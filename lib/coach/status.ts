import { grokConfigFromEnv } from "./grok";
import { clientKey, isCrossSite, error, json } from "./http";
import type { SlidingWindowRateLimiter } from "./rate-limit";

export const XAI_MODELS_URL = "https://api.x.ai/v1/models";
const STATUS_TIMEOUT_MS = 8_000;

export interface StatusDeps {
  env: Record<string, string | undefined>;
  rateLimiter: SlidingWindowRateLimiter;
  fetch?: typeof fetch;
  timeoutMs?: number;
}

export type UpstreamStatus = "ok" | "rejected" | "timeout" | "network" | `http_${number}`;

/**
 * GET answers whether the server has an xAI key and whether xAI accepts it, so
 * a failing coach can be told apart from a missing or rejected key. It never
 * returns the key or any part of it.
 */
export async function handleStatusRequest(request: Request, deps: StatusDeps): Promise<Response> {
  if (isCrossSite(request.headers)) return error(403, "forbidden");
  const limit = deps.rateLimiter.check(clientKey(request.headers));
  if (!limit.allowed) {
    return error(429, "rate_limited", { "Retry-After": String(limit.retryAfterSeconds) });
  }

  const config = grokConfigFromEnv(deps.env);
  if (config === null) {
    return json(200, { configured: false, upstream: null, model: null });
  }

  const fetchImpl = deps.fetch ?? fetch;
  const timeout = new AbortController();
  const timer = setTimeout(() => timeout.abort(), deps.timeoutMs ?? STATUS_TIMEOUT_MS);
  let upstream: UpstreamStatus;
  try {
    const response = await fetchImpl(XAI_MODELS_URL, {
      headers: { Authorization: `Bearer ${config.apiKey}`, Accept: "application/json" },
      signal: timeout.signal,
      cache: "no-store",
      redirect: "error",
    });
    await response.body?.cancel().catch(() => undefined);
    if (response.ok) upstream = "ok";
    else if (response.status === 401 || response.status === 403) upstream = "rejected";
    else upstream = `http_${response.status}`;
  } catch {
    upstream = timeout.signal.aborted ? "timeout" : "network";
  } finally {
    clearTimeout(timer);
  }
  return json(200, { configured: true, upstream, model: config.model });
}
