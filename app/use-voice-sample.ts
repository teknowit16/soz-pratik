"use client";

import { useCallback, useEffect, useRef, useState } from "react";

type Sample = { url: string; seconds: number };
type Status = "idle" | "requesting" | "recording";
const limit = 30;

export function useVoiceSample() {
  const [sample, setSample] = useState<Sample | null>(null);
  const [status, setStatus] = useState<Status>("idle");
  const [error, setError] = useState("");
  const [seconds, setSeconds] = useState(0);
  const recorder = useRef<MediaRecorder | null>(null);
  const stream = useRef<MediaStream | null>(null);
  const timer = useRef<ReturnType<typeof setInterval> | null>(null);
  const url = useRef<string | null>(null);
  const generation = useRef(0);

  const endTimer = useCallback(() => {
    if (timer.current !== null) clearInterval(timer.current);
    timer.current = null;
  }, []);

  const release = useCallback(() => {
    generation.current += 1;
    endTimer();
    const active = recorder.current;
    if (active && active.state !== "inactive") active.stop();
    recorder.current = null;
    stream.current?.getTracks().forEach((track) => track.stop());
    stream.current = null;
    if (url.current) URL.revokeObjectURL(url.current);
    url.current = null;
  }, [endTimer]);

  useEffect(() => release, [release]);

  const discard = useCallback(() => {
    release();
    setSample(null);
    setStatus("idle");
    setError("");
    setSeconds(0);
  }, [release]);

  async function start(onReady: () => void) {
    if (status !== "idle") return;
    discard();
    if (!navigator.mediaDevices?.getUserMedia || typeof MediaRecorder === "undefined") {
      setError("Bu tarayıcı ses kaydını desteklemiyor. Kayıt olmadan devam edebilirsin.");
      return;
    }

    const attempt = generation.current;
    setStatus("requesting");
    try {
      const input = await navigator.mediaDevices.getUserMedia({ audio: true });
      if (attempt !== generation.current) {
        input.getTracks().forEach((track) => track.stop());
        return;
      }

      stream.current = input;
      const active = new MediaRecorder(input);
      recorder.current = active;
      const chunks: Blob[] = [];
      let started = performance.now();
      active.ondataavailable = ({ data }) => {
        if (data.size) chunks.push(data);
      };
      active.onerror = () => {
        if (attempt !== generation.current) return;
        discard();
        setError("Kayıt tamamlanamadı. Yeniden deneyebilir veya kayıt olmadan devam edebilirsin.");
      };
      active.onstop = () => {
        if (attempt !== generation.current) return;
        endTimer();
        input.getTracks().forEach((track) => track.stop());
        stream.current = null;
        recorder.current = null;
        setStatus("idle");
        const blob = new Blob(chunks, { type: active.mimeType || chunks[0]?.type });
        if (!blob.size) {
          setError("Kayıt alınamadı. Yeniden deneyebilir veya kayıt olmadan devam edebilirsin.");
          return;
        }
        url.current = URL.createObjectURL(blob);
        setSample({ url: url.current, seconds: Math.max(1, Math.round((performance.now() - started) / 1000)) });
        onReady();
      };
      active.start();
      started = performance.now();
      setStatus("recording");
      timer.current = setInterval(() => {
        const elapsed = Math.floor((performance.now() - started) / 1000);
        setSeconds(Math.min(limit, elapsed));
        if (elapsed >= limit && active.state === "recording") active.stop();
      }, 200);
    } catch (reason) {
      if (attempt !== generation.current) return;
      discard();
      setError(reason instanceof DOMException && reason.name === "NotAllowedError"
        ? "Mikrofon izni verilmedi. Kayıt olmadan devam edebilirsin."
        : "Mikrofona erişilemedi. Kayıt olmadan devam edebilirsin.");
    }
  }

  const stop = () => {
    if (recorder.current?.state === "recording") recorder.current.stop();
  };

  return { sample, status, error, seconds, start, stop, discard };
}
