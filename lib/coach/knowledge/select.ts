import type { Scenario } from "../scenarios";
import { KNOWLEDGE_CARDS, KNOWLEDGE_IDS, type KnowledgeCard, type KnowledgeId } from "./cards";

/** How many cards may enter one prompt. */
export const MAX_KNOWLEDGE_CARDS = 3;

/** Character budget for the rendered card block, header included. */
export const KNOWLEDGE_CHAR_BUDGET = 1600;

const RED_FLAGS = new Set(["adultOnset", "neurologicalEvent", "medicationChange"]);

const SCENARIO_CARD: Partial<Record<Scenario, KnowledgeId>> = {
  cafe: "ordering",
  shopping: "ordering",
  complaint: "ordering",
  phone: "phone",
  interview: "interview",
  presentation: "presentation",
  introduction: "selfDisclosure",
  doctor: "selfDisclosure",
};

const SITUATION_CARD: Record<string, KnowledgeId> = {
  phone: "phone",
  ordering: "ordering",
  shopping: "ordering",
  interviews: "interview",
  presentations: "presentation",
  meetings: "presentation",
  reading: "pausing",
  introductions: "selfDisclosure",
  ownName: "preparatorySet",
  strangers: "desensitization",
  authority: "selfDisclosure",
  school: "presentation",
  family: "avoidanceReduction",
  friends: "avoidanceReduction",
};

const FOCUS_ALIASES: readonly (readonly [string, KnowledgeId])[] = [
  ["easy onset", "easyOnset"],
  ["yumuşak başlangıç", "easyOnset"],
  ["light contact", "lightContact"],
  ["hafif dokunuş", "lightContact"],
  ["continuous voicing", "continuousVoicing"],
  ["sürekli ses", "continuousVoicing"],
  ["prolonged speech", "prolongedSpeech"],
  ["uzatılmış konuşma", "prolongedSpeech"],
  ["rate control", "rateControl"],
  ["konuşma hızı", "rateControl"],
  ["pausing", "pausing"],
  ["duraklama", "pausing"],
  ["cancellation", "cancellation"],
  ["iptal", "cancellation"],
  ["pull-out", "pullOut"],
  ["pull out", "pullOut"],
  ["sıyrıl", "pullOut"],
  ["preparatory", "preparatorySet"],
  ["hazırlık", "preparatorySet"],
  ["voluntary stutter", "voluntaryStuttering"],
  ["gönüllü kekeleme", "voluntaryStuttering"],
  ["desensit", "desensitization"],
  ["duyarsız", "desensitization"],
  ["self-disclosure", "selfDisclosure"],
  ["self disclosure", "selfDisclosure"],
  ["kendini aç", "selfDisclosure"],
  ["cognitive", "cognitiveRestructuring"],
  ["düşünce", "cognitiveRestructuring"],
  ["avoidance", "avoidanceReduction"],
  ["kaçınma", "avoidanceReduction"],
  ["eye contact", "eyeContact"],
  ["göz teması", "eyeContact"],
  ["phone", "phone"],
  ["telefon", "phone"],
  ["ordering", "ordering"],
  ["sipariş", "ordering"],
  ["interview", "interview"],
  ["mülakat", "interview"],
  ["presentation", "presentation"],
  ["sunum", "presentation"],
];

const TEXT_HINTS: readonly (readonly [string, KnowledgeId])[] = [
  ["telefon", "phone"],
  ["phone", "phone"],
  ["mülakat", "interview"],
  ["interview", "interview"],
  ["sunum", "presentation"],
  ["presentation", "presentation"],
  ["sipariş", "ordering"],
  ["order a", "ordering"],
  ["kaçın", "avoidanceReduction"],
  ["avoid", "avoidanceReduction"],
  ["göz teması", "eyeContact"],
  ["eye contact", "eyeContact"],
  ["gönüllü", "voluntaryStuttering"],
  ["voluntary", "voluntaryStuttering"],
];

export interface KnowledgeQuery {
  scenario?: Scenario;
  focus?: string;
  /** Latest user message. Used only as a keyword hint. */
  text?: string;
  techniques?: readonly string[];
  situations?: readonly string[];
  /** Completed journey level, 0–40. */
  highestLevel?: number;
  limit?: number;
}

const IDS = new Set<string>(KNOWLEDGE_IDS);

