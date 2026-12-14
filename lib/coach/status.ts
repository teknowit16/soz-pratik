import { DEFAULT_XAI_MODEL, grokConfigFromEnv } from "./grok";

export interface CoachStatus {
  ok: boolean;
  configured: boolean;
  model: string;
  message: string;
}

/** Whether a coach reply can be attempted. Never includes the key. */
export function coachStatus(env: Record<string, string | undefined>): CoachStatus {
  const config = grokConfigFromEnv(env);
  const configured = config !== null;
  return {
    ok: configured,
    configured,
    model: config?.model ?? DEFAULT_XAI_MODEL,
    message: configured
      ? "Koç hazır. The coach is ready."
      : "Koç anahtarı tanımlı değil. The coach key is not set.",
  };
}
