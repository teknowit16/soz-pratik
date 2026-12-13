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
