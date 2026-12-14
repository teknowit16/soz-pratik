import { describe, expect, it, vi } from "vitest";

import { createSecurityBooks, mintSessionToken } from "@/lib/security";

import { handleCoachRequest } from "../http";
import { parseSessionReview } from "../review";
import { jsonResponse, noSleep, responsesBody } from "./fixtures";

const SECRET = "test-session-secret-value";
const token = mintSessionToken({ SESSION_SECRET: SECRET }).token;

function post(body: unknown) {
  return new Request("https://soz.test/api/coach", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      origin: "https://soz.test",
      "sec-fetch-site": "same-origin",
      "x-soz-session": token,
    },
    body: JSON.stringify(body),
  });
}

const transcript = {
  locale: "en",
  mode: "sessionReview",
  messages: [
    { role: "assistant", text: "What would you like?" },
    { role: "user", text: "A tea, please. I kept going." },
  ],
};

describe("parseSessionReview", () => {
  it("keeps a fenced object and drops techniques and levels outside the contract", () => {
    const review = parseSessionReview(`Sure.\n\`\`\`json\n${JSON.stringify({
      summary: "You ordered the tea you wanted.",
      strengths: ["You stayed with the word.", "You stayed with the word."],
      techniquesNoticed: ["easyOnset", "invented", "pausing"],
      nextSteps: ["Try the same line once more."],
      suggestedLevels: [0, 8, 8, 41, 12],
      extra: true,
    })}\n\`\`\``);
    expect(review).toEqual({
      summary: "You ordered the tea you wanted.",
      strengths: ["You stayed with the word."],
      techniquesNoticed: ["easyOnset", "pausing"],
      nextSteps: ["Try the same line once more."],
      suggestedLevels: [8, 12],
    });
  });

  it("rejects a review with no summary", () => {
    expect(parseSessionReview('{"summary":"  ","strengths":[]}')).toBeNull();
  });
});

describe("session review route", () => {
  it("returns the review and does not call the model for a crisis transcript", async () => {
    const fetchMock = vi.fn<typeof fetch>();
    const response = await handleCoachRequest(
      post({
        ...transcript,
        messages: [{ role: "user", text: "I want to kill myself tonight" }],
      }),
      {
        env: { SESSION_SECRET: SECRET, XAI_API_KEY: "test-key" },
        books: createSecurityBooks(),
        fetch: fetchMock,
        sleep: noSleep,
      },
    );
    expect(response.status).toBe(200);
    const body = await response.json();
    expect(body.nextSteps[0]).toContain("112");
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("answers 503 when the model does not return a review", async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => jsonResponse(responsesBody("not json")));
    const response = await handleCoachRequest(post(transcript), {
      env: { SESSION_SECRET: SECRET, XAI_API_KEY: "test-key" },
      books: createSecurityBooks(),
      fetch: fetchMock,
      sleep: noSleep,
    });
    expect(response.status).toBe(503);
    expect(await response.json()).toEqual({ error: "ai_unavailable" });
  });
});
