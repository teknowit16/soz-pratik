import { z } from "zod";

import { grokConfigFromEnv } from "./grok";
import { clientKey, error, isCrossSite, json, refuseUnauthenticatedAi } from "./http";
import { CappedRateLimiter, type RateLimiter } from "./rate-limit";
import { LOCALES, type Locale } from "./scenarios";
import { codePointLength } from "./text";

export const XAI_STT_URL = "https://api.x.ai/v1/stt";
export const XAI_TTS_URL = "https://api.x.ai/v1/tts";
export const DEFAULT_STT_MODEL = "grok-voice-transcribe-2.0";
export const DEFAULT_TTS_VOICE = "ara";

export const VOICE_LIMITS = {
  /** A 60 s mono 16-bit take is about 2 MB at 16 kHz and 5.8 MB at 48 kHz. */
  maxAudioBytes: 8 * 1024 * 1024,
  minAudioBytes: 1_024,
  /** Multipart framing around the audio. */
  maxFormOverheadBytes: 16 * 1024,
  maxSpeechChars: 1_200,
  maxSpeechBodyBytes: 16 * 1024,
  maxSpeechAudioBytes: 6 * 1024 * 1024,
  maxTranscriptChars: 800,
  maxUpstreamJsonBytes: 256 * 1024,
} as const;

const MODEL_ID = /^[A-Za-z0-9][A-Za-z0-9._:-]{0,63}$/;
const VOICE_ID = /^[a-z0-9][a-z0-9_-]{1,31}$/;
const STT_TIMEOUT_MS = 30_000;
const TTS_TIMEOUT_MS = 30_000;

export interface VoiceHttpDeps {
  env: Record<string, string | undefined>;
  rateLimiter: RateLimiter;
  fetch?: typeof fetch;
  timeoutMs?: number;
  log?: (message: string) => void;
}

/**
 * Kept for tests. The live routes share [coachRateLimiter] with chat so
 * speech cannot be called as a separate free service.
 */
export const VOICE_RATE_LIMIT = {
  limit: 10,
  windowMs: 60_000,
  burst: 3,
  burstWindowMs: 10_000,
  maxClients: 10_000,
} as const;

function sttModel(env: VoiceHttpDeps["env"]): string {
  const value = env.XAI_STT_MODEL?.trim();
  return value && MODEL_ID.test(value) ? value : DEFAULT_STT_MODEL;
}

function ttsVoice(env: VoiceHttpDeps["env"]): string {
  const value = env.XAI_TTS_VOICE?.trim().toLowerCase();
  return value && VOICE_ID.test(value) ? value : DEFAULT_TTS_VOICE;
}

function isWav(bytes: Uint8Array): boolean {
  const tag = (offset: number) => String.fromCharCode(...bytes.subarray(offset, offset + 4));
  return bytes.length >= 12 && tag(0) === "RIFF" && tag(8) === "WAVE";
}

/** Reads a request body, or returns null once it exceeds [maxBytes]. */
async function readBytes(
  source: { body: ReadableStream<Uint8Array> | null },
  maxBytes: number,
): Promise<Uint8Array | null> {
  if (source.body === null) return new Uint8Array();
  const reader = source.body.getReader();
  const chunks: Uint8Array[] = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.byteLength;
    if (size > maxBytes) {
      await reader.cancel().catch(() => undefined);
      return null;
    }
    chunks.push(value);
  }
  const all = new Uint8Array(size);
  let offset = 0;
  for (const chunk of chunks) {
    all.set(chunk, offset);
    offset += chunk.byteLength;
  }
  return all;
}

type Upstream =
  | { ok: true; response: Response }
  | { ok: false; reason: "timeout" | "aborted" | "network" | "http"; status?: number };

