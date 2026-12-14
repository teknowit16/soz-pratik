import { connection } from "next/server";

import { coachStatus } from "@/lib/coach/status";

/**
 * A public, unpaid check. Opening it in a browser does not call xAI and
 * does not reveal the key.
 */
export async function GET(): Promise<Response> {
  await connection();
  return new Response(JSON.stringify(coachStatus(process.env)), {
    status: 200,
    headers: {
      "Cache-Control": "no-store",
      "Content-Type": "application/json; charset=utf-8",
    },
  });
}
