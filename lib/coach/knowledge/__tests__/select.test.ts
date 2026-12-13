import { describe, expect, it } from "vitest";

import { KNOWLEDGE_CARDS, KNOWLEDGE_IDS } from "../cards";
import { renderKnowledge, selectKnowledge } from "../select";

describe("knowledge cards", () => {
  it("has a usable card for every technique and situation", () => {
    for (const id of KNOWLEDGE_IDS) {
      const card = KNOWLEDGE_CARDS[id];
      expect(card.id).toBe(id);
      expect(card.summary.length).toBeGreaterThan(20);
      expect(card.steps.length).toBeGreaterThanOrEqual(3);
      expect(card.cues.length).toBeGreaterThan(0);
      expect(card.mistakes.length).toBeGreaterThan(0);
      expect(card.when.length).toBeGreaterThan(10);
      expect(card.sources.length).toBeGreaterThan(0);
    }
  });

  it("puts the chosen technique ahead of the scene", () => {
    const cards = selectKnowledge({ scenario: "cafe", focus: "easy onset" });
    expect(cards.map((card) => card.id)).toEqual(["easyOnset", "ordering"]);
  });

  it("uses the scene, then the journey level, and ignores unknown techniques", () => {
    const cards = selectKnowledge({
      scenario: "phone",
      techniques: ["not-a-technique", "pausing"],
      highestLevel: 19,
    });
    expect(cards.map((card) => card.id)).toEqual(["pausing", "phone", "pullOut"]);
  });

  it("reads a Turkish hint in the latest message", () => {
    const cards = selectKnowledge({ text: "Yarın bir mülakatım var" });
    expect(cards.map((card) => card.id)).toEqual(["interview"]);
  });

  it("stops at three cards", () => {
    const cards = selectKnowledge({
      focus: "eye contact",
      techniques: ["cancellation", "pullOut", "preparatorySet"],
      situations: ["phone", "ordering"],
      highestLevel: 30,
    });
    expect(cards).toHaveLength(3);
    expect(cards[0]?.id).toBe("eyeContact");
  });

  it("drops a card that would exceed the character budget", () => {
    const cards = selectKnowledge({
      techniques: ["easyOnset", "lightContact", "pausing"],
    });
    const full = renderKnowledge(cards);
    const tight = renderKnowledge(cards, 700);
    expect(full).toContain("[easyOnset]");
    expect(full).toContain("[pausing]");
    expect(tight).toContain("[easyOnset]");
    expect(tight).not.toContain("[pausing]");
    expect(tight.length).toBeLessThanOrEqual(700);
  });
});
