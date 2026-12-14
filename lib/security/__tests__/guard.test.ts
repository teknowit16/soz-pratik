import { createHmac } from "node:crypto";
import { describe, expect, it, vi } from "vitest";
import { z } from "zod";

import { POST } from "@/app/api/session/route";
import {
  PAID_COSTS,
  PAID_LIMITS,
  SPEECH_CAPS,
  admitPaidRequest,
  dailyBudget,
  guardPaidJson,
  handleSessionRequest,
  inspectSpeechAudio,
  mintSessionToken,
  openPaidRequest,
  quoteSpeechText,
  speakCost,
  type SecurityDeps,
} from "@/lib/security";

import { GLOBAL_BUCKET, createSecurityBooks } from "../quota";
import { issueSessionToken } from "../session";

const SECRET = "test-session-secret-value";
const SCHEMA = z.strictObject({ text: z.string().min(1).max(40) });

function harness(budget?: string) {
  let now = 1_700_000_000_000;
  const deps: SecurityDeps = {
    env: { SESSION_SECRET: SECRET, ...(budget === undefined ? {} : { COACH_DAILY_BUDGET: budget }) },
    books: createSecurityBooks(),
    now: () => now,
  };
  return {
    deps,
    books: deps.books ?? createSecurityBooks(),
    get now() {
      return now;
    },
    set now(value: number) {
      now = value;
    },
    token(at = now) {
      return mintSessionToken(deps.env, at);
    },
  };
}

function sessionRequest(headers: Record<string, string> = {}, body?: string): Request {
  return new Request("https://soz.test/api/session", {
    method: "POST",
    headers: {
      origin: "https://soz.test",
      "sec-fetch-site": "same-origin",
      "x-forwarded-for": "203.0.113.10",
      ...headers,
    },
    body,
  });
}

function paidRequest(
  token: string | null,
  body: string,
  headers: Record<string, string> = {},
): Request {
  return new Request("https://soz.test/api/coach", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      origin: "https://soz.test",
      "sec-fetch-site": "same-origin",
      "x-forwarded-for": "203.0.113.10",
      ...(token === null ? {} : { "X-Soz-Session": token }),
      ...headers,
    },
    body,
  });
}

async function guard(
  box: ReturnType<typeof harness>,
  token: string | null,
  body: string,
  headers: Record<string, string> = {},
  cost: number | ((value: { text: string }) => number) = PAID_COSTS.chat,
) {
  return guardPaidJson(
    paidRequest(token, body, headers),
    { schema: SCHEMA, maxBytes: 2_048, cost },
    box.deps,
  );
}

async function errorBody(response: Response): Promise<{ error?: string }> {
  return response.json() as Promise<{ error?: string }>;
}

describe("session tokens", () => {
  it("mint a token that verifies only under the same secret", () => {
    const box = harness();
    const minted = box.token();
    expect(minted.token.split(".")).toHaveLength(2);
    const claims = JSON.parse(Buffer.from(minted.token.split(".")[0], "base64url").toString("utf8"));
    expect(Object.keys(claims).sort()).toEqual(["exp", "iat", "sid"]);
    expect(minted.sessionId).toBe(claims.sid);
    expect(minted.expiresAt).toBe(Math.floor(box.now / 1000) * 1000 + PAID_LIMITS.sessionTtlMs);

    const verified = openPaidRequest(paidRequest(minted.token, "{}"), box.deps);
    expect(verified.ok).toBe(true);
    if (verified.ok) expect(verified.value.sessionId).toBe(minted.sessionId);

    const other = { SESSION_SECRET: "another-session-secret-value" };
    expect(openPaidRequest(paidRequest(minted.token, "{}"), { ...box.deps, env: other }).ok).toBe(false);
  });

  it("rejects expiry, a stretched lifetime, a future issue time and extra claims", () => {
    const box = harness();
    const minted = box.token();
    const second = Math.floor(box.now / 1000);
    expect(
      openPaidRequest(paidRequest(minted.token, "{}"), { ...box.deps, now: () => minted.expiresAt - 1000 }).ok,
    ).toBe(true);
    expect(
      openPaidRequest(paidRequest(minted.token, "{}"), { ...box.deps, now: () => minted.expiresAt }).ok,
    ).toBe(false);

    const sid = "abcdefghij0123456789ab";
    const stretched = issueSessionToken({ sid, iat: second, exp: second + 3 * 60 * 60 }, box.deps.env);
    const early = issueSessionToken({ sid, iat: second + 120, exp: second + 180 }, box.deps.env);
    expect(openPaidRequest(paidRequest(stretched, "{}"), box.deps).ok).toBe(false);
    expect(openPaidRequest(paidRequest(early, "{}"), box.deps).ok).toBe(false);

    const payload = Buffer.from(
      JSON.stringify({ sid, iat: second, exp: second + 60, role: "admin" }),
    ).toString("base64url");
    const signature = createHmac("sha256", Buffer.from(SECRET, "utf8")).update(payload).digest("base64url");
    expect(openPaidRequest(paidRequest(`${payload}.${signature}`, "{}"), box.deps).ok).toBe(false);
  });

  it("rejects a forged signature and does not treat a short secret as configured", () => {
    const box = harness();
    const minted = box.token();
    const [payload, signature] = minted.token.split(".");
    const forged = `${payload}.${signature.slice(0, -1)}${signature.endsWith("a") ? "b" : "a"}`;
    expect(openPaidRequest(paidRequest(forged, "{}"), box.deps).ok).toBe(false);

    const anonymous = mintSessionToken({}, box.now);
    expect(openPaidRequest(paidRequest(anonymous.token, "{}"), { ...box.deps, env: {} }).ok).toBe(true);
    expect(
      openPaidRequest(paidRequest(anonymous.token, "{}"), { ...box.deps, env: { SESSION_SECRET: "short" } }).ok,
    ).toBe(true);
    expect(
      openPaidRequest(paidRequest(anonymous.token, "{}"), {
        ...box.deps,
        env: { SESSION_SECRET: "soz-dev-session-key" },
      }).ok,
    ).toBe(false);
    expect(anonymous.token).not.toContain("soz-dev-session-key");
  });
});

