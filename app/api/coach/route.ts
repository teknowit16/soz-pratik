import { handleCoachRequest } from "@/lib/coach/http";
import { sharedSecurityBooks, withDurableQuota } from "@/lib/security";

export async function POST(request: Request): Promise<Response> {
  return withDurableQuota(() =>
    handleCoachRequest(request, {
      env: process.env,
      books: sharedSecurityBooks(),
      log: (message) => console.warn(message),
    }),
  );
}
