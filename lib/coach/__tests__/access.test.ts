import { describe, expect, it, vi } from "vitest";

import { paidAccess } from "../access";
import { handleCoachRequest, type CoachHttpDeps } from "../http";
import { SlidingWindowRateLimiter } from "../rate-limit";
import { jsonResponse, noSleep, responsesBody } from "./fixtures";

const CODE = "practice-code";

function post(headers: Record<string, string> = {}) {
  return new Request("https://soz.test/api/coach", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      origin: "https://soz.test",
      ...headers,
    },
    body: JSON.stringify({
      locale: "tr",
      mode: "freeChat",
      messages: [{ role: "user", text: "Merhaba" }],
    }),
  });
}

function deps(env: Record<string, string | undefined>): CoachHttpDeps {
  return {
    env,
    fetch: vi.fn<typeof fetch>(async () => jsonResponse(responsesBody("Selam"))),
    rateLimiter: new SlidingWindowRateLimiter({
      limit: 5,
      windowMs: 60_000,
      burst: 5,
      burstWindowMs: 10_000,
      maxClients: 10,
      now: () => 0,
    }),
    sleep: noSleep,
  };
}

describe("paidAccess", () => {
  it("stays locked until a long enough code is configured", () => {
    expect(paidAccess(new Headers(), {})).toBe("locked");
    expect(paidAccess(new Headers(), { COACH_ACCESS_CODE: "short" })).toBe("locked");
    expect(paidAccess(new Headers({ "x-coach-code": CODE }), { COACH_ACCESS_CODE: CODE })).toBe("ok");
    expect(paidAccess(new Headers({ "x-coach-code": "wrong-code" }), { COACH_ACCESS_CODE: CODE })).toBe(
      "required",
    );
  });
});

describe("paid routes", () => {
  it("does not call the model when the practice code is missing", async () => {
    const env = deps({ XAI_API_KEY: "k" });
    const response = await handleCoachRequest(post({ "x-coach-code": CODE }), env);
    expect(response.status).toBe(503);
    expect(await response.json()).toEqual({ error: "coach_locked" });
    expect(env.fetch).not.toHaveBeenCalled();
  });

  it("does not call the model for a wrong code and does not echo it", async () => {
    const env = deps({ XAI_API_KEY: "k", COACH_ACCESS_CODE: CODE });
    const response = await handleCoachRequest(post({ "x-coach-code": "not-the-code" }), env);
    const text = await response.text();
    expect(response.status).toBe(401);
    expect(JSON.parse(text)).toEqual({ error: "coach_code_required" });
    expect(text).not.toContain(CODE);
    expect(env.fetch).not.toHaveBeenCalled();
  });

  it("calls the model only after the code matches", async () => {
    const env = deps({ XAI_API_KEY: "k", COACH_ACCESS_CODE: CODE });
    const response = await handleCoachRequest(post({ "x-coach-code": CODE }), env);
    expect(response.status).toBe(200);
    expect(env.fetch).toHaveBeenCalledOnce();
  });
});
