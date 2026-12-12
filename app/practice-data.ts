import { BriefcaseBusiness, MessageSquare, Phone } from "lucide-react";

export const goals = [
  {
    name: "Telefon görüşmesi",
    description: "Aramak veya gelen çağrıyı yanıtlamak",
    icon: Phone,
    reflection: "Bugün telefonda bir konuşma başlatmayı düşün.",
    introduction: "Telefon görüşmesine kısa, yazılı bir provayla başla.",
    exercise: "Telefonda ilk merhaba",
    label: "Yazılı telefon provası",
    scene: "Bir randevu almak için aradığını düşün. İlk selamı seçerek başlayabilirsin.",
    speaker: "Sanal görevli",
    prompt: "Merhaba, nasıl yardımcı olabilirim?",
    answers: ["Merhaba, randevu almak istiyorum.", "İyi günler, bir randevu için arıyorum."],
    feedback: "Elbette, hangi gün sana uygun?",
  },
  {
    name: "İş yerinde konuşma",
    description: "Bir toplantıda söz almak veya fikir paylaşmak",
    icon: BriefcaseBusiness,
    reflection: "Bugün bir toplantıda söz almak istediğini düşün.",
    introduction: "Toplantıda söz almayı kısa, yazılı bir provayla dene.",
    exercise: "Toplantıda ilk söz",
    label: "Yazılı toplantı provası",
    scene: "Bir ekip toplantısındasın. Fikrini paylaşmak için sana uygun bir giriş seç.",
    speaker: "Ekip arkadaşın",
    prompt: "Bu konuda eklemek istediğin bir şey var mı?",
    answers: ["Evet, kısa bir önerim var.", "Ben de bir fikir paylaşmak isterim."],
    feedback: "Elbette, seni dinliyorum.",
  },
  {
    name: "Günlük sohbet",
    description: "Yeni biriyle tanışmak veya sohbet başlatmak",
    icon: MessageSquare,
    reflection: "Bugün yeni biriyle sohbet başlattığını düşün.",
    introduction: "Günlük sohbete kısa, yazılı bir tanışma provasıyla başla.",
    exercise: "Sohbette ilk merhaba",
    label: "Yazılı sohbet provası",
    scene: "Bir arkadaşının davetinde yeni biriyle tanışıyorsun. İlk selamı seçerek başla.",
    speaker: "Yeni tanıştığın kişi",
    prompt: "Merhaba! Tanıştığımıza sevindim.",
    answers: ["Merhaba, ben de çok sevindim.", "Selam! Nasılsın?"],
    feedback: "Teşekkürler, burada olmak çok güzel.",
  },
] as const;

export const cafe = {
  label: "Yazılı kafe provası",
  exercise: "Kafe siparişi",
  scene: "Bir kafedesin. Sipariş vermek için sana uygun bir cümle seç.",
  speaker: "Kafe görevlisi",
  prompt: "Merhaba, ne almak istersiniz?",
  answers: ["Merhaba, bir filtre kahve alabilir miyim?", "Merhaba, bir çay rica ediyorum."],
  feedback: "Tabii, siparişini hemen hazırlıyorum.",
};

export const reflections = [
  ["Genelde rahat hissediyorum", "Bazen kısa bir prova iyi gelebilir.", "genelde rahat hissettiğini"],
  ["Bazen zorlanıyorum", "Kısa ve rehberli bir prova bana uygun.", "bazen zorlandığını"],
  ["Şu an zorlayıcı geliyor", "Daha küçük bir adımla başlamak isterim.", "bunun şu an zorlayıcı geldiğini"],
] as const;

export const lessons = [
  { title: "Rahat bir başlangıç", focus: "Omuzlarını serbest bırak", exercise: "Rahatlama molası", description: "Rahat bir pozisyon bul, omuzlarını gevşet ve doğal nefesinin ritmini fark et.", minutes: 2 },
  { title: "Nefesle başla", focus: "Rahat bir ritim bul", exercise: "4–4–4 nefes döngüsü", description: "Konuşmaya geçmeden önce kendi ritminde kısa bir nefes molası ver.", minutes: 3 },
  { title: "Yumuşak ses başlangıcı", focus: "Sesine yumuşak bir başlangıç ver", exercise: "Nefesten sese", description: "Nefesini verirken sesini zorlamadan hafif bir “mmm” sesi dene.", minutes: 3 },
  { title: "Kelimeye geçiş", focus: "Bir kelimeyi kendi hızında söyle", exercise: "İlk kelimem", description: "Nefesini verirken rahat bir sesle “merhaba” de. Hazır hissettiğin kadarını denemen yeterli.", minutes: 3 },
] as const;

export const phases = ["Nefes al", "Tut", "Nefes ver"] as const;

export type Entry = { id: string; title: string; minutes: number; date: number };
export type Progress = { completed: number[]; entries: Entry[]; target: number; startingWeek: number | null };
export const storageKey = "soz-pratik-v1";

export function weekStart(date = new Date()) {
  const start = new Date(date);
  start.setDate(start.getDate() - ((start.getDay() + 6) % 7));
  start.setHours(0, 0, 0, 0);
  return start.getTime();
}

export function initialProgress(): Progress {
  return { completed: [0], entries: [], target: 20, startingWeek: weekStart() };
}

export function loadProgress(): Progress {
  try {
    const raw = localStorage.getItem(storageKey);
    if (!raw) return initialProgress();
    const value = JSON.parse(raw) as Progress;
    if (Array.isArray(value.completed) && Array.isArray(value.entries)
      && [10, 15, 20, 30].includes(value.target) && Number.isFinite(value.startingWeek)) {
      return value;
    }
  } catch {
    // The app also works in a browser with storage disabled.
  }
  return initialProgress();
}

export function weeklyMinutes(progress: Progress) {
  if (progress.startingWeek === null) return 12;
  const start = weekStart();
  return progress.entries.reduce((sum, entry) => entry.date >= start ? sum + entry.minutes : sum, progress.startingWeek === start ? 12 : 0);
}

const serverProgress: Progress = { completed: [0], entries: [], target: 20, startingWeek: null };
let cached: Progress | undefined;
const progressEvent = "soz-progress-changed";

export function getServerProgress() {
  return serverProgress;
}

export function getProgress() {
  cached ??= loadProgress();
  return cached;
}

export function subscribeProgress(listener: () => void) {
  function onStorage(event: StorageEvent) {
    if (event.key === storageKey || event.key === null) {
      cached = loadProgress();
      listener();
    }
  }
  window.addEventListener("storage", onStorage);
  window.addEventListener(progressEvent, listener);
  return () => {
    window.removeEventListener("storage", onStorage);
    window.removeEventListener(progressEvent, listener);
  };
}

export function updateProgress(update: (value: Progress) => Progress) {
  cached = update(getProgress());
  try {
    localStorage.setItem(storageKey, JSON.stringify(cached));
  } catch {
    // Keep progress in memory when the browser blocks storage.
  }
  window.dispatchEvent(new Event(progressEvent));
}
