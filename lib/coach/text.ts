const TURKISH_FOLD: Record<string, string> = {
  ı: "i",
  ş: "s",
  ğ: "g",
  ç: "c",
  ö: "o",
  ü: "u",
};

/**
 * Lowercases, removes diacritics and folds Turkish letters to ASCII so that
 * "Öldürmek", "oldurmek" and "ÖLDÜRMEK" compare equal. Every run of
 * non-alphanumeric characters (including apostrophes) becomes one space.
 */
export function foldText(text: string): string {
  return text
    .toLowerCase()
    .replace(/[ışğçöü]/g, (letter) => TURKISH_FOLD[letter] ?? letter)
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .replace(/[^a-z0-9]+/g, " ")
    .trim();
}

/** Length in Unicode code points, so emoji and Turkish letters count once. */
export function codePointLength(text: string): number {
  return Array.from(text).length;
}
