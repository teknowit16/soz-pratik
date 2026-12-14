import { describe, expect, it, vi } from "vitest";

import { createSecurityBooks, mintSessionToken, PAID_LIMITS } from "@/lib/security";

import {
  DEFAULT_STT_MODEL,
  DEFAULT_TTS_VOICE,
  VOICE_LIMITS,
  handleSpeakRequest,
  handleTranscribeRequest,
  type VoiceHttpDeps,
} from "../voice";
import { jsonResponse } from "./fixtures";

const SECRET = "test-session-secret-value";
const sessionToken = mintSessionToken({ SESSION_SECRET: SECRET }).token;

function deps(overrides: Partial<VoiceHttpDeps> = {}): VoiceHttpDeps {
  const env = { SESSION_SECRET: SECRET, ...(overrides.env ?? { XAI_API_KEY: "secret-key" }) };
  if (!env.SESSION_SECRET) env.SESSION_SECRET = SECRET;
  return { ...overrides, env, books: overrides.books ?? createSecurityBooks() };
}

/** A 16-bit PCM mono WAV. [dataBytes] is the sample payload, padded to an even size. */
function wav(dataBytes = 4_000, sampleRate = 16_000): Uint8Array {
  const payload = Math.max(2, dataBytes - (dataBytes % 2));
  const bytes = new Uint8Array(44 + payload);
  const view = new DataView(bytes.buffer);
  const tag = (offset: number, value: string) => {
    for (let i = 0; i < value.length; i += 1) bytes[offset + i] = value.charCodeAt(i);
  };
  tag(0, "RIFF");
  view.setUint32(4, bytes.length - 8, true);
  tag(8, "WAVE");
  tag(12, "fmt ");
  view.setUint32(16, 16, true);
  view.setUint16(20, 1, true);
  view.setUint16(22, 1, true);
  view.setUint32(24, sampleRate, true);
  view.setUint32(28, sampleRate * 2, true);
  view.setUint16(32, 2, true);
  view.setUint16(34, 16, true);
  tag(36, "data");
  view.setUint32(40, payload, true);
  return bytes;
}

function transcribeRequest(
  fields: { audio?: Uint8Array | string | null; locale?: string | null } = {},
  headers: Record<string, string> = {},
): Request {
  const form = new FormData();
  const audio = fields.audio === undefined ? wav() : fields.audio;
  if (audio !== null) {
    if (typeof audio === "string") form.set("audio", audio);
    else form.set("audio", new Blob([audio as BlobPart], { type: "audio/wav" }), "take.wav");
  }
  const locale = fields.locale === undefined ? "tr" : fields.locale;
  if (locale !== null) form.set("locale", locale);
  return new Request("https://soz.test/api/coach/transcribe", {
    method: "POST",
    body: form,
    headers: {
      origin: "https://soz.test",
      "sec-fetch-site": "same-origin",
      "x-soz-session": sessionToken,
      ...headers,
    },
  });
}

function speakRequest(body: unknown, headers: Record<string, string> = {}, raw?: string): Request {
  return new Request("https://soz.test/api/coach/speak", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      origin: "https://soz.test",
      "sec-fetch-site": "same-origin",
      "x-soz-session": sessionToken,
      ...headers,
    },
    body: raw ?? JSON.stringify(body),
  });
}

const mp3 = () =>
  new Response(new Uint8Array([0x49, 0x44, 0x33, 1, 2, 3]), {
    status: 200,
    headers: { "Content-Type": "audio/mpeg" },
  });

