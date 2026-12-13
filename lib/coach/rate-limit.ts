export interface RateLimitOptions {
  /** Requests allowed in any rolling [windowMs]. */
  limit: number;
  windowMs: number;
  /** Requests allowed in any rolling [burstWindowMs]; caps short spikes. */
  burst: number;
  burstWindowMs: number;
  /** Oldest clients are forgotten beyond this many, bounding memory. */
  maxClients: number;
  now?: () => number;
}

export type RateLimitDecision =
  | { allowed: true }
  | { allowed: false; retryAfterSeconds: number };

export const COACH_RATE_LIMIT: Omit<RateLimitOptions, "now"> = {
  limit: 10,
  windowMs: 60_000,
  burst: 3,
  burstWindowMs: 10_000,
  maxClients: 10_000,
};

export interface RateLimiter {
  check(key: string): RateLimitDecision;
}

/** Ceiling on all clients together, so spoofed or rotating client keys cannot raise the AI spend. */
/**
 * Shared by chat, transcription and speech. One client stops at
 * [COACH_RATE_LIMIT] (10) before this ceiling (30), so one visitor cannot
 * spend the key at the old ~300/minute pace or lock everyone else out.
 */
export const GLOBAL_RATE_LIMIT: Omit<RateLimitOptions, "now"> = {
  limit: 30,
  windowMs: 60_000,
  burst: 8,
  burstWindowMs: 10_000,
  maxClients: 1,
};

/** Applies a per-client limit and then one shared limit over every client. */
export class CappedRateLimiter implements RateLimiter {
  private readonly perClient: SlidingWindowRateLimiter;
  private readonly shared: SlidingWindowRateLimiter;

  constructor(
    perClient: Omit<RateLimitOptions, "now">,
    shared: Omit<RateLimitOptions, "now"> = GLOBAL_RATE_LIMIT,
  ) {
    this.perClient = new SlidingWindowRateLimiter(perClient);
    this.shared = new SlidingWindowRateLimiter(shared);
  }

  check(key: string): RateLimitDecision {
    const own = this.perClient.check(key);
    if (!own.allowed) return own;
    return this.shared.check("all");
  }
}

/**
 * In-memory sliding-window limiter keyed by client. State lives in one server
 * process; a multi-instance deployment needs a shared store instead.
 */
export class SlidingWindowRateLimiter implements RateLimiter {
  private readonly hits = new Map<string, number[]>();
  private readonly now: () => number;

  constructor(private readonly options: RateLimitOptions) {
    if (options.burst > options.limit || options.burstWindowMs > options.windowMs) {
      throw new RangeError("burst must fit inside the main window");
    }
    this.now = options.now ?? Date.now;
  }

  check(key: string): RateLimitDecision {
    const now = this.now();
    const { limit, windowMs, burst, burstWindowMs } = this.options;
    const recent = (this.hits.get(key) ?? []).filter((at) => now - at < windowMs);

    if (recent.length >= limit) {
      this.remember(key, recent);
      return this.deny(recent[recent.length - limit] + windowMs - now);
    }
    const inBurst = recent.filter((at) => now - at < burstWindowMs);
    if (inBurst.length >= burst) {
      this.remember(key, recent);
      return this.deny(inBurst[inBurst.length - burst] + burstWindowMs - now);
    }

    recent.push(now);
    this.remember(key, recent);
    return { allowed: true };
  }

  get size(): number {
    return this.hits.size;
  }

  private deny(waitMs: number): RateLimitDecision {
    return { allowed: false, retryAfterSeconds: Math.max(1, Math.ceil(waitMs / 1000)) };
  }

  /** Re-inserts the key so Map order tracks recency, then evicts the oldest. */
  private remember(key: string, recent: number[]): void {
    this.hits.delete(key);
    if (recent.length > 0) this.hits.set(key, recent);
    while (this.hits.size > this.options.maxClients) {
      const oldest = this.hits.keys().next().value;
      if (oldest === undefined) break;
      this.hits.delete(oldest);
    }
  }
}
