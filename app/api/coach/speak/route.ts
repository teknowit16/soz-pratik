import { coachRateLimiter } from "@/lib/coach/http";
import { handleSpeakRequest } from "@/lib/coach/voice";

export async function POST(request: Request): Promise<Response> {
  return handleSpeakRequest(request, {
    env: process.env,
    rateLimiter: coachRateLimiter(),
    log: (message) => console.warn(message),
  });
}
