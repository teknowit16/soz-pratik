import { handleSessionRequest, sharedSecurityBooks } from "@/lib/security";

/** Mints a short-lived anonymous session for the paid routes. */
export function POST(request: Request): Promise<Response> {
  return handleSessionRequest(request, {
    env: process.env,
    books: sharedSecurityBooks(),
  });
}
