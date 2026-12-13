import { handleIntakeAnalyze } from "@/lib/intake/http";

/** Structured practice narrative. `books` is omitted so this shares the process budget. */
export function POST(request: Request): Promise<Response> {
  return handleIntakeAnalyze(request, {
    env: process.env,
    log: (message) => console.warn(message),
  });
}
