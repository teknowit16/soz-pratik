import { coachRateLimiter } from "@/lib/coach/http";
import { handleStatusRequest } from "@/lib/coach/status";

export async function GET(request: Request): Promise<Response> {
  return handleStatusRequest(request, { env: process.env, rateLimiter: coachRateLimiter() });
}
