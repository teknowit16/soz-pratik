import { handleIntakeFollowups } from "@/lib/intake/http";
import { withDurableQuota } from "@/lib/security";

/** Three follow-up questions. `books` is omitted so this shares the process budget. */
export function POST(request: Request): Promise<Response> {
  return withDurableQuota(() =>
    handleIntakeFollowups(request, {
      env: process.env,
      log: (message) => console.warn(message),
    }),
  );
}
