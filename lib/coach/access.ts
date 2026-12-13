import { createHash, timingSafeEqual } from "node:crypto";

/** Header the app sends after the learner enters the practice code. */
export const COACH_ACCESS_HEADER = "x-coach-code";

const MIN_CODE_LENGTH = 8;
const MAX_CODE_LENGTH = 64;

/**
 * The shared practice code. Empty, short or overlong values count as unset,
 * so a paid route never runs on a guessable default.
 */
export function coachAccessCodeFromEnv(
  env: Record<string, string | undefined>,
): string | null {
  const code = env.COACH_ACCESS_CODE?.trim();
  if (!code || code.length < MIN_CODE_LENGTH || code.length > MAX_CODE_LENGTH) {
    return null;
  }
  return code;
}

export type PaidAccess = "ok" | "locked" | "required";

/**
 * `locked`: the server has no practice code, so the paid route stays shut.
 * `required`: a code is set and this request did not present it.
 * Comparison is on hashes so the check does not leak the code's length.
 */
export function paidAccess(
  headers: Headers,
  env: Record<string, string | undefined>,
): PaidAccess {
  const expected = coachAccessCodeFromEnv(env);
  if (expected === null) return "locked";
  const given = headers.get(COACH_ACCESS_HEADER)?.trim() ?? "";
  const a = createHash("sha256").update(expected).digest();
  const b = createHash("sha256").update(given).digest();
  return timingSafeEqual(a, b) ? "ok" : "required";
}
