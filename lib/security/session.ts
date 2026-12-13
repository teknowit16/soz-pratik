import { createHmac, randomBytes, timingSafeEqual } from "node:crypto";

import { clientKey, declaresMoreThan, errorResponse, isCrossSite, json, readLimitedBytes } from "./http";
import { PAID_LIMITS, nowOf, resolveBooks, type SecurityDeps } from "./quota";

/** Header clients send back on every paid request. HTTP names are case-insensitive. */
export const SESSION_HEADER = "x-soz-session";

const MIN_SECRET_CHARS = 16;
const MAX_SECRET_CHARS = 512;
const MAX_TOKEN_CHARS = 512;
const CLOCK_SKEW_SECONDS = 60;
const MINT_BODY_BYTES = 1024;
const SID_PATTERN = /^[A-Za-z0-9_-]{16,32}$/;

/**
 * Random key used only when SESSION_SECRET is missing or the wrong length.
 * Generated once per process, never a checked-in string, so a restart drops
 * outstanding tokens and clients mint a new one.
 */
let fallbackSecret: Buffer | null = null;

function sessionKey(env: Record<string, string | undefined>): Buffer {
  const configured = env.SESSION_SECRET?.trim() ?? "";
  if (configured.length >= MIN_SECRET_CHARS && configured.length <= MAX_SECRET_CHARS) {
    return Buffer.from(configured, "utf8");
  }
  fallbackSecret ??= randomBytes(32);
  return fallbackSecret;
}

interface SessionClaims {
  sid: string;
  iat: number;
  exp: number;
}

function ttlSeconds(): number {
  return Math.floor(PAID_LIMITS.sessionTtlMs / 1000);
}

function sign(claims: SessionClaims, env: Record<string, string | undefined>): string {
  const payload = Buffer.from(
    JSON.stringify({ sid: claims.sid, iat: claims.iat, exp: claims.exp }),
    "utf8",
  ).toString("base64url");
  const signature = createHmac("sha256", sessionKey(env)).update(payload).digest("base64url");
  return `${payload}.${signature}`;
}

/** Signs exactly these claims. Production minting goes through [mintSessionToken]. */
export function issueSessionToken(
  claims: SessionClaims,
  env: Record<string, string | undefined>,
): string {
  return sign(claims, env);
}

export interface MintedSession {
  token: string;
  sessionId: string;
  /** Unix milliseconds when the token stops being accepted. */
  expiresAt: number;
}

/** A new anonymous session, valid for about two hours. */
export function mintSessionToken(
  env: Record<string, string | undefined>,
  now = Date.now(),
): MintedSession {
  const iat = Math.floor(now / 1000);
  const exp = iat + ttlSeconds();
  const sessionId = randomBytes(16).toString("base64url");
  return {
    token: sign({ sid: sessionId, iat, exp }, env),
    sessionId,
    expiresAt: exp * 1000,
  };
}

export type VerifiedSession = { ok: true; sessionId: string } | { ok: false };

/**
 * Checks the HMAC, then the lifetime. Expired, forged, oversized and
 * over-long tokens all fail the same way, so the reason is not leaked.
 */
export function verifySessionToken(
  token: string,
  env: Record<string, string | undefined>,
  now = Date.now(),
): VerifiedSession {
  if (token.length < 40 || token.length > MAX_TOKEN_CHARS) return { ok: false };
  const dot = token.indexOf(".");
  if (dot <= 0 || dot !== token.lastIndexOf(".")) return { ok: false };
  const payload = token.slice(0, dot);
  const signature = token.slice(dot + 1);
  if (!/^[A-Za-z0-9_-]+$/.test(payload) || !/^[A-Za-z0-9_-]+$/.test(signature)) {
    return { ok: false };
  }

  const expected = createHmac("sha256", sessionKey(env)).update(payload).digest();
  const given = Buffer.from(signature, "base64url");
  if (given.length !== expected.length || !timingSafeEqual(given, expected)) return { ok: false };

  const claims = readClaims(payload);
  if (claims === null) return { ok: false };
  const nowSeconds = Math.floor(now / 1000);
  if (claims.exp <= claims.iat || claims.exp - claims.iat > ttlSeconds() + CLOCK_SKEW_SECONDS) {
    return { ok: false };
  }
  if (claims.iat > nowSeconds + CLOCK_SKEW_SECONDS || nowSeconds >= claims.exp) return { ok: false };
  return { ok: true, sessionId: claims.sid };
}

function readClaims(payload: string): SessionClaims | null {
  let raw: unknown;
  try {
    raw = JSON.parse(Buffer.from(payload, "base64url").toString("utf8"));
  } catch {
    return null;
  }
  if (typeof raw !== "object" || raw === null) return null;
  const record = raw as Record<string, unknown>;
  if (Object.keys(record).some((key) => key !== "sid" && key !== "iat" && key !== "exp")) return null;
  const { sid, iat, exp } = record;
  if (typeof sid !== "string" || !SID_PATTERN.test(sid)) return null;
  if (!Number.isSafeInteger(iat) || !Number.isSafeInteger(exp)) return null;
  if ((iat as number) < 0 || (exp as number) < 0) return null;
  return { sid, iat: iat as number, exp: exp as number };
}

/**
 * POST /api/session. Cross-site and oversized calls are refused before they
 * touch the mint limiter. The body is ignored; the token is the whole answer.
 */
export async function handleSessionRequest(request: Request, deps: SecurityDeps): Promise<Response> {
  if (isCrossSite(request.headers)) return errorResponse(403, "forbidden");
  if (declaresMoreThan(request.headers, MINT_BODY_BYTES)) return errorResponse(413, "payload_too_large");
  const body = await readLimitedBytes(request, MINT_BODY_BYTES);
  if (body === null) return errorResponse(413, "payload_too_large");

  const now = nowOf(deps);
  const books = resolveBooks(deps);
  const key = clientKey(request.headers);
  const decision = books.mint.peek(key, now, 1);
  if (!decision.ok) {
    return errorResponse(429, "rate_limited", { "Retry-After": String(decision.retryAfterSeconds) });
  }
  books.mint.commit(key, now, 1);

  const minted = mintSessionToken(deps.env, now);
  return json(200, {
    token: minted.token,
    expiresAt: new Date(minted.expiresAt).toISOString(),
  });
}
