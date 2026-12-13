import type { CoachRequest } from "./schema";
import type { Locale } from "./scenarios";

const OFF_TOPIC: Record<Locale, { chat: string; scene: string }> = {
  tr: {
    chat: "Bu konuda yardımcı olamam ama pratiğimize kaldığımız yerden devam edebiliriz. Sen nasıl devam etmek istersin?",
    scene: "Bu konuda yardımcı olamam ama pratiğimize devam edebiliriz.",
  },
  en: {
    chat: "I can't help with that, but we can pick the practice back up where we left off. How would you like to continue?",
    scene: "I can't help with that, but we can keep practising.",
  },
};

const SCENE_LEAD: Record<Locale, string> = {
  tr: "Resim için üç yeni soru hazırladım. Birini seç ve yanıtını sesli anlat.",
  en: "Here are three new questions about the picture. Pick one and answer it out loud.",
};

/** Fixed, friendly refusal for requests the model must never see. */
export function offTopicReply(request: CoachRequest): string {
  const lines = OFF_TOPIC[request.locale];
  return request.mode === "sceneQuestions" ? lines.scene : lines.chat;
}

export function sceneLead(locale: Locale): string {
  return SCENE_LEAD[locale];
}
