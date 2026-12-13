import type { z } from "zod";

/** Error codes every guarded (paid) route can answer with. */
export type PaidErrorCode =
  | "forbidden"
  | "session_invalid"
  | "unsupported_media_type"
  | "payload_too_large"
  | "invalid_json"
  | "invalid_request"
  | "rate_limited"
  | "coach_busy";

export type GuardOutcome<T> = { ok: true; value: T } | { ok: false; response: Response };

const BASE_HEADERS = {
  "Cache-Control": "no-store",
  "Content-Type": "application/json; charset=utf-8",
} as const;

const ALLOWED_FETCH_SITES = new Set(["same-origin", "none"]);
const IP_LIKE = /^[0-9A-Fa-f:.]{2,45}$/;

export function json(status: number, body: unknown, headers: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...BASE_HEADERS, ...headers },
  });
}

export function errorResponse<Code extends string>(
  status: number,
  code: Code,
  headers?: Record<string, string>,
): Response {
  return json(status, { error: code }, headers);
}

export function refuse<T>(status: number, code: PaidErrorCode, headers?: Record<string, string>): GuardOutcome<T> {
  return { ok: false, response: errorResponse(status, code, headers) };
}

/**
 * Browsers send Sec-Fetch-Site on every request. A value other than
 * same-origin/none means another site triggered the request. A request that
 * omits the header (a script, or an old client) is refused unless it also
 * sends an Origin that is not the literal "null". The native app sends that
 * Origin; the value is not compared with the host, because a proxy rewrites it.
 */
export function isCrossSite(headers: Headers): boolean {
  const site = headers.get("sec-fetch-site");
  if (site !== null) return !ALLOWED_FETCH_SITES.has(site.trim().toLowerCase());
  const origin = headers.get("origin")?.trim().toLowerCase();
  return !origin || origin === "null";
}

/**
 * Last X-Forwarded-For hop (the one the nearest proxy appended, which a client
 * cannot choose), then X-Real-IP; shared bucket when neither is usable.
 */
export function clientKey(headers: Headers): string {
  const forwarded = headers.get("x-forwarded-for")?.split(",").at(-1)?.trim();
  if (forwarded && IP_LIKE.test(forwarded)) return forwarded;
  const real = headers.get("x-real-ip")?.trim();
  if (real && IP_LIKE.test(real)) return real;
  return "unknown";
}

/** The media type without parameters, lowercased; null when absent. */
export function mediaType(headers: Headers): string | null {
  return headers.get("content-type")?.split(";")[0]?.trim().toLowerCase() || null;
}

/** True when the declared Content-Length already exceeds [maxBytes]. */
export function declaresMoreThan(headers: Headers, maxBytes: number): boolean {
  const declared = Number(headers.get("content-length") ?? "0");
  return Number.isFinite(declared) && declared > maxBytes;
}

/** Reads a body, or returns null once it exceeds [maxBytes]. */
export async function readLimitedBytes(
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

/**
 * Content type, size, JSON and schema checks for a JSON request body. Errors
 * are generic and never echo the input.
 */
export async function parseJsonBody<Schema extends z.ZodType>(
  request: Request,
  schema: Schema,
  options: { maxBytes: number },
): Promise<GuardOutcome<z.output<Schema>>> {
  if (mediaType(request.headers) !== "application/json") return refuse(415, "unsupported_media_type");
  if (declaresMoreThan(request.headers, options.maxBytes)) return refuse(413, "payload_too_large");
  const bytes = await readLimitedBytes(request, options.maxBytes);
  if (bytes === null) return refuse(413, "payload_too_large");

  let body: unknown;
  try {
    body = JSON.parse(new TextDecoder("utf-8", { fatal: true }).decode(bytes));
  } catch {
    return refuse(400, "invalid_json");
  }
  const parsed = schema.safeParse(body);
  if (!parsed.success) return refuse(400, "invalid_request");
  return { ok: true, value: parsed.data };
}