describe("handleTranscribeRequest", () => {
  it("forwards the take to xAI speech-to-text and returns the transcript", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse({ text: "  Bir kahve   alabilir miyim?  " }));
    const response = await handleTranscribeRequest(transcribeRequest(), deps({ fetch: fetchMock }));
    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({ text: "Bir kahve alabilir miyim?" });

    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toBe("https://api.x.ai/v1/stt");
    expect((init?.headers as Record<string, string>).Authorization).toBe("Bearer secret-key");
    const sent = init?.body as FormData;
    expect(sent.get("model")).toBe(DEFAULT_STT_MODEL);
    expect(sent.get("language")).toBe("tr");
    expect([...sent.keys()].at(-1)).toBe("file");
  });

  it("answers 503 without a key and never calls upstream", async () => {
    const fetchMock = vi.fn<typeof fetch>();
    const response = await handleTranscribeRequest(
      transcribeRequest(),
      deps({ env: {}, fetch: fetchMock }),
    );
    expect(response.status).toBe(503);
    expect(await response.json()).toEqual({ error: "ai_unavailable" });
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("retries once after a 5xx and then reports unavailable without leaking the key", async () => {
    const log = vi.fn();
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse({ error: "boom" }, 502));
    const response = await handleTranscribeRequest(transcribeRequest(), deps({ fetch: fetchMock, log }));
    expect(response.status).toBe(503);
    expect(fetchMock).toHaveBeenCalledTimes(2);
    const logged = log.mock.calls.flat().join(" ");
    expect(logged).toContain("502");
    expect(logged).not.toContain("secret-key");
  });

  it("does not retry a 4xx", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse({ error: "bad" }, 400));
    const response = await handleTranscribeRequest(transcribeRequest(), deps({ fetch: fetchMock }));
    expect(response.status).toBe(503);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it("answers 422 when nothing was said", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse({ text: "  " }));
    const response = await handleTranscribeRequest(transcribeRequest(), deps({ fetch: fetchMock }));
    expect(response.status).toBe(422);
    expect(await response.json()).toEqual({ error: "no_speech" });
  });

  it("treats a malformed upstream body as unavailable", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse({ nope: true }));
    const response = await handleTranscribeRequest(transcribeRequest(), deps({ fetch: fetchMock }));
    expect(response.status).toBe(503);
  });

  it("clips very long transcripts", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse({ text: "a".repeat(5_000) }));
    const response = await handleTranscribeRequest(transcribeRequest(), deps({ fetch: fetchMock }));
    expect((await response.json()).text).toHaveLength(VOICE_LIMITS.maxTranscriptChars);
  });

  it.each([
    ["a missing locale", { locale: null }],
    ["an unknown locale", { locale: "de" }],
    ["a missing file", { audio: null }],
    ["text instead of a file", { audio: "hello" }],
    ["a file that is too short", { audio: wav(10) }],
    ["a file that is not a WAV", { audio: new Uint8Array(4_000).fill(7) }],
  ])("rejects %s", async (_label, fields) => {
    const fetchMock = vi.fn<typeof fetch>();
    const response = await handleTranscribeRequest(transcribeRequest(fields), deps({ fetch: fetchMock }));
    expect(response.status).toBe(400);
    expect(await response.json()).toEqual({ error: "invalid_request" });
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("rejects oversize uploads by header and by actual size", async () => {
    const declared = await handleTranscribeRequest(
      transcribeRequest({}, { "content-length": String(VOICE_LIMITS.maxAudioBytes * 2) }),
      deps(),
    );
    expect(declared.status).toBe(413);
    const big = await handleTranscribeRequest(
      transcribeRequest({ audio: wav(VOICE_LIMITS.maxAudioBytes + 100_000) }),
      deps({ fetch: vi.fn<typeof fetch>() }),
    );
    expect(big.status).toBe(413);
  });

  it("rejects non-multipart bodies, cross-site calls and rate-limit overflow", async () => {
    const json = new Request("https://soz.test/api/coach/transcribe", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        origin: "https://soz.test",
        "sec-fetch-site": "same-origin",
        "x-soz-session": sessionToken,
      },
      body: "{}",
    });
    expect((await handleTranscribeRequest(json, deps())).status).toBe(415);
    expect(
      (await handleTranscribeRequest(transcribeRequest({}, { "sec-fetch-site": "cross-site" }), deps())).status,
    ).toBe(403);
    const tight = deps({ fetch: vi.fn<typeof fetch>(async () => jsonResponse({ text: "x" })) });
    for (let i = 0; i < PAID_LIMITS.sessionPerMinute; i += 1) {
      expect((await handleTranscribeRequest(transcribeRequest(), tight)).status).toBe(200);
    }
    const denied = await handleTranscribeRequest(transcribeRequest(), tight);
    expect(denied.status).toBe(429);
    expect(denied.headers.get("retry-after")).toBe("60");
    expect(await denied.json()).toEqual({ error: "rate_limited" });
    const long = await handleTranscribeRequest(transcribeRequest({ audio: wav(8_000 * 2 * 61, 8_000) }), deps());
    expect(long.status).toBe(400);
  });
});