describe("POST /api/session", () => {
  it("returns a token the paid guard accepts", async () => {
    const box = harness();
    const response = await handleSessionRequest(sessionRequest(), box.deps);
    expect(response.status).toBe(200);
    expect(response.headers.get("cache-control")).toBe("no-store");
    const body = (await response.json()) as { token: string; expiresAt: string };
    expect(Object.keys(body).sort()).toEqual(["expiresAt", "token"]);
    expect(body.expiresAt).toBe(new Date(Math.floor(box.now / 1000) * 1000 + PAID_LIMITS.sessionTtlMs).toISOString());
    const opened = openPaidRequest(paidRequest(body.token, "{}"), box.deps);
    expect(opened.ok).toBe(true);
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(0);
  });

  it("refuses cross-site and oversized mints before they spend the mint quota", async () => {
    const box = harness();
    for (let i = 0; i < 3; i += 1) {
      const cross = await handleSessionRequest(
        sessionRequest({ "sec-fetch-site": "cross-site" }),
        box.deps,
      );
      expect(cross.status).toBe(403);
      const huge = await handleSessionRequest(
        sessionRequest({ "content-length": "5000" }),
        box.deps,
      );
      expect(huge.status).toBe(413);
    }
    for (let i = 0; i < PAID_LIMITS.mintPerMinute; i += 1) {
      expect((await handleSessionRequest(sessionRequest(), box.deps)).status).toBe(200);
    }
    const limited = await handleSessionRequest(sessionRequest(), box.deps);
    expect(limited.status).toBe(429);
    expect(limited.headers.get("retry-after")).toBe("60");
    expect(await errorBody(limited)).toEqual({ error: "rate_limited" });
    expect((await handleSessionRequest(sessionRequest({ "x-forwarded-for": "203.0.113.11" }), box.deps)).status).toBe(
      200,
    );
  });

  it("is the route the app publishes", () => {
    expect(POST).toEqual(expect.any(Function));
  });
});

