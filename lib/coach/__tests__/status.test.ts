import { describe, expect, it, vi } from "vitest";

import { SlidingWindowRateLimiter } from "../rate-limit";
import { handleStatusRequest } from "../status";

function limiter(limit = 10) {
  return new SlidingWindowRateLimiter({
    limit,
    windowMs: 60_000,
    burst: limit,
    burstWindowMs: 10_000,
    maxClients: 10,
    now: () => 0,
  });
}

const get = (headers: Record<string, string> = {}) =>
  new Request("https://app.test/api/coach/status", {
    headers: { origin: "https://app.test", ...headers },
  });

describe("handleStatusRequest", () => {
  it("reports a missing key without calling xAI", async () => {
    const fetchMock = vi.fn<typeof fetch>();
    const response = await handleStatusRequest(get(), {
      env: {},
      rateLimiter: limiter(),
      fetch: fetchMock,
    });
    expect(await response.json()).toEqual({ configured: false, upstream: null, model: null });
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("reports ok when xAI accepts the key and never echoes it", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => new Response("{}", { status: 200 }));
    const response = await handleStatusRequest(get(), {
      env: { XAI_API_KEY: "xai-secret-key" },
      rateLimiter: limiter(),
      fetch: fetchMock,
    });
    const text = await response.text();
    expect(JSON.parse(text)).toEqual({ configured: true, upstream: "ok", model: "grok-4.7" });
    expect(text).not.toContain("secret");
    const [, init] = fetchMock.mock.calls[0];
    expect((init?.headers as Record<string, string>).Authorization).toBe("Bearer xai-secret-key");
  });

  it.each([
    [401, "rejected"],
    [403, "rejected"],
    [500, "http_500"],
  ])("maps an upstream %i to %s", async (status, expected) => {
    const response = await handleStatusRequest(get(), {
      env: { XAI_API_KEY: "k" },
      rateLimiter: limiter(),
      fetch: async () => new Response("no", { status }),
    });
    expect((await response.json()).upstream).toBe(expected);
  });

  it("reports a network failure", async () => {
    const response = await handleStatusRequest(get(), {
      env: { XAI_API_KEY: "k" },
      rateLimiter: limiter(),
      fetch: async () => {
        throw new Error("down");
      },
    });
    expect((await response.json()).upstream).toBe("network");
  });

  it("refuses cross-site and rate-limited requests", async () => {
    const deps = { env: { XAI_API_KEY: "k" }, rateLimiter: limiter(1), fetch: async () => new Response("{}") };
    expect((await handleStatusRequest(get({ "sec-fetch-site": "cross-site" }), deps)).status).toBe(403);
    expect((await handleStatusRequest(get(), deps)).status).toBe(200);
    expect((await handleStatusRequest(get(), deps)).status).toBe(429);
  });
});
