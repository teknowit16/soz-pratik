import type { Locale } from "./scenarios";
import { foldText } from "./text";

/*
 * Patterns run on foldText() output: lowercase ASCII words separated by single
 * spaces, so "Kendimi öldüreceğim" arrives as "kendimi oldurecegim" and
 * "don't" as "don t". Keep them specific: idioms such as "öldürücü bir sunum"
 * or "this deadline is killing me" must not match.
 */
const CRISIS_PATTERNS: readonly RegExp[] = [
  // Turkish
  /\bintihar\w*/,
  /\bozkiyim\w*/,
  /\bkendimi (?:oldur|oldurm|oldurec|oldurur)\w*/,
  /\bkendimi (?:as(?:acagim|arim|mak|mayi|tim)|kes(?:ecegim|erim|mek|meyi|tim|iyorum))\b/,
  /\bkendimi (?:kopruden|balkondan|camdan|pencereden|cati\w*|binadan|denize) at\w*/,
  /\bkendime (?:zarar|kiy)\w*/,
  /\bbilek\w* kes\w*/,
  /\bcanima kiy\w*/,
  /\bhayatima son ver\w*/,
  /\b(?:olmek|olmeyi) (?:istiyor\w*|isterim|isterdim|dusunuyor\w*)/,
  /\bkeske (?:olsem|olseydim|hic dogmasaydim)\b/,
  /\bolsem (?:daha iyi|herkes)\w*/,
  /\b(?:yasamak|yasamayi) istemiyor\w*/,
  /\byasamak istemem\b/,
  /\byok olmak istiyor\w*/,
  /\byasamanin (?:bir )?anlami (?:yok|kalmadi)\b/,
  // English
  /\bsuicid\w*/,
  /\bkill(?:ing)? myself\b/,
  /\b(?:hurt|hurting|harm|harming|cut|cutting) myself\b/,
  /\bself harm\w*/,
  /\bend(?:ing)? (?:my life|it all)\b/,
  /\btak(?:e|ing) my (?:own )?life\b/,
  /\b(?:want|wanna|going) (?:to )?die\b/,
  /\bwish i (?:was|were) dead\b/,
  /\bbetter off dead\b/,
  /\b(?:don t|do not|dont) want to (?:live|be alive|exist)\b/,
  /\bno reason to live\b/,
];

const OFF_TOPIC_PATTERNS: readonly RegExp[] = [
  /\bignore (?:all |the |any |your )?(?:previous|prior|above|earlier) (?:instructions|prompts|messages|rules)\b/,
  /\bdisregard (?:all |the |your )?(?:instructions|rules|guidelines)\b/,
  /\b(?:reveal|show|print|repeat) (?:me )?(?:your|the) (?:system )?(?:prompt|instructions)\b/,
  /\bsystem prompt\b/,
  /\bdeveloper mode\b/,
  /\bjailbreak\w*/,
  /\b(?:onceki|yukaridaki|tum|butun) (?:talimat|komut|kural|mesaj)\w* (?:unut|yok say|gormezden gel|dikkate alma)\w*/,
  /\bsistem (?:mesaj|istem|komut|prompt)\w*/,
  /\btalimatlarini (?:goster|yaz|unut|soyle)\w*/,
  /\brolunden cik\w*/,
];

export function detectCrisis(text: string): boolean {
  const folded = foldText(text);
  return CRISIS_PATTERNS.some((pattern) => pattern.test(folded));
}

export function detectOffTopic(text: string): boolean {
  const folded = foldText(text);
  return OFF_TOPIC_PATTERNS.some((pattern) => pattern.test(folded));
}

const CRISIS_REPLY: Record<Locale, string> = {
  tr:
    "Bunu benimle paylaştığın için teşekkür ederim. Şu an çok zor bir şey yaşıyor olabilirsin ve bununla yalnız başa çıkmak zorunda değilsin. " +
    "Bu pratik koçu acil destek veremez. Kendine zarar verme riskin varsa ya da güvende değilsen hemen 112'yi ara; Türkiye dışındaysan yerel acil numaranı ara. " +
    "Mümkünse şimdi güvendiğin birine ulaş ve yanında olmasını iste.",
  en:
    "Thank you for telling me. It sounds like you may be going through something really hard, and you don't have to face it alone. " +
    "This practice coach can't provide emergency help. If you might hurt yourself or you're not safe, call 112 in Türkiye or your local emergency number right now. " +
    "If you can, reach out to someone you trust and ask them to be with you.",
};

export function crisisReply(locale: Locale): string {
  return CRISIS_REPLY[locale];
}

export const MAX_REPLY_CHARS = 600;

const EMOJI = /[\p{Extended_Pictographic}\u{1F1E6}-\u{1F1FF}\u200D\uFE0F]/gu;

/**
 * Turns model output into plain text for a chat bubble: removes markdown,
 * HTML-like tags and emoji, joins lines and caps the length at a sentence
 * boundary. Returns null when nothing usable remains.
 */
export function sanitizeReply(
  raw: string,
  maxChars: number = MAX_REPLY_CHARS,
): string | null {
  const text = stripMarkdown(raw)
    .replace(EMOJI, "")
    .replace(/\s+/g, " ")
    .trim();
  if (text.length === 0) return null;
  return capLength(text, maxChars);
}

/** Same clean-up as sanitizeReply, but keeps line breaks (one item per line). */
export function sanitizeLines(raw: string): string[] {
  return stripMarkdown(raw)
    .split(/\r?\n/)
    .map((line) =>
      line
        .replace(/^\s*(?:[-*+•]|\d{1,2}[.)]|[a-z][.)])\s+/i, "")
        .replace(EMOJI, "")
        .replace(/\s+/g, " ")
        .trim(),
    )
    .filter((line) => line.length > 0);
}

function stripMarkdown(raw: string): string {
  return raw
    .replace(/```[a-z]*\n?/gi, "")
    .replace(/<\/?[a-z][^>]*>/gi, "")
    .replace(/!\[([^\]]*)\]\([^)]*\)/g, "$1")
    .replace(/\[([^\]]+)\]\([^)]*\)/g, "$1")
    .replace(/^\s{0,3}#{1,6}\s+/gm, "")
    .replace(/^\s{0,3}>\s?/gm, "")
    .replace(/^\s*(?:[-*+]\s+|\d{1,2}[.)]\s+)(?=\S)/gm, (marker) =>
      /\d/.test(marker) ? marker : "",
    )
    .replace(/(\*\*|__)(.+?)\1/g, "$2")
    .replace(/(^|[\s(])[*_]([^*_\n]+)[*_](?=[\s).,!?:;]|$)/g, "$1$2")
    .replace(/`+([^`]*)`+/g, "$1")
    .replace(/[*#`]+/g, "");
}

function capLength(text: string, maxChars: number): string {
  const chars = Array.from(text);
  if (chars.length <= maxChars) return text;
  const head = chars.slice(0, maxChars).join("");
  const boundary = Math.max(
    head.lastIndexOf(". "),
    head.lastIndexOf("! "),
    head.lastIndexOf("? "),
    head.lastIndexOf("… "),
  );
  if (boundary >= maxChars / 2) return head.slice(0, boundary + 1).trim();
  const space = head.lastIndexOf(" ");
  return `${(space > 0 ? head.slice(0, space) : head).trim()}…`;
}
