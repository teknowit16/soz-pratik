/**
 * Abuse protection for routes that spend money or can be scraped.
 *
 * Clients mint an anonymous token with POST /api/session and send it back as
 * `X-Soz-Session`. A paid route then runs in this order; an earlier failure
 * does not spend any shared quota:
 *
 * 1. `openPaidRequest` — cross-site requests are 403, a bad session is 401
 *    `session_invalid`.
 * 2. Validate the body (content type, size, schema, speech caps).
 * 3. `admitPaidRequest` — per session (12/min and 150/day), per client
 *    (30/min), then the shared minute ceiling (120) and the daily budget.
 *    Shared exhaustion is 503 `coach_busy` with Retry-After. A visitor's own
 *    limit is 429 `rate_limited`, so one client cannot lock the others out.
 *
 * `guardPaidJson` does all three steps for a JSON body. Omit `books` on
 * `SecurityDeps` so every route in this process shares one counter. Admitted
 * hits are written to quota_stamps when DATABASE_URL is set, and loaded again
 * after a restart.
 *
 * The HMAC key is `SESSION_SECRET` (16–512 characters). When that is unset,
 * the process generates a random key at first use. There is no built-in key.
 * `COACH_DAILY_BUDGET` is the daily cost ceiling (default 2000).
 */

export { PAID_COSTS, PAID_LIMITS, dailyBudget, type SecurityDeps } from "./quota";
export {
  createSecurityBooks,
  sharedSecurityBooks,
  type SecurityBooks,
} from "./quota";

export {
  admitPaidRequest,
  guardPaidJson,
  openPaidRequest,
  type PaidAdmission,
  type PaidJsonResult,
} from "./guard";

export {
  SESSION_HEADER,
  handleSessionRequest,
  mintSessionToken,
  verifySessionToken,
  type MintedSession,
  type VerifiedSession,
} from "./session";

export {
  SPEECH_CAPS,
  inspectSpeechAudio,
  quoteSpeechText,
  speakCost,
  type SpeechAudio,
  type SpeechAudioProblem,
} from "./speech";

export { withDurableQuota } from "./durable";

export {
  clientKey,
  errorResponse,
  isCrossSite,
  json,
  parseJsonBody,
  type GuardOutcome,
  type PaidErrorCode,
} from "./http";
