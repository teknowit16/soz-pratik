import { z } from "zod";

import { LOCALES } from "./scenarios";
import { codePointLength } from "./text";

export const PROFILE_SITUATIONS = [
  "phone",
  "ownName",
  "introductions",
  "ordering",
  "shopping",
  "meetings",
  "presentations",
  "interviews",
  "strangers",
  "authority",
  "family",
  "friends",
  "school",
  "reading",
] as const;

export const PROFILE_GOALS = [
  "phone",
  "work",
  "social",
  "ordering",
  "presentations",
  "interviews",
  "reading",
  "confidence",
  "lessAvoidance",
  "lessTension",
] as const;

export const PROFILE_TECHNIQUES = [
  "easyOnset",
  "lightContact",
  "continuousVoicing",
  "prolongedSpeech",
  "pausing",
  "rateControl",
  "cancellation",
  "pullOut",
  "preparatorySet",
  "voluntaryStuttering",
  "desensitization",
  "selfDisclosure",
  "cognitiveRestructuring",
] as const;

export const PROFILE_FLAGS = [
  "adultOnset",
  "neurologicalEvent",
  "medicationChange",
  "clutteringSigns",
  "highDistress",
  "noCurrentSupport",
] as const;

const LEVEL = ["low", "moderate", "high"] as const;
const CONTROL = /[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/;
const UPDATED_AT = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,3})?(?:Z|[+-]\d{2}:\d{2})$/;

const summary = z
  .string()
  .refine((value) => !CONTROL.test(value), "control")
  .refine((value) => codePointLength(value) <= 600, "too long");

export const learnerProfileSchema = z.strictObject({
  version: z.literal(1),
  updatedAt: z.string().refine((value) => UPDATED_AT.test(value) && Number.isFinite(Date.parse(value)), "updatedAt"),
  locale: z.enum(LOCALES),
  severity: z.number().int().min(0).max(8).nullable(),
  situations: z.array(z.enum(PROFILE_SITUATIONS)).max(5),
  avoidance: z.enum(LEVEL).nullable(),
  anxiety: z.enum(LEVEL).nullable(),
  goals: z.array(z.enum(PROFILE_GOALS)).max(4),
  techniques: z.array(z.enum(PROFILE_TECHNIQUES)).max(4),
  flags: z.array(z.enum(PROFILE_FLAGS)).max(4),
  summary,
});

const ISO_DATE = /^\d{4}-\d{2}-\d{2}$/;

function realIsoDate(value: string): boolean {
  if (!ISO_DATE.test(value)) return false;
  const [year, month, day] = value.split("-").map(Number);
  const date = new Date(Date.UTC(year, month - 1, day));
  return date.getUTCFullYear() === year && date.getUTCMonth() === month - 1 && date.getUTCDate() === day;
}

/** What the person chose to share. The photo never leaves the device. */
export const personContextSchema = z
  .strictObject({
    name: z
      .string()
      .refine((value) => !CONTROL.test(value), "control")
      .transform((value) => value.trim())
      .refine((value) => value.length > 0 && codePointLength(value) <= 50, "name"),
    birthDate: z.string().refine(realIsoDate, "birthDate"),
    ageYears: z.number().int().min(13).max(120),
    goal: z.enum(["phone", "work", "daily"]),
  })
  .partial()
  .refine((value) => Object.keys(value).length > 0, "empty");

export type PersonContext = z.output<typeof personContextSchema>;

export const journeyContextSchema = z.strictObject({
  highestLevel: z.number().int().min(0).max(40),
  currentLevel: z.number().int().min(1).max(40).optional(),
});

export type LearnerProfile = z.output<typeof learnerProfileSchema>;
export type JourneyContext = z.output<typeof journeyContextSchema>;

/** Parses an optional JSON string from a multipart field. Absent is valid. */
export function parseOptionalJson<T>(
  raw: FormDataEntryValue | null,
  schema: z.ZodType<T>,
): { ok: true; value: T | undefined } | { ok: false } {
  if (raw == null || raw === "") return { ok: true, value: undefined };
  if (typeof raw !== "string") return { ok: false };
  try {
    const parsed = schema.safeParse(JSON.parse(raw));
    return parsed.success ? { ok: true, value: parsed.data } : { ok: false };
  } catch {
    return { ok: false };
  }
}
