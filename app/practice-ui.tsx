"use client";

import { Activity, ArrowLeft, ArrowRight, BarChart3, BatteryFull, Check, Home, Map, MicOff, Pause, Play, Signal, SlidersHorizontal, Wifi, X, type LucideIcon } from "lucide-react";
import { type ReactNode, useEffect, useRef, useState } from "react";
import { Button } from "@/components/ui/button";
import { phases } from "./practice-data";

export const tabs = [
  { id: "home", name: "Günlük", icon: Home },
  { id: "path", name: "Öğrenme Yolu", icon: Map },
  { id: "history", name: "Geçmiş", icon: BarChart3 },
  { id: "settings", name: "Ayarlar", icon: SlidersHorizontal },
] as const;
export type Tab = (typeof tabs)[number]["id"];

export function StatusBar() {
  return <div className="status-bar" aria-hidden="true">
    <span>9:41</span><div><Signal size={13} /><Wifi size={13} /><BatteryFull size={18} /></div>
  </div>;
}

export function Navigation({ active, onChange }: { active: Tab; onChange: (tab: Tab) => void }) {
  return <nav className="tabs" aria-label="Ana gezinme">
    {tabs.map(({ id, name, icon: Icon }) => (
      <Button key={id} type="button" variant="ghost" className="tab" aria-current={active === id ? "page" : undefined} onClick={() => onChange(id)}>
        <span className="tab-icon"><Icon size={18} /></span><span>{name}</span>
      </Button>
    ))}
  </nav>;
}

export function Brand() {
  return <div className="brand-row"><span className="wordmark"><span><Activity size={18} /></span>söz.</span><span className="eyebrow">Günlük pratik</span></div>;
}

export function Header({ title, badge, onBack, close }: { title: string; badge?: string; onBack: () => void; close?: boolean }) {
  const Icon = close ? X : ArrowLeft;
  return <header className="screen-header">
    <Button className="back-button" variant="ghost" size="icon" aria-label={close ? "Kapat" : "Geri dön"} onClick={onBack}><Icon size={20} /></Button>
    <span>{title}</span>{badge && <span className="badge">{badge}</span>}
  </header>;
}

export function Title({ label, title, children, className = "" }: { label?: string; title: string; children?: ReactNode; className?: string }) {
  return <div className={`title-block ${className}`}>
    {label && <p className="eyebrow">{label}</p>}
    <h1 tabIndex={-1}>{title}</h1>
    {children && <p className="intro">{children}</p>}
  </div>;
}

export function Action({ children, icon: Icon = ArrowRight, tone = "primary", onClick, disabled = false }: { children: ReactNode; icon?: LucideIcon | null; tone?: "primary" | "outline" | "mint" | "delete"; onClick: () => void; disabled?: boolean }) {
  return <Button type="button" variant={tone === "outline" || tone === "delete" ? "outline" : "default"} className={`action action-${tone}`} onClick={onClick} disabled={disabled}>
    {Icon && tone !== "mint" && <Icon aria-hidden="true" size={18} />}{children}{Icon && tone === "mint" && <Icon aria-hidden="true" size={18} />}
  </Button>;
}

export function Actions({ children }: { children: ReactNode }) {
  return <div className="actions">{children}</div>;
}

export function Rings({ pulse = false }: { pulse?: boolean }) {
  return <svg className={pulse ? "rings rings-pulse" : "rings"} viewBox="0 0 168 168" fill="none" aria-hidden="true">
    {[16, 26, 36, 46, 56, 66, 76].map((r, i) => <circle key={r} cx="84" cy="84" r={r} stroke="currentColor" opacity={0.9 - i * 0.075} />)}
    {pulse && <path d="M25 84h33l9-13 9 23 10-39 11 50 10-21h52" stroke="currentColor" strokeLinecap="round" strokeLinejoin="round" />}
  </svg>;
}

