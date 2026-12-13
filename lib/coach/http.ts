import {
  PAID_COSTS,
  admitPaidRequest,
  openPaidRequest,
  type SecurityBooks,
} from "@/lib/security";

import type { GrokFailure } from "./grok";
import { grokConfigFromEnv, readLimited } from "./grok";
import { coachRequestSchema, LIMITS, type CoachErrorCode } from "./schema";
import { ReviewUnavailableError, generateSessionReview } from "./review";
import { CoachUnavailableError, generateCoachReply } from "./service";

export type { SecurityBooks };

export interface CoachHttpDeps {
  env: Record<string, string | undefined>;
  /** Omit on the server so this process shares one budget. Tests pass a fresh book. */
  books?: SecurityBooks;
  now?: () => number;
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

export function json(status: number, body: unknown, headers: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...BASE_HEADERS, ...headers },
  });
}

export function error(status: number, code: CoachErrorCode, headers?: Record<string, string>): Response {
  return json(status, { error: code }, headers);
}

export { clientKey, isCrossSite } from "@/lib/security";

function security(deps: CoachHttpDeps) {
  return { env: deps.env, books: deps.books, now: deps.now };
}

function isJson(headers: Headers): boolean {
  const type = headers.get("content-type")?.split(";")[0]?.trim().toLowerCase();
  return type === "application/json";
}

export async function handleCoachRequest(
  request: Request,
  deps: CoachHttpDeps,
): Promise<Response> {
  const opened = openPaidRequest(request, security(deps));
  if (!opened.ok) return opened.response;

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

  const admitted = admitPaidRequest(opened.value, PAID_COSTS.chat, security(deps));
  if (!admitted.ok) return admitted.response;

  try {
    if (parsed.data.mode === "sessionReview") {
      const review = await generateSessionReview(parsed.data, {
        grok: grokConfigFromEnv(deps.env),
        fetch: deps.fetch,
        signal: request.signal,
        timeoutMs: deps.timeoutMs,
        retryDelayMs: deps.retryDelayMs,
        sleep: deps.sleep,
        onUpstreamFailure: (reason, status) =>
          deps.log?.(`[coach] review ${reason}${status ? ` ${status}` : ""}`),
      });
      return json(200, review);
    }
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
    if (failure instanceof CoachUnavailableError || failure instanceof ReviewUnavailableError) {
      deps.log?.(`[coach] unavailable: ${failure.reason}`);
      return error(503, "ai_unavailable");
    }
    deps.log?.("[coach] unexpected failure");
    return error(500, "internal");
  }
}
