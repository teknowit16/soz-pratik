import { z } from "zod";

import { callGrok, type GrokConfig, type GrokFailure } from "./grok";
import { detectCrisis } from "./guardrails";
import { PROFILE_TECHNIQUES } from "./profile";
import type { Locale } from "./scenarios";
import type { CoachRequest } from "./schema";
import { codePointLength } from "./text";

const TECHNIQUE_IDS = new Set<string>(PROFILE_TECHNIQUES);

const shortText = z
  .string()
  .trim()
  .min(1)
  .refine((value) => codePointLength(value) <= 160, "too long");

export const sessionReviewSchema = z.strictObject({
  summary: z
    .string()
    .trim()
    .min(1)
    .refine((value) => codePointLength(value) <= 400, "too long"),
  strengths: z.array(shortText).max(3),
  techniquesNoticed: z.array(z.enum(PROFILE_TECHNIQUES)).max(4),
  nextSteps: z.array(shortText).max(3),
  suggestedLevels: z.array(z.number().int().min(1).max(40)).max(3),
});

export type SessionReview = z.output<typeof sessionReviewSchema>;

const CRISIS_REVIEW: Record<Locale, SessionReview> = {
  tr: {
    summary: "Zor bir şey paylaştın. Bu bir pratik notu, acil destek değil.",
    strengths: [],
    techniquesNoticed: [],
    nextSteps: ["Güvende değilsen hemen 112'yi ara."],
    suggestedLevels: [],
  },
  en: {
    summary: "You shared something difficult. This note is not emergency help.",
    strengths: [],
    techniquesNoticed: [],
    nextSteps: ["If you are not safe, call 112 right now."],
    suggestedLevels: [],
  },
};

function asList(value: unknown): unknown[] {
  return Array.isArray(value) ? value : [];
}

function clipStrings(value: unknown, max: number): string[] {
  const seen = new Set<string>();
  const kept: string[] = [];
  for (const item of asList(value)) {
    if (typeof item !== "string") continue;
    const text = item.trim();
    if (text.length === 0 || codePointLength(text) > 160 || seen.has(text)) continue;
    seen.add(text);
    kept.push(text);
    if (kept.length === max) break;
  }
  return kept;
}

/** Turns a model reply into a review. Unknown techniques and levels are dropped. */
export function parseSessionReview(raw: string): SessionReview | null {
  const start = raw.indexOf("{");
  const end = raw.lastIndexOf("}");
  if (start < 0 || end <= start) return null;
  let json: unknown;
  try {
    json = JSON.parse(raw.slice(start, end + 1));
  } catch {
    return null;
  }
  if (json === null || typeof json !== "object" || Array.isArray(json)) return null;
  const record = json as Record<string, unknown>;
  const techniques = asList(record.techniquesNoticed).filter(
    (item): item is string => typeof item === "string" && TECHNIQUE_IDS.has(item),
  );
  const levels: number[] = [];
  for (const level of asList(record.suggestedLevels)) {
    if (typeof level !== "number" || !Number.isInteger(level) || level < 1 || level > 40) continue;
    if (levels.includes(level)) continue;
    levels.push(level);
    if (levels.length === 3) break;
  }
  const parsed = sessionReviewSchema.safeParse({
    summary: typeof record.summary === "string" ? record.summary : "",
    strengths: clipStrings(record.strengths, 3),
    techniquesNoticed: techniques.slice(0, 4),
    nextSteps: clipStrings(record.nextSteps, 3),
    suggestedLevels: levels,
  });
  return parsed.success ? parsed.data : null;
}

export function reviewSystemPrompt(locale: Locale): string {
  return [
    "You review one speaking-practice session for a person who stutters. You are a practice coach, not a clinician.",
    "If the context names an age or a practice goal, make nextSteps fit that life. Never write their name or birth date into the JSON.",
    "Return one JSON object and no other text. Keys:",
    "summary: one warm sentence in the user's language, at most 400 characters, with no personal data.",
    "strengths: up to 3 short strings about what they approached, not how fluent they sounded.",
    "techniquesNoticed: up to 4 ids, only from this list: " + PROFILE_TECHNIQUES.join(", ") + ".",
    "nextSteps: up to 3 short practice steps they can try next.",
    "suggestedLevels: up to 3 integers from 1 to 40 that match those steps. Use [] when you are unsure.",
    "Do not diagnose, prescribe, or promise that stuttering will go away. A speech-language therapist is the right partner for therapy. Mention a doctor only for sudden adult onset, a neurological event, or a medication change.",
    locale === "tr"
      ? "Write summary, strengths and nextSteps in Turkish."
      : "Write summary, strengths and nextSteps in English.",
  ].join("\n");
}

export function reviewUserContent(request: Extract<CoachRequest, { mode: "sessionReview" }>): string {
  const lines = request.messages.map((message) => `${message.role}: ${message.text.replace(/[<>]/g, " ")}`);
  const person = request.person;
  const about = [
    person?.name ? `preferred name ${person.name}` : "",
    person?.birthDate ? `date of birth ${person.birthDate}` : "",
    person?.ageYears != null ? `age ${person.ageYears}` : "",
    person?.goal ? `practice goal ${person.goal}` : "",
  ].filter((part) => part.length > 0);
  const extra = about.length > 0 ? `\nPerson: ${about.join("; ")}` : "";
  return `<context>${lines.join("\n")}${extra}</context>`;
}

export interface ReviewDeps {
  grok: GrokConfig | null;
  fetch?: typeof fetch;
  signal?: AbortSignal;
  timeoutMs?: number;
  retryDelayMs?: number;
  sleep?: (ms: number) => Promise<void>;
  onUpstreamFailure?: (reason: GrokFailure, status?: number) => void;
}

export class ReviewUnavailableError extends Error {
  constructor(readonly reason: GrokFailure | "not_configured") {
    super(`review unavailable: ${reason}`);
    this.name = "ReviewUnavailableError";
  }
}

export async function generateSessionReview(
  request: Extract<CoachRequest, { mode: "sessionReview" }>,
  deps: ReviewDeps,
): Promise<SessionReview> {
  if (request.messages.some((message) => message.role === "user" && detectCrisis(message.text))) {
    return CRISIS_REVIEW[request.locale];
  }
  if (deps.grok === null) throw new ReviewUnavailableError("not_configured");
  const result = await callGrok(deps.grok, {
    input: [
      { role: "system", content: reviewSystemPrompt(request.locale) },
      { role: "user", content: reviewUserContent(request) },
    ],
    maxOutputTokens: 700,
    fetch: deps.fetch,
    signal: deps.signal,
    timeoutMs: deps.timeoutMs,
    retryDelayMs: deps.retryDelayMs,
    sleep: deps.sleep,
  });
  if (!result.ok) {
    deps.onUpstreamFailure?.(result.reason, result.status);
    throw new ReviewUnavailableError(result.reason);
  }
  const review = parseSessionReview(result.text);
  if (review === null) {
    deps.onUpstreamFailure?.("malformed");
    throw new ReviewUnavailableError("malformed");
  }
  return review;
}
