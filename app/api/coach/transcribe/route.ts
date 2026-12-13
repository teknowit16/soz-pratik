import { handleTranscribeRequest } from "@/lib/coach/voice";
import { sharedSecurityBooks } from "@/lib/security";

export async function POST(request: Request): Promise<Response> {
  return handleTranscribeRequest(request, {
    env: process.env,
    books: sharedSecurityBooks(),
    log: (message) => console.warn(message),
  });
}