/** One upstream call with a timeout and a single retry after a 5xx or network error. */
async function callUpstream(
  make: () => RequestInit,
  url: string,
  deps: VoiceHttpDeps,
  signal: AbortSignal,
): Promise<Upstream> {
  const fetchImpl = deps.fetch ?? fetch;
  let last: Upstream = { ok: false, reason: "network" };
  for (let attempt = 0; attempt < 2; attempt++) {
    if (signal.aborted) return { ok: false, reason: "aborted" };
    const timeout = new AbortController();
    const timer = setTimeout(() => timeout.abort(), deps.timeoutMs ?? STT_TIMEOUT_MS);
    try {
      const response = await fetchImpl(url, {
        ...make(),
        signal: AbortSignal.any([signal, timeout.signal]),
        cache: "no-store",
        redirect: "error",
      });
      if (response.ok) return { ok: true, response };
      await response.body?.cancel().catch(() => undefined);
      last = { ok: false, reason: "http", status: response.status };
      if (response.status < 500) return last;
    } catch {
      if (signal.aborted) return { ok: false, reason: "aborted" };
      last = { ok: false, reason: timeout.signal.aborted ? "timeout" : "network" };
    } finally {
      clearTimeout(timer);
    }
  }
  return last;
}

function describe(failure: Extract<Upstream, { ok: false }>): string {
  return `${failure.reason}${failure.status ? ` ${failure.status}` : ""}`;
}

const transcriptSchema = z.object({ text: z.string() });

/**
 * POST multipart `audio` (a WAV take) and `locale`; answers `{ text }` from
 * xAI speech-to-text. Audio is forwarded and never stored or logged.
 */
export async function handleTranscribeRequest(
  request: Request,
  deps: VoiceHttpDeps,
): Promise<Response> {
  if (isCrossSite(request.headers)) return error(403, "forbidden");
  const limit = deps.rateLimiter.check(clientKey(request.headers));
  if (!limit.allowed) {
    return error(429, "rate_limited", { "Retry-After": String(limit.retryAfterSeconds) });
  }
  const refused = refuseUnauthenticatedAi(request.headers, deps.env);
  if (refused) return refused;
  const type = request.headers.get("content-type")?.split(";")[0]?.trim().toLowerCase();
  if (type !== "multipart/form-data") return error(415, "unsupported_media_type");

  const maxBody = VOICE_LIMITS.maxAudioBytes + VOICE_LIMITS.maxFormOverheadBytes;
  const declared = Number(request.headers.get("content-length") ?? "0");
  if (Number.isFinite(declared) && declared > maxBody) return error(413, "payload_too_large");
  const body = await readBytes(request, maxBody);
  if (body === null) return error(413, "payload_too_large");

  let form: FormData;
  try {
    form = await new Response(body as BodyInit, {
      headers: { "content-type": request.headers.get("content-type") ?? "" },
    }).formData();
  } catch {
    return error(400, "invalid_request");
  }
  const locale = form.get("locale");
  const audio = form.get("audio");
  if (
    typeof locale !== "string" ||
    !(LOCALES as readonly string[]).includes(locale) ||
    typeof audio === "string" ||
    audio === null
  ) {
    return error(400, "invalid_request");
  }
  const bytes = new Uint8Array(await audio.arrayBuffer());
  if (
    bytes.length < VOICE_LIMITS.minAudioBytes ||
    bytes.length > VOICE_LIMITS.maxAudioBytes ||
    !isWav(bytes)
  ) {
    return error(400, "invalid_request");
  }

  const config = grokConfigFromEnv(deps.env);
  if (config === null) {
    deps.log?.("[voice] transcribe unavailable: not_configured");
    return error(503, "ai_unavailable");
  }

  const upstream = await callUpstream(
    () => {
      const upstreamForm = new FormData();
      upstreamForm.set("model", sttModel(deps.env));
      upstreamForm.set("language", locale);
      upstreamForm.set("format", "true");
      // The API requires the file to be the last field.
      upstreamForm.set("file", new Blob([bytes as BlobPart], { type: "audio/wav" }), "speech.wav");
      return {
        method: "POST",
        headers: { Authorization: `Bearer ${config.apiKey}`, Accept: "application/json" },
        body: upstreamForm,
      };
    },
    XAI_STT_URL,
    deps,
    request.signal,
  );
  if (!upstream.ok) {
    deps.log?.(`[voice] transcribe upstream ${describe(upstream)}`);
    return error(503, "ai_unavailable");
  }

  const raw = await readBytes(upstream.response, VOICE_LIMITS.maxUpstreamJsonBytes);
  let parsed: z.ZodSafeParseResult<{ text: string }>;
  try {
    parsed = transcriptSchema.safeParse(JSON.parse(new TextDecoder().decode(raw ?? new Uint8Array())));
  } catch {
    parsed = { success: false } as typeof parsed;
  }
  if (!parsed.success) {
    deps.log?.("[voice] transcribe upstream malformed");
    return error(503, "ai_unavailable");
  }
  const text = parsed.data.text.replace(/\s+/g, " ").trim();
  if (text.length === 0) return error(422, "no_speech");
  const clipped = Array.from(text).slice(0, VOICE_LIMITS.maxTranscriptChars).join("");
  return json(200, { text: clipped });
}