describe("paid request order", () => {
  it("checks cross-site, then the session, then the body, and only then spends", async () => {
    const box = harness();
    const minted = box.token();
    const cost = vi.fn(() => PAID_COSTS.chat);
    const secret = "UNIQUE-SECRET-PHRASE";

    const cross = await guardPaidJson(
      paidRequest(null, `{"text":"${secret}"}`, {
        "sec-fetch-site": "cross-site",
        "content-length": "999999",
      }),
      { schema: SCHEMA, maxBytes: 2_048, cost },
      box.deps,
    );
    expect(cross.ok).toBe(false);
    if (!cross.ok) {
      expect(cross.response.status).toBe(403);
      expect(await cross.response.text()).not.toContain(secret);
    }

    const missing = await guardPaidJson(
      paidRequest(null, `{"text":"${secret}"}`, { "content-length": "999999" }),
      { schema: SCHEMA, maxBytes: 2_048, cost },
      box.deps,
    );
    expect(missing.ok).toBe(false);
    if (!missing.ok) expect(missing.response.status).toBe(401);

    const forged = await guard(box, `${minted.token}x`, `{"text":"${secret}"}`);
    expect(forged.ok).toBe(false);
    if (!forged.ok) {
      expect(forged.response.status).toBe(401);
      expect(await errorBody(forged.response)).toEqual({ error: "session_invalid" });
    }

    const typed = await guard(box, minted.token, `{"text":"${secret}"}`, { "content-type": "text/plain" });
    expect(typed.ok).toBe(false);
    if (!typed.ok) expect(typed.response.status).toBe(415);

    const broken = await guard(box, minted.token, "{not json");
    expect(broken.ok).toBe(false);
    if (!broken.ok) {
      expect(broken.response.status).toBe(400);
      expect(await broken.response.text()).toBe('{"error":"invalid_json"}');
    }

    const invalid = await guard(box, minted.token, `{"text":"","leak":"${secret}"}`);
    expect(invalid.ok).toBe(false);
    if (!invalid.ok) {
      expect(await invalid.response.text()).toBe('{"error":"invalid_request"}');
    }
    expect(cost).not.toHaveBeenCalled();
    expect(box.books.sessionMinute.used(minted.sessionId, box.now)).toBe(0);
    expect(box.books.globalMinute.used(GLOBAL_BUCKET, box.now)).toBe(0);
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(0);

    const allowed = await guard(box, minted.token, '{"text":"merhaba"}', {}, cost);
    expect(allowed.ok).toBe(true);
    if (allowed.ok) {
      expect(allowed.value).toEqual({ text: "merhaba" });
      expect(allowed.admission.sessionId).toBe(minted.sessionId);
      expect(allowed.admission.clientKey).toBe("203.0.113.10");
    }
    expect(cost).toHaveBeenCalledTimes(1);
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(PAID_COSTS.chat);
  });

  it("uses the last forwarded hop and allows the native app's origin", () => {
    const box = harness();
    const minted = box.token();
    const opened = openPaidRequest(
      paidRequest(minted.token, "{}", {
        "x-forwarded-for": "1.1.1.1, 198.51.100.9",
        origin: "https://phone.example",
        "sec-fetch-site": "none",
      }),
      box.deps,
    );
    expect(opened.ok).toBe(true);
    if (opened.ok) expect(opened.value.clientKey).toBe("198.51.100.9");

    expect(
      openPaidRequest(paidRequest(minted.token, "{}", { "sec-fetch-site": "" }), box.deps).ok,
    ).toBe(false);
    expect(
      openPaidRequest(
        paidRequest(minted.token, "{}", { origin: "https://phone.example", "sec-fetch-site": "" }),
        box.deps,
      ).ok,
    ).toBe(false);
    expect(
      openPaidRequest(paidRequest(minted.token, "{}", { "sec-fetch-site": "same-origin" }), box.deps).ok,
    ).toBe(true);
    expect(
      openPaidRequest(paidRequest(minted.token, "{}", { "sec-fetch-site": "same-site" }), box.deps).ok,
    ).toBe(false);
  });
});

