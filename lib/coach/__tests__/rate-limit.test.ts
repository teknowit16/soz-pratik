import { describe, expect, it } from "vitest";

import { CappedRateLimiter, SlidingWindowRateLimiter } from "../rate-limit";

function limiter(overrides: Partial<ConstructorParameters<typeof SlidingWindowRateLimiter>[0]> = {}) {
  let now = 1_000_000;
  const instance = new SlidingWindowRateLimiter({
    limit: 5,
    windowMs: 60_000,
    burst: 3,
    burstWindowMs: 10_000,
    maxClients: 100,
    now: () => now,
    ...overrides,
  });
  return {
    instance,
    advance: (ms: number) => {
      now += ms;
    },
  };
}

describe("SlidingWindowRateLimiter", () => {
  it("caps bursts and reports when the next request fits", () => {
    const { instance, advance } = limiter();
    expect(instance.check("a").allowed).toBe(true);
    advance(1_000);
    expect(instance.check("a").allowed).toBe(true);
    expect(instance.check("a").allowed).toBe(true);
    expect(instance.check("a")).toEqual({ allowed: false, retryAfterSeconds: 9 });
    expect(instance.check("b").allowed).toBe(true);
    advance(9_000);
    expect(instance.check("a").allowed).toBe(true);
  });

  it("caps the rolling window and slides", () => {
    const { instance, advance } = limiter();
    for (let i = 0; i < 5; i++) {
      expect(instance.check("a").allowed).toBe(true);
      advance(11_000);
    }
    const denied = instance.check("a");
    expect(denied).toEqual({ allowed: false, retryAfterSeconds: 5 });
    advance(4_999);
    expect(instance.check("a").allowed).toBe(false);
    advance(1);
    expect(instance.check("a").allowed).toBe(true);
  });

  it("does not count denied requests", () => {
    const { instance, advance } = limiter();
    for (let i = 0; i < 3; i++) instance.check("a");
    for (let i = 0; i < 10; i++) expect(instance.check("a").allowed).toBe(false);
    advance(10_000);
    expect(instance.check("a").allowed).toBe(true);
  });

  it("forgets the least recently seen clients beyond the cap", () => {
    const { instance } = limiter({ maxClients: 2 });
    instance.check("a");
    instance.check("b");
    instance.check("a");
    instance.check("c");
    expect(instance.size).toBe(2);
    for (let i = 0; i < 3; i++) expect(instance.check("b").allowed).toBe(true);
  });

  it("rejects a burst window larger than the main window", () => {
    expect(() => limiter({ burst: 10 })).toThrow(RangeError);
  });
});

describe("CappedRateLimiter", () => {
  const options = { limit: 100, windowMs: 60_000, burst: 100, burstWindowMs: 10_000, maxClients: 10 };

  it("limits one client on its own", () => {
    const capped = new CappedRateLimiter({ ...options, limit: 2, burst: 2 }, { ...options, maxClients: 1 });
    expect(capped.check("a").allowed).toBe(true);
    expect(capped.check("a").allowed).toBe(true);
    expect(capped.check("a").allowed).toBe(false);
    expect(capped.check("b").allowed).toBe(true);
  });

  it("caps all clients together even when every key is new", () => {
    const capped = new CappedRateLimiter(options, { ...options, limit: 3, burst: 3, maxClients: 1 });
    const results = ["a", "b", "c", "d", "e"].map((key) => capped.check(key).allowed);
    expect(results).toEqual([true, true, true, false, false]);
  });
});
