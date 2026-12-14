import { handleSpeakRequest } from "@/lib/coach/voice";
import { sharedSecurityBooks, withDurableQuota } from "@/lib/security";

export async function POST(request: Request): Promise<Response> {
  return withDurableQuota(() =>
    handleSpeakRequest(request, {
      env: process.env,
      books: sharedSecurityBooks(),
      log: (message) => console.warn(message),
    }),
  );
}
