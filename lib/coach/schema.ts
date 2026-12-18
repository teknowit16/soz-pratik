import { z } from "zod";

import { journeyContextSchema, learnerProfileSchema, personContextSchema } from "./profile";
import { LOCALES, SCENARIOS } from "./scenarios";
import { codePointLength } from "./text";

export const LIMITS = {
  /** Request bodies are rejected before parsing above this size. */
  maxBodyBytes: 32 * 1024,
  maxMessages: 24,
  maxMessageChars: 800,
  /** Sum over all messages; keeps the upstream prompt small. */
  maxConversationChars: 9_600,
  maxContextChars: 200,
  maxSceneAltChars: 600,
  maxScenePrompts: 8,
  maxScenePromptChars: 240,
} as const;

// Tab, line feed and carriage return are the only control characters allowed.
const CONTROL_CHARACTERS = /[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/;

function text(maxChars: number) {
  return z
    .string()
    .refine((value) => !CONTROL_CHARACTERS.test(value), "control characters")
    .transform((value) => value.trim())
    .refine((value) => value.length > 0, "empty")
    .refine((value) => codePointLength(value) <= maxChars, "too long");
}

const locale = z.enum(LOCALES);
const scenario = z.enum(SCENARIOS);

const message = z.strictObject({
  role: z.enum(["user", "assistant"]),
  text: text(LIMITS.maxMessageChars),
});

const messages = z
  .array(message)
  .max(LIMITS.maxMessages)
  .refine(
    (list) =>
      list.reduce((total, item) => total + codePointLength(item.text), 0) <=
      LIMITS.maxConversationChars,
    "conversation too long",
  );

/** A chat turn must end with the user's message for the partner to answer. */
const chatMessages = messages.refine(
  (list) => list.length > 0 && list[list.length - 1].role === "user",
  "last message must come from the user",
);

const learner = {
  profile: learnerProfileSchema.optional(),
  journey: journeyContextSchema.optional(),
  person: personContextSchema.optional(),
};

const roleplay = z.strictObject({
  locale,
  mode: z.literal("roleplay"),
  scenario,
  goal: text(LIMITS.maxContextChars).optional(),
  focus: text(LIMITS.maxContextChars).optional(),
  messages: chatMessages,
  ...learner,
});

const freeChat = z.strictObject({
  locale,
  mode: z.literal("freeChat"),
  focus: text(LIMITS.maxContextChars).optional(),
  messages: chatMessages,
  ...learner,
});

const sessionReview = z.strictObject({
  locale,
  mode: z.literal("sessionReview"),
  messages: messages.refine((list) => list.some((item) => item.role === "user"), "needs a user turn"),
  ...learner,
});

const sceneQuestions = z.strictObject({
  locale,
  mode: z.literal("sceneQuestions"),
  scene: z.strictObject({
    alt: text(LIMITS.maxSceneAltChars),
    prompts: z.array(text(LIMITS.maxScenePromptChars)).max(LIMITS.maxScenePrompts),
  }),
  messages: messages.default([]),
  ...learner,
});

export const coachRequestSchema = z.discriminatedUnion("mode", [
  roleplay,
  freeChat,
  sceneQuestions,
  sessionReview,
]);

export type CoachRequest = z.output<typeof coachRequestSchema>;
export type RoleplayRequest = Extract<CoachRequest, { mode: "roleplay" }>;
export type SceneQuestionsRequest = Extract<
  CoachRequest,
  { mode: "sceneQuestions" }
>;
export type CoachMessage = z.output<typeof message>;

/** `safety` marks the fixed crisis and off-topic replies that never reach the model. */
export type CoachSource = "grok" | "safety";
export type CoachSafety = "crisis" | "offTopic";

export interface CoachResponse {
  reply: string;
  source: CoachSource;
  safety?: CoachSafety;
  questions?: string[];
}

export type CoachErrorCode =
  | "forbidden"
  | "unsupported_media_type"
  | "payload_too_large"
  | "invalid_json"
  | "invalid_request"
  | "rate_limited"
  | "ai_unavailable"
  | "no_speech"
  | "internal";
