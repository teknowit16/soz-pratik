import { describe, expect, it } from "vitest";

import { coachStatus } from "../status";

describe("coachStatus", () => {
  it("says the coach is ready without echoing the key", () => {
    const status = coachStatus({ XAI_API_KEY: "secret-value", XAI_MODEL: "grok-4.3" });
    expect(status).toEqual({
      ok: true,
      configured: true,
      model: "grok-4.3",
      message: "Koç hazır. The coach is ready.",
    });
    expect(JSON.stringify(status)).not.toContain("secret-value");
  });

  it("says the key is missing", () => {
    expect(coachStatus({}).configured).toBe(false);
    expect(coachStatus({}).ok).toBe(false);
  });
});
