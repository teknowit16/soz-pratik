import { describe, expect, it } from "vitest";

import { buildSystemPrompt } from "../prompts";
import type { CoachRequest } from "../schema";

const freeChat: CoachRequest = {
  locale: "tr",
  mode: "freeChat",
  messages: [{ role: "user", text: "Merhaba" }],
};

const roleplay: CoachRequest = {
  locale: "en",
  mode: "roleplay",
  scenario: "cafe",
  messages: [{ role: "user", text: "A tea, please." }],
};

describe("buildSystemPrompt", () => {
  it("coaches stuttering instead of sending the user away", () => {
    const prompt = buildSystemPrompt(freeChat);
    expect(prompt).toContain("never answer them by only referring");
    expect(prompt).toContain("easy onset");
    expect(prompt).toContain("pull-out");
    expect(prompt).toContain("voluntary stuttering");
    expect(prompt).toContain("Never diagnose");
    expect(prompt).toContain("will be cured");
    expect(prompt).not.toContain("suggest talking to a speech and language therapist or a doctor");
    expect(prompt).not.toContain("Do not mention speaking or fluency techniques");
  });

  it("builds the practice step around the chosen technique", () => {
    const prompt = buildSystemPrompt({ ...freeChat, focus: "pausing between phrases" });
    expect(prompt).toContain("pausing between phrases");
    expect(prompt).toContain("Build the practice step around it");
  });

  it("keeps role-play in the scene until the user asks for practice", () => {
    const prompt = buildSystemPrompt(roleplay);
    expect(prompt).toContain("barista");
    expect(prompt).toContain("pause the role and coach one step");
    expect(prompt).toContain("Reply only in natural, everyday English");
    expect(prompt).toContain("[ordering]");
    expect(prompt).toContain("Relevant practice cards");
  });

  it("uses the learner profile and journey when choosing a card", () => {
    const prompt = buildSystemPrompt({
      ...freeChat,
      profile: {
        version: 1,
        updatedAt: "2026-12-14T10:00:00.000Z",
        locale: "tr",
        severity: 3,
        situations: ["phone"],
        avoidance: "moderate",
        anxiety: "high",
        goals: ["phone"],
        techniques: ["pullOut"],
        flags: ["medicationChange"],
        summary: "Telefon konuşmaları zor.",
      },
      journey: { highestLevel: 12, currentLevel: 13 },
    });
    expect(prompt).toContain("[pullOut]");
    expect(prompt).toContain("[phone]");
    expect(prompt).toContain("12 levels completed");
    expect(prompt).toContain("now on level 13");
    expect(prompt).toContain("medication change");
    expect(prompt).toContain("Telefon konuşmaları zor.");
    expect(prompt).toContain("<context>");
  });

  it("uses the person's age and goal when choosing the step", () => {
    const prompt = buildSystemPrompt({
      ...freeChat,
      person: { name: "Ada", birthDate: "1992-12-18", ageYears: 34, goal: "work" },
    });
    expect(prompt).toContain('preferred name "Ada"');
    expect(prompt).toContain("date of birth 1992-12-18");
    expect(prompt).toContain("age on their device today 34");
    expect(prompt).toContain("practice goal work");
    expect(prompt).toContain("write a treatment plan");
  });

  it("leaves picture questions as questions", () => {
    const prompt = buildSystemPrompt({
      locale: "tr",
      mode: "sceneQuestions",
      scene: { alt: "Bir park", prompts: [] },
      messages: [],
    });
    expect(prompt).toContain("exactly three");
    expect(prompt).not.toContain("Practice knowledge");
  });
});
