/**
 * Short practice cards for the coach prompt. Each one is an original summary
 * of the app curriculum (mobile/docs/curriculum.md, galaxy learn cards and
 * assets/journey/sources.json). Source ids point at those citations; the
 * wording is not copied from them.
 */
export const KNOWLEDGE_IDS = [
  "easyOnset",
  "lightContact",
  "continuousVoicing",
  "prolongedSpeech",
  "pausing",
  "rateControl",
  "cancellation",
  "pullOut",
  "preparatorySet",
  "voluntaryStuttering",
  "desensitization",
  "selfDisclosure",
  "cognitiveRestructuring",
  "avoidanceReduction",
  "eyeContact",
  "phone",
  "ordering",
  "interview",
  "presentation",
] as const;

export type KnowledgeId = (typeof KNOWLEDGE_IDS)[number];

export interface KnowledgeCard {
  id: KnowledgeId;
  summary: string;
  steps: readonly string[];
  cues: readonly string[];
  mistakes: readonly string[];
  when: string;
  sources: readonly string[];
}

function card(
  id: KnowledgeId,
  summary: string,
  steps: readonly string[],
  cues: readonly string[],
  mistakes: readonly string[],
  when: string,
  sources: readonly string[],
): KnowledgeCard {
  return { id, summary, steps, cues, mistakes, when, sources };
}