describe("quotas", () => {
  function admit(box: ReturnType<typeof harness>, sessionId: string, clientKey: string, cost = 1) {
    return admitPaidRequest({ sessionId, clientKey }, cost, box.deps);
  }

  it("stops one session at 12 per minute without touching the shared ceiling", async () => {
    const box = harness();
    for (let i = 0; i < PAID_LIMITS.sessionPerMinute; i += 1) {
      expect((await admit(box, "session-a", "203.0.113.1")).ok).toBe(true);
    }
    const blocked = await admit(box, "session-a", "203.0.113.1");
    expect(blocked.ok).toBe(false);
    if (!blocked.ok) {
      expect(blocked.response.status).toBe(429);
      expect(blocked.response.headers.get("retry-after")).toBe("60");
      expect(await errorBody(blocked.response)).toEqual({ error: "rate_limited" });
    }
    expect(box.books.globalMinute.used(GLOBAL_BUCKET, box.now)).toBe(PAID_LIMITS.sessionPerMinute);
    expect((await admit(box, "session-b", "203.0.113.1")).ok).toBe(true);
  });

  it("stops one client at 30 per minute so they cannot fill the global ceiling", async () => {
    const box = harness();
    const ip = "203.0.113.30";
    for (let session = 0; session < 3; session += 1) {
      const room = session < 2 ? PAID_LIMITS.sessionPerMinute : 6;
      for (let n = 0; n < room; n += 1) {
        expect((await admit(box, `s-${session}`, ip)).ok).toBe(true);
      }
    }
    const blocked = await admit(box, "s-extra", ip);
    expect(blocked.ok).toBe(false);
    if (!blocked.ok) expect(blocked.response.status).toBe(429);
    expect(box.books.globalMinute.used(GLOBAL_BUCKET, box.now)).toBe(PAID_LIMITS.clientPerMinute);
    expect((await admit(box, "other", "203.0.113.31")).ok).toBe(true);
  });

  it("returns coach_busy when the shared minute ceiling is reached and does not record the refusal", async () => {
    const box = harness();
    for (let i = 0; i < PAID_LIMITS.sessionPerMinute; i += 1) {
      expect((await admit(box, "full-session", "198.51.100.1")).ok).toBe(true);
    }
    let shared = PAID_LIMITS.sessionPerMinute;
    const others = [
      ["198.51.100.2", 30],
      ["198.51.100.3", 30],
      ["198.51.100.4", 30],
      ["198.51.100.5", 18],
    ] as const;
    for (const [ip, count] of others) {
      for (let n = 0; n < count; n += 1) {
        const session = `g-${ip}-${Math.floor(n / PAID_LIMITS.sessionPerMinute)}`;
        expect((await admit(box, session, ip)).ok).toBe(true);
        shared += 1;
      }
    }
    expect(shared).toBe(PAID_LIMITS.globalPerMinute);
    expect(box.books.globalMinute.used(GLOBAL_BUCKET, box.now)).toBe(PAID_LIMITS.globalPerMinute);

    const ownLimit = await admit(box, "full-session", "198.51.100.1");
    expect(ownLimit.ok).toBe(false);
    if (!ownLimit.ok) expect(ownLimit.response.status).toBe(429);

    const busy = await admit(box, "fresh-session", "198.51.100.9");
    expect(busy.ok).toBe(false);
    if (!busy.ok) {
      expect(busy.response.status).toBe(503);
      expect(busy.response.headers.get("retry-after")).toBe("60");
      expect(await errorBody(busy.response)).toEqual({ error: "coach_busy" });
    }
    expect(box.books.globalMinute.used(GLOBAL_BUCKET, box.now)).toBe(PAID_LIMITS.globalPerMinute);
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(PAID_LIMITS.globalPerMinute);
    expect(box.books.sessionMinute.used("fresh-session", box.now)).toBe(0);
  });

  it("enforces the session day cap with a long retry", async () => {
    const box = harness();
    let admitted = 0;
    for (let i = 0; i < PAID_LIMITS.sessionPerDay + 1; i += 1) {
      if (i > 0 && i % 10 === 0) box.now += 60_000;
      const result = await admit(box, "day-session", "203.0.113.40");
      if (result.ok) {
        admitted += 1;
      } else {
        expect(i).toBe(PAID_LIMITS.sessionPerDay);
        expect(result.response.status).toBe(429);
        expect(Number(result.response.headers.get("retry-after"))).toBeGreaterThan(3_600);
      }
    }
    expect(admitted).toBe(PAID_LIMITS.sessionPerDay);
  });

  it("spends the daily budget only for admitted calls", async () => {
    const box = harness("3");
    expect((await admit(box, "b1", "203.0.113.50", 2)).ok).toBe(true);
    const tooMuch = await admit(box, "b2", "203.0.113.50", 2);
    expect(tooMuch.ok).toBe(false);
    if (!tooMuch.ok) expect(tooMuch.response.status).toBe(503);
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(2);
    expect((await admit(box, "b3", "203.0.113.50", 1)).ok).toBe(true);
    const empty = await admit(box, "b4", "203.0.113.50", 1);
    expect(empty.ok).toBe(false);
    if (!empty.ok) expect(empty.response.status).toBe(503);
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(3);

    const minted = box.token();
    const invalid = await guard(box, minted.token, "{");
    expect(invalid.ok).toBe(false);
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(3);
  });

  it("reads the daily budget from the environment", () => {
    expect(dailyBudget({})).toBe(PAID_LIMITS.defaultDailyBudget);
    expect(dailyBudget({ COACH_DAILY_BUDGET: "50" })).toBe(50);
    expect(dailyBudget({ COACH_DAILY_BUDGET: "0" })).toBe(PAID_LIMITS.defaultDailyBudget);
    expect(dailyBudget({ COACH_DAILY_BUDGET: "nope" })).toBe(PAID_LIMITS.defaultDailyBudget);
    expect(dailyBudget({ COACH_DAILY_BUDGET: "1000001" })).toBe(PAID_LIMITS.defaultDailyBudget);
    expect(dailyBudget({ COACH_DAILY_BUDGET: "1000000" })).toBe(1_000_000);
  });
});

