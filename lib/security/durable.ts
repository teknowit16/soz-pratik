import { sql } from "@/lib/db";

import {
  sharedSecurityBooks,
  takeQuotaWrites,
  type QuotaWrite,
  type SecurityBooks,
} from "./quota";

const DAY_MS = 24 * 60 * 60 * 1000;

const BUCKETS = [
  "sessionMinute",
  "sessionDay",
  "clientMinute",
  "globalMinute",
  "budget",
  "mint",
] as const;

type Bucket = (typeof BUCKETS)[number];

let ready: Promise<void> | null = null;

function databaseUrl(): string {
  return process.env.DATABASE_URL?.trim() ?? "";
}

function isBucket(value: string): value is Bucket {
  return (BUCKETS as readonly string[]).includes(value);
}

/** Loads the last day of stamps into the shared books, once per process. */
export function ensureSharedQuota(): Promise<void> {
  if (databaseUrl() === "") return Promise.resolve();
  ready ??= hydrate().catch((error: unknown) => {
    ready = null;
    throw error;
  });
  return ready;
}

async function hydrate(): Promise<void> {
  const now = Date.now();
  await sql("delete from quota_stamps where at_ms < $1", [now - DAY_MS]);
  const rows = await sql<{ bucket: string; subject: string; at_ms: string | number; cost: number }>(
    "select bucket, subject, at_ms, cost from quota_stamps where at_ms >= $1",
    [now - DAY_MS],
  );
  const books = sharedSecurityBooks();
  for (const name of BUCKETS) books[name].enablePersistence(name);
  for (const row of rows) {
    if (!isBucket(row.bucket)) continue;
    const at = typeof row.at_ms === "number" ? row.at_ms : Number(row.at_ms);
    const cost = typeof row.cost === "number" ? row.cost : Number(row.cost);
    if (!Number.isSafeInteger(at) || !Number.isSafeInteger(cost)) continue;
    books[row.bucket].restore(row.subject, at, cost);
  }
}

/** Writes the hits admitted since the last flush. No-op without a database. */
export async function flushQuotaWrites(): Promise<void> {
  const writes = takeQuotaWrites();
  if (writes.length === 0 || databaseUrl() === "") return;
  const params: unknown[] = [];
  const values = writes.map((write, index) => {
    const base = index * 4;
    params.push(write.bucket, write.subject, write.at, write.cost);
    return `($${base + 1}, $${base + 2}, $${base + 3}, $${base + 4})`;
  });
  await sql(
    `insert into quota_stamps (bucket, subject, at_ms, cost) values ${values.join(", ")}`,
    params,
  );
}

/**
 * Runs a paid route after the shared counters are loaded, then stores any
 * hits it admitted. A store failure answers 503 and does not call the model.
 */
export async function withDurableQuota(run: () => Promise<Response>): Promise<Response> {
  try {
    await ensureSharedQuota();
  } catch {
    console.warn("[quota] load failed");
    return new Response(JSON.stringify({ error: "coach_busy" }), {
      status: 503,
      headers: { "Cache-Control": "no-store", "Content-Type": "application/json; charset=utf-8", "Retry-After": "30" },
    });
  }
  try {
    return await run();
  } finally {
    try {
      await flushQuotaWrites();
    } catch {
      console.warn("[quota] write failed");
    }
  }
}

export type { QuotaWrite, SecurityBooks };
