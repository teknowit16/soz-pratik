import type { z } from "zod";

import { clientKey, isCrossSite, parseJsonBody, refuse, type GuardOutcome } from "./http";
import { dailyBudget, nowOf, resolveBooks, tryAdmit, type SecurityDeps } from "./quota";
import { SESSION_HEADER, verifySessionToken } from "./session";

/** Who a paid request was admitted as. Quotas are charged against both ids. */
export interface PaidAdmission {
  sessionId: string;
  clientKey: string;
}

export type PaidJsonResult<T> =
  | { ok: true; admission: PaidAdmission; value: T }
  | { ok: false; response: Response };

/**
 * Step 1 of a paid route. Refuses another website, then a missing, forged or
 * expired session. Does not read the body and does not spend any quota.
 */
export function openPaidRequest(
  request: Request,
  deps: SecurityDeps,
): GuardOutcome<PaidAdmission> {
  if (isCrossSite(request.headers)) return refuse(403, "forbidden");
  const token = request.headers.get(SESSION_HEADER)?.trim() ?? "";
  const verified = verifySessionToken(token, deps.env, nowOf(deps));
  if (!verified.ok) return refuse(401, "session_invalid");
  return {
    ok: true,
    value: { sessionId: verified.sessionId, clientKey: clientKey(request.headers) },
  };
}

/**
 * Step 3 of a paid route. Call it only after the body is known to be valid.
 * Session and client limits answer 429; the shared minute ceiling and the
 * daily budget answer 503 coach_busy. A refusal spends nothing.
 */
export function admitPaidRequest(
  admission: PaidAdmission,
  cost: number,
  deps: SecurityDeps,
): GuardOutcome<PaidAdmission> {
  const decision = tryAdmit(
    resolveBooks(deps),
    admission,
    cost,
    dailyBudget(deps.env),
    nowOf(deps),
  );
  if (!decision.ok) {
    return refuse(decision.status, decision.code, {
      "Retry-After": String(decision.retryAfterSeconds),
    });
  }
  return { ok: true, value: admission };
}

/**
 * JSON paid route: cross-site check, session, then the body, then quotas.
 * [cost] is read only after the body validates, so a bad request cannot
 * spend the shared budget. [cost] may be a number or a function of the body
 * (speech, for example, depends on the text length).
 */
export async function guardPaidJson<Schema extends z.ZodType>(
  request: Request,
  options: {
    schema: Schema;
    maxBytes: number;
    cost: number | ((value: z.output<Schema>) => number);
  },
  deps: SecurityDeps,
): Promise<PaidJsonResult<z.output<Schema>>> {
  const opened = openPaidRequest(request, deps);
  if (!opened.ok) return opened;
  const parsed = await parseJsonBody(request, options.schema, { maxBytes: options.maxBytes });
  if (!parsed.ok) return parsed;
  const cost = typeof options.cost === "function" ? options.cost(parsed.value) : options.cost;
  const admitted = admitPaidRequest(opened.value, cost, deps);
  if (!admitted.ok) return admitted;
  return { ok: true, admission: opened.value, value: parsed.value };
}
