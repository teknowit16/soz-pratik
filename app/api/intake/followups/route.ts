import { handleIntakeFollowups } from "@/lib/intake/http";

/** Three follow-up questions. `books` is omitted so this shares the process budget. */
export function POST(request: Request): Promise<Response> {
  return handleIntakeFollowups(request, {
    env: process.env,
    log: (message) => console.warn(message),
  });
}