export function Tile({ icon: Icon, tone = "" }: { icon: LucideIcon; tone?: string }) {
  return <span className={`tile ${tone}`} aria-hidden="true"><Icon size={21} strokeWidth={1.7} /></span>;
}

export function Meter({ value, max, label }: { value: number; max: number; label: string }) {
  return <div className="meter" role="progressbar" aria-label={label} aria-valuemax={max} aria-valuenow={Math.min(max, value)}>
    <span style={{ width: `${Math.min(100, value / max * 100)}%` }} />
  </div>;
}

export function CardRow({ icon, title, detail, onClick, tone = "", trailing: Trailing = ArrowRight }: { icon: LucideIcon; title: string; detail: string; onClick?: () => void; tone?: string; trailing?: LucideIcon | null }) {
  const content = <><Tile icon={icon} tone={tone} /><span className="row-copy"><strong>{title}</strong><small>{detail}</small></span>{Trailing && <Trailing className="row-trailing" aria-hidden="true" size={17} />}</>;
  return onClick
    ? <Button type="button" variant="ghost" className={`card-row ${tone}`} onClick={onClick}>{content}</Button>
    : <div className={`card-row ${tone}`}>{content}</div>;
}

export function Notice({ icon: Icon, title, children }: { icon: LucideIcon; title?: string; children?: ReactNode }) {
  return <div className={`notice${title ? " notice-titled" : ""}`}>
    <Icon aria-hidden="true" size={18} /><div>{title && <strong>{title}</strong>}{children && <div>{children}</div>}</div>
  </div>;
}

export function Choice({ name, value, checked, onChange, icon, title, description, compact = false }: { name: string; value: string; checked: boolean; onChange: () => void; icon?: LucideIcon; title: string; description?: string; compact?: boolean }) {
  return <label className={`choice${checked ? " selected" : ""}${compact ? " choice-compact" : ""}`}>
    <input type="radio" name={name} value={value} checked={checked} onChange={onChange} className="sr-only" />
    {icon && <Tile icon={icon} tone={checked ? "active-tile" : ""} />}
    <span className="row-copy"><strong>{title}</strong>{description && <small>{description}</small>}</span>
    <span className="radio-mark" aria-hidden="true">{checked && <Check size={compact ? 12 : 17} />}</span>
  </label>;
}

export function PhaseChips({ active }: { active?: number }) {
  return <div className="phases" aria-label="Nefes aşamaları">
    {phases.map((phase, index) => <div key={phase} className={active === undefined || active === index ? "phase active-phase" : "phase"} aria-current={active === index ? "step" : undefined}>
      <strong>{phase}</strong><span>4 sn</span>
    </div>)}
  </div>;
}

const phaseSeconds = 4;
const roundCount = 3;
const roundSeconds = phaseSeconds * phases.length;
const totalSeconds = roundSeconds * roundCount;

