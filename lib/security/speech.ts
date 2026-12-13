import { PAID_COSTS } from "./quota";

/**
 * Caps for the speech routes. The byte floor and ceiling match the takes the
 * app already sends; the duration cap stops a small header from wrapping a
 * long recording. Audio is 16-bit PCM mono, the same layout `encodeWav` writes.
 */
export const SPEECH_CAPS = {
  maxAudioBytes: 8 * 1024 * 1024,
  minAudioBytes: 1_024,
  maxDurationMs: 60_000,
  maxTtsChars: 1_200,
} as const;

const SAMPLE_RATES = new Set([8000, 11025, 16000, 22050, 24000, 32000, 44100, 48000]);
const MAX_CHUNKS = 32;

export type SpeechAudioProblem = "size" | "format" | "duration";

export type SpeechAudio =
  | { ok: true; durationMs: number; sampleRate: number }
  | { ok: false; problem: SpeechAudioProblem };

/** True when [bytes] is a short enough 16-bit PCM mono WAV. */
export function inspectSpeechAudio(bytes: Uint8Array): SpeechAudio {
  if (bytes.byteLength < SPEECH_CAPS.minAudioBytes || bytes.byteLength > SPEECH_CAPS.maxAudioBytes) {
    return { ok: false, problem: "size" };
  }
  const parsed = parsePcmWav(bytes);
  if (parsed === null) return { ok: false, problem: "format" };
  const maxDataBytes = parsed.sampleRate * 2 * (SPEECH_CAPS.maxDurationMs / 1000);
  if (parsed.dataBytes > maxDataBytes) return { ok: false, problem: "duration" };
  const durationMs = Math.floor((parsed.dataBytes * 1000) / (parsed.sampleRate * 2));
  if (durationMs < 1) return { ok: false, problem: "duration" };
  return { ok: true, durationMs, sampleRate: parsed.sampleRate };
}

/**
 * Cost of speaking [text], or a refusal when it is empty or over the cap.
 * The count is Unicode code points, after the caller has trimmed the text.
 */
export function quoteSpeechText(
  text: string,
): { ok: true; chars: number; cost: number } | { ok: false } {
  const chars = Array.from(text).length;
  if (chars < 1 || chars > SPEECH_CAPS.maxTtsChars) return { ok: false };
  return { ok: true, chars, cost: speakCost(chars) };
}

/** One cost unit per started slice of 400 characters. */
export function speakCost(charCount: number): number {
  if (!Number.isInteger(charCount) || charCount < 0) {
    throw new RangeError("charCount");
  }
  if (charCount === 0) return 0;
  return Math.ceil(charCount / PAID_COSTS.speakCharsPerUnit);
}

function parsePcmWav(bytes: Uint8Array): { sampleRate: number; dataBytes: number } | null {
  if (bytes.byteLength < 44) return null;
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  if (tag(bytes, 0) !== "RIFF" || tag(bytes, 8) !== "WAVE") return null;
  if (view.getUint32(4, true) + 8 !== bytes.byteLength) return null;

  let sampleRate: number | null = null;
  let dataBytes: number | null = null;
  let offset = 12;
  for (let chunks = 0; chunks < MAX_CHUNKS && offset + 8 <= bytes.byteLength; chunks += 1) {
    const id = tag(bytes, offset);
    const size = view.getUint32(offset + 4, true);
    const start = offset + 8;
    const next = start + size + (size % 2);
    if (!Number.isSafeInteger(next) || next > bytes.byteLength) return null;
    if (id === "fmt ") {
      if (sampleRate !== null || size < 16 || start + 16 > bytes.byteLength) return null;
      const format = view.getUint16(start, true);
      const channels = view.getUint16(start + 2, true);
      const rate = view.getUint32(start + 4, true);
      const byteRate = view.getUint32(start + 8, true);
      const blockAlign = view.getUint16(start + 12, true);
      const bits = view.getUint16(start + 14, true);
      if (
        format !== 1 ||
        channels !== 1 ||
        bits !== 16 ||
        !SAMPLE_RATES.has(rate) ||
        byteRate !== rate * 2 ||
        blockAlign !== 2
      ) {
        return null;
      }
      sampleRate = rate;
    } else if (id === "data") {
      if (dataBytes !== null || size === 0 || size % 2 !== 0) return null;
      dataBytes = size;
    }
    offset = next;
  }
  if (sampleRate === null || dataBytes === null || offset !== bytes.byteLength) return null;
  return { sampleRate, dataBytes };
}

function tag(bytes: Uint8Array, offset: number): string {
  return String.fromCharCode(bytes[offset], bytes[offset + 1], bytes[offset + 2], bytes[offset + 3]);
}
