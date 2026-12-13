import { z } from "zod";

import { codePointLength } from "@/lib/coach/text";

export const INTAKE_LIMITS = {
  /** Scores, a short note and up to three follow-up answers. */
  maxBodyBytes: 16 * 1024,
  maxNoteChars: 600,
  maxFollowups: 3,
  maxQuestionChars: 240,
  maxAnswerChars: 600,
  maxListItemChars: 40,
} as const;

const SITUATIONS = [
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

const GOALS = [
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

const TECHNIQUES = [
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

const FLAGS = [
  "adultOnset",
  "neurologicalEvent",
  "medicationChange",
  "clutteringSigns",
  "highDistress",
  "noCurrentSupport",
] as const;

const PRIORITIES = [
  "referral",
  "rate",
  "restructuring",
  "avoidance",
  "feelings",
  "support",
  "foundations",
] as const;

const WEEKLY_TARGETS = [30, 50, 70, 90, 105] as const;

const CONTROL_CHARACTERS = /[\u0000-\u001F\u007F]/;

function boundedText(maxChars: number, allowEmpty: boolean) {
  return z
    .string()
    .max(maxChars * 4)
    .refine((value) => !CONTROL_CHARACTERS.test(value), "control characters")
    .refine((value) => allowEmpty || value.trim().length > 0, "empty")
    .refine((value) => codePointLength(value) <= maxChars, "too long");
}

const names = (values: readonly string[], max: number) =>
  z.array(z.enum(values as [string, ...string[]])).max(max);

const optionalInt = (max: number) => z.number().int().min(0).max(max).nullable();

const optionalUnit = z.number().finite().min(0).max(1_000).nullable();

export const intakeScoresSchema = z.strictObject({
  severity: optionalInt(8),
  severityBest: optionalInt(8),
  severityWorst: optionalInt(8),
  variability: optionalInt(8),
  speechPercent: optionalInt(100),
  clutteringPercent: optionalInt(100),
  avoidance: z.enum(["low", "moderate", "high"]).nullable(),
  avoidanceMean: z.number().finite().min(0).max(3).nullable(),
  anxiety: z.enum(["low", "moderate", "high"]).nullable(),
  anxietyIndex: z.number().finite().min(0).max(1).nullable(),
  phq2: optionalInt(6),
  gad2: optionalInt(6),
  impactPercent: optionalInt(100),
  situations: names(SITUATIONS, 5),
  goals: names(GOALS, 4),
  techniques: names(TECHNIQUES, 4),
  flags: names(FLAGS, 4),
  weeklyTarget: z.union([
    z.literal(30),
    z.literal(50),
    z.literal(70),
    z.literal(90),
    z.literal(105),
  ]),
  startLevel: z.number().int().min(1).max(40),
  priorities: names(PRIORITIES, 4),
  needsReferral: z.boolean(),
  highDistress: z.boolean(),
  sampleRating: optionalInt(8),
  readingRate: optionalUnit,
  spontaneousRate: optionalUnit,
});

const followup = z.strictObject({
  question: boundedText(INTAKE_LIMITS.maxQuestionChars, false),
  answer: boundedText(INTAKE_LIMITS.maxAnswerChars, true),
});

/** What the model may see. Recordings and full transcripts are not accepted. */
export const intakeRequestSchema = z.strictObject({
  locale: z.enum(["tr", "en"]),
  scores: intakeScoresSchema,
  note: boundedText(INTAKE_LIMITS.maxNoteChars, true),
  followups: z.array(followup).max(INTAKE_LIMITS.maxFollowups),
});

export type IntakeRequest = z.output<typeof intakeRequestSchema>;

export const intakeSituations = SITUATIONS;
export const intakeGoals = GOALS;
export const intakeTechniques = TECHNIQUES;
export const intakeFlags = FLAGS;
export const intakeWeeklyTargets = WEEKLY_TARGETS;