const speakSchema = z.strictObject({
  locale: z.enum(LOCALES),
  text: z
    .string()
    .transform((value) => value.trim())
    .refine((value) => value.length > 0, "empty")
    .refine((value) => codePointLength(value) <= VOICE_LIMITS.maxSpeechChars, "too long")
    .refine((value) => !/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/.test(value), "control"),
});

const SPEECH_LANGUAGE: Record<Locale, string> = { tr: "tr", en: "en" };

/** POST JSON `{ text, locale }`; answers MP3 audio from xAI text-to-speech. */
export async function handleSpeakRequest(
  request: Request,
  deps: VoiceHttpDeps,
): Promise<Response> {
  if (isCrossSite(request.headers)) return error(403, "forbidden");
  const limit = deps.rateLimiter.check(clientKey(request.headers));
  if (!limit.allowed) {
    return error(429, "rate_limited", { "Retry-After": String(limit.retryAfterSeconds) });
  }
  const refused = refuseUnauthenticatedAi(request.headers, deps.env);
  if (refused) return refused;
  const type = request.headers.get("content-type")?.split(";")[0]?.trim().toLowerCase();
  if (type !== "application/json") return error(415, "unsupported_media_type");
  const declared = Number(request.headers.get("content-length") ?? "0");
  if (Number.isFinite(declared) && declared > VOICE_LIMITS.maxSpeechBodyBytes) {
    return error(413, "payload_too_large");
  }
  const body = await readBytes(request, VOICE_LIMITS.maxSpeechBodyBytes);
  if (body === null) return error(413, "payload_too_large");

  let parsed: ReturnType<typeof speakSchema.safeParse>;
  try {
    parsed = speakSchema.safeParse(JSON.parse(new TextDecoder().decode(body)));
  } catch {
    return error(400, "invalid_json");
  }
  if (!parsed.success) return error(400, "invalid_request");

  const config = grokConfigFromEnv(deps.env);
  if (config === null) {
    deps.log?.("[voice] speak unavailable: not_configured");
    return error(503, "ai_unavailable");
  }

  const { text, locale } = parsed.data;
  const upstream = await callUpstream(
    () => ({
      method: "POST",
      headers: {
        Authorization: `Bearer ${config.apiKey}`,
        "Content-Type": "application/json",
        Accept: "audio/mpeg",
      },
      body: JSON.stringify({
        text,
        voice_id: ttsVoice(deps.env),
        language: SPEECH_LANGUAGE[locale],
        output_format: { codec: "mp3", sample_rate: 24_000, bit_rate: 96_000 },
      }),
    }),
    XAI_TTS_URL,
    { ...deps, timeoutMs: deps.timeoutMs ?? TTS_TIMEOUT_MS },
    request.signal,
  );
  if (!upstream.ok) {
    deps.log?.(`[voice] speak upstream ${describe(upstream)}`);
    return error(503, "ai_unavailable");
  }
  const contentType = upstream.response.headers.get("content-type")?.split(";")[0]?.trim() ?? "";
  if (!contentType.startsWith("audio/")) {
    deps.log?.("[voice] speak upstream returned a non-audio body");
    return error(503, "ai_unavailable");
  }
  const audio = await readBytes(upstream.response, VOICE_LIMITS.maxSpeechAudioBytes);
  if (audio === null || audio.length === 0) {
    deps.log?.("[voice] speak upstream audio empty or too large");
    return error(503, "ai_unavailable");
  }
  return new Response(audio as BodyInit, {
    status: 200,
    headers: {
      "Content-Type": contentType,
      "Content-Length": String(audio.length),
      "Cache-Control": "no-store",
      "X-Content-Type-Options": "nosniff",
    },
  });
}

let sharedLimiter: RateLimiter | null = null;

/** Shared by the speech-to-text and text-to-speech routes. */
export function voiceRateLimiter(): RateLimiter {
  sharedLimiter ??= new CappedRateLimiter(VOICE_RATE_LIMIT);
  return sharedLimiter;
}