function fold(value: string): string {
  return value.toLocaleLowerCase("tr").replaceAll("ı", "i").replaceAll("i̇", "i");
}

function asId(value: string | undefined): KnowledgeId | undefined {
  if (!value || !IDS.has(value)) return undefined;
  return value as KnowledgeId;
}

function matchPhrase(value: string | undefined, pairs: readonly (readonly [string, KnowledgeId])[]): KnowledgeId | undefined {
  if (!value) return undefined;
  const folded = fold(value);
  if (IDS.has(value)) return value as KnowledgeId;
  const compact = folded.replaceAll(/[\s_-]+/g, "");
  for (const id of KNOWLEDGE_IDS) {
    if (compact === id.toLowerCase()) return id;
  }
  for (const [phrase, id] of pairs) {
    if (folded.includes(fold(phrase))) return id;
  }
  return undefined;
}

function levelCard(level: number): KnowledgeId {
  if (level <= 7) return "easyOnset";
  if (level <= 8) return "lightContact";
  if (level <= 10) return "continuousVoicing";
  if (level <= 12) return "prolongedSpeech";
  if (level <= 14) return "rateControl";
  if (level <= 16) return "pausing";
  if (level <= 17) return "voluntaryStuttering";
  if (level <= 18) return "cancellation";
  if (level <= 19) return "pullOut";
  if (level <= 20) return "preparatorySet";
  if (level <= 22) return "cognitiveRestructuring";
  if (level <= 23) return "selfDisclosure";
  if (level <= 24) return "eyeContact";
  if (level <= 26) return "avoidanceReduction";
  if (level <= 27) return "phone";
  if (level <= 28) return "interview";
  return "presentation";
}

/** Picks up to three cards. Focus wins, then known techniques, the scene, situations, the message, then the journey level. */
export function selectKnowledge(query: KnowledgeQuery): KnowledgeCard[] {
  const limit = Math.min(query.limit ?? MAX_KNOWLEDGE_CARDS, MAX_KNOWLEDGE_CARDS);
  const chosen: KnowledgeId[] = [];
  const add = (id: KnowledgeId | undefined) => {
    if (!id || chosen.includes(id) || chosen.length >= limit) return;
    chosen.push(id);
  };

  add(matchPhrase(query.focus, FOCUS_ALIASES));
  for (const technique of query.techniques ?? []) add(asId(technique));
  add(query.scenario ? SCENARIO_CARD[query.scenario] : undefined);
  for (const situation of query.situations ?? []) add(SITUATION_CARD[situation]);
  add(matchPhrase(query.text, TEXT_HINTS));
  if (typeof query.highestLevel === "number" && query.highestLevel > 0) {
    add(levelCard(query.highestLevel));
  }
  return chosen.map((id) => KNOWLEDGE_CARDS[id]);
}

function renderCard(card: KnowledgeCard): string {
  return [
    `[${card.id}] ${card.summary} Sources: ${card.sources.join(", ")}.`,
    `Steps: ${card.steps.join(" ")}`,
    `Cues: ${card.cues.join(" ")} Avoid: ${card.mistakes.join(" ")}`,
    `When: ${card.when}`,
  ].join(" ");
}

/**
 * Renders [cards] inside [budget] characters. A card that would not fit is
 * left out, so the prompt never grows by a partial card.
 */
export function renderKnowledge(
  cards: readonly KnowledgeCard[],
  budget = KNOWLEDGE_CHAR_BUDGET,
): string {
  if (cards.length === 0) return "";
  const header = "Relevant practice cards. Teach at most one, with its cue, then ask them to try it.";
  const lines = [header];
  let used = header.length;
  for (const card of cards) {
    const block = renderCard(card);
    if (used + 1 + block.length > budget) break;
    lines.push(block);
    used += 1 + block.length;
  }
  return lines.length === 1 ? "" : lines.join("\n");
}

/** One line for medical red flags. Empty when the profile has none. */
export function redFlagNote(flags: readonly string[] | undefined): string {
  if (!flags?.some((flag) => RED_FLAGS.has(flag))) return "";
  return "Learner flag: sudden adult onset, a neurological event, or a medication change can need a doctor or a speech-language therapist. Ordinary stuttering does not. Do not diagnose, and do not send them away instead of the practice step.";
}