describe("speech caps", () => {
  it("prices speech by started slices of 400 characters and caps the length", () => {
    expect(speakCost(1)).toBe(1);
    expect(speakCost(PAID_COSTS.speakCharsPerUnit)).toBe(1);
    expect(speakCost(PAID_COSTS.speakCharsPerUnit + 1)).toBe(2);
    expect(speakCost(800)).toBe(2);
    expect(speakCost(801)).toBe(3);
    expect(quoteSpeechText("ğ".repeat(400))).toEqual({ ok: true, chars: 400, cost: 1 });
    expect(quoteSpeechText("👍".repeat(401))).toEqual({ ok: true, chars: 401, cost: 2 });
    expect(quoteSpeechText("a".repeat(SPEECH_CAPS.maxTtsChars)).ok).toBe(true);
    expect(quoteSpeechText("a".repeat(SPEECH_CAPS.maxTtsChars + 1))).toEqual({ ok: false });
    expect(quoteSpeechText("")).toEqual({ ok: false });
  });

  it("accepts a minute of 16-bit mono audio and rejects size, format and duration", () => {
    const oneSecond = pcmWav(1, 16_000);
    const heard = inspectSpeechAudio(oneSecond);
    expect(heard).toEqual({ ok: true, durationMs: 1000, sampleRate: 16_000 });

    const minute = pcmWav(60, 8_000);
    expect(inspectSpeechAudio(minute).ok).toBe(true);
    const long = pcmWav(61, 8_000);
    expect(inspectSpeechAudio(long)).toEqual({ ok: false, problem: "duration" });

    expect(speechProblem(new Uint8Array(SPEECH_CAPS.minAudioBytes - 1))).toBe("size");
    expect(speechProblem(new Uint8Array(SPEECH_CAPS.maxAudioBytes + 1))).toBe("size");
    expect(speechProblem(new Uint8Array(2_048))).toBe("format");

    const warped = pcmWav(1, 16_000);
    new DataView(warped.buffer).setUint32(28, 999, true);
    expect(speechProblem(warped)).toBe("format");
    expect(inspectSpeechAudio(wavWithJunkChunk()).ok).toBe(true);
  });
});

function speechProblem(bytes: Uint8Array): string | null {
  const result = inspectSpeechAudio(bytes);
  return result.ok ? null : result.problem;
}

function pcmWav(seconds: number, sampleRate: number): Uint8Array {
  const dataBytes = Math.round(seconds * sampleRate) * 2;
  const bytes = new Uint8Array(44 + dataBytes);
  const view = new DataView(bytes.buffer);
  writeTag(bytes, 0, "RIFF");
  view.setUint32(4, bytes.length - 8, true);
  writeTag(bytes, 8, "WAVE");
  writeTag(bytes, 12, "fmt ");
  view.setUint32(16, 16, true);
  view.setUint16(20, 1, true);
  view.setUint16(22, 1, true);
  view.setUint32(24, sampleRate, true);
  view.setUint32(28, sampleRate * 2, true);
  view.setUint16(32, 2, true);
  view.setUint16(34, 16, true);
  writeTag(bytes, 36, "data");
  view.setUint32(40, dataBytes, true);
  return bytes;
}

/** fmt, a padding junk chunk, then data. The walk must not assume a 44-byte header. */
function wavWithJunkChunk(): Uint8Array {
  const dataBytes = 1_000;
  const bytes = new Uint8Array(12 + 24 + 12 + 8 + dataBytes);
  const view = new DataView(bytes.buffer);
  writeTag(bytes, 0, "RIFF");
  view.setUint32(4, bytes.length - 8, true);
  writeTag(bytes, 8, "WAVE");
  writeTag(bytes, 12, "fmt ");
  view.setUint32(16, 16, true);
  view.setUint16(20, 1, true);
  view.setUint16(22, 1, true);
  view.setUint32(24, 16_000, true);
  view.setUint32(28, 32_000, true);
  view.setUint16(32, 2, true);
  view.setUint16(34, 16, true);
  writeTag(bytes, 36, "JUNK");
  view.setUint32(40, 4, true);
  writeTag(bytes, 48, "data");
  view.setUint32(52, dataBytes, true);
  return bytes;
}

function writeTag(bytes: Uint8Array, offset: number, value: string): void {
  for (let i = 0; i < 4; i += 1) bytes[offset + i] = value.charCodeAt(i);
}
