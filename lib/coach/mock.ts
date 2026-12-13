import type { CoachRequest, CoachResponse, SceneQuestionsRequest } from "./schema";
import type { Locale, Scenario } from "./scenarios";
import { foldText } from "./text";

type Lines = Record<Locale, readonly string[]>;

/**
 * Scripted partner lines used when Grok is not configured or unavailable.
 * Each line answers a typical user turn and ends with one open question.
 */
const ROLEPLAY_LINES: Record<Scenario, Lines> = {
  cafe: {
    tr: [
      "Tabii, hemen hazırlıyorum. Sıcak mı olsun, soğuk mu? Boyu küçük, orta ya da büyük olarak seçebilirsiniz; hangisini istersiniz?",
      "Harika seçim. Bugün taze kurabiyemiz ve havuçlu kekimiz var; yanına bir şey ister misiniz?",
      "Not aldım. Burada mı içeceksiniz, yoksa paket mi yapalım?",
      "Tamamdır, toplam 145 lira. Kartla mı ödemek istersiniz, nakit mi?",
      "Siparişiniz birazdan hazır olacak. Bu arada, kahvenizi genelde nasıl içersiniz?",
    ],
    en: [
      "Sure, coming right up. Would you like it hot or iced, and in a small, medium or large?",
      "Great choice. We have fresh cookies and carrot cake today; would you like something with it?",
      "Got it. Is that for here or to go?",
      "All right, that's 6.50 in total. Would you like to pay by card or cash?",
      "Your order will be ready in a moment. By the way, how do you usually take your coffee?",
    ],
  },
  phone: {
    tr: [
      "Tabii, yardımcı olayım. Randevuyu hangi bölüm ya da hangi doktor için almak istersiniz?",
      "Bakıyorum hemen. Bu hafta perşembe 10.30 ya da cuma 15.00 boş görünüyor; hangisi size daha uygun?",
      "Randevunuzu not ettim. Randevudan bir gün önce size kısa mesajla hatırlatma gönderelim mi?",
      "Her şey hazır. Gelmeden önce sormak istediğiniz başka bir şey var mı?",
    ],
    en: [
      "Of course, I can help with that. Which department or doctor would you like the appointment with?",
      "Let me check. Thursday at 10:30 or Friday at 3 pm are free this week; which one works better for you?",
      "I've noted your appointment. Would you like a text reminder the day before?",
      "You're all set. Is there anything else you'd like to ask before your visit?",
    ],
  },
  interview: {
    tr: [
      "Teşekkürler, tanıştığımıza memnun oldum. Biraz kendinizden ve şu anki işinizden bahseder misiniz?",
      "İlginç. Bu pozisyona başvurmanızın en önemli nedeni nedir?",
      "Anlıyorum. Zorlandığınız bir iş durumunu ve onu nasıl çözdüğünüzü anlatabilir misiniz?",
      "Güzel bir örnek. Bir ekipte genelde nasıl bir rol üstlenirsiniz?",
      "Son olarak, sizin bize sormak istediğiniz bir şey var mı?",
    ],
    en: [
      "Thank you, nice to meet you. Could you tell me a little about yourself and your current role?",
      "Interesting. What made you apply for this position?",
      "I see. Can you describe a difficult situation at work and how you handled it?",
      "That's a good example. What role do you usually take on in a team?",
      "Finally, is there anything you'd like to ask us?",
    ],
  },
  introduction: {
    tr: [
      "Memnun oldum! Ben Deniz, pazarlama ekibindeyim. Sen hangi ekiptesin?",
      "Ne güzel. Buraya başlamadan önce neler yapıyordun?",
      "Kulağa ilginç geliyor. İş dışında en çok neyle vakit geçirmeyi seversin?",
      "Harika! Öğle arasında birlikte kahve içmeye ne dersin?",
    ],
    en: [
      "Nice to meet you! I'm Deniz from the marketing team. Which team are you on?",
      "Oh, nice. What were you doing before you started here?",
      "That sounds interesting. What do you like to do outside of work?",
      "Great! How about grabbing a coffee together at lunch?",
    ],
  },
  directions: {
    tr: [
      "Tabii, yardımcı olayım. Tam olarak nereye gitmek istiyorsunuz?",
      "Orası buraya yaklaşık on dakika. Yürüyerek mi gideceksiniz, yoksa otobüse mi bineceksiniz?",
      "O zaman bu caddeden düz gidin ve ikinci ışıktan sağa dönün. Sonrasını da tarif etmemi ister misiniz?",
      "Köşede büyük bir eczane göreceksiniz; gideceğiniz yer hemen yanında. Aradığınız başka bir yer var mı?",
    ],
    en: [
      "Sure, happy to help. Where exactly are you trying to go?",
      "It's about ten minutes from here. Are you walking or taking the bus?",
      "Then go straight down this street and turn right at the second traffic light. Would you like me to explain the rest of the way?",
      "You'll see a big pharmacy on the corner; the place is right next to it. Is there anywhere else you're looking for?",
    ],
  },
  presentation: {
    tr: [
      "Teşekkürler, çok net bir giriş oldu. Bu konuyu seçmenizin nedeni neydi?",
      "Bahsettiğiniz ikinci noktayı biraz daha açabilir misiniz?",
      "Bunun günlük hayatta nasıl işlediğine dair bir örnek verebilir misiniz?",
      "Çok faydalı oldu. Dinleyicilerin sunumunuzdan tek bir şeyi hatırlamasını isteseydiniz, bu ne olurdu?",
    ],
    en: [
      "Thank you, that was a clear introduction. Why did you choose this topic?",
      "Could you say a bit more about your second point?",
      "Could you give an example of how this works in everyday life?",
      "Very useful. If the audience remembered just one thing from your talk, what should it be?",
    ],
  },
  doctor: {
    tr: [
      "Geçmiş olsun. Bu şikâyet ne zamandır devam ediyor?",
      "Anladım. Gün içinde en çok ne zaman hissediyorsunuz, sabah mı akşam mı?",
      "Peki, bu durum günlük işlerinizi ya da uykunuzu etkiliyor mu?",
      "Not aldım. Muayeneden önce bana sormak istediğiniz başka bir şey var mı?",
    ],
    en: [
      "I'm sorry to hear that. How long has this been going on?",
      "I see. When do you notice it most during the day, in the morning or in the evening?",
      "And is it affecting your daily routine or your sleep?",
      "I've made a note of that. Is there anything else you'd like to ask me before the examination?",
    ],
  },
  smallTalk: {
    tr: [
      "Ne güzel! Bu hafta sonu ne yapmayı planlıyorsun?",
      "Kulağa keyifli geliyor. En son izlediğin ya da okuduğun güzel şey neydi?",
      "Bunu not edeyim! Hiç gitmediğin ama görmeyi çok istediğin bir yer var mı?",
      "Harika bir seçim. Oraya gitsen ilk ne yapardın?",
    ],
    en: [
      "Nice! What are you planning to do this weekend?",
      "Sounds fun. What's the last good thing you watched or read?",
      "I'll note that one! Is there a place you've never been to but would love to visit?",
      "Great choice. What would you do first if you went there?",
    ],
  },
  shopping: {
    tr: [
      "Hoş geldiniz! Bugün ne arıyorsunuz, kendiniz için mi yoksa hediye mi?",
      "Anladım. Hangi renkleri ya da tarzı daha çok seversiniz?",
      "Şu rafta size uyabilecek birkaç model var. Hangi bedeni denemek istersiniz?",
      "Kabinler hemen şurada. Denedikten sonra nasıl olduğunu bana söyler misiniz?",
    ],
    en: [
      "Welcome! What are you looking for today, something for yourself or a gift?",
      "I see. Which colours or styles do you usually like?",
      "We have a few models on this rack that might suit you. Which size would you like to try?",
      "The fitting rooms are just over there. Could you let me know how it fits after you try it?",
    ],
  },
  complaint: {
    tr: [
      "Yaşadığınız sorun için üzgünüm, hemen bakalım. Ürünü ne zaman aldınız ve sorun tam olarak ne?",
      "Anlıyorum, bu gerçekten can sıkıcı. Sorun ilk ne zaman ortaya çıktı?",
      "Bilgiler için teşekkürler. Ürünün değiştirilmesini mi yoksa para iadesini mi tercih edersiniz?",
      "Talebinizi kaydettim, en kısa sürede dönüş yapacağız. Sizin için yapabileceğim başka bir şey var mı?",
    ],
    en: [
      "I'm sorry about the trouble, let's sort it out. When did you buy the product, and what exactly is wrong?",
      "I understand, that's really frustrating. When did the problem first start?",
      "Thanks for the details. Would you prefer a replacement or a refund?",
      "I've logged your request and we'll get back to you soon. Is there anything else I can help you with?",
    ],
  },
};

