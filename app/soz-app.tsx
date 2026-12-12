"use client";

import { ArrowRight, Check, Clock3, Info, LockKeyhole, Map, MessageSquare, Mic, Phone, RotateCw, Square, Trash2, Wind } from "lucide-react";
import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from "react";
import { Button } from "@/components/ui/button";
import {
  Action, Actions, AudioPlayer, Brand, Breathing, CardRow, Choice, Header, Meter, Navigation,
  Notice, PhaseChips, Rings, StatusBar, SuccessArt, Tile, Title, timeLabel, type Tab,
} from "./practice-ui";
import {
  cafe, getProgress, getServerProgress, goals, lessons, reflections, subscribeProgress, updateProgress, weeklyMinutes,
} from "./practice-data";
import { useVoiceSample } from "./use-voice-sample";

const assessmentSteps = ["goal", "reflection", "voice", "preview", "recommendation"] as const;
type Assessment = (typeof assessmentSteps)[number];
type Screen = Tab | Assessment | "lesson" | "breathing" | "summary" | "scenario";

const entryDate = new Intl.DateTimeFormat("tr-TR", { day: "numeric", month: "long", year: "numeric" });

export default function SozApp() {
  const [screen, setScreen] = useState<Screen>("home");
  const [lessonIndex, setLessonIndex] = useState(1);
  const [lessonOrigin, setLessonOrigin] = useState<Tab>("home");
  const [goal, setGoal] = useState(0);
  const [reflection, setReflection] = useState(1);
  const [isCafe, setIsCafe] = useState(false);
  const [answer, setAnswer] = useState(0);
  const [submitted, setSubmitted] = useState(false);
  const progress = useSyncExternalStore(subscribeProgress, getProgress, getServerProgress);
  const voice = useVoiceSample();
  const viewport = useRef<HTMLElement>(null);
  const previousScreen = useRef<Screen>("home");

  const goalData = goals[goal];
  const scenario = isCafe ? cafe : goalData;
  const lesson = lessons[lessonIndex];
  const nextLesson = lessons[lessonIndex + 1];
  const recommendedIndex = lessons.findIndex((_, index) => !progress.completed.includes(index));
  const todayIndex = recommendedIndex < 0 ? 1 : recommendedIndex;
  const today = lessons[todayIndex];
  const minutes = weeklyMinutes(progress);
  const step = screen === "goal" ? 1 : screen === "reflection" ? 2 : screen === "voice" || screen === "preview" ? 3 : 4;
  const assessment = assessmentSteps.includes(screen as Assessment);
  const activeTab = screen === "home" || screen === "path" || screen === "history" || screen === "settings" ? screen : null;

  useEffect(() => {
    if (previousScreen.current === screen) return;
    previousScreen.current = screen;
    viewport.current?.scrollTo(0, 0);
    viewport.current?.querySelector("h1")?.focus({ preventScroll: true });
  }, [screen]);

  const saveEntry = useCallback((title: string, duration: number, completedLesson?: number) => {
    const entry = { id: crypto.randomUUID(), title, minutes: duration, date: Date.now() };
    updateProgress((value) => ({
      ...value,
      completed: completedLesson !== undefined && !value.completed.includes(completedLesson)
        ? [...value.completed, completedLesson]
        : value.completed,
      entries: [entry, ...value.entries],
    }));
  }, []);

  const finishLesson = useCallback(() => {
    saveEntry(lesson.exercise, lesson.minutes, lessonIndex);
    setScreen("summary");
  }, [lesson, lessonIndex, saveEntry]);

  function openLesson(index: number, origin: Tab) {
    setLessonIndex(index);
    setLessonOrigin(origin);
    setScreen("lesson");
  }

  function openScenario(cafeScenario: boolean) {
    voice.discard();
    setAnswer(0);
    setSubmitted(false);
    setIsCafe(cafeScenario);
    setScreen("scenario");
  }

  function backAssessment() {
    if (screen === "goal") setScreen("home");
    else if (screen === "reflection") setScreen("goal");
    else if (screen === "voice") {
      voice.discard();
      setScreen("reflection");
    } else if (screen === "preview") setScreen("voice");
    else setScreen(voice.sample ? "preview" : "voice");
  }

  return <div className="app-shell">
    <StatusBar />
    <main ref={viewport} className={`screen screen-${screen}`} id="ana-icerik">
      {screen === "home" && <>
        <Brand />
        <Title title="Kendi hızında ilerle.">Bugün sesine biraz zaman ayır.</Title>
        <section className="dark-card hero-card" aria-label="Bugünün pratiği">
          <Rings pulse />
          <p className="eyebrow">Bugünün pratiği</p>
          <h2>{today.title}</h2>
          <p>Seviye 1 · Nefes ve hazırlık</p>
          <span className="icon-line"><Clock3 size={14} />{today.minutes} dk · 1 egzersiz</span>
          <Action tone="mint" onClick={() => openLesson(todayIndex, "home")}>Pratiğe başla</Action>
        </section>
        <section className="weekly panel" aria-label="Haftalık hedef">
          <div className="split"><strong>Bu hafta</strong><strong>{minutes} / {progress.target} dk</strong></div>
          <Meter value={minutes} max={progress.target} label="Haftalık hedef" />
          <p>{minutes < progress.target ? `Haftalık hedefine ${progress.target - minutes} dakika kaldı.` : "Haftalık hedefine ulaştın."}</p>
        </section>
        <section className="discover">
          <h2>Keşfet</h2>
          <CardRow icon={MessageSquare} title="Kafe siparişi" detail="Yazılı senaryo · 4 dk" onClick={() => openScenario(true)} tone="sand" />
          <CardRow icon={Mic} title="Başlangıç kaydı" detail="İsteğe bağlı · Yalnızca bu cihazda" onClick={() => setScreen("goal")} />
        </section>
      </>}

      {screen === "path" && <>
        <Title label="Müfredat" title="Öğrenme Yolu">Bir adım, bir alışkanlık.</Title>
        <section className="dark-card level-card">
          <div className="split"><p className="eyebrow">Seviye 01</p><span>{progress.completed.length} / {lessons.length} ders</span></div>
          <h2>Temel Teknikler</h2>
          <Meter value={progress.completed.length} max={lessons.length} label="Temel Teknikler ders ilerlemesi" />
        </section>
        <section className="curriculum">
          <h2><span>01 /</span> Nefes ve hazırlık</h2>
          <ol className="lesson-list">
            {lessons.map((item, index) => {
              const completed = progress.completed.includes(index);
              const ready = index === recommendedIndex;
              const Icon = completed ? Check : ready ? Wind : LockKeyhole;
              const status = completed ? `Tamamlandı · ${item.minutes} dk` : ready ? `Sıradaki · ${item.minutes} dk` : "Önceki dersi tamamla";
              return <li key={item.title}>
                <span className={`lesson-icon${ready ? " current" : completed ? " done" : ""}`} aria-hidden="true"><Icon size={20} /></span>
                <Button variant="ghost" className={`lesson-row${ready ? " current" : ""}`} disabled={!completed && !ready} onClick={() => openLesson(index, "path")}>
                  <span className="row-copy"><strong>{item.title}</strong><small>{status}</small></span>{ready && <ArrowRight size={17} aria-hidden="true" />}
                </Button>
              </li>;
            })}
          </ol>
        </section>
        <Notice icon={progress.completed.length === lessons.length ? Map : LockKeyhole} title="Seviye 2 · Günlük Konuşma">
          {progress.completed.length === lessons.length ? "Günlük konuşma için Keşfet’teki provaları dene." : "Temel Teknikler bitince açılır."}
        </Notice>
      </>}

      {screen === "lesson" && <>
        <Header title="Ders detayı" badge={`DERS 0${lessonIndex + 1} / 04`} onBack={() => setScreen(lessonOrigin)} />
        <Title label="Seviye 1 / Nefes ve hazırlık" title={lesson.title}>{lesson.description}</Title>
        <section className="dark-card exercise-card">
          <Rings />
          <Tile icon={Wind} tone="dark-tile" />
          <p className="eyebrow">Dersin odağı</p>
          <h2>{lesson.focus}</h2>
          <span className="icon-line"><Clock3 size={14} />Yaklaşık {lesson.minutes} dk</span>
        </section>
        <section className="exercise-list">
          <h2>Egzersiz</h2>
          <CardRow icon={Wind} title={lesson.exercise} detail={lessonIndex === 1 ? "Rehberli · 3 tur" : "Kendi hızında · 1 egzersiz"} onClick={() => setScreen("breathing")} />
        </section>
        {lessonIndex === 1 && <PhaseChips />}
        <Notice icon={Info}>Bu egzersiz mikrofon gerektirmez. Dilersen istediğin an ara verebilirsin.</Notice>
        <Actions><Action onClick={() => setScreen("breathing")}>Egzersize başla</Action></Actions>
      </>}

      {screen === "breathing" && (lessonIndex === 1
        ? <Breathing title={lesson.title} onClose={() => setScreen("lesson")} onDone={finishLesson} />
        : <>
          <Header title={lesson.title} close onBack={() => setScreen("lesson")} />
          <Title label="Rehberli egzersiz" title={lesson.exercise}>{lesson.description}</Title>
          <section className="dark-card exercise-card"><Rings /><Tile icon={Wind} tone="dark-tile" /><h2>{lesson.focus}</h2><p>Hazır olduğunda bu adımı tamamla.</p></section>
          <Notice icon={Info}>Bu egzersiz mikrofon gerektirmez.</Notice>
          <Actions><Action icon={Check} onClick={finishLesson}>Egzersizi tamamla</Action></Actions>
        </>)}

      {screen === "summary" && <>
        <Header title="Egzersiz özeti" close onBack={() => setScreen(lessonOrigin)} />
        <SuccessArt />
        <Title className="centered" label="Pratik tamamlandı" title="Bir adım daha.">
          {lessonIndex === 1 ? "Nefes pratiğini" : "Pratiğini"} tamamladın. Kendi hızında devam edebilirsin.
        </Title>
        <CardRow icon={Wind} title={lesson.exercise} detail={lessonIndex === 1 ? "3 / 3 tur tamamlandı" : "1 / 1 egzersiz tamamlandı"} trailing={Check} />
        {nextLesson && <Notice icon={Map} title="Sıradaki ders açıldı">{nextLesson.title}</Notice>}
        <Actions>
          <Action onClick={() => nextLesson ? openLesson(lessonIndex + 1, "path") : setScreen("path")}>{nextLesson ? "Sonraki derse geç" : "Öğrenme yoluna dön"}</Action>
          <Action tone="outline" icon={RotateCw} onClick={() => setScreen("breathing")}>Tekrar et</Action>
        </Actions>
      </>}

      {assessment && <>
        <Header title="Başlangıç değerlendirmesi" badge={`${step} / 4`} onBack={backAssessment} />
        <div className="steps" role="progressbar" aria-label="Başlangıç değerlendirmesi" aria-valuenow={step} aria-valuemax={4}>
          {[1, 2, 3, 4].map((number) => <span key={number} className={number <= step ? "step-filled" : ""} />)}
        </div>
      </>}

      {screen === "goal" && <>
        <Title label="Hedef" title="Neyi prova etmek istersin?">Günlük hayatından bir konuşma durumu seç. Öneriyi bu hedefe göre hazırlayacağım.</Title>
        <fieldset className="choices"><legend className="sr-only">Konuşma hedefin</legend>{goals.map((item, index) =>
          <Choice key={item.name} name="hedef" value={String(index)} checked={goal === index} onChange={() => { setGoal(index); voice.discard(); }} icon={item.icon} title={item.name} description={item.description} />,
        )}</fieldset>
        <Notice icon={Info} title="Hedefin değişebilir">Daha sonra başka bir durum seçebilir veya doğrudan bir egzersize geçebilirsin.</Notice>
        <Actions><Action onClick={() => setScreen("reflection")}>Devam et</Action></Actions>
      </>}

      {screen === "reflection" && <>
        <Title label="Öz değerlendirme" title="Bu durum sana nasıl geliyor?">{goalData.reflection} Sana en yakın yanıtı seç.</Title>
        <Notice icon={goalData.icon} title={`Hedefin: ${goalData.name}`} />
        <fieldset className="choices"><legend className="sr-only">Sana en yakın yanıt</legend>{reflections.map(([name, description], index) =>
          <Choice key={name} name="oz-degerlendirme" value={String(index)} checked={reflection === index} onChange={() => setReflection(index)} title={name} description={description} />,
        )}</fieldset>
        <p className="footnote">Doğru veya yanlış yanıt yok. Bu seçim bir puana dönüşmez.</p>
        <Actions><Action onClick={() => setScreen("voice")}>Devam et</Action></Actions>
      </>}

      {screen === "voice" && <>
        <Title label="İsteğe bağlı" title="Kısa bir ses örneği ver">İstersen aşağıdaki cümleyi kendi hızında oku. Kayıt vermeden de önerini görebilirsin.</Title>
        <section className="dark-card quote-card"><Rings /><Tile icon={Mic} tone="dark-tile" /><p className="eyebrow">Okuma örneği</p><blockquote>“Merhaba, yarın için bir randevu almak istiyorum.”</blockquote></section>
        <Notice icon={LockKeyhole} title="Mikrofon ve gizlilik">İzin yalnızca kayıt başlatırken istenir. Örnek cihazında kalır; bu sürümde AI analizi yapılmaz.</Notice>
        {voice.error && <p className="inline-error" role="alert">{voice.error}</p>}
        <Actions>
          <Action icon={voice.status === "recording" ? Square : Mic} disabled={voice.status === "requesting"} onClick={() => voice.status === "recording" ? voice.stop() : void voice.start(() => setScreen("preview"))}>
            {voice.status === "recording" ? `Kaydı bitir · ${timeLabel(voice.seconds)}` : voice.status === "requesting" ? "Mikrofon izni bekleniyor…" : "Kayda başla"}
          </Action>
          <Action tone="outline" icon={null} onClick={() => { voice.discard(); setScreen("recommendation"); }}>Kayıt olmadan devam et</Action>
        </Actions>
      </>}

      {screen === "preview" && <>
        <Title label="Kayıt önizlemesi" title="Ses örneğini dinle">İstersen kaydını dinle veya yeniden al. Kaydı saklamak zorunda değilsin.</Title>
        {voice.sample ? <>
          <AudioPlayer key={voice.sample.url} {...voice.sample} />
          <Action tone="delete" icon={Trash2} onClick={voice.discard}>Kaydı sil</Action>
        </> : <div className="panel deleted-sample" role="status">Kayıt silindi. Önerini yine de görebilirsin.</div>}
        <Notice icon={Info} title="Öneri yanıtlarına dayanır">Bu sürüm ses örneğini analiz etmez. Kaydı silsen de önerini görebilirsin.</Notice>
        <Actions>
          <Action onClick={() => setScreen("recommendation")}>Öneriyi gör</Action>
          <Action tone="outline" icon={RotateCw} onClick={() => { voice.discard(); setScreen("voice"); }}>Yeniden kaydet</Action>
        </Actions>
      </>}

      {screen === "recommendation" && <>
        <Title label="Kişisel başlangıç" title="İlk egzersizin">{goalData.introduction}</Title>
        <section className="dark-card exercise-card recommendation-card">
          <Rings /><Tile icon={goalData.icon} tone="dark-tile" /><p className="eyebrow">Önerilen pratik</p>
          <h2>{goalData.exercise}</h2><p className="icon-line"><Info size={15} />2 dk · Yazılı prova · Mikrofon gerektirmez</p>
        </section>
        <section className="panel why-card">
          <h2>Bu egzersiz neden önerildi?</h2>
          <p>{goalData.name} hedefini seçtin ve {reflections[reflection][2]} belirttin. Bu prova, ilk selamı kendi hızında denemene alan açar.</p>
          <small className="icon-line"><Info size={14} />Yanıtlarına göre · Ses analizi kullanılmadı</small>
        </section>
        <p className="footnote">Bu bir pratik önerisi, seviye tespiti veya tanı değil.</p>
        <Actions>
          <Action onClick={() => openScenario(false)}>Egzersize başla</Action>
          <Action tone="outline" icon={null} onClick={() => setScreen("goal")}>Başka egzersiz seç</Action>
        </Actions>
      </>}

      {screen === "scenario" && <>
        <Header title={scenario.label} close onBack={() => setScreen(submitted || isCafe ? "home" : "recommendation")} />
        <Title label={isCafe ? "Günlük konuşma" : "Önerilen ilk egzersiz"} title={scenario.exercise}>{scenario.scene}</Title>
        <section className="dark-card quote-card scenario-quote">
          <p className="eyebrow icon-line">{isCafe ? <MessageSquare size={15} /> : <Phone size={15} />}{scenario.speaker}</p>
          <blockquote>“{submitted ? scenario.feedback : scenario.prompt}”</blockquote>
        </section>
        {submitted ? <div className="scenario-feedback" role="status">
          <CardRow icon={Check} title="Yanıtın gönderildi" detail={scenario.answers[answer]} trailing={null} />
          <p className="footnote">İlk adımı tamamladın. İstersen başka bir yanıtla tekrar deneyebilirsin.</p>
        </div> : <fieldset className="choices scenario-choices">
          <legend>Nasıl yanıt verirsin?</legend>
          {scenario.answers.map((text, index) => <Choice key={text} name="yanit" value={String(index)} checked={answer === index} onChange={() => setAnswer(index)} title={text} compact />)}
        </fieldset>}
        <Notice icon={Info}>Bu bir simülasyon. Mikrofon kapalı; gerçek arama yapılmaz.</Notice>
        <Actions>{submitted ? <>
          <Action onClick={() => setScreen("home")}>Günlüğe dön</Action>
          <Action tone="outline" icon={RotateCw} onClick={() => { setAnswer(0); setSubmitted(false); }}>Tekrar dene</Action>
        </> : <Action onClick={() => { saveEntry(scenario.exercise, isCafe ? 4 : 2); setSubmitted(true); }}>Yanıtı gönder</Action>}</Actions>
      </>}

      {screen === "history" && <>
        <Title label="Pratik günlüğü" title="Geçmiş">Kendi hızında attığın adımlar.</Title>
        {progress.entries.length ? <ul className="history-list">{progress.entries.map((entry) => <li key={entry.id}>
          <CardRow icon={Check} title={entry.title} detail={`${entryDate.format(entry.date)} · ${entry.minutes} dk`} trailing={null} />
        </li>)}</ul> : <section className="panel empty-card"><Tile icon={Clock3} /><h2>Henüz yeni pratik yok</h2><p>Tamamladığın egzersizleri burada görebilirsin.</p><Action onClick={() => setScreen("home")}>Günlük pratiğe dön</Action></section>}
      </>}

      {screen === "settings" && <>
        <Title label="Kendi ritmin" title="Ayarlar">Pratik hedefini kendine göre ayarla.</Title>
        <fieldset className="choices settings-choices">
          <legend>Haftalık hedef</legend>
          {[10, 15, 20, 30].map((target) => <Choice key={target} name="haftalik-hedef" value={String(target)} title={`${target} dakika`} compact checked={target === progress.target} onChange={() => updateProgress((value) => ({ ...value, target }))} />)}
        </fieldset>
        <Notice icon={LockKeyhole} title="Verilerin bu tarayıcıda kalır">Pratik geçmişin ve hedefin burada saklanır. Ses kaydı gönderilmez ve başlangıç akışından çıkınca silinir.</Notice>
      </>}
    </main>
    {activeTab && <Navigation active={activeTab} onChange={setScreen} />}
    <div className={`home-indicator${activeTab ? " with-tabs" : ""}`} aria-hidden="true"><span /></div>
  </div>;
}
