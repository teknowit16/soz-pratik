import { paidAccess } from "./access";
import type { GrokFailure } from "./grok";
import { grokConfigFromEnv, readLimited } from "./grok";
import { CappedRateLimiter, COACH_RATE_LIMIT, type RateLimiter } from "./rate-limit";
import { coachRequestSchema, LIMITS, type CoachErrorCode } from "./schema";
import { CoachUnavailableError, generateCoachReply } from "./service";

export interface CoachHttpDeps {
  env: Record<string, string | undefined>;
  rateLimiter: RateLimiter;
  fetch?: typeof fetch;
  timeoutMs?: number;
  retryDelayMs?: number;
  sleep?: (ms: number) => Promise<void>;
  log?: (message: string) => void;
}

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

export function error(status: number, code: CoachErrorCode, headers?: Record<string, string>): Response {
  return json(status, { error: code }, headers);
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

/** Shuts a paid route until the practice code is configured and presented. */
export function refuseUnauthenticatedAi(
  headers: Headers,
  env: Record<string, string | undefined>,
): Response | null {
  switch (paidAccess(headers, env)) {
    case "locked":
      return error(503, "coach_locked");
    case "required":
      return error(401, "coach_code_required");
    default:
      return null;
  }
}

function isJson(headers: Headers): boolean {
  const type = headers.get("content-type")?.split(";")[0]?.trim().toLowerCase();
  return type === "application/json";
}

export async function handleCoachRequest(
  request: Request,
  deps: CoachHttpDeps,
): Promise<Response> {
  if (isCrossSite(request.headers)) return error(403, "forbidden");

  const limit = deps.rateLimiter.check(clientKey(request.headers));
  if (!limit.allowed) {
    return error(429, "rate_limited", { "Retry-After": String(limit.retryAfterSeconds) });
  }
  const refused = refuseUnauthenticatedAi(request.headers, deps.env);
  if (refused) return refused;

  if (!isJson(request.headers)) return error(415, "unsupported_media_type");

  const declared = Number(request.headers.get("content-length") ?? "0");
  if (Number.isFinite(declared) && declared > LIMITS.maxBodyBytes) {
    return error(413, "payload_too_large");
  }
  const raw = await readLimited(request, LIMITS.maxBodyBytes);
  if (raw === null) return error(413, "payload_too_large");

  let body: unknown;
  try {
    body = JSON.parse(raw);
  } catch {
    return error(400, "invalid_json");
  }
  const parsed = coachRequestSchema.safeParse(body);
  if (!parsed.success) return error(400, "invalid_request");

  try {
    const reply = await generateCoachReply(parsed.data, {
      grok: grokConfigFromEnv(deps.env),
      fetch: deps.fetch,
      signal: request.signal,
      timeoutMs: deps.timeoutMs,
      retryDelayMs: deps.retryDelayMs,
      sleep: deps.sleep,
      onUpstreamFailure: (reason: GrokFailure, status?: number) =>
        deps.log?.(`[coach] upstream ${reason}${status ? ` ${status}` : ""}`),
    });
    return json(200, reply);
  } catch (failure) {
    if (failure instanceof CoachUnavailableError) {
      deps.log?.(`[coach] unavailable: ${failure.reason}`);
      return error(503, "ai_unavailable");
    }
    deps.log?.("[coach] unexpected failure");
    return error(500, "internal");
  }
}

let sharedLimiter: RateLimiter | null = null;

/** One limiter per server process, created on first use. */
export function coachRateLimiter(): RateLimiter {
  sharedLimiter ??= new CappedRateLimiter(COACH_RATE_LIMIT);
  return sharedLimiter;
}
