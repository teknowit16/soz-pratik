import { handleTranscribeRequest, voiceRateLimiter } from "@/lib/coach/voice";

export async function POST(request: Request): Promise<Response> {
  return handleTranscribeRequest(request, {
    env: process.env,
    rateLimiter: voiceRateLimiter(),
    log: (message) => console.warn(message),
  });
}
