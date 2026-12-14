import { z } from "zod";

import type { ModelMessage } from "./prompts";

export const XAI_RESPONSES_URL = "https://api.x.ai/v1/responses";
export const DEFAULT_XAI_MODEL = "grok-4.3";

const MODEL_ID = /^[A-Za-z0-9][A-Za-z0-9._:-]{0,63}$/;
/** Models that accept `reasoning.effort: "low"` (docs.x.ai, Reasoning guide). */
const LOW_EFFORT_MODELS = /^grok-4\.(?:3|5|6|7)(?:$|[-.])/;
const NO_REASONING_MODELS = /^grok-4\.3(?:$|[-.])/;

/**
 * grok-4.3 can turn reasoning off, which is what a short coach reply needs.
 * Later Grok models cannot; they get the lowest effort so a chat does not
 * sit in a long think. Other models are left alone.
 */
function reasoningField(model: string): { reasoning: { effort: "none" | "low" } } | Record<string, never> {
  if (NO_REASONING_MODELS.test(model)) return { reasoning: { effort: "none" } };
  if (LOW_EFFORT_MODELS.test(model)) return { reasoning: { effort: "low" } };
  return {};
}

export interface GrokConfig {
  apiKey: string;
  model: string;
}

/** Reads the server-only xAI settings; null means the AI is not configured. */
export function grokConfigFromEnv(env: Record<string, string | undefined>): GrokConfig | null {
  const apiKey = env.XAI_API_KEY?.trim();
  if (!apiKey) return null;
  const model = env.XAI_MODEL?.trim();
  return {
    apiKey,
    model: model && MODEL_ID.test(model) ? model : DEFAULT_XAI_MODEL,
  };
}

export type GrokFailure =
  | "timeout"
  | "aborted"
  | "network"
  | "http"
  | "too_large"
  | "malformed"
  | "incomplete"
  | "empty";

export type GrokResult =
  | { ok: true; text: string }
  | { ok: false; reason: GrokFailure; status?: number };

export interface GrokCallOptions {
  input: ModelMessage[];
  maxOutputTokens: number;
  fetch?: typeof fetch;
  /** Per-attempt timeout. */
  timeoutMs?: number;
  /** Delay before the single retry. */
  retryDelayMs?: number;
  /** Aborts the call, e.g. when the client disconnects. */
  signal?: AbortSignal;
  sleep?: (ms: number) => Promise<void>;
}

const MAX_UPSTREAM_BYTES = 512 * 1024;

const responseSchema = z.object({
  status: z.string().optional(),
  output: z.array(
    z.object({
      type: z.string(),
      content: z
        .array(z.object({ type: z.string(), text: z.string().optional() }))
        .optional(),
    }),
  ),
});

/** Joins the `output_text` parts of every `message` item in a Responses body. */
export function extractOutputText(body: unknown): GrokResult {
  const parsed = responseSchema.safeParse(body);
  if (!parsed.success) return { ok: false, reason: "malformed" };
  if (parsed.data.status !== undefined && parsed.data.status !== "completed") {
    return { ok: false, reason: "incomplete" };
  }
  const text = parsed.data.output
    .filter((item) => item.type === "message")
    .flatMap((item) => item.content ?? [])
    .filter((part) => part.type === "output_text" && typeof part.text === "string")
    .map((part) => part.text)
    .join("\n")
    .trim();
  return text.length > 0 ? { ok: true, text } : { ok: false, reason: "empty" };
}

const defaultSleep = (ms: number) => new Promise<void>((resolve) => setTimeout(resolve, ms));

/**
 * Calls the xAI Responses API once, retrying a single time after a 5xx or a
 * network error. Never throws; the caller reports the failure.
 */
export async function callGrok(
  config: GrokConfig,
  options: GrokCallOptions,
): Promise<GrokResult> {
  const sleep = options.sleep ?? defaultSleep;
  const first = await attempt(config, options);
  if (first.ok || !isRetryable(first) || options.signal?.aborted) return first;
  await sleep(options.retryDelayMs ?? 400);
  if (options.signal?.aborted) return { ok: false, reason: "aborted" };
  return attempt(config, options);
}

function isRetryable(result: Extract<GrokResult, { ok: false }>): boolean {
  return (
    result.reason === "network" ||
    (result.reason === "http" && result.status !== undefined && result.status >= 500)
  );
}

async function attempt(config: GrokConfig, options: GrokCallOptions): Promise<GrokResult> {
  const fetchImpl = options.fetch ?? fetch;
  const timeout = new AbortController();
  const timer = setTimeout(() => timeout.abort(), options.timeoutMs ?? 20_000);
  const signal = options.signal
    ? AbortSignal.any([options.signal, timeout.signal])
    : timeout.signal;

  const body = {
    model: config.model,
    input: options.input,
    store: false,
    max_output_tokens: options.maxOutputTokens,
    ...reasoningField(config.model),
  };

  try {
    const response = await fetchImpl(XAI_RESPONSES_URL, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${config.apiKey}`,
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify(body),
      signal,
      cache: "no-store",
      redirect: "error",
    });
    if (!response.ok) {
      await response.body?.cancel().catch(() => undefined);
      return { ok: false, reason: "http", status: response.status };
    }
    const raw = await readLimited(response, MAX_UPSTREAM_BYTES);
    if (raw === null) return { ok: false, reason: "too_large" };
    let json: unknown;
    try {
      json = JSON.parse(raw);
    } catch {
      return { ok: false, reason: "malformed" };
    }
    return extractOutputText(json);
  } catch {
    if (timeout.signal.aborted) return { ok: false, reason: "timeout" };
    if (options.signal?.aborted) return { ok: false, reason: "aborted" };
    return { ok: false, reason: "network" };
  } finally {
    clearTimeout(timer);
  }
}

/** Reads a body as UTF-8 text, or returns null once it exceeds [maxBytes]. */
export async function readLimited(
  source: { body: ReadableStream<Uint8Array> | null },
  maxBytes: number,
): Promise<string | null> {
  if (source.body === null) return "";
  const reader = source.body.getReader();
  const decoder = new TextDecoder();
  let size = 0;
  let text = "";
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.byteLength;
    if (size > maxBytes) {
      await reader.cancel().catch(() => undefined);
      return null;
    }
    text += decoder.decode(value, { stream: true });
  }
  return text + decoder.decode();
}