const FREE_CHAT_LINES: Lines = {
  tr: [
    "Bunu duymak güzel. Biraz daha anlatır mısın, nasıl başladı?",
    "İlginç bir bakış açısı. Sence bunun en keyifli yanı ne?",
    "Anlıyorum. Bugün seni gülümseten küçük bir şey oldu mu?",
    "Güzel. Bu hafta kendine ayıracağın bir zaman olacak mı, o zaman ne yapmak istersin?",
  ],
  en: [
    "That's good to hear. Could you tell me a bit more about how it started?",
    "Interesting point of view. What do you enjoy most about it?",
    "I see. Did anything small make you smile today?",
    "Nice. Will you have some time for yourself this week, and what would you like to do with it?",
  ],
};

const OFF_TOPIC_LEAD: Record<Locale, string> = {
  tr: "Bu konuda yardımcı olamam ama pratiğimize devam edebiliriz.",
  en: "I can't help with that, but we can keep practising.",
};

const SCENE_LEAD: Record<Locale, string> = {
  tr: "Resim için üç yeni soru hazırladım. Birini seç ve yanıtını sesli anlat.",
  en: "Here are three new questions about the picture. Pick one and answer it out loud.",
};

const SCENE_QUESTIONS: Lines = {
  tr: [
    "Bu sahnedeki insanlar birbirine ne söylüyor olabilir? Aralarında geçen bir konuşmayı uydurup anlatır mısın?",
    "Bu andan hemen önce neler olmuş olabilir? Hikâyeyi baştan anlat.",
    "Bu sahnenin içinde olsaydın ne yapardın ve neler hissederdin?",
    "Resimdeki birini seç: Kim olabilir ve bugün nasıl bir gün geçiriyor?",
    "Bu sahneden bir saat sonra neler değişmiş olur? Ayrıntılarıyla anlat.",
    "Bu yer sana kendi hayatından hangi anıyı hatırlatıyor? Biraz anlatır mısın?",
  ],
  en: [
    "What might the people in this scene be saying to each other? Can you make up their conversation?",
    "What might have happened just before this moment? Tell the story from the beginning.",
    "If you were in this scene, what would you do and how would you feel?",
    "Pick one person in the picture: who might they be, and what kind of day are they having?",
    "What will have changed an hour after this scene? Describe it in detail.",
    "Which memory from your own life does this place remind you of? Tell me about it.",
  ],
};

