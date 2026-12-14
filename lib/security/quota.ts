/**
 * Rolling quotas. The hot copy lives in this process so a request does not
 * wait on a round trip to decide. When DATABASE_URL is set, every admitted
 * hit is also inserted into quota_stamps and reloaded after a restart, so a
 * deploy does not hand out a fresh budget. Windows are rolling, not calendar
 * days: a hit drops out [windowMs] after it was recorded. Nothing here is logged.
 */

export const PAID_LIMITS = {
  sessionPerMinute: 12,
  sessionPerDay: 150,
  clientPerMinute: 30,
  globalPerMinute: 120,
  /** Used when COACH_DAILY_BUDGET is missing or not a positive integer. */
  defaultDailyBudget: 2_000,
  maxDailyBudget: 1_000_000,
  sessionTtlMs: 2 * 60 * 60 * 1000,
  /** Anonymous session minting, per client. Separate from the paid budgets. */
  mintPerMinute: 10,
  maxTrackedKeys: 20_000,
} as const;

const MINUTE_MS = 60_000;
const DAY_MS = 24 * 60 * 60 * 1000;

/** What one admitted call costs against the shared daily budget. */
export const PAID_COSTS = {
  chat: 1,
  transcribe: 2,
  /** Spoken replies cost one unit per started slice of this many characters. */
  speakCharsPerUnit: 400,
} as const;

/** Bucket shared by every admitted request. Not a session id or an address. */
export const GLOBAL_BUCKET = "all";

/** Largest cost one admitted request may charge. A bug fails closed. */
export const MAX_REQUEST_COST = 10_000;

export interface SecurityDeps {
  env: Record<string, string | undefined>;
  /** Injected clock. Defaults to Date.now. */
  now?: () => number;
  /**
   * Counters to charge. Omit this on the server so every paid route shares
   * one process-wide book. Tests pass a fresh book.
   */
  books?: SecurityBooks;
}

export interface SecurityBooks {
  sessionMinute: SpendWindow;
  sessionDay: SpendWindow;
  clientMinute: SpendWindow;
  globalMinute: SpendWindow;
  budget: SpendWindow;
  mint: SpendWindow;
}

interface Stamp {
  at: number;
  cost: number;
}

export type WindowPeek =
  | { ok: true }
  | { ok: false; retryAfterSeconds: number };

/**
 * Rolling window of costs per key. [peek] does not record a hit; [commit]
 * does. Callers peek every gate first and commit only when all of them allow,
 * so a denied request spends nothing.
 */
export class SpendWindow {
  private readonly entries = new Map<string, Stamp[]>();
  private persistBucket: string | null = null;

  constructor(
    private readonly limit: number,
    private readonly windowMs: number,
    private readonly maxKeys: number,
  ) {
    if (!Number.isInteger(limit) || limit < 1) throw new RangeError("limit");
    if (!Number.isInteger(windowMs) || windowMs < 1) throw new RangeError("window");
    if (!Number.isInteger(maxKeys) || maxKeys < 1) throw new RangeError("maxKeys");
  }

  peek(key: string, now: number, cost: number, limit = this.limit): WindowPeek {
    assertCost(cost);
    if (cost > limit) return { ok: false, retryAfterSeconds: this.fullWindow() };
    const recent = this.live(key, now);
    const used = total(recent);
    if (used + cost <= limit) return { ok: true };
    return { ok: false, retryAfterSeconds: waitUntil(recent, used + cost - limit, this.windowMs, now) };
  }

  /** Records [cost]. A zero cost is not stored, so it cannot grow the map. */
  commit(key: string, now: number, cost: number): void {
    assertCost(cost);
    if (cost === 0) return;
    const next = this.live(key, now).slice();
    next.push({ at: now, cost });
    this.entries.delete(key);
    this.entries.set(key, next);
    this.evict(key);
    if (this.persistBucket !== null) noteQuotaWrite(this.persistBucket, key, now, cost);
  }

  /** Reloads one stamp from the durable store. Does not write it back. */
  restore(key: string, at: number, cost: number): void {
    assertCost(cost);
    if (cost === 0) return;
    const stored = this.entries.get(key) ?? [];
    stored.push({ at, cost });
    this.entries.set(key, stored);
  }

  /** Turns on the write-through queue for this window. */
  enablePersistence(bucket: string): void {
    this.persistBucket = bucket;
  }

  used(key: string, now: number): number {
    return total(this.live(key, now));
  }

  private fullWindow(): number {
    return Math.max(1, Math.ceil(this.windowMs / 1000));
  }

  private live(key: string, now: number): Stamp[] {
    const stored = this.entries.get(key);
    if (!stored) return [];
    const recent = stored.filter((stamp) => now - stamp.at < this.windowMs);
    if (recent.length === 0) this.entries.delete(key);
    else if (recent.length !== stored.length) this.entries.set(key, recent);
    return recent;
  }

  /** Drops the oldest keys past [maxKeys]. The key just written stays. */
  private evict(keep: string): void {
    while (this.entries.size > this.maxKeys) {
      const oldest = this.entries.keys().next().value;
      if (oldest === undefined || oldest === keep) return;
      this.entries.delete(oldest);
    }
  }
}

