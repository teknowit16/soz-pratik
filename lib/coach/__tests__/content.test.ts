import { readdirSync, readFileSync } from "node:fs";
import path from "node:path";
import { describe, expect, it } from "vitest";

import { coachRequestSchema } from "../schema";

interface Localized {
  tr: string;
  en: string;
}
interface Exercise {
  id: string;
  kind: string;
  params: Record<string, unknown>;
}

const JOURNEY_DIR = path.resolve(process.cwd(), "mobile/assets/journey");

function exercises(): Exercise[] {
  return readdirSync(JOURNEY_DIR)
    .filter((name) => /^galaxy_\d+\.json$/.test(name))
    .flatMap((name) => {
      const galaxy = JSON.parse(
        readFileSync(path.join(JOURNEY_DIR, name), "utf8"),
      ) as { levels: { exercises: Exercise[] }[] };
      return galaxy.levels.flatMap((level) => level.exercises);
    });
}

const roleplays = exercises().filter((e) => e.kind === "roleplay");
const pictures = exercises().filter((e) => e.kind === "picture");

describe("journey content is accepted by the coach API", () => {
  it("contains roleplay and picture exercises", () => {
    expect(roleplays.length).toBeGreaterThan(0);
    expect(pictures.length).toBeGreaterThan(0);
  });

  it.each(roleplays.map((e) => [e.id, e] as const))(
    "roleplay %s maps to a valid request in both locales",
    (_id, exercise) => {
      const params = exercise.params as {
        scenario: string;
        goal: Localized;
        opening: Localized;
        focus: Localized;
      };
      for (const locale of ["tr", "en"] as const) {
        const result = coachRequestSchema.safeParse({
          locale,
          mode: "roleplay",
          scenario: params.scenario,
          goal: params.goal[locale],
          focus: params.focus[locale],
          messages: [
            { role: "assistant", text: params.opening[locale] },
            { role: "user", text: "Hello" },
          ],
        });
        expect(result.success, JSON.stringify(result.error?.issues)).toBe(true);
      }
    },
  );

  it.each(pictures.map((e) => [e.id, e] as const))(
    "picture %s maps to a valid sceneQuestions request in both locales",
    (_id, exercise) => {
      const params = exercise.params as {
        alt: Localized;
        prompts: Localized[];
      };
      for (const locale of ["tr", "en"] as const) {
        const result = coachRequestSchema.safeParse({
          locale,
          mode: "sceneQuestions",
          scene: {
            alt: params.alt[locale],
            prompts: params.prompts.map((p) => p[locale]),
          },
          messages: [],
        });
        expect(result.success, JSON.stringify(result.error?.issues)).toBe(true);
      }
    },
  );
});
