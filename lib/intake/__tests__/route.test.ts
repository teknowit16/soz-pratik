import { describe, expect, it, vi } from "vitest";

import { jsonResponse, noSleep, responsesBody } from "@/lib/coach/__tests__/fixtures";
import { GLOBAL_BUCKET, createSecurityBooks } from "@/lib/security/quota";
import { mintSessionToken } from "@/lib/security";

import { handleIntakeAnalyze, handleIntakeFollowups, type IntakeHttpDeps } from "../http";
import { INTAKE_DISCLAIMER } from "../service";

const SECRET = "test-session-secret-value";

const scores = {
  severity: 4,
  severityBest: 2,
  severityWorst: 6,
  variability: 4,
  speechPercent: 50,
  clutteringPercent: 0,
  avoidance: "high",
  avoidanceMean: 2.5,
  anxiety: "moderate",
  anxietyIndex: 0.4,
  phq2: 1,
  gad2: 2,
  impactPercent: 40,
  situations: ["phone"],
  goals: ["phone"],
  techniques: ["easyOnset"],
  flags: [],
  weeklyTarget: 50,
  startLevel: 6,
  priorities: ["avoidance"],
  needsReferral: false,
  highDistress: false,
  sampleRating: null,
  readingRate: null,
  spontaneousRate: null,
};

function body(note = "Toplantılarda zorlanıyorum.", followups: { question: string; answer: string }[] = []) {
  return { locale: "tr", scores, note, followups };
}

function harness(env: Record<string, string | undefined> = { XAI_API_KEY: "test-key" }) {
  const now = 1_700_000_000_000;
  const books = createSecurityBooks();
  const deps: IntakeHttpDeps = {
    env: { SESSION_SECRET: SECRET, ...env },
    books,
    now: () => now,
    fetch: async () => jsonResponse(responsesBody("unused")),
    sleep: noSleep,
  };
  return {
    deps,
    books,
    now,
    token: () => mintSessionToken(deps.env, now).token,
  };
}

function post(token: string | null, payload: unknown, headers: Record<string, string> = {}) {
  return new Request("https://soz.test/api/intake/followups", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      origin: "https://soz.test",
      "sec-fetch-site": "same-origin",
      "x-forwarded-for": "203.0.113.10",
      ...(token === null ? {} : { "X-Soz-Session": token }),
      ...headers,
    },
    body: JSON.stringify(payload),
  });
}

const narrative = {
  summary: "Telefon ve toplantılarda pratik, yumuşak başlangıçla küçük adımlar halinde ilerleyebilir.",
  strengths: ["Konuşmayı denemeye devam ediyor"],
  priorities: ["Telefonda kısa bir cümle"],
  startLevel: 6,
  techniques: ["easyOnset"],
  situations: ["phone"],
  weeklyTarget: 50,
  flags: [],
};

