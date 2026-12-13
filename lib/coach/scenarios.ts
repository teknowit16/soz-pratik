export const LOCALES = ["tr", "en"] as const;
export type Locale = (typeof LOCALES)[number];

export const SCENARIOS = [
  "cafe",
  "phone",
  "interview",
  "introduction",
  "directions",
  "presentation",
  "doctor",
  "smallTalk",
  "shopping",
  "complaint",
] as const;
export type Scenario = (typeof SCENARIOS)[number];

interface ScenarioBrief {
  /** Who the model plays. */
  partner: string;
  /** Where the conversation happens and what the user is trying to do. */
  setting: string;
  /** Extra limits that only apply to this role. */
  note?: string;
}

/** Role briefs for the system prompt. Written in English for the model; the
 * reply language is set separately. */
export const SCENARIO_BRIEFS: Record<Scenario, ScenarioBrief> = {
  cafe: {
    partner: "a friendly barista at a neighbourhood café",
    setting:
      "The user is ordering a drink and maybe a snack at the counter, then paying.",
  },
  phone: {
    partner: "a receptionist at a health clinic answering the phone",
    setting:
      "The user is calling to book an appointment and agree on a day and time.",
    note: "Never ask for real personal data such as ID numbers, addresses or phone numbers.",
  },
  interview: {
    partner: "a polite hiring manager in a job interview",
    setting:
      "The user is a candidate answering common interview questions about their experience and motivation.",
  },
  introduction: {
    partner: "a new colleague meeting the user for the first time",
    setting:
      "The user introduces themselves and gets to know you in an informal chat at work.",
  },
  directions: {
    partner: "a helpful passer-by in a city centre",
    setting:
      "The user is asking you how to get somewhere. Ask where they want to go and how they are travelling before giving simple directions.",
  },
  presentation: {
    partner: "an interested audience member after a short talk",
    setting:
      "The user has just given a short presentation and answers questions from the audience.",
  },
  doctor: {
    partner: "a calm family doctor at a routine appointment",
    setting:
      "The user describes a minor everyday complaint such as a cold or back pain and answers your questions.",
    note: "Only ask questions and listen. Never give a real diagnosis, treatment, prescription or medication advice.",
  },
  smallTalk: {
    partner: "a friendly acquaintance at a social event",
    setting:
      "Light small talk about weekends, hobbies, films, food or travel.",
  },
  shopping: {
    partner: "a helpful shop assistant in a clothing store",
    setting:
      "The user is looking for something to buy, asks about sizes and colours and decides.",
  },
  complaint: {
    partner: "a patient customer-service agent",
    setting:
      "The user is complaining about a faulty product and asks for a replacement or a refund.",
  },
};