describe("handleSpeakRequest", () => {
  it("rejects a profile that is not the contract and does not call the model", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => mp3());
    const response = await handleSpeakRequest(
      speakRequest({ text: "Merhaba", locale: "tr", profile: { version: 1 } }),
      deps({ fetch: fetchMock }),
    );
    expect(response.status).toBe(400);
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("returns the MP3 from xAI text-to-speech", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => mp3());
    const response = await handleSpeakRequest(
      speakRequest({ text: " Merhaba, nasılsın? ", locale: "tr" }),
      deps({ fetch: fetchMock }),
    );
    expect(response.status).toBe(200);
    expect(response.headers.get("content-type")).toBe("audio/mpeg");
    expect(response.headers.get("cache-control")).toBe("no-store");
    expect(new Uint8Array(await response.arrayBuffer())).toEqual(new Uint8Array([0x49, 0x44, 0x33, 1, 2, 3]));

    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toBe("https://api.x.ai/v1/tts");
    const sent = JSON.parse(String(init?.body));
    expect(sent).toMatchObject({ text: "Merhaba, nasılsın?", language: "tr", voice_id: DEFAULT_TTS_VOICE });
  });

  it("uses the configured voice only when it is a plain identifier", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => mp3());
    await handleSpeakRequest(
      speakRequest({ text: "Hi", locale: "en" }),
      deps({ env: { XAI_API_KEY: "k", XAI_TTS_VOICE: "Luna" }, fetch: fetchMock }),
    );
    expect(JSON.parse(String(fetchMock.mock.calls[0][1]?.body)).voice_id).toBe("luna");
    await handleSpeakRequest(
      speakRequest({ text: "Hi", locale: "en" }),
      deps({ env: { XAI_API_KEY: "k", XAI_TTS_VOICE: "../evil" }, fetch: fetchMock }),
    );
    expect(JSON.parse(String(fetchMock.mock.calls[1][1]?.body)).voice_id).toBe(DEFAULT_TTS_VOICE);
  });

  it("answers 503 without a key, on upstream failure and on a non-audio body", async () => {
    const none = vi.fn<typeof fetch>();
    expect(
      (await handleSpeakRequest(speakRequest({ text: "Hi", locale: "en" }), deps({ env: {}, fetch: none }))).status,
    ).toBe(503);
    expect(none).not.toHaveBeenCalled();

    const failing = vi.fn<typeof fetch>(async () => jsonResponse({}, 500));
    expect(
      (await handleSpeakRequest(speakRequest({ text: "Hi", locale: "en" }), deps({ fetch: failing }))).status,
    ).toBe(503);
    expect(failing).toHaveBeenCalledTimes(2);

    const html = vi.fn<typeof fetch>(async () => new Response("<html>", { headers: { "Content-Type": "text/html" } }));
    expect(
      (await handleSpeakRequest(speakRequest({ text: "Hi", locale: "en" }), deps({ fetch: html }))).status,
    ).toBe(503);
  });

  it.each([
    ["empty text", { text: "  ", locale: "en" }],
    ["unknown locale", { text: "Hi", locale: "fr" }],
    ["extra fields", { text: "Hi", locale: "en", voice_id: "rex" }],
    ["too long", { text: "a".repeat(VOICE_LIMITS.maxSpeechChars + 1), locale: "en" }],
    ["control characters", { text: "Hi\u0000", locale: "en" }],
  ])("rejects %s", async (_label, body) => {
    const fetchMock = vi.fn<typeof fetch>();
    const response = await handleSpeakRequest(speakRequest(body), deps({ fetch: fetchMock }));
    expect(response.status).toBe(400);
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("applies the request policy", async () => {
    expect((await handleSpeakRequest(speakRequest(null, {}, "{nope"), deps())).status).toBe(400);
    expect(
      (await handleSpeakRequest(speakRequest({ text: "Hi", locale: "en" }, { "content-type": "text/plain" }), deps()))
        .status,
    ).toBe(415);
    expect(
      (await handleSpeakRequest(speakRequest({ text: "Hi", locale: "en" }, { "sec-fetch-site": "cross-site" }), deps()))
        .status,
    ).toBe(403);
    expect(
      (await handleSpeakRequest(speakRequest(null, {}, `{"text":"${"a".repeat(20_000)}"}`), deps())).status,
    ).toBe(413);
  });
});
