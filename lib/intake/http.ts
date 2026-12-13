import { grokConfigFromEnv, type GrokFailure } from "@/lib/coach/grok";
import {
  PAID_COSTS,
  errorResponse,
  guardPaidJson,
  json,
  openPaidRequest,
  parseJsonBody,
  type SecurityBooks,
} from "@/lib/security";

import { INTAKE_LIMITS, intakeRequestSchema, type IntakeRequest } from "./schema";
import {
  generateFollowups,
  generateNarrative,
  IntakeUnavailableError,
  intakeRequestHasCrisis,
} from "./service";

export interface IntakeHttpDeps {
  env: Record<string, string | undefined>;
  /** Omit on the server so every paid route shares one budget. Tests pass a fresh book. */
  books?: SecurityBooks;
  now?: () => number;
  fetch?: typeof fetch;
  timeoutMs?: number;
  retryDelayMs?: number;
  sleep?: (ms: number) => Promise<void>;
  log?: (message: string) => void;
}

function security(deps: IntakeHttpDeps) {
  return { env: deps.env, books: deps.books, now: deps.now };
}

/**
 * Same order as `guardPaidJson`, with two stops that must not spend quota:
 * a crisis note returns before admission, and a missing API key returns 503
 * `ai_unavailable` before `admitPaidRequest`. The body can be read only once,
 * so the key check uses a clone and `guardPaidJson` then admits at chat weight.
 */
async function openIntake(
  request: Request,
  deps: IntakeHttpDeps,
): Promise<{ ok: true; value: IntakeRequest } | { ok: false; response: Response }> {
  const opened = openPaidRequest(request, security(deps));
  if (!opened.ok) return opened;
  const parsed = await parseJsonBody(request.clone(), intakeRequestSchema, {
    maxBytes: INTAKE_LIMITS.maxBodyBytes,
  });
  if (!parsed.ok) return parsed;
  if (intakeRequestHasCrisis(parsed.value)) return { ok: false, response: json(200, { crisis: true }) };
  if (grokConfigFromEnv(deps.env) === null) {
    deps.log?.("[intake] unavailable: not_configured");
    return { ok: false, response: errorResponse(503, "ai_unavailable") };
  }
  const guarded = await guardPaidJson(
    request,
    { schema: intakeRequestSchema, maxBytes: INTAKE_LIMITS.maxBodyBytes, cost: PAID_COSTS.chat },
    security(deps),
  );
  if (!guarded.ok) return guarded;
  return { ok: true, value: guarded.value };
}

function modelDeps(deps: IntakeHttpDeps, request: Request) {
  return {
    grok: grokConfigFromEnv(deps.env),
    fetch: deps.fetch,
    signal: request.signal,
    timeoutMs: deps.timeoutMs,
    retryDelayMs: deps.retryDelayMs,
    sleep: deps.sleep,
    onUpstreamFailure: (reason: GrokFailure, status?: number) =>
      deps.log?.(`[intake] upstream ${reason}${status ? ` ${status}` : ""}`),
  };
}

export async function handleIntakeFollowups(request: Request, deps: IntakeHttpDeps): Promise<Response> {
  const opened = await openIntake(request, deps);
  if (!opened.ok) return opened.response;
  try {
    const questions = await generateFollowups(opened.value, modelDeps(deps, request));
    return json(200, { questions });
  } catch (failure) {
    if (failure instanceof IntakeUnavailableError) {
      deps.log?.(`[intake] followups ${failure.reason}`);
      return errorResponse(503, "ai_unavailable");
    }
    deps.log?.("[intake] followups unexpected");
    return errorResponse(500, "internal");
  }
}

export async function handleIntakeAnalyze(request: Request, deps: IntakeHttpDeps): Promise<Response> {
  const opened = await openIntake(request, deps);
  if (!opened.ok) return opened.response;
  try {
    const narrative = await generateNarrative(opened.value, modelDeps(deps, request));
    return json(200, narrative);
  } catch (failure) {
    if (failure instanceof IntakeUnavailableError) {
      deps.log?.(`[intake] analyze ${failure.reason}`);
      return errorResponse(503, "ai_unavailable");
    }
    deps.log?.("[intake] analyze unexpected");
    return errorResponse(500, "internal");
  }
}
