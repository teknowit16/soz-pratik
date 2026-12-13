import { callGrok, type GrokConfig, type GrokFailure } from "./grok";
import { crisisReply, detectCrisis, detectOffTopic, sanitizeLines, sanitizeReply } from "./guardrails";
import { mockReply, offTopicReply, sceneLead } from "./mock";
import { buildModelInput } from "./prompts";
import type { CoachRequest, CoachResponse } from "./schema";

export interface CoachServiceDeps {
  grok: GrokConfig | null;
  fetch?: typeof fetch;
  signal?: AbortSignal;
  timeoutMs?: number;
  retryDelayMs?: number;
  sleep?: (ms: number) => Promise<void>;
  /** Receives failure reasons only, never message contents. */
  onUpstreamFailure?: (reason: GrokFailure, status?: number) => void;
}

const MAX_OUTPUT_TOKENS = 1_024;
const MAX_QUESTION_CHARS = 240;

function latestUserText(request: CoachRequest): string | null {
  for (let i = request.messages.length - 1; i >= 0; i--) {
    if (request.messages[i].role === "user") return request.messages[i].text;
  }
  return null;
}

/** Keeps up to three distinct questions from a model's line-per-question output. */
export function parseQuestions(raw: string, existing: readonly string[]): string[] | null {
  const seen = new Set(existing.map((prompt) => prompt.toLocaleLowerCase()));
  const questions: string[] = [];
  for (const line of sanitizeLines(raw)) {
    const question = line.replace(/^["“'”]+|["“'”]+$/g, "").trim();
    const key = question.toLocaleLowerCase();
    if (
      !question.includes("?") ||
      question.length < 12 ||
      Array.from(question).length > MAX_QUESTION_CHARS ||
      seen.has(key)
    ) {
      continue;
    }
    seen.add(key);
    questions.push(question);
    if (questions.length === 3) return questions;
  }
  return null;
}

/**
 * Produces the partner's reply. Safety checks run first and never reach the
 * model; without a Grok configuration, or when Grok fails, a deterministic
 * scripted reply is returned and labelled `source: "mock"`.
 */
export async function generateCoachReply(
  request: CoachRequest,
  deps: CoachServiceDeps,
): Promise<CoachResponse> {
  const latest = latestUserText(request);
  if (latest !== null && detectCrisis(latest)) {
    return { reply: crisisReply(request.locale), source: "mock", safety: "crisis" };
  }
  if (latest !== null && detectOffTopic(latest)) {
    return { reply: offTopicReply(request), source: "mock", safety: "offTopic" };
  }
  if (deps.grok === null) return mockReply(request);

  const result = await callGrok(deps.grok, {
    input: buildModelInput(request),
    maxOutputTokens: MAX_OUTPUT_TOKENS,
    fetch: deps.fetch,
    signal: deps.signal,
    timeoutMs: deps.timeoutMs,
    retryDelayMs: deps.retryDelayMs,
    sleep: deps.sleep,
  });
  if (!result.ok) {
    deps.onUpstreamFailure?.(result.reason, result.status);
    return mockReply(request);
  }

  if (request.mode === "sceneQuestions") {
    const questions = parseQuestions(result.text, request.scene.prompts);
    if (questions === null) {
      deps.onUpstreamFailure?.("malformed");
      return mockReply(request);
    }
    return { reply: sceneLead(request.locale), source: "grok", questions };
  }

  const reply = sanitizeReply(result.text);
  if (reply === null) {
    deps.onUpstreamFailure?.("empty");
    return mockReply(request);
  }
  return { reply, source: "grok" };
}
