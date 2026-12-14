import { describe, expect, it, vi } from "vitest";

import {
  callGrok,
  DEFAULT_XAI_MODEL,
  extractOutputText,
  grokConfigFromEnv,
  XAI_RESPONSES_URL,
} from "../grok";
import { jsonResponse, noSleep, responsesBody } from "./fixtures";

const config = { apiKey: "test-key", model: "grok-4.7" };
const input = [
  { role: "system" as const, content: "Be kind." },
  { role: "user" as const, content: "Merhaba" },
];

describe("grokConfigFromEnv", () => {
  it("needs a key and falls back to the default model", () => {
    expect(grokConfigFromEnv({})).toBeNull();
    expect(grokConfigFromEnv({ XAI_API_KEY: "  " })).toBeNull();
    expect(grokConfigFromEnv({ XAI_API_KEY: "k" })).toEqual({ apiKey: "k", model: DEFAULT_XAI_MODEL });
    expect(grokConfigFromEnv({ XAI_API_KEY: "k", XAI_MODEL: "grok-4.6" })?.model).toBe("grok-4.6");
    expect(grokConfigFromEnv({ XAI_API_KEY: "k", XAI_MODEL: "bad model;" })?.model).toBe(
      DEFAULT_XAI_MODEL,
    );
  });
});

describe("extractOutputText", () => {
  it("joins output_text parts of message items", () => {
    expect(extractOutputText(responsesBody("Merhaba!"))).toEqual({ ok: true, text: "Merhaba!" });
  });

  it.each([
    ["no output array", { id: "x" }],
    ["output is not an array", { output: "text" }],
    ["message item without content", { output: [{ type: "message" }] }],
    ["only reasoning", { output: [{ type: "reasoning" }] }],
  ])("rejects %s", (_, body) => {
    expect(extractOutputText(body).ok).toBe(false);
  });

  it("treats an incomplete response as a failure", () => {
    expect(extractOutputText(responsesBody("Half", "incomplete"))).toEqual({
      ok: false,
      reason: "incomplete",
    });
  });
});

describe("callGrok", () => {
  it("posts a Responses request and parses the reply", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse(responsesBody("Tabii!")));
    const result = await callGrok(config, { input, maxOutputTokens: 512, fetch: fetchMock });

    expect(result).toEqual({ ok: true, text: "Tabii!" });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toBe(XAI_RESPONSES_URL);
    expect(init?.method).toBe("POST");
    expect(new Headers(init?.headers).get("authorization")).toBe("Bearer test-key");
    expect(JSON.parse(String(init?.body))).toEqual({
      model: "grok-4.7",
      input,
      store: false,
      max_output_tokens: 512,
      reasoning: { effort: "low" },
    });
  });

  it("turns reasoning off for grok-4.3 so a coach reply stays short", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse(responsesBody("Merhaba")));
    await callGrok({ apiKey: "k", model: "grok-4.3" }, { input, maxOutputTokens: 256, fetch: fetchMock });
    expect(JSON.parse(String(fetchMock.mock.calls[0][1]?.body)).reasoning).toEqual({ effort: "none" });
  });

  it("omits the reasoning effort for models that do not document it", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse(responsesBody("Hi")));
    await callGrok({ ...config, model: "grok-4.20-0309-non-reasoning" }, {
      input,
      maxOutputTokens: 512,
      fetch: fetchMock,
    });
    expect(JSON.parse(String(fetchMock.mock.calls[0][1]?.body))).not.toHaveProperty("reasoning");
  });

  it("retries once after a 5xx", async () => {
    const fetchMock = vi
      .fn<typeof fetch>()
      .mockResolvedValueOnce(jsonResponse({ error: "busy" }, 503))
      .mockResolvedValueOnce(jsonResponse(responsesBody("Second try")));
    const sleep = vi.fn(noSleep);
    const result = await callGrok(config, { input, maxOutputTokens: 512, fetch: fetchMock, sleep });
    expect(result).toEqual({ ok: true, text: "Second try" });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(sleep).toHaveBeenCalledTimes(1);
  });

  it("gives up after the single retry", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse({}, 500));
    const result = await callGrok(config, { input, maxOutputTokens: 512, fetch: fetchMock, sleep: noSleep });
    expect(result).toEqual({ ok: false, reason: "http", status: 500 });
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it("retries a network error but not a 4xx", async () => {
    const network = vi
      .fn<typeof fetch>()
      .mockRejectedValueOnce(new TypeError("fetch failed"))
      .mockResolvedValueOnce(jsonResponse(responsesBody("Back")));
    expect(await callGrok(config, { input, maxOutputTokens: 512, fetch: network, sleep: noSleep })).toEqual({
      ok: true,
      text: "Back",
    });

    const unauthorized = vi.fn<typeof fetch>(async () => jsonResponse({}, 401));
    expect(
      await callGrok(config, { input, maxOutputTokens: 512, fetch: unauthorized, sleep: noSleep }),
    ).toEqual({ ok: false, reason: "http", status: 401 });
    expect(unauthorized).toHaveBeenCalledTimes(1);
  });

  it("times out without retrying", async () => {
    vi.useFakeTimers();
    try {
      const fetchMock = vi.fn<typeof fetch>(
        (_url, init) =>
          new Promise<Response>((_, reject) => {
            init?.signal?.addEventListener("abort", () =>
              reject(new DOMException("aborted", "AbortError")),
            );
          }),
      );
      const pending = callGrok(config, {
        input,
        maxOutputTokens: 512,
        fetch: fetchMock,
        timeoutMs: 20_000,
        sleep: noSleep,
      });
      await vi.advanceTimersByTimeAsync(20_000);
      expect(await pending).toEqual({ ok: false, reason: "timeout" });
      expect(fetchMock).toHaveBeenCalledTimes(1);
    } finally {
      vi.useRealTimers();
    }
  });

  it("reports malformed and oversized bodies", async () => {
    const notJson = vi.fn<typeof fetch>(async () => new Response("<html>", { status: 200 }));
    expect(await callGrok(config, { input, maxOutputTokens: 512, fetch: notJson })).toEqual({
      ok: false,
      reason: "malformed",
    });
    const wrongShape = vi.fn<typeof fetch>(async () => jsonResponse({ choices: [] }));
    expect(await callGrok(config, { input, maxOutputTokens: 512, fetch: wrongShape })).toEqual({
      ok: false,
      reason: "malformed",
    });
    const huge = vi.fn<typeof fetch>(async () => new Response("x".repeat(600 * 1024)));
    expect(await callGrok(config, { input, maxOutputTokens: 512, fetch: huge })).toEqual({
      ok: false,
      reason: "too_large",
    });
  });

  it("stops when the caller aborts", async () => {
    const controller = new AbortController();
    const fetchMock = vi.fn<typeof fetch>(
      (_url, init) =>
        new Promise<Response>((_, reject) => {
          init?.signal?.addEventListener("abort", () =>
            reject(new DOMException("aborted", "AbortError")),
          );
        }),
    );
    const pending = callGrok(config, {
      input,
      maxOutputTokens: 512,
      fetch: fetchMock,
      signal: controller.signal,
      sleep: noSleep,
    });
    controller.abort();
    expect(await pending).toEqual({ ok: false, reason: "aborted" });
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });
});
