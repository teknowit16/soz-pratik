import { handleCoachRequest } from "@/lib/coach/http";
import { sharedSecurityBooks } from "@/lib/security";

export async function POST(request: Request): Promise<Response> {
  return handleCoachRequest(request, {
    env: process.env,
    books: sharedSecurityBooks(),
    log: (message) => console.warn(message),
  });
}