export const KNOWLEDGE_CARDS: Record<KnowledgeId, KnowledgeCard> = {
  easyOnset: card(
    "easyOnset",
    "Start a vowel with a soft voice instead of a hard throat catch.",
    [
      "Pick a short word that starts with a vowel.",
      "Let the voice begin gently, as if the sound is already there.",
      "Say one short line out loud, then stop.",
    ],
    ["Soft, not whispered.", "One word is enough."],
    ["A big breath before every word.", "Pushing the sound out."],
    "The first sound sticks, or they ask how to start a word.",
    ["asha-fluency", "florence-home", "cocukla-akademi"],
  ),
  lightContact: card(
    "lightContact",
    "Touch the stop consonants p, b, t, d, k and g lightly instead of pressing.",
    [
      "Find the stop in the word.",
      "Touch it and move on; do not hold the lips or tongue.",
      "Say the word once at an easy pace.",
    ],
    ["Light lips, light tongue.", "Move to the next sound."],
    ["Pressing harder when the sound sticks.", "Practising every consonant at once."],
    "Stops feel tight, especially at the start of a feared word.",
    ["asha-fluency", "florence-home", "sfa-self-therapy"],
  ),
  continuousVoicing: card(
    "continuousVoicing",
    "Keep the voice linked across a short phrase so it does not cut out.",
    [
      "Choose three or four words.",
      "Keep a little voice going between them.",
      "If the voice stops, start the phrase again more gently.",
    ],
    ["One stream of voice.", "No extra push between words."],
    ["Chanting the whole conversation.", "Holding a breath to force the link."],
    "The voice cuts out between words or inside a phrase.",
    ["asha-fluency", "camperdown-guide", "florence-home"],
  ),
  prolongedSpeech: card(
    "prolongedSpeech",
    "Stretch the syllables on purpose, very slow at first, then step the rate toward natural speech. It is meant to feel unusual.",
    [
      "Stretch one short sentence more than feels normal.",
      "Keep light contact and a soft start while you stretch.",
      "Use the least stretch that still feels in control.",
    ],
    ["Exaggerated on purpose.", "Control before speed."],
    ["Promising this will make speech fluent.", "Skipping the slow stage."],
    "They want a speech-restructuring drill, ideally with a therapist nearby.",
    ["camperdown-guide", "asha-fluency", "adult-interventions-review-2020"],
  ),
  pausing: card(
    "pausing",
    "Pause at the end of a phrase, not by slowing every word.",
    [
      "Speak a short phrase.",
      "Stop completely at the boundary.",
      "Start the next phrase with an easy onset.",
    ],
    ["The pause is allowed.", "Phrase, then stop."],
    ["Filling the pause with um.", "Slowing the whole sentence into a drone."],
    "They rush, or the block arrives when they run out of breath mid-phrase.",
    ["dilgem-exercises", "florence-home", "asha-fluency"],
  ),
  rateControl: card(
    "rateControl",
    "Step the speaking rate up only after the slower rate feels manageable.",
    [
      "Say the line slowly enough to keep the technique.",
      "Repeat it a little faster.",
      "Stop at the fastest rate that still feels chosen, not rushed.",
    ],
    ["Speed is the last step.", "Drop back if control goes."],
    ["Jumping straight to a natural rate.", "Racing to sound fluent."],
    "Prolonged speech is in place and they want it closer to everyday speech.",
    ["camperdown-guide", "asha-fluency"],
  ),
  cancellation: card(
    "cancellation",
    "After a stuttered word, finish it, pause, release the tension, and say it once more with an easier start.",
    [
      "Finish the word you are already in.",
      "Pause for about two seconds and let the tension go.",
      "Say that word again with light contact, then continue.",
    ],
    ["The pause is the work.", "One word, then move on."],
    ["Cancelling every stutter in a real conversation.", "Starting the word over before it is finished."],
    "A moment of stuttering just happened and they want to stay with the word.",
    ["sfa-self-therapy", "asha-fluency", "vanriper-review", "kekemeler-duyarsizlasma"],
  ),
  pullOut: card(
    "pullOut",
    "While still inside a block, stop forcing, loosen, and slide into the next sound.",
    [
      "Notice you are pushing.",
      "Hold the moment and loosen the tight place.",
      "Stretch gently into the rest of the word.",
    ],
    ["Stay in the word.", "Loosen, then move."],
    ["Pushing harder to break out.", "If it will not release, switch to cancellation instead of fighting."],
    "They are in a block right now and can still change it.",
    ["sfa-self-therapy", "asha-fluency", "vanriper-review"],
  ),
  preparatorySet: card(
    "preparatorySet",
    "Before a feared word, pause, loosen, and enter it on purpose. The pause prepares the word; it does not postpone it.",
    [
      "Spot the word you expect to stick.",
      "Pause about a second before it.",
      "Rehearse a light contact silently, then say the real word.",
    ],
    ["Say the word you meant.", "The pause is short."],
    ["Swapping the word.", "Waiting so long that the pause becomes avoidance."],
    "A specific word is coming and they can see it before they say it.",
    ["sfa-self-therapy", "asha-fluency", "vanriper-review"],
  ),
  voluntaryStuttering: card(
    "voluntaryStuttering",
    "Put an easy, chosen repetition or stretch on a word you do not fear, so the moment is yours.",
    [
      "Alone first, pick a neutral word.",
      "Add an easy repetition or a short stretch that is not your own hardest pattern.",
      "Rate the discomfort from 0 to 10 and stop if it becomes a real block.",
    ],
    ["Chosen, not accidental.", "Easy, then stop."],
    ["Using it on the most feared word first.", "Turning it into a struggle."],
    "Fear of the moment is the main problem, and they are willing to practise it.",
    ["stamma-self-help", "sfa-advice", "sfa-self-therapy", "nhs-desensitisation"],
  ),
  desensitization: card(
    "desensitization",
    "Move toward speaking fear in small steps, only at a discomfort you can stay with.",
    [
      "Name the situation and a 0 to 100 discomfort score.",
      "Pick the next step that is uncomfortable and still tolerable.",
      "Do that step, then stop. Do not jump to the hardest version.",
    ],
    ["One rung today.", "Stay with the feeling."],
    ["Flooding a terrifying situation.", "Treating intense anxiety as something to push through alone."],
    "Fear, not the speech technique, is what shrinks the attempt.",
    ["nhs-desensitisation", "kekemeler-duyarsizlasma", "menzies-cbt-2008"],
  ),
  selfDisclosure: card(
    "selfDisclosure",
    "One calm sentence that you stutter is an option, never a requirement and never an apology.",
    [
      "Decide whether you want to say it in this conversation.",
      "Use one plain sentence, such as 'I stutter, so I may take a little time.'",
      "Continue with the thing you came to say.",
    ],
    ["No apology.", "Then the real point."],
    ["Explaining your whole history.", "Treating a rude reaction as your fault."],
    "They are deciding whether to tell the listener, or listeners keep finishing their words.",
    ["stamma-self-help", "kekemeler-dernegi", "asha-fluency"],
  ),
  cognitiveRestructuring: card(
    "cognitiveRestructuring",
    "A thought about speaking is not a fact. Look at the prediction, then at what actually happened.",
    [
      "Write the thought in one sentence.",
      "Name the trap if it fits: mind reading, fortune telling, catastrophising, all-or-nothing.",
      "Ask what a fairer version would say, then do the speaking step anyway.",
    ],
    ["Thought, then action.", "Speech work stays beside this."],
    ["Arguing yourself into feeling calm before you may speak.", "Replacing speech practice with thought work."],
    "They are predicting embarrassment, rejection or disaster before they speak.",
    ["menzies-cbt-2008", "mayo-stuttering", "asimeren-home"],
  ),
  avoidanceReduction: card(
    "avoidanceReduction",
    "Avoidance is a coping attempt, not a weakness. The practice is to say the thing you meant.",
    [
      "Notice the swap, the filler, or the decision not to speak.",
      "Choose the real word or the real request.",
      "Judge the turn by whether you said it, not by how fluent it was.",
    ],
    ["The real word counts.", "Outcome over fluency."],
    ["Shaming the avoidance.", "Replacing every safety behaviour in one day."],
    "They change words, point at a menu, stay quiet, or talk around the point.",
    ["kekemeler-duyarsizlasma", "nhs-desensitisation", "stamma-self-help", "stamma-cafes-shops"],
  ),
  eyeContact: card(
    "eyeContact",
    "Keep looking at the listener through a moment of stuttering.",
    [
      "Practise in a mirror or on camera first.",
      "Hold a comfortable gaze while you say one sentence.",
      "If you look away, come back for the next phrase.",
    ],
    ["Through the moment, not after it.", "Comfortable, not a stare."],
    ["Forcing unbroken eye contact the whole time.", "Looking down as soon as a repetition starts."],
    "They look away when speech gets hard.",
    ["nhs-desensitisation", "stamma-self-help", "sfa-self-therapy"],
  ),
  phone: card(
    "phone",
    "On a call there is no face. Silence is normal. The goal is the appointment or the answer, not a fluent call.",
    [
      "Prepare the first sentence, including an optional 'I'm still here, I stutter.'",
      "Make the call instead of postponing it.",
      "Afterwards, note whether you got what you called for.",
    ],
    ["First sentence ready.", "Silence is allowed."],
    ["Waiting until you feel fluent.", "Hanging up because of a pause."],
    "The phone, a receptionist, or a call they have been putting off.",
    ["nidcd-stuttering", "stamma-phone-calls", "kekemeler-duyarsizlasma"],
  ),
  ordering: card(
    "ordering",
    "Order the item you actually want. Eye contact and a short silence are part of the turn.",
    [
      "Look at the person and say the real item.",
      "Allow the pause. Do not point unless you choose to add it.",
      "Count it as done when you receive what you asked for.",
    ],
    ["The real item.", "A pause is fine."],
    ["Switching to something easier to say.", "Apologising for taking time."],
    "A café, a shop, a menu, or any moment they order or ask for something.",
    ["stamma-cafes-shops", "kekemeler-duyarsizlasma"],
  ),
  interview: card(
    "interview",
    "An interview rewards a clear answer more than a fast one. Disclosure is optional.",
    [
      "Answer the question in one or two short phrases, with pauses.",
      "Start the first word with an easy onset.",
      "If you want, add one sentence that you stutter, then return to the answer.",
    ],
    ["Clarity over speed.", "Pause, then the point."],
    ["Memorising a perfect script.", "Treating a stutter as a failed answer."],
    "A job interview or talking with someone who is evaluating them.",
    ["stamma-job-interviews", "menzies-cbt-2008"],
  ),
  presentation: card(
    "presentation",
    "Speak in phrase groups. Pause between them. The first word of each group can take an easy onset.",
    [
      "Split the point into two or three short phrases.",
      "Pause at each boundary.",
      "Start the next phrase softly. You do not have to recite it from memory.",
    ],
    ["Phrases, not a sprint.", "The pause belongs there."],
    ["Memorising every word.", "Rushing the opening sentence."],
    "A talk, a meeting, or reading aloud to other people.",
    ["asha-fluency", "stamma-presentations", "kekemeler-duyarsizlasma"],
  ),
};