function userTurns(request: CoachRequest): number {
  return request.messages.filter((message) => message.role === "user").length;
}

function pick(lines: readonly string[], turn: number): string {
  return lines[Math.max(0, turn - 1) % lines.length];
}

/** Stable 32-bit FNV-1a hash, so the same scene always gets the same set. */
function hash(text: string): number {
  let value = 0x811c9dc5;
  for (let i = 0; i < text.length; i++) {
    value ^= text.charCodeAt(i);
    value = Math.imul(value, 0x01000193);
  }
  return value >>> 0;
}

function partnerLine(request: CoachRequest): string {
  if (request.mode === "roleplay") {
    return pick(ROLEPLAY_LINES[request.scenario][request.locale], userTurns(request));
  }
  return pick(FREE_CHAT_LINES[request.locale], userTurns(request));
}

export function mockSceneQuestions(request: SceneQuestionsRequest): string[] {
  const pool = SCENE_QUESTIONS[request.locale];
  const existing = new Set(request.scene.prompts.map(foldText));
  const unused = pool.filter((question) => !existing.has(foldText(question)));
  const choices = unused.length >= 3 ? unused : pool;
  const start = hash(foldText(request.scene.alt)) % choices.length;
  return [0, 1, 2].map((offset) => choices[(start + offset) % choices.length]);
}

/** Deterministic reply for any valid request. */
export function mockReply(request: CoachRequest): CoachResponse {
  if (request.mode === "sceneQuestions") {
    return {
      reply: SCENE_LEAD[request.locale],
      source: "mock",
      questions: mockSceneQuestions(request),
    };
  }
  return { reply: partnerLine(request), source: "mock" };
}

/** Gentle refusal that steers back to the practice conversation. */
export function offTopicReply(request: CoachRequest): string {
  if (request.mode === "sceneQuestions") return OFF_TOPIC_LEAD[request.locale];
  return `${OFF_TOPIC_LEAD[request.locale]} ${partnerLine(request)}`;
}

export function sceneLead(locale: Locale): string {
  return SCENE_LEAD[locale];
}

/** Read-only view of every scripted line, for content checks. */
export const MOCK_SCRIPTS = {
  roleplay: ROLEPLAY_LINES,
  freeChat: FREE_CHAT_LINES,
  sceneQuestions: SCENE_QUESTIONS,
} as const;
