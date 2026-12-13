import { coachRateLimiter, handleCoachRequest } from "@/lib/coach/http";

export async function POST(request: Request): Promise<Response> {
  return handleCoachRequest(request, {
    env: process.env,
    rateLimiter: coachRateLimiter(),
    log: (message) => console.warn(message),
  });
}
