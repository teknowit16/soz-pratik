import { describe, expect, it } from "vitest";

import { MOCK_SCRIPTS, mockReply, offTopicReply } from "../mock";
import type { CoachRequest } from "../schema";
import { LOCALES, SCENARIOS } from "../scenarios";

function words(text: string): number {
  return text.split(/\s+/).filter(Boolean).length;
}

function roleplay(scenario: (typeof SCENARIOS)[number], locale: "tr" | "en", turns: number): CoachRequest {
  const messages: CoachRequest["messages"] = [];
  for (let i = 0; i < turns; i++) {
    messages.push({ role: "assistant", text: "Partner line" });
    messages.push({ role: "user", text: "User line" });
  }
  return { locale, mode: "roleplay", scenario, messages };
}

describe("mock replies", () => {
  it("cover every scenario in both locales with short, question-ending lines", () => {
    for (const scenario of SCENARIOS) {
      for (const locale of LOCALES) {
        const lines = MOCK_SCRIPTS.roleplay[scenario][locale];
        expect(lines.length).toBeGreaterThanOrEqual(4);
        expect(lines.length).toBe(MOCK_SCRIPTS.roleplay[scenario][locale === "tr" ? "en" : "tr"].length);
        for (const line of lines) {
          expect(line.trim().endsWith("?")).toBe(true);
          expect(words(line)).toBeLessThanOrEqual(60);
        }
      }
    }
    for (const locale of LOCALES) {
      for (const line of MOCK_SCRIPTS.freeChat[locale]) expect(line.endsWith("?")).toBe(true);
    }
  });

  it("are deterministic and follow the conversation turn", () => {
    const first = mockReply(roleplay("cafe", "tr", 1));
    expect(first).toEqual(mockReply(roleplay("cafe", "tr", 1)));
    expect(first.source).toBe("mock");
    expect(first.reply).toBe(MOCK_SCRIPTS.roleplay.cafe.tr[0]);
    expect(mockReply(roleplay("cafe", "tr", 2)).reply).toBe(MOCK_SCRIPTS.roleplay.cafe.tr[1]);
    expect(mockReply(roleplay("cafe", "en", 1)).reply).toBe(MOCK_SCRIPTS.roleplay.cafe.en[0]);
    const lines = MOCK_SCRIPTS.roleplay.phone.en;
    expect(mockReply(roleplay("phone", "en", lines.length + 1)).reply).toBe(lines[0]);
  });

  it("use Turkish characters in Turkish and none in English", () => {
    expect(mockReply(roleplay("doctor", "tr", 1)).reply).toMatch(/[çğıöşüÇĞİÖŞÜ]/);
    for (const scenario of SCENARIOS) {
      for (const line of MOCK_SCRIPTS.roleplay[scenario].en) {
        expect(line).not.toMatch(/[çğıöşüÇĞİÖŞÜ]/);
      }
    }
  });

  it("answer free chat", () => {
    const reply = mockReply({
      locale: "en",
      mode: "freeChat",
      messages: [{ role: "user", text: "I went hiking" }],
    });
    expect(reply.reply).toBe(MOCK_SCRIPTS.freeChat.en[0]);
  });

  it("produce three fresh scene questions that avoid the existing prompts", () => {
    const existing = MOCK_SCRIPTS.sceneQuestions.en[0];
    const request: CoachRequest = {
      locale: "en",
      mode: "sceneQuestions",
      scene: { alt: "A family cooking in a kitchen", prompts: [existing] },
      messages: [],
    };
    const reply = mockReply(request);
    expect(reply.questions).toHaveLength(3);
    expect(new Set(reply.questions).size).toBe(3);
    expect(reply.questions).not.toContain(existing);
    expect(mockReply(request)).toEqual(reply);
    const turkish = mockReply({ ...request, locale: "tr", scene: { alt: "Mutfak", prompts: [] } });
    expect(turkish.questions?.every((q) => MOCK_SCRIPTS.sceneQuestions.tr.includes(q))).toBe(true);
  });

  it("steer off-topic requests back to the scenario", () => {
    const reply = offTopicReply(roleplay("shopping", "tr", 1));
    expect(reply).toContain("yardımcı olamam");
    expect(reply).toContain(MOCK_SCRIPTS.roleplay.shopping.tr[0]);
  });
});