function total(stamps: readonly Stamp[]): number {
  return stamps.reduce((sum, stamp) => sum + stamp.cost, 0);
}

/** Seconds until the oldest stamps covering [need] cost have aged out. */
function waitUntil(stamps: readonly Stamp[], need: number, windowMs: number, now: number): number {
  let freed = 0;
  let at = stamps[0]?.at ?? now;
  for (const stamp of stamps) {
    freed += stamp.cost;
    at = stamp.at;
    if (freed >= need) break;
  }
  return Math.max(1, Math.ceil((at + windowMs - now) / 1000));
}

export interface QuotaWrite {
  bucket: string;
  subject: string;
  at: number;
  cost: number;
}

const pendingWrites: QuotaWrite[] = [];

/** Queued by a window that has persistence on. Flushed by the route. */
export function noteQuotaWrite(bucket: string, subject: string, at: number, cost: number): void {
  pendingWrites.push({ bucket, subject, at, cost });
}

/** Removes and returns every write waiting to be stored. */
export function takeQuotaWrites(): QuotaWrite[] {
  return pendingWrites.splice(0, pendingWrites.length);
}

function assertCost(cost: number): void {
  if (!Number.isSafeInteger(cost) || cost < 0 || cost > MAX_REQUEST_COST) {
    throw new RangeError("cost must be an integer from 0 to 10000");
  }
}

export function createSecurityBooks(): SecurityBooks {
  const keys = PAID_LIMITS.maxTrackedKeys;
  return {
    sessionMinute: new SpendWindow(PAID_LIMITS.sessionPerMinute, MINUTE_MS, keys),
    sessionDay: new SpendWindow(PAID_LIMITS.sessionPerDay, DAY_MS, keys),
    clientMinute: new SpendWindow(PAID_LIMITS.clientPerMinute, MINUTE_MS, keys),
    globalMinute: new SpendWindow(PAID_LIMITS.globalPerMinute, MINUTE_MS, 1),
    budget: new SpendWindow(PAID_LIMITS.defaultDailyBudget, DAY_MS, 1),
    mint: new SpendWindow(PAID_LIMITS.mintPerMinute, MINUTE_MS, keys),
  };
}

let shared: SecurityBooks | null = null;

/** The one book for this process. Created on first use, never from a constant. */
export function sharedSecurityBooks(): SecurityBooks {
  shared ??= createSecurityBooks();
  return shared;
}

export function resolveBooks(deps: SecurityDeps): SecurityBooks {
  return deps.books ?? sharedSecurityBooks();
}

export function nowOf(deps: SecurityDeps): number {
  return deps.now?.() ?? Date.now();
}

/**
 * Daily budget in cost units. Anything that is not an integer from 1 to
 * [PAID_LIMITS.maxDailyBudget] falls back to the default, so a blank or
 * mistyped variable cannot open an unlimited spend or shut the coach by accident.
 */
export function dailyBudget(env: Record<string, string | undefined>): number {
  const raw = env.COACH_DAILY_BUDGET?.trim() ?? "";
  if (!/^[1-9]\d{0,6}$/.test(raw)) return PAID_LIMITS.defaultDailyBudget;
  const value = Number(raw);
  if (value > PAID_LIMITS.maxDailyBudget) return PAID_LIMITS.defaultDailyBudget;
  return value;
}

export interface QuotaSubject {
  sessionId: string;
  clientKey: string;
}

export type AdmitDecision =
  | { ok: true }
  | {
      ok: false;
      status: 429 | 503;
      code: "rate_limited" | "coach_busy";
      retryAfterSeconds: number;
    };

/**
 * Session minute, session day, client minute, then the shared minute ceiling
 * and the shared daily budget. The shared gates are only spent when every
 * earlier gate allows. A visitor therefore gets 429 from their own limit
 * before they can exhaust the shared budget.
 */
export function tryAdmit(
  books: SecurityBooks,
  subject: QuotaSubject,
  cost: number,
  budgetLimit: number,
  now: number,
): AdmitDecision {
  assertCost(cost);
  const gates = [
    { window: books.sessionMinute, key: subject.sessionId, cost: 1, limit: undefined, busy: false },
    { window: books.sessionDay, key: subject.sessionId, cost: 1, limit: undefined, busy: false },
    { window: books.clientMinute, key: subject.clientKey, cost: 1, limit: undefined, busy: false },
    { window: books.globalMinute, key: GLOBAL_BUCKET, cost: 1, limit: undefined, busy: true },
    { window: books.budget, key: GLOBAL_BUCKET, cost, limit: budgetLimit, busy: true },
  ] as const;

  for (const gate of gates) {
    const decision = gate.window.peek(gate.key, now, gate.cost, gate.limit);
    if (!decision.ok) {
      return {
        ok: false,
        status: gate.busy ? 503 : 429,
        code: gate.busy ? "coach_busy" : "rate_limited",
        retryAfterSeconds: decision.retryAfterSeconds,
      };
    }
  }
  for (const gate of gates) {
    gate.window.commit(gate.key, now, gate.cost);
  }
  return { ok: true };
}