export function Breathing({ title, onClose, onDone }: { title: string; onClose: () => void; onDone: () => void }) {
  const [seconds, setSeconds] = useState(totalSeconds);
  const [running, setRunning] = useState(true);
  const timeLeft = useRef(totalSeconds * 1000);

  useEffect(() => {
    if (!running) return;
    const deadline = performance.now() + timeLeft.current;
    const timer = setInterval(() => {
      timeLeft.current = Math.max(0, deadline - performance.now());
      const next = Math.ceil(timeLeft.current / 1000);
      setSeconds(next);
      if (next === 0) {
        clearInterval(timer);
        onDone();
      }
    }, 60);
    return () => {
      clearInterval(timer);
      timeLeft.current = Math.max(0, deadline - performance.now());
    };
  }, [running, onDone]);

  const elapsed = Math.min(totalSeconds - 1, totalSeconds - seconds);
  const round = Math.floor(elapsed / roundSeconds) + 1;
  const phase = Math.floor((elapsed % roundSeconds) / phaseSeconds);
  const count = phaseSeconds - elapsed % phaseSeconds;
  const arc = 2 * Math.PI * 91;
  return <>
    <Header title={title} badge={`${round}. TUR / ${roundCount}`} close onBack={onClose} />
    <div aria-live="polite"><Title label="4–4–4 nefes döngüsü" title={phases[phase]}>Zorlamadan, kendi ritminde.</Title></div>
    <div className="timer-card">
      <svg viewBox="0 0 260 260" aria-hidden="true" className="timer-rings">
        {[37, 55, 72, 91, 110, 128].map((r, i) => <circle key={r} cx="130" cy="130" r={r} fill={r === 91 ? "#1c4237" : "none"} stroke="#a1c9a9" strokeOpacity={0.33 - i * 0.03} />)}
        <circle cx="130" cy="130" r="91" fill="none" stroke="#b8dabc" strokeWidth="3" strokeLinecap="round" transform="rotate(-90 130 130)" strokeDasharray={arc} strokeDashoffset={arc * (count - 1) / phaseSeconds} />
      </svg>
      <div className="timer-count"><span>{String(count).padStart(2, "0")}</span><small>Saniye</small></div>
    </div>
    <PhaseChips active={phase} />
    <p className="private-line"><MicOff size={15} />Mikrofon kapalı · Kayıt yapılmıyor</p>
    <Actions><Action icon={running ? Pause : Play} onClick={() => setRunning(!running)}>{running ? "Duraklat" : "Devam et"}</Action></Actions>
  </>;
}

export function SuccessArt() {
  return <div className="success-art" aria-hidden="true">
    <Rings /><i className="dot dot-one" /><i className="dot dot-two" /><span className="spark spark-one">+</span><span className="spark spark-two">+</span>
    <span className="success-check"><Check size={25} /></span>
  </div>;
}

export function timeLabel(seconds: number, pad = false) {
  const minutes = Math.floor(seconds / 60);
  return `${pad ? String(minutes).padStart(2, "0") : minutes}:${String(Math.floor(seconds % 60)).padStart(2, "0")}`;
}

const wave = [11, 16, 23, 14, 30, 39, 20, 32, 40, 25, 16, 30, 40, 30, 14, 23, 37, 29, 17, 26, 18, 12, 21, 14, 9, 13];

export function AudioPlayer({ url, seconds }: { url: string; seconds: number }) {
  const audio = useRef<HTMLAudioElement>(null);
  const [playing, setPlaying] = useState(false);
  const [current, setCurrent] = useState(0);
  const [error, setError] = useState(false);
  async function toggle() {
    if (!audio.current) return;
    if (!audio.current.paused) audio.current.pause();
    else {
      try {
        await audio.current.play();
        setError(false);
      } catch {
        setError(true);
      }
    }
  }
  const Icon = playing ? Pause : Play;
  return <div className="dark-card audio-card">
    <div className="split"><span className="eyebrow">Ses örneği</span><strong>{timeLabel(seconds, true)}</strong></div>
    <div className="audio-controls">
      <Button className="play-recording" type="button" size="icon" onClick={toggle} aria-label={playing ? "Oynatmayı duraklat" : "Ses örneğini oynat"}><Icon size={20} /></Button>
      <svg viewBox="0 0 254 44" className="waveform" aria-hidden="true">
        {wave.map((height, i) => <line key={i} x1={3 + i * 9.5} x2={3 + i * 9.5} y1={22 - height / 2} y2={22 + height / 2} stroke="currentColor" strokeWidth="3" strokeLinecap="round" opacity={!playing || i / wave.length <= current / seconds ? 0.9 : 0.45} />)}
      </svg>
    </div>
    <audio ref={audio} src={url} preload="metadata" onPlay={() => setPlaying(true)} onPause={() => setPlaying(false)} onEnded={() => setPlaying(false)} onTimeUpdate={({ currentTarget }) => setCurrent(currentTarget.currentTime)} />
    <span>{timeLabel(current)} / {timeLabel(seconds)}</span>
    {error && <p role="alert">Ses örneği oynatılamadı.</p>}
  </div>;
}
