import { coachRateLimiter } from "@/lib/coach/http";
import { handleTranscribeRequest } from "@/lib/coach/voice";

export async function POST(request: Request): Promise<Response> {
  return handleTranscribeRequest(request, {
    env: process.env,
    rateLimiter: coachRateLimiter(),
    log: (message) => console.warn(message),
  });
}
