import { handleSessionRequest, sharedSecurityBooks, withDurableQuota } from "@/lib/security";

/** Mints a short-lived anonymous session for the paid routes. */
export function POST(request: Request): Promise<Response> {
  return withDurableQuota(() =>
    handleSessionRequest(request, {
      env: process.env,
      books: sharedSecurityBooks(),
    }),
  );
}
