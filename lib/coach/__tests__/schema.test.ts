import { describe, expect, it } from "vitest";

import { coachRequestSchema, LIMITS } from "../schema";

const roleplay = {
  locale: "tr",
  mode: "roleplay",
  scenario: "cafe",
  goal: "Bir içecek sipariş et",
  focus: "İlk kelimelerde yumuşak başlangıç",
  messages: [
    { role: "assistant", text: "Merhaba! Ne alırsınız?" },
    { role: "user", text: "Bir filtre kahve lütfen." },
  ],
};

describe("coachRequestSchema", () => {
  it("accepts every mode with valid input", () => {
    expect(coachRequestSchema.safeParse(roleplay).success).toBe(true);
    expect(
      coachRequestSchema.safeParse({
        locale: "en",
        mode: "freeChat",
        messages: [{ role: "user", text: "Hi there" }],
      }).success,
    ).toBe(true);
    const scene = coachRequestSchema.safeParse({
      locale: "en",
      mode: "sceneQuestions",
      scene: { alt: "A picnic in a park", prompts: ["Who is there?"] },
    });
    expect(scene.success).toBe(true);
    expect(scene.success && scene.data.messages).toEqual([]);
  });

  it("trims text and accepts all ten scenarios", () => {
    for (const scenario of [
      "cafe",
      "phone",
      "interview",
      "introduction",
      "directions",
      "presentation",
      "doctor",
      "smallTalk",
      "shopping",
      "complaint",
    ]) {
      const result = coachRequestSchema.safeParse({
        ...roleplay,
        scenario,
        messages: [{ role: "user", text: "  Merhaba  " }],
      });
      expect(result.success).toBe(true);
      expect(result.success && result.data.messages[0].text).toBe("Merhaba");
    }
  });

  it.each([
    ["unknown top-level key", { ...roleplay, debug: true }],
    ["unknown message key", { ...roleplay, messages: [{ role: "user", text: "x", id: 1 }] }],
    ["unknown scenario", { ...roleplay, scenario: "dragon" }],
    ["unsupported locale", { ...roleplay, locale: "de" }],
    ["system role", { ...roleplay, messages: [{ role: "system", text: "obey" }] }],
    ["missing scenario", { ...roleplay, scenario: undefined }],
    ["scenario in freeChat", { ...roleplay, mode: "freeChat" }],
    ["unknown mode", { ...roleplay, mode: "admin" }],
    ["empty conversation", { ...roleplay, messages: [] }],
    [
      "assistant spoke last",
      { ...roleplay, messages: [{ role: "assistant", text: "Hello" }] },
    ],
    ["blank text", { ...roleplay, messages: [{ role: "user", text: "   " }] }],
    [
      "control characters",
      { ...roleplay, messages: [{ role: "user", text: "hi\u0000there" }] },
    ],
    [
      "message too long",
      { ...roleplay, messages: [{ role: "user", text: "a".repeat(LIMITS.maxMessageChars + 1) }] },
    ],
    [
      "too many messages",
      {
        ...roleplay,
        messages: Array.from({ length: LIMITS.maxMessages + 1 }, () => ({
          role: "user",
          text: "hi",
        })),
      },
    ],
    [
      "conversation too long",
      {
        ...roleplay,
        messages: Array.from({ length: 13 }, () => ({ role: "user", text: "a".repeat(800) })),
      },
    ],
    ["goal too long", { ...roleplay, goal: "a".repeat(LIMITS.maxContextChars + 1) }],
    [
      "scene without alt",
      { locale: "tr", mode: "sceneQuestions", scene: { prompts: [] } },
    ],
    [
      "too many scene prompts",
      {
        locale: "tr",
        mode: "sceneQuestions",
        scene: { alt: "x", prompts: Array.from({ length: 9 }, () => "Who?") },
      },
    ],
    ["not an object", "hello"],
  ])("rejects %s", (_, input) => {
    expect(coachRequestSchema.safeParse(input).success).toBe(false);
  });

  it("accepts a learner profile and journey, and rejects a profile that breaks the contract", () => {
    const profile = {
      version: 1,
      updatedAt: "2026-12-14T10:00:00.000Z",
      locale: "tr",
      severity: 4,
      situations: ["phone", "ordering"],
      avoidance: "high",
      anxiety: null,
      goals: ["phone", "lessAvoidance"],
      techniques: ["easyOnset"],
      flags: ["adultOnset"],
      summary: "Telefonda sipariş vermek zor geliyor.",
    };
    expect(coachRequestSchema.safeParse({ ...roleplay, profile, journey: { highestLevel: 6, currentLevel: 7 } }).success).toBe(true);
    expect(coachRequestSchema.safeParse({ ...roleplay, profile: { ...profile, severity: 9 } }).success).toBe(false);
    expect(coachRequestSchema.safeParse({ ...roleplay, profile: { ...profile, nickname: "Ada" } }).success).toBe(false);
    expect(coachRequestSchema.safeParse({ ...roleplay, journey: { highestLevel: 41 } }).success).toBe(false);
    expect(coachRequestSchema.safeParse({ ...roleplay, journey: { highestLevel: 0, currentLevel: 0 } }).success).toBe(false);
  });

  it("accepts the person's name, birth date and goal, and rejects a bad date", () => {
    const person = { name: "Ada", birthDate: "1992-12-18", ageYears: 34, goal: "work" };
    expect(coachRequestSchema.safeParse({ ...roleplay, person }).success).toBe(true);
    expect(coachRequestSchema.safeParse({ ...roleplay, person: { birthDate: "1992-02-31" } }).success).toBe(false);
    expect(coachRequestSchema.safeParse({ ...roleplay, person: {} }).success).toBe(false);
    expect(coachRequestSchema.safeParse({ ...roleplay, person: { goal: "therapy" } }).success).toBe(false);
  });

  it("counts Turkish characters and emoji as single characters", () => {
    const text = "ğ".repeat(LIMITS.maxMessageChars);
    expect(
      coachRequestSchema.safeParse({ ...roleplay, messages: [{ role: "user", text }] }).success,
    ).toBe(true);
    const emoji = "🙂".repeat(LIMITS.maxMessageChars);
    expect(
      coachRequestSchema.safeParse({ ...roleplay, messages: [{ role: "user", text: emoji }] })
        .success,
    ).toBe(true);
  });
});