describe("intake routes", () => {
  it("returns three questions at chat cost and does not log the note", async () => {
    const box = harness();
    const fetchMock = vi.fn<typeof fetch>(async () =>
      jsonResponse(
        responsesBody("Telefonda en çok ne zor geliyor?\nToplantıda bir cümle denemek ister misin?\nBu hafta neye vakit ayırabilirsin?"),
      ),
    );
    const log = vi.fn();
    const response = await handleIntakeFollowups(
      post(box.token(), body("GIZLI-NOT-42")),
      { ...box.deps, fetch: fetchMock, log },
    );
    expect(response.status).toBe(200);
    expect(response.headers.get("cache-control")).toBe("no-store");
    const json = await response.json();
    expect(json.questions).toHaveLength(3);
    expect(json.questions[0]).toContain("?");
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(1);
    const sent = JSON.parse(String(fetchMock.mock.calls[0][1]?.body));
    expect(sent.max_output_tokens).toBe(400);
    expect(sent.input[1].content).toContain("GIZLI-NOT-42");
    expect(log).not.toHaveBeenCalled();
  });

  it("does not charge or call the model when the API key is missing", async () => {
    const box = harness({});
    const fetchMock = vi.fn<typeof fetch>();
    const log = vi.fn();
    const response = await handleIntakeFollowups(post(box.token(), body()), {
      ...box.deps,
      fetch: fetchMock,
      log,
    });
    expect(response.status).toBe(503);
    expect(await response.json()).toEqual({ error: "ai_unavailable" });
    expect(fetchMock).not.toHaveBeenCalled();
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(0);
    expect(log.mock.calls.flat().join(" ")).toContain("not_configured");
    expect(log.mock.calls.flat().join(" ")).not.toContain("Toplantılarda");
  });

  it("returns a crisis result for self-harm text and lets an idiom through", async () => {
    const box = harness();
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse(responsesBody("Bir soru daha var mı?\nİkinci soru nedir?\nÜçüncü soru gelir mi?")));
    const crisis = await handleIntakeFollowups(
      post(box.token(), body("kendime zarar vermek istiyorum")),
      { ...box.deps, fetch: fetchMock },
    );
    expect(crisis.status).toBe(200);
    expect(await crisis.json()).toEqual({ crisis: true });
    expect(fetchMock).not.toHaveBeenCalled();
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(1);

    const idiom = await handleIntakeFollowups(
      post(box.token(), body("öldürücü bir sunum hazırlıyorum")),
      { ...box.deps, fetch: fetchMock },
    );
    expect(idiom.status).toBe(200);
    expect(fetchMock).toHaveBeenCalledOnce();
  });

  it("rate limits a burst of crisis notes and still does not call the model", async () => {
    const box = harness();
    const token = box.token();
    const fetchMock = vi.fn<typeof fetch>();
    for (let i = 0; i < 12; i += 1) {
      const allowed = await handleIntakeFollowups(
        post(token, body("kendime zarar vermek istiyorum")),
        { ...box.deps, fetch: fetchMock },
      );
      expect(allowed.status).toBe(200);
    }
    const limited = await handleIntakeFollowups(
      post(token, body("kendime zarar vermek istiyorum")),
      { ...box.deps, fetch: fetchMock },
    );
    expect(limited.status).toBe(429);
    expect(await limited.json()).toEqual({ error: "rate_limited" });
    expect(fetchMock).not.toHaveBeenCalled();
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(12);
  });

  it("answers 503 when the model does not write three questions", async () => {
    const box = harness();
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse(responsesBody("Tamam.")));
    const response = await handleIntakeFollowups(post(box.token(), body()), { ...box.deps, fetch: fetchMock });
    expect(response.status).toBe(503);
    expect(await response.json()).toEqual({ error: "ai_unavailable" });
  });

  it("returns a narrative with the fixed disclaimer and refuses a broken one", async () => {
    const box = harness();
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse(responsesBody(JSON.stringify(narrative))));
    const log = vi.fn();
    const response = await handleIntakeAnalyze(post(box.token(), body("GIZLI-NOT-42")), {
      ...box.deps,
      fetch: fetchMock,
      log,
    });
    expect(response.status).toBe(200);
    const json = await response.json();
    expect(json.disclaimer).toBe(INTAKE_DISCLAIMER.tr);
    expect(json.summary).toBe(narrative.summary);
    expect(json.weeklyTarget).toBe(50);
    const sent = JSON.parse(String(fetchMock.mock.calls[0][1]?.body));
    expect(sent.max_output_tokens).toBe(1200);
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(1);
    expect(log.mock.calls.flat().join(" ")).not.toContain("GIZLI-NOT-42");

    const broken = await handleIntakeAnalyze(post(box.token(), body()), {
      ...box.deps,
      fetch: vi.fn<typeof fetch>(async () => jsonResponse(responsesBody("not json"))),
    });
    expect(broken.status).toBe(503);
    expect(await broken.json()).toEqual({ error: "ai_unavailable" });
  });

  it("rejects a bad session and a bad body before spending the budget", async () => {
    const box = harness();
    const missing = await handleIntakeFollowups(post(null, body()), box.deps);
    expect(missing.status).toBe(401);
    expect(await missing.json()).toEqual({ error: "session_invalid" });

    const cross = await handleIntakeFollowups(
      post(box.token(), body(), { "sec-fetch-site": "cross-site" }),
      box.deps,
    );
    expect(cross.status).toBe(403);

    const invalid = await handleIntakeFollowups(post(box.token(), { locale: "tr" }), box.deps);
    expect(invalid.status).toBe(400);
    expect(await invalid.json()).toEqual({ error: "invalid_request" });

    const huge = await handleIntakeFollowups(
      post(box.token(), body(), { "content-length": "999999" }),
      box.deps,
    );
    expect(huge.status).toBe(413);
    expect(box.books.budget.used(GLOBAL_BUCKET, box.now)).toBe(0);
  });
});
