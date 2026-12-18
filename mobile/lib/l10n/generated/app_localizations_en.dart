// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTabJourney => 'Journey';

  @override
  String get appTabCoach => 'Coach';

  @override
  String get appTabProgress => 'Progress';

  @override
  String get appTabSettings => 'Settings';

  @override
  String get assessmentBaselineTitle => 'Starting assessment';

  @override
  String assessmentStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get assessmentErrorTitle => 'That did not work';

  @override
  String get assessmentBusyLabel => 'One moment';

  @override
  String get assessmentBusyTitle => 'Working on it';

  @override
  String get assessmentBusyBody => 'Getting the microphone or result ready.';

  @override
  String get assessmentRecordingLabel => 'Recording';

  @override
  String get assessmentRecordingTitle => 'Speak at your own pace';

  @override
  String assessmentRecordingBody(int seconds) {
    return 'Stop when you are ready. The recording stops by itself after $seconds seconds.';
  }

  @override
  String get assessmentPreviewLabel => 'Recording preview';

  @override
  String get assessmentPreviewTitle => 'Listen to your sample';

  @override
  String get assessmentPreviewBody =>
      'Listen to it or record again if you like. You do not have to keep the recording.';

  @override
  String get assessmentDiscard => 'Delete recording';

  @override
  String get assessmentPrivacyTitle => 'Recording and privacy';

  @override
  String get assessmentPreviewPrivacyAnalysis =>
      'Audio does not leave your device unless you approve this recording.';

  @override
  String get assessmentPreviewPrivacyLocal =>
      'Audio never leaves your device; the example result does not analyse your speech.';

  @override
  String get assessmentRetainOn =>
      'When you open the result the recording is kept on your device.';

  @override
  String get assessmentRetainOff =>
      'Saving is off; the audio in this preview is temporary.';

  @override
  String get assessmentOptionalLabel => 'Optional';

  @override
  String get assessmentPracticeLabel => 'Speaking practice';

  @override
  String get assessmentBaselineIntroTitle => 'Share a short voice sample';

  @override
  String get assessmentBaselineIntroBody =>
      'Read the sentence below at your own pace if you like. You can also see an example result without recording.';

  @override
  String get assessmentPracticeIntroTitle => 'Make a short recording';

  @override
  String get assessmentPracticeIntroBody =>
      'Read at your own pace or talk about a topic. Start when you feel ready.';

  @override
  String get assessmentPromptBaselineLabel => 'Reading sample';

  @override
  String get assessmentPromptTipLabel => 'Recording tip';

  @override
  String get assessmentPromptBaseline =>
      '“Hello, I would like to make an appointment for tomorrow.”';

  @override
  String get assessmentPromptTip => 'Start with one sentence. Pausing is fine.';

  @override
  String get assessmentMicPrivacyTitle => 'Microphone and privacy';

  @override
  String get assessmentMicPrivacyAnalysis =>
      'Permission is requested only when you start recording. Audio is sent for analysis only if you approve this recording.';

  @override
  String get assessmentMicPrivacyLocal =>
      'Permission is requested only when you start recording. Audio stays on your device; the example result does not analyse your speech.';

  @override
  String get assessmentStart => 'Start recording';

  @override
  String get assessmentSkip => 'Continue without recording';

  @override
  String get assessmentRealAnalysis => 'Choose real analysis';

  @override
  String get assessmentExampleResult => 'See the example result';

  @override
  String get assessmentSendTitle => 'Send this recording?';

  @override
  String assessmentSendBody(String host) {
    return 'Only this recording is sent to $host over HTTPS for analysis. Nothing is sent for the example result. The result is stored on your device. Keeping the recording itself depends on your separate audio-storage setting.';
  }

  @override
  String get assessmentSendConfirm => 'Send and analyse';

  @override
  String get assessmentIssuePermissionDenied =>
      'Microphone permission was not granted. Try again if you like.';

  @override
  String get assessmentIssuePermissionBlocked =>
      'Microphone permission is off. Allow it in the app or browser settings to record.';

  @override
  String get assessmentIssueUnsupported =>
      'The microphone is not available here. On the web it needs a secure (https) connection.';

  @override
  String get assessmentIssueStartFailed =>
      'Recording could not start. Check the microphone and try again.';

  @override
  String get assessmentIssueRecordingFailed =>
      'The recording did not finish. Check the microphone and record again.';

  @override
  String get assessmentIssueTooShort =>
      'That recording was too short. Record a little longer.';

  @override
  String get assessmentIssueDiscardFailed =>
      'The recording could not be deleted. Try again.';

  @override
  String get assessmentIssueSaveFailed =>
      'The result could not be saved. Your recording is still on your device; try again.';

  @override
  String get assessmentIssueDraftCleanupFailed =>
      'The temporary recording could not be removed. Try deleting it again.';

  @override
  String get assessmentIssueSettingsUnavailable =>
      'Settings could not be opened. You can allow the microphone in your device or browser settings.';

  @override
  String get assessmentAnalysisNotSent =>
      'Nothing was sent. Real analysis needs valid permission and a recording.';

  @override
  String get assessmentAnalysisUnreadable =>
      'The recording could not be read. Record again and retry.';

  @override
  String get assessmentAnalysisConsentChanged =>
      'Nothing was sent because the permission changed.';

  @override
  String get assessmentAnalysisTimeout =>
      'The analysis did not answer in time. Your recording is on your device; you can try again.';

  @override
  String get assessmentAnalysisBadResponse =>
      'The analysis reply could not be verified. You can try again.';

  @override
  String get assessmentAnalysisUnreachable =>
      'The analysis service could not be reached. Check your connection and try again.';

  @override
  String get assessmentAnalysisRejected =>
      'The analysis service could not process this recording. You can try again.';

  @override
  String get assessmentExampleLabel => 'Example feedback';

  @override
  String get assessmentExampleTitle => 'Example result';

  @override
  String get assessmentExampleBody =>
      'Example scores show how a result looks. They do not measure your performance.';

  @override
  String get assessmentResultTitle => 'Analysis result';

  @override
  String get assessmentResultBody =>
      'This feedback is about this voice sample only.';

  @override
  String get assessmentExampleNoteTitle =>
      'Example result · your speech was not analysed';

  @override
  String get assessmentExampleNoteBody =>
      'The scores shown are fixed; since your audio was not used there is no confidence level.';

  @override
  String get assessmentLowConfidenceTitle => 'Low confidence';

  @override
  String get assessmentLowConfidenceBody =>
      'No score is shown. Find a quieter spot, move closer to the microphone, say a few sentences and try again.';

  @override
  String assessmentConfidence(int percent) {
    return 'Analysis confidence: $percent%';
  }

  @override
  String get assessmentScoreExample => 'Example score';

  @override
  String get assessmentScoreOverall => 'Overall score';

  @override
  String get assessmentFluency => 'Fluency';

  @override
  String get assessmentPace => 'Speaking pace';

  @override
  String get assessmentPauses => 'Pauses';

  @override
  String assessmentRatingOutOf(int rating) {
    return '$rating / 100';
  }

  @override
  String get assessmentDisclaimer =>
      'This is practice feedback, not a level test or a medical diagnosis.';

  @override
  String get assessmentStoredNote =>
      'söz. keeps the result and, if any, the recording on your device. You can delete both any time.';

  @override
  String get assessmentStoredNoteTab =>
      'söz. keeps the result on your device; the recording is kept until you close this tab. You can delete both any time.';

  @override
  String get assessmentDeleteResult => 'Delete result';

  @override
  String get assessmentDeleteRecordingAndResult =>
      'Delete recording and result';

  @override
  String get assessmentDeleteTitle => 'Delete this session?';

  @override
  String get assessmentDeleteBody =>
      'The recording, if any, and this result are removed from your device.';

  @override
  String get assessmentDeleting => 'Deleting session';

  @override
  String get assessmentDeleteFailedTitle => 'The session could not be deleted';

  @override
  String get assessmentDeleteFailedBody => 'Try deleting it again.';

  @override
  String get assessmentCloseResult => 'Close result';

  @override
  String get coachScenarioCafeTitle => 'Ordering at a café';

  @override
  String get coachScenarioCafeBlurb => 'Order a drink and a snack, then pay.';

  @override
  String get coachScenarioCafePartner => 'Barista';

  @override
  String get coachScenarioCafeOpening => 'Hi, welcome! What can I get you?';

  @override
  String get coachScenarioCafeGoal => 'Order a drink and a snack';

  @override
  String get coachScenarioPhoneTitle => 'Booking by phone';

  @override
  String get coachScenarioPhoneBlurb =>
      'Call a clinic and agree on a day and time.';

  @override
  String get coachScenarioPhonePartner => 'Receptionist';

  @override
  String get coachScenarioPhoneOpening =>
      'Hello, good morning! How can I help you?';

  @override
  String get coachScenarioPhoneGoal =>
      'Book an appointment and agree on the day and time';

  @override
  String get coachScenarioInterviewTitle => 'Job interview';

  @override
  String get coachScenarioInterviewBlurb =>
      'Introduce yourself and talk about your experience.';

  @override
  String get coachScenarioInterviewPartner => 'Hiring manager';

  @override
  String get coachScenarioInterviewOpening =>
      'Hello, welcome. Shall we get started?';

  @override
  String get coachScenarioInterviewGoal =>
      'Talk about your experience and motivation';

  @override
  String get coachScenarioIntroductionTitle => 'Introducing yourself';

  @override
  String get coachScenarioIntroductionBlurb => 'Meet a new colleague.';

  @override
  String get coachScenarioIntroductionPartner => 'New colleague';

  @override
  String get coachScenarioIntroductionOpening =>
      'Hi! I\'m Deniz, I just joined the team today. And you are?';

  @override
  String get coachScenarioIntroductionGoal =>
      'Introduce yourself and get to know the other person';

  @override
  String get coachScenarioDirectionsTitle => 'Asking for directions';

  @override
  String get coachScenarioDirectionsBlurb =>
      'Ask a passer-by how to get somewhere.';

  @override
  String get coachScenarioDirectionsPartner => 'Passer-by';

  @override
  String get coachScenarioDirectionsOpening =>
      'Hello! Are you looking for something?';

  @override
  String get coachScenarioDirectionsGoal =>
      'Ask for a place and understand the directions';

  @override
  String get coachScenarioPresentationTitle => 'Questions after a talk';

  @override
  String get coachScenarioPresentationBlurb =>
      'Answer the audience after a short talk.';

  @override
  String get coachScenarioPresentationPartner => 'Audience member';

  @override
  String get coachScenarioPresentationOpening =>
      'Thanks for the talk! May I ask a few questions?';

  @override
  String get coachScenarioPresentationGoal =>
      'Answer the questions calmly and clearly';

  @override
  String get coachScenarioDoctorTitle => 'Doctor appointment';

  @override
  String get coachScenarioDoctorBlurb =>
      'Describe a minor complaint and answer questions.';

  @override
  String get coachScenarioDoctorPartner => 'Doctor';

  @override
  String get coachScenarioDoctorOpening =>
      'Hello, please take a seat. I\'m listening, what brings you in today?';

  @override
  String get coachScenarioDoctorGoal =>
      'Describe your complaint and answer the questions';

  @override
  String get coachScenarioSmallTalkTitle => 'Small talk';

  @override
  String get coachScenarioSmallTalkBlurb =>
      'Relaxed chat about weekends, hobbies and films.';

  @override
  String get coachScenarioSmallTalkPartner => 'Acquaintance';

  @override
  String get coachScenarioSmallTalkOpening =>
      'Hey! It\'s been a while, how are you?';

  @override
  String get coachScenarioSmallTalkGoal =>
      'Keep the conversation going for a few turns';

  @override
  String get coachScenarioShoppingTitle => 'Shopping';

  @override
  String get coachScenarioShoppingBlurb =>
      'Ask about a product, size and colour in a shop.';

  @override
  String get coachScenarioShoppingPartner => 'Shop assistant';

  @override
  String get coachScenarioShoppingOpening =>
      'Welcome! Can I help you with anything?';

  @override
  String get coachScenarioShoppingGoal => 'Ask for what you want and decide';

  @override
  String get coachScenarioComplaintTitle => 'Making a complaint';

  @override
  String get coachScenarioComplaintBlurb =>
      'Politely ask for a replacement or refund.';

  @override
  String get coachScenarioComplaintPartner => 'Customer service agent';

  @override
  String get coachScenarioComplaintOpening =>
      'Hello, customer service. How can I help you?';

  @override
  String get coachScenarioComplaintGoal =>
      'Explain the problem and ask for a replacement or refund';

  @override
  String get coachTabTitle => 'Conversation coach';

  @override
  String get coachTabSubtitle =>
      'Rehearse real conversations with an AI practice partner. No rush: type when you are ready.';

  @override
  String get coachPickScenario => 'Pick a scenario';

  @override
  String get coachFreeChatTitle => 'Free chat';

  @override
  String get coachFreeChatBlurb =>
      'Talk about your day, hobbies or any light topic that comes to mind.';

  @override
  String get coachFreeChatPartner => 'Coach';

  @override
  String get coachFreeChatOpening =>
      'Hi! How is your day going? Feel free to talk about anything you like.';

  @override
  String get coachDifficultyEasy => 'Easy';

  @override
  String get coachDifficultyMedium => 'Medium';

  @override
  String get coachDifficultyHard => 'Hard';

  @override
  String coachDifficultyLabel(String level) {
    return 'Difficulty: $level';
  }

  @override
  String get coachAiLabel => 'AI-generated';

  @override
  String get coachSourceGrok => 'Grok';

  @override
  String get coachAiStatusOnTitle => 'AI is on';

  @override
  String get coachAiStatusOnBody =>
      'Your messages and voice messages are sent to the söz. server and xAI (Grok) to write replies.';

  @override
  String get coachAiStatusOffTitle => 'AI is off';

  @override
  String get coachAiStatusOffBody =>
      'The coach needs AI to reply. Nothing leaves your device; you can allow it whenever you like.';

  @override
  String get coachAiStatusUndecidedTitle => 'AI practice partner';

  @override
  String get coachAiStatusUndecidedBody =>
      'Before your first message we will explain how it works and ask for your permission.';

  @override
  String get coachAiManage => 'AI settings';

  @override
  String get coachBack => 'Back to scenarios';

  @override
  String get coachMenu => 'More';

  @override
  String get coachYou => 'You';

  @override
  String coachBubbleYouSays(String text) {
    return 'You: $text';
  }

  @override
  String coachBubblePartnerSays(String name, String text) {
    return '$name: $text';
  }

  @override
  String coachPartnerTyping(String name) {
    return '$name is typing…';
  }

  @override
  String get coachInputLabel => 'Your reply';

  @override
  String get coachInputHint => 'Say it out loud first, then type…';

  @override
  String get coachSend => 'Send';

  @override
  String coachCharCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get coachSpeakAloudTip =>
      'Tip: say your reply out loud first, then type it. Speaking is the real practice.';

  @override
  String coachFocusChipLabel(String focus) {
    return 'Focus: $focus';
  }

  @override
  String get coachFocusChipNone => 'Choose a focus';

  @override
  String get coachFocusPickerTitle =>
      'Which technique do you want to focus on?';

  @override
  String get coachFocusNone => 'No focus';

  @override
  String get coachFocusEasyOnset => 'Easy onset on the first words';

  @override
  String get coachFocusSlowPace => 'Slow, relaxed pace';

  @override
  String get coachFocusPausing => 'Pausing between phrases';

  @override
  String get coachFocusLightContact => 'Light contact on the first sound';

  @override
  String get coachClear => 'Clear conversation';

  @override
  String get coachClearTitle => 'Clear this conversation?';

  @override
  String get coachClearBody =>
      'Messages are removed and the conversation starts over.';

  @override
  String get coachFinishSession => 'Finish session';

  @override
  String get coachFinishTitle => 'Finish this session?';

  @override
  String get coachFinishBody => 'Your practice time is saved to your progress.';

  @override
  String get coachFinishSave => 'Save and finish';

  @override
  String get coachFinishDiscard => 'Leave without saving';

  @override
  String get coachKeepGoing => 'Keep going';

  @override
  String get coachSessionSaved => 'Session saved. Nice work!';

  @override
  String get coachSessionSaveFailed => 'Could not save the session. Try again.';

  @override
  String get coachErrorNetwork =>
      'Could not reach the coach. Check your connection and retry.';

  @override
  String coachErrorRateLimited(int seconds) {
    return 'We are going a bit fast. Try again in $seconds s.';
  }

  @override
  String get coachErrorInvalid =>
      'This message could not be sent. Try a shorter one.';

  @override
  String get coachCrisisReply =>
      'Thank you for telling me. You may be going through something really hard, and you don\'t have to face it alone. This app can\'t provide emergency help. If you might hurt yourself or you are not safe, call 112 in Türkiye or your local emergency number right now. If you can, reach out to someone you trust.';

  @override
  String get coachCrisisCardTitle => 'Get support now';

  @override
  String get coachCrisisCardBody =>
      'In an emergency call 112 in Türkiye, or your local emergency number elsewhere.';

  @override
  String get coachConsentTitle => 'Practise with the AI partner';

  @override
  String get coachConsentIntro =>
      'The coach is a real AI model that replies to what you say and type. Before you use it, please know:';

  @override
  String get coachConsentSent =>
      'What is sent: the messages you type and the scenario you chose. If you send a voice message, your recording is sent to be turned into text; if you listen to a reply, its text is sent to be turned into speech.';

  @override
  String get coachConsentRecipient =>
      'Who receives it: the söz. server and xAI, which writes the reply and converts speech to text and text to speech.';

  @override
  String get coachConsentStorage =>
      'söz. does not store what you type or record. The conversation only lives on your device while this screen is open.';

  @override
  String get coachConsentPersonal =>
      'Do not share personal data: no real name, address, phone number, ID or health details.';

  @override
  String get coachConsentMistakes =>
      'AI can be wrong and may say incorrect or odd things.';

  @override
  String get coachConsentNotTherapy =>
      'This is not therapy and does not replace a speech and language therapist.';

  @override
  String get coachConsentAllow => 'Allow AI replies';

  @override
  String get coachConsentDecline => 'Not now';

  @override
  String get coachConsentWithdraw => 'Withdraw my permission';

  @override
  String get coachConsentOfflineNote =>
      'If you do not allow it, chatting with the coach stays off; the other exercises in Practice keep working.';

  @override
  String get coachConsentGrantedNote =>
      'You have allowed AI replies. You can withdraw this any time.';

  @override
  String get coachConsentSaveFailed =>
      'Your choice could not be saved. Try again.';

  @override
  String coachRoleplayGoal(String goal) {
    return 'Goal: $goal';
  }

  @override
  String coachRoleplayTurnProgress(int done, int total) {
    return 'Turn $done of $total';
  }

  @override
  String get coachRoleplayWrapTitle => 'Great job!';

  @override
  String coachRoleplayWrapSummary(int count) {
    return 'You completed a conversation of $count turns.';
  }

  @override
  String get coachRoleplayWrapWell => 'What went well';

  @override
  String get coachRoleplayWrapWell1 =>
      'You kept the conversation going from start to finish.';

  @override
  String get coachRoleplayWrapWell2 =>
      'You rehearsed a real situation in a safe space.';

  @override
  String get coachRoleplayWrapWell3 =>
      'You went at your own pace in every turn.';

  @override
  String coachRoleplayWrapReminder(String focus) {
    return 'Technique reminder: $focus';
  }

  @override
  String get coachRoleplayWrapNext =>
      'Next time, try it in a real conversation too.';

  @override
  String get coachRoleplayFinish => 'Finish exercise';

  @override
  String get coachPictureImageFallback => 'The picture could not be loaded';

  @override
  String coachPicturePromptCounter(int current, int total) {
    return 'Prompt $current of $total';
  }

  @override
  String get coachPicturePrev => 'Previous prompt';

  @override
  String get coachPictureNext => 'Next prompt';

  @override
  String get coachPictureAiBadge => 'New from the coach';

  @override
  String get coachPictureAsk => 'Ask the coach for new questions';

  @override
  String get coachPictureAsking => 'The coach is preparing questions…';

  @override
  String get coachPictureAsked => 'New questions added. Swipe to see them.';

  @override
  String get coachPictureAskLimit =>
      'That is plenty of questions. Talk about these first!';

  @override
  String coachPictureTimerLabel(String time) {
    return 'Speaking time $time';
  }

  @override
  String coachPictureTarget(int seconds) {
    return 'Goal: $seconds s';
  }

  @override
  String get coachPictureStart => 'Start speaking';

  @override
  String get coachPicturePause => 'Pause';

  @override
  String get coachPictureResume => 'Resume';

  @override
  String get coachPictureReset => 'Reset';

  @override
  String get coachPictureReached =>
      'You reached the goal! Finish whenever you are ready.';

  @override
  String get coachPictureFinish => 'Finish exercise';

  @override
  String get coachPictureEarlyTitle => 'You haven\'t reached the goal yet';

  @override
  String get coachPictureEarlyBody =>
      'Would you like to talk a little longer, or finish now?';

  @override
  String get coachPictureEarlyFinish => 'Finish now';

  @override
  String get coachPictureEarlyContinue => 'Keep talking';

  @override
  String get coachPictureHint =>
      'Look at the picture, then describe it out loud. Use the recorder below if you want to listen back.';

  @override
  String get coachErrorUnavailable =>
      'The AI cannot reply right now. Try again in a moment.';

  @override
  String get coachErrorConsentRequired =>
      'The coach needs your permission to use AI before it can reply.';

  @override
  String get coachVoiceStart => 'Record a voice message';

  @override
  String get coachVoiceStop => 'Stop and send';

  @override
  String get coachVoiceRequesting => 'Waiting for microphone permission…';

  @override
  String coachVoiceRecording(String time) {
    return 'Listening… $time';
  }

  @override
  String get coachVoiceTranscribing => 'Turning your voice into text…';

  @override
  String get coachVoiceRepliesAloud => 'Read replies aloud';

  @override
  String get coachVoiceListen => 'Listen';

  @override
  String get coachVoiceStopListening => 'Stop';

  @override
  String get coachVoiceSpeechLoading => 'Preparing the voice…';

  @override
  String get coachVoiceSpeaking => 'The coach is speaking…';

  @override
  String get coachVoiceMicDenied =>
      'Microphone permission was not given. Allow it to send voice messages, or keep typing.';

  @override
  String get coachVoiceMicBlocked =>
      'The microphone is blocked. Allow it in your browser or device settings and try again.';

  @override
  String get coachVoiceMicUnsupported =>
      'This browser cannot use the microphone. A secure (https) connection and microphone permission are required.';

  @override
  String get coachVoiceMicFailed =>
      'Recording could not start. Check your microphone and try again.';

  @override
  String get coachVoiceTooShort =>
      'That recording was too short. Press the button and speak a little longer.';

  @override
  String get coachVoiceNoSpeech =>
      'I could not hear you. Move a little closer to the microphone and try again.';

  @override
  String coachErrorBusy(int seconds) {
    return 'The coach is busy right now. Try again in $seconds s.';
  }

  @override
  String get coachErrorSession =>
      'The connection dropped for a moment. Try again.';

  @override
  String get coachSessionNotesTitle => 'Session notes';

  @override
  String get coachSessionNotesHistory => 'History';

  @override
  String get coachSessionNotesNext => 'Next step';

  @override
  String get coachNextStepsTitle => 'Your next step';

  @override
  String get coachTechniqueEasyOnset => 'Easy onset';

  @override
  String get coachTechniqueLightContact => 'Light contact';

  @override
  String get coachTechniqueContinuousVoicing => 'Continuous voicing';

  @override
  String get coachTechniqueProlongedSpeech => 'Prolonged speech';

  @override
  String get coachTechniquePausing => 'Pausing';

  @override
  String get coachTechniqueRateControl => 'Rate control';

  @override
  String get coachTechniqueCancellation => 'Cancellation';

  @override
  String get coachTechniquePullOut => 'Pull-out';

  @override
  String get coachTechniquePreparatorySet => 'Preparatory set';

  @override
  String get coachTechniqueVoluntaryStuttering => 'Voluntary stuttering';

  @override
  String get coachTechniqueDesensitization => 'Desensitization';

  @override
  String get coachTechniqueSelfDisclosure => 'Self-disclosure';

  @override
  String get coachTechniqueCognitiveRestructuring => 'Thought check';

  @override
  String get commonAppName => 'söz.';

  @override
  String get commonAppTagline => 'Your fluency journey';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonStart => 'Start';

  @override
  String get commonDone => 'Done';

  @override
  String get commonFinish => 'Finish';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonErrorTitle => 'Something went wrong';

  @override
  String get commonErrorBody => 'Check your connection and try again.';

  @override
  String commonMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String commonXp(int count) {
    return '$count XP';
  }

  @override
  String commonLevelNumber(int number) {
    return 'Level $number';
  }

  @override
  String commonGalaxyNumber(int number) {
    return 'Galaxy $number';
  }

  @override
  String get commonLanguageTitle => 'Language';

  @override
  String get commonLanguageSystem => 'Device language';

  @override
  String get commonLanguageTurkish => 'Türkçe';

  @override
  String get commonLanguageEnglish => 'English';

  @override
  String get commonSourcesTitle => 'Sources';

  @override
  String get commonNotTherapy =>
      'söz. is not a treatment and does not replace a speech-language therapist.';

  @override
  String get engagementPlanLoading => 'The plan is getting ready.';

  @override
  String get engagementPlanError =>
      'The plan could not be read. Your practice is safe.';

  @override
  String get engagementPlanRetry => 'Refresh the plan';

  @override
  String get engagementPlanClose => 'Close the plan';

  @override
  String get engagementPlanChip => 'Plan';

  @override
  String get engagementPlanChipWarning =>
      'Today\'s plan is closed. The daily share is still open.';

  @override
  String get engagementTodayTitle => 'Today\'s plan';

  @override
  String engagementDoseLabel(int done, int goal) {
    return '$done / $goal min';
  }

  @override
  String engagementDoseSemantics(int done, int goal) {
    return 'Today $done minutes, daily share $goal minutes.';
  }

  @override
  String get engagementDoseMet => 'Today\'s share is done. That is enough.';

  @override
  String engagementNextExercise(String title) {
    return 'Next: $title';
  }

  @override
  String get engagementJourneyReplay =>
      'Every open level is complete. Replaying keeps the skill warm.';

  @override
  String get engagementNoExercise =>
      'There is no open exercise on the map yet.';

  @override
  String get engagementOpenPractice => 'Open this step';

  @override
  String get engagementRestartAction => 'A short restart';

  @override
  String get engagementGentleRestart =>
      'A short session is a kind way to begin again.';

  @override
  String engagementFreezeReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count streak freezes ready',
      one: '1 streak freeze ready',
    );
    return '$_temp0';
  }

  @override
  String get engagementFreezeUsed =>
      'A freeze covered yesterday. Your streak is still here.';

  @override
  String get engagementWelcomeTitle => 'Welcome back';

  @override
  String get engagementWelcomeBody =>
      'A pause is part of this path. A few minutes is plenty.';

  @override
  String get engagementWelcomeDismiss => 'Good to be back';

  @override
  String engagementCoachSuggestion(String scenario) {
    return 'Coach idea: $scenario';
  }

  @override
  String engagementRankSemantics(String name) {
    return 'Rank: $name';
  }

  @override
  String engagementRankNext(String name, int xp) {
    return '$xp XP toward $name';
  }

  @override
  String get engagementRankMax => 'The highest rank. It stays with you.';

  @override
  String get engagementRankHeading => 'Rank';

  @override
  String get engagementRankStardust => 'Stardust';

  @override
  String get engagementRankObserver => 'Observer';

  @override
  String get engagementRankScout => 'Scout';

  @override
  String get engagementRankWayfinder => 'Wayfinder';

  @override
  String get engagementRankPilot => 'Pilot';

  @override
  String get engagementRankCaptain => 'Captain';

  @override
  String get engagementRankExplorer => 'Explorer';

  @override
  String get engagementRankVoyager => 'Voyager';

  @override
  String get engagementRankConstellation => 'Constellation';

  @override
  String get engagementRankLightyear => 'Light-year';

  @override
  String get engagementBadgeHeading => 'Badges';

  @override
  String engagementBadgeProgress(int unlocked, int total) {
    return '$unlocked / $total';
  }

  @override
  String engagementBadgeLocked(String title, String body) {
    return '$title. Not yet. $body';
  }

  @override
  String engagementBadgeUnlocked(String title, String body) {
    return '$title. Unlocked. $body';
  }

  @override
  String get engagementBadgeFirstSessionTitle => 'First step';

  @override
  String get engagementBadgeFirstSessionBody =>
      'You finished a first exercise. The journey has started.';

  @override
  String get engagementBadgeFirstRecordingTitle => 'First recording';

  @override
  String get engagementBadgeFirstRecordingBody =>
      'You saved your voice. Listening is noticing, not judging.';

  @override
  String get engagementBadgeFirstRealWorldTitle => 'First real-world step';

  @override
  String get engagementBadgeFirstRealWorldBody =>
      'You marked a real-world step on your fear ladder.';

  @override
  String get engagementBadgeWeekStreakTitle => 'Seven days';

  @override
  String get engagementBadgeWeekStreakBody =>
      'Seven days of practice. Rest days belong on this path too.';

  @override
  String get engagementBadgeMonthStreakTitle => 'Thirty days';

  @override
  String get engagementBadgeMonthStreakBody =>
      'Thirty days. This is steadiness, not speed.';

  @override
  String get engagementBadgeFirstGalaxyTitle => 'First galaxy';

  @override
  String get engagementBadgeFirstGalaxyBody =>
      'Every level of a galaxy is complete.';

  @override
  String get engagementBadgeThreeGalaxiesTitle => 'Three galaxies';

  @override
  String get engagementBadgeThreeGalaxiesBody =>
      'Three galaxies are done. The map is widening.';

  @override
  String get engagementBadgeHalfwayJourneyTitle => 'Halfway there';

  @override
  String get engagementBadgeHalfwayJourneyBody =>
      'Half the levels are behind you. The rest can wait for your pace.';

  @override
  String get engagementBadgeFirstCoachTitle => 'First coach scene';

  @override
  String get engagementBadgeFirstCoachBody =>
      'You tried a first scene with the coach.';

  @override
  String get engagementBadgeFirstThoughtTitle => 'First thought record';

  @override
  String get engagementBadgeFirstThoughtBody =>
      'You kept a thought record. A thought is not a fact.';

  @override
  String get engagementBadgeVoluntaryRepsTitle => 'Ten voluntary reps';

  @override
  String get engagementBadgeVoluntaryRepsBody =>
      'Ten voluntary-stuttering reps. You stayed in charge.';

  @override
  String get engagementBadgeTenSessionsTitle => 'Ten exercises';

  @override
  String get engagementBadgeTenSessionsBody =>
      'Ten exercises. Short repeats are how a skill settles.';

  @override
  String get engagementBadgeHourOfPracticeTitle => 'One hour';

  @override
  String get engagementBadgeHourOfPracticeBody =>
      'One hour in total. The minutes added up.';

  @override
  String get engagementBadgeComebackTitle => 'You came back';

  @override
  String get engagementBadgeComebackBody =>
      'You paused and came back. Coming back is enough.';

  @override
  String get engagementBadgeThreeStarsTitle => 'Three stars';

  @override
  String get engagementBadgeThreeStarsBody =>
      'Three stars on a level. Repetition is what makes it stick.';

  @override
  String get engagementCelebrateHeading => 'A new badge';

  @override
  String get engagementCelebrateAction => 'I\'ll keep it';

  @override
  String get engagementRecapHeading => 'This week';

  @override
  String engagementRecapMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String engagementRecapDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days of practice',
      one: '1 day of practice',
    );
    return '$_temp0';
  }

  @override
  String engagementRecapExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String engagementRecapLevels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levels finished',
      one: '1 level finished',
    );
    return '$_temp0';
  }

  @override
  String get engagementRecapOpen =>
      'The week is open. Even a short session starts it.';

  @override
  String get engagementRecapEasier =>
      'Speaking felt easier to you this week. A good sign.';

  @override
  String get engagementRecapHarder =>
      'This week felt a bit harder. Hard weeks happen; short, gentle practice still counts.';

  @override
  String get engagementRecapGoal =>
      'The weekly time is in. Keeping the rhythm is enough.';

  @override
  String get engagementRecapCoach =>
      'You have shown up on two days. A short coach scene can be a good next step.';

  @override
  String get engagementRecapSteady =>
      'Small steps are adding up. The same pace is plenty.';

  @override
  String get engagementReminderHeading => 'Daily reminder';

  @override
  String get engagementReminderBody =>
      'A short invitation at the time you choose. Nothing is sent while this is off.';

  @override
  String get engagementReminderSwitch => 'Turn the reminder on';

  @override
  String engagementReminderTime(String time) {
    return 'Time $time';
  }

  @override
  String get engagementReminderFallback =>
      'If system notifications are off, a short note appears here after your chosen time while söz. is open.';

  @override
  String get engagementReminderSaveError =>
      'The reminder could not be saved. You can try again.';

  @override
  String get engagementBannerHeading => 'A good moment for a short practice';

  @override
  String get engagementBannerBody =>
      'Today\'s share is still open. A few minutes is enough.';

  @override
  String get engagementBannerDismiss => 'Later';

  @override
  String get engagementBannerAction => 'Start now';

  @override
  String get engagementNotifyTitle => 'A short practice';

  @override
  String get engagementNotifyBody =>
      'A few minutes is enough. söz. is here when you are ready.';

  @override
  String get intakeTitle => 'Getting-to-know-you check';

  @override
  String get intakeHomeBody =>
      'Let us see where speaking feels easier and where it feels harder. This is not a diagnosis. It is a short look that shapes your practice.';

  @override
  String get intakeHomeDuration =>
      'About 12–18 minutes. You can skip any section, and your place is saved.';

  @override
  String get intakeDisclaimer =>
      'These results are not a diagnosis, a treatment, or a prescription. If stuttering began in adulthood, changed suddenly, or followed a neurological event, see a doctor or a neurologist.';

  @override
  String get intakeStart => 'Start now';

  @override
  String get intakeResume => 'Continue where you left off';

  @override
  String get intakeViewResults => 'See your results';

  @override
  String get intakeRetake => 'Take it again';

  @override
  String get intakeDiscardDraft => 'Delete the draft';

  @override
  String get intakeSettingsTitle => 'Getting-to-know-you check';

  @override
  String get intakeSettingsBody => 'Start, continue, or review your results.';

  @override
  String get intakeProgressTitle => 'Your profile';

  @override
  String get intakeProgressEmpty =>
      'You have not done a getting-to-know-you check yet. You can start it from Settings.';

  @override
  String intakeProgressSeverity(int score) {
    return 'Typical week: $score/8';
  }

  @override
  String get intakeTrendFirst =>
      'This is your first rating. We will compare it next time.';

  @override
  String get intakeTrendEasier =>
      'Your typical week is lighter than the previous check.';

  @override
  String get intakeTrendSame => 'Your typical week matches the previous check.';

  @override
  String get intakeTrendHarder =>
      'Your typical week is harder than the previous check.';

  @override
  String get intakeTrendUnrated => 'This check has no severity rating.';

  @override
  String get intakeOnboardingTitle => 'Let us get to know you';

  @override
  String get intakeOnboardingBody =>
      'If you like, take a short getting-to-know-you check. We will see where speaking is harder and shape practice around that. This is not a diagnosis. You can open it later from Settings.';

  @override
  String get intakeOnboardingStart => 'Start now';

  @override
  String get intakeOnboardingLater => 'Later';

  @override
  String get intakeReminderTitle => 'Shall we get to know you first?';

  @override
  String get intakeReminderBody =>
      'The check tunes practice and the coach scene to you. It takes about 12–18 minutes and is not a diagnosis. You do not have to do it now.';

  @override
  String get intakeReminderNow => 'Do it now';

  @override
  String get intakeReminderLater => 'Later';

  @override
  String intakeModuleStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get intakeModuleBackgroundTitle => 'Your story';

  @override
  String get intakeModuleBackgroundBody =>
      'We ask when stuttering began, whether you have had support, and who is with you now.';

  @override
  String get intakeModuleSpeechTitle => 'Speech behaviours';

  @override
  String get intakeModuleSpeechBody =>
      'Mark what you have noticed in your speech over recent weeks. Leave blank anything you are unsure about.';

  @override
  String get intakeModuleSeverityTitle => 'Severity and variability';

  @override
  String get intakeModuleSeverityBody =>
      'A scale where 0 is no stuttering and 8 is extremely severe. Mark a typical week, your best week, and your hardest week.';

  @override
  String get intakeModuleAvoidanceTitle => 'Avoidance and safety tricks';

  @override
  String get intakeModuleAvoidanceBody =>
      'Ways you make speaking feel safer. Using them often is not a failure.';

  @override
  String get intakeModuleFeelingsTitle => 'Feelings and thoughts';

  @override
  String get intakeModuleFeelingsBody =>
      'Feelings about speaking, plus two short screening pairs. They do not diagnose anything. They help us understand how you feel.';

  @override
  String get intakeModuleImpactTitle => 'Life, goals, readiness';

  @override
  String get intakeModuleImpactBody =>
      'We ask where speaking sits in your life, what you want to change, and how ready you feel.';

  @override
  String get intakeModuleSampleTitle => 'Speech sample';

  @override
  String get intakeModuleSampleBody =>
      'If you want, record a short reading and about a minute of spontaneous speech. The recording stays on your device and is not sent without consent.';

  @override
  String get intakeModuleFollowupTitle => 'Follow-up questions';

  @override
  String get intakeModuleFollowupBody =>
      'Three short questions based on your answers. You can leave them blank and finish.';

  @override
  String get intakeOnsetLabel => 'When did stuttering begin?';

  @override
  String get intakeOnsetChildhood => 'In childhood';

  @override
  String get intakeOnsetAdolescence => 'In adolescence';

  @override
  String get intakeOnsetAdulthood => 'In adulthood';

  @override
  String get intakeOnsetUnsure => 'I am not sure';

  @override
  String get intakeFamilyLabel => 'Does stuttering run in your family?';

  @override
  String get intakeFamilyYes => 'Yes';

  @override
  String get intakeFamilyNo => 'No';

  @override
  String get intakeFamilyUnsure => 'I do not know';

  @override
  String get intakeTherapyLabel => 'Have you had speech therapy?';

  @override
  String get intakeTherapyNone => 'No';

  @override
  String get intakeTherapyPast => 'I used to';

  @override
  String get intakeTherapyCurrent => 'I am in therapy now';

  @override
  String get intakeSlpLabel =>
      'Are you working with a speech-language therapist now?';

  @override
  String get intakeYes => 'Yes';

  @override
  String get intakeNo => 'No';

  @override
  String get intakeLanguagesLabel => 'Which languages do you speak?';

  @override
  String get intakeLanguageTr => 'Turkish';

  @override
  String get intakeLanguageEn => 'English';

  @override
  String get intakeLanguageOther => 'Another language';

  @override
  String get intakeSupportLabel => 'Who supports you most right now?';

  @override
  String get intakeSupportNone => 'No one';

  @override
  String get intakeSupportFamily => 'Family or friends';

  @override
  String get intakeSupportSlp => 'My therapist';

  @override
  String get intakeSupportSelfHelp => 'A self-help group';

  @override
  String get intakeSupportOther => 'Someone else';

  @override
  String get intakeRedFlagsLabel => 'Do any of these describe you?';

  @override
  String get intakeRedFlagAdult => 'Stuttering began in adulthood';

  @override
  String get intakeRedFlagNeurological =>
      'It began after a stroke, head injury, or neurological illness';

  @override
  String get intakeRedFlagMedication =>
      'It began or changed after a medication change';

  @override
  String get intakeRedFlagSudden => 'It changed suddenly recently';

  @override
  String get intakeReferralTitle => 'A medical check is a good idea';

  @override
  String get intakeReferralBody =>
      'If a speech difference began in adulthood, changed suddenly, or followed a neurological event, we suggest seeing a doctor or a neurologist. This is not an emergency alarm. You can still keep practising.';

  @override
  String get intakeSpeechPrompt =>
      'How often did you notice this in recent weeks?';

  @override
  String get intakeSpeechRepetitions => 'Sound or syllable repetitions';

  @override
  String get intakeSpeechProlongations => 'Prolongations';

  @override
  String get intakeSpeechBlocks => 'Blocks, when the sound will not come';

  @override
  String get intakeSpeechTension => 'Tension in the face, jaw, or neck';

  @override
  String get intakeSpeechSecondary =>
      'Extra movements such as blinking or a head jerk';

  @override
  String get intakeClutterTitle => 'Rate and clarity';

  @override
  String get intakeClutterRate => 'My speech gets very fast or irregular';

  @override
  String get intakeClutterCollapsing =>
      'I collapse syllables or run words together';

  @override
  String get intakeClutterUnderstanding =>
      'People say they did not catch what I said';

  @override
  String get intakeClutterAwareness =>
      'I do not notice the rush; someone else points it out';

  @override
  String get intakeFrequency0 => 'Never';

  @override
  String get intakeFrequency1 => 'Sometimes';

  @override
  String get intakeFrequency2 => 'Often';

  @override
  String get intakeFrequency3 => 'Almost always';

  @override
  String get intakeCamperdownHelp =>
      '0 is no stuttering. 8 is extremely severe.';

  @override
  String get intakeSeverityTypical => 'A typical week';

  @override
  String get intakeSeverityBest => 'Your best week';

  @override
  String get intakeSeverityWorst => 'Your hardest week';

  @override
  String get intakeSituationsLabel =>
      'How hard is stuttering in each situation? 0 is not at all, 8 is extremely.';

  @override
  String get intakeSituationPhone => 'Phone calls';

  @override
  String get intakeSituationOwnName => 'Saying your own name';

  @override
  String get intakeSituationIntroductions => 'Introductions';

  @override
  String get intakeSituationOrdering => 'Ordering';

  @override
  String get intakeSituationShopping => 'Shopping';

  @override
  String get intakeSituationMeetings => 'Meetings';

  @override
  String get intakeSituationPresentations => 'Presentations';

  @override
  String get intakeSituationInterviews => 'Interviews';

  @override
  String get intakeSituationStrangers => 'Strangers';

  @override
  String get intakeSituationAuthority => 'Speaking with someone in authority';

  @override
  String get intakeSituationFamily => 'Family';

  @override
  String get intakeSituationFriends => 'Friends';

  @override
  String get intakeSituationSchool => 'School or class';

  @override
  String get intakeSituationReading => 'Reading aloud';

  @override
  String get intakeAvoidanceSubstitution => 'I swap in an easier word';

  @override
  String get intakeAvoidanceCircumlocution =>
      'I talk around the word instead of saying it';

  @override
  String get intakeAvoidanceSituations => 'I avoid some situations altogether';

  @override
  String get intakeAvoidancePretending =>
      'When I get stuck I pretend I am thinking';

  @override
  String get intakeAvoidanceLettingOthers =>
      'I let someone else do the talking';

  @override
  String get intakeFeelingAnxiety => 'Anxiety before or during speaking';

  @override
  String get intakeFeelingEvaluation => 'Fear of being judged';

  @override
  String get intakeFeelingShame => 'Shame';

  @override
  String get intakeFeelingEfficacy =>
      'I can keep speaking when a moment gets hard';

  @override
  String get intakeIntensity0 => 'Not at all';

  @override
  String get intakeIntensity1 => 'A little';

  @override
  String get intakeIntensity2 => 'Quite a bit';

  @override
  String get intakeIntensity3 => 'Very much';

  @override
  String get intakePhqTitle => 'The last two weeks';

  @override
  String get intakePhqInterest => 'Little interest or pleasure in doing things';

  @override
  String get intakePhqMood => 'Feeling down, depressed, or hopeless';

  @override
  String get intakeGadTitle => 'Anxiety screening';

  @override
  String get intakeGadNervous => 'Feeling nervous, anxious, or on edge';

  @override
  String get intakeGadControl => 'Not being able to stop or control worrying';

  @override
  String get intakeDays0 => 'Not at all';

  @override
  String get intakeDays1 => 'Several days';

  @override
  String get intakeDays2 => 'More than half the days';

  @override
  String get intakeDays3 => 'Nearly every day';

  @override
  String get intakeWellbeingNote =>
      'These two short screenings do not diagnose anything. A higher score means a conversation with a clinician could help.';

  @override
  String get intakeNoteLabel => 'Anything you want to add?';

  @override
  String get intakeNoteHint => 'You can leave this empty.';

  @override
  String get intakeCrisisTitle => 'Support matters right now';

  @override
  String get intakeCrisisBody =>
      'What you wrote points to a hard moment. In Türkiye, call 112. Elsewhere, use your local emergency number. We do not diagnose here, and this text does not replace a clinician.';

  @override
  String get intakeImpactWork => 'Work';

  @override
  String get intakeImpactSchool => 'School or study';

  @override
  String get intakeImpactSocial => 'Social life';

  @override
  String get intakeImpactRelationship => 'Close relationships';

  @override
  String get intakeGoalsLabel => 'What do you want to move toward?';

  @override
  String get intakeGoalPhone => 'Phone calls';

  @override
  String get intakeGoalWork => 'Speaking at work';

  @override
  String get intakeGoalSocial => 'Social conversation';

  @override
  String get intakeGoalOrdering => 'Ordering';

  @override
  String get intakeGoalPresentations => 'Giving presentations';

  @override
  String get intakeGoalInterviews => 'Interviews';

  @override
  String get intakeGoalReading => 'Reading aloud';

  @override
  String get intakeGoalConfidence => 'Feeling more confident while speaking';

  @override
  String get intakeGoalLessAvoidance => 'Avoiding less';

  @override
  String get intakeGoalLessTension => 'Speaking with less tension';

  @override
  String get intakeReadinessLabel => 'How close are you to making a change?';

  @override
  String get intakeReadinessPre => 'I am not thinking about a change right now';

  @override
  String get intakeReadinessContemplation =>
      'I am thinking about it and have not started';

  @override
  String get intakeReadinessPreparation => 'I am getting ready to start';

  @override
  String get intakeReadinessAction => 'I am already practising';

  @override
  String get intakeReadinessMaintenance => 'I am keeping the habit going';

  @override
  String get intakeTimeLabel => 'When do you prefer to practise?';

  @override
  String get intakeTimeMorning => 'Morning';

  @override
  String get intakeTimeAfternoon => 'Afternoon';

  @override
  String get intakeTimeEvening => 'Evening';

  @override
  String get intakeTimeFlexible => 'Whenever';

  @override
  String get intakeSampleMinor =>
      'Speech recording is available only on adult profiles, and only with voice consent. You can skip this section.';

  @override
  String get intakeSampleConsent =>
      'Turning a recording into text means the audio leaves the device. We ask permission before sending it. The server does not keep the audio.';

  @override
  String get intakeReadingTitle => 'Reading passage';

  @override
  String get intakeReadingPassage =>
      'She liked her morning coffee by the kitchen window. Outside, children laughed on the way to school, and a seller pulled a crate of apples onto the stall. That afternoon she had a small meeting. She kept her notes plain: a greeting, her name, three short sentences, and one question. On the way she talked with a neighbor about the weather. At the market she asked for one loaf and a bottle of water. In the evening she called her mother. The familiar voice still met a first sentence she shaped a little slowly. Speaking was not an exam. Each sentence made room for the next. Tomorrow she would begin again at the same window, because practice settles when it is repeated. She took a short walk and asked how the day had gone. She did not rush the answer.';

  @override
  String get intakeSpontaneousTitle => 'Spontaneous speech';

  @override
  String get intakeSpontaneousPrompt =>
      'Tell us about a conversation in the last week that really took effort. Say where you were, who you were talking with, and what you wanted in that moment. There is no right answer. About a minute is enough.';

  @override
  String get intakeTranscribe => 'Transcribe';

  @override
  String get intakeTranscribeWorking => 'Transcribing…';

  @override
  String get intakeTranscribeFailed =>
      'Transcription failed. You can still rate yourself from 0 to 8.';

  @override
  String intakeRateResult(String rate) {
    return 'About $rate syllables per minute. This is not a fluency score. Pauses count in the time.';
  }

  @override
  String get intakeRateEmpty =>
      'A recording has to be transcribed before a rate can be shown.';

  @override
  String get intakeSelfRateLabel =>
      'How would you rate yourself on this sample?';

  @override
  String get intakeFollowupIntro =>
      'These questions do not ask for a diagnosis. A short answer is enough.';

  @override
  String get intakeFollowupLoad => 'Get the questions';

  @override
  String get intakeFollowupMissing =>
      'The questions did not arrive. Your local results are still saved.';

  @override
  String get intakeFollowupHint => 'You can leave this blank.';

  @override
  String get intakeFollowupCrisis =>
      'This text points to a moment that needs support. The questions were not sent to the model.';

  @override
  String get intakeResultsTitle => 'Your results';

  @override
  String get intakeLocalTitle => 'Local scores';

  @override
  String get intakeAiTitle => 'Narrative';

  @override
  String get intakeAiMissing =>
      'The narrative did not arrive. Your scores are here. You can try again. We do not show invented text.';

  @override
  String get intakeAiRetry => 'Try the narrative again';

  @override
  String get intakeDomainSpeech => 'Speech behaviours';

  @override
  String get intakeDomainClutter => 'Rate and clarity';

  @override
  String get intakeDomainAvoidance => 'Avoidance';

  @override
  String get intakeDomainAnxiety => 'Anxiety and feelings';

  @override
  String get intakeDomainImpact => 'Place in daily life';

  @override
  String get intakeBandLow => 'Low';

  @override
  String get intakeBandModerate => 'Moderate';

  @override
  String get intakeBandHigh => 'High';

  @override
  String get intakeBandUnknown => 'No score';

  @override
  String intakeSeverityLine(int score) {
    return 'Typical week $score/8';
  }

  @override
  String get intakeSeverityMissing =>
      'There is no severity rating. You can add one if you take the check again.';

  @override
  String intakeVariabilityLine(int score) {
    return 'Gap between the hardest and best week: $score';
  }

  @override
  String get intakePrioritiesTitle => 'Priorities';

  @override
  String get intakePriorityReferral => 'A medical opinion first';

  @override
  String get intakePriorityRate => 'Rate and clarity';

  @override
  String get intakePriorityRestructuring => 'Reshaping speech';

  @override
  String get intakePriorityAvoidance => 'Reducing avoidance';

  @override
  String get intakePriorityFeelings => 'Anxiety and feelings';

  @override
  String get intakePrioritySupport => 'A support network';

  @override
  String get intakePriorityFoundations => 'Foundation practice';

  @override
  String get intakeTechniquesTitle => 'Technique focus';

  @override
  String get intakeTechniqueEasyOnset => 'Easy onset';

  @override
  String get intakeTechniqueLightContact => 'Light contact';

  @override
  String get intakeTechniqueContinuousVoicing => 'Continuous voicing';

  @override
  String get intakeTechniqueProlongedSpeech => 'Prolonged speech';

  @override
  String get intakeTechniquePausing => 'Pausing';

  @override
  String get intakeTechniqueRateControl => 'Rate control';

  @override
  String get intakeTechniqueCancellation => 'Cancellation';

  @override
  String get intakeTechniquePullOut => 'Pull-out';

  @override
  String get intakeTechniquePreparatorySet => 'Preparatory set';

  @override
  String get intakeTechniqueVoluntaryStuttering => 'Voluntary stuttering';

  @override
  String get intakeTechniqueDesensitization => 'Desensitization';

  @override
  String get intakeTechniqueSelfDisclosure => 'Self-disclosure';

  @override
  String get intakeTechniqueCognitiveRestructuring => 'Cognitive restructuring';

  @override
  String get intakeFlagsTitle => 'Flags to keep in mind';

  @override
  String get intakeFlagAdultOnset => 'Adult onset';

  @override
  String get intakeFlagNeurological => 'Neurological event';

  @override
  String get intakeFlagMedication => 'Medication change';

  @override
  String get intakeFlagCluttering => 'Rate and clarity signs';

  @override
  String get intakeFlagDistress => 'High distress';

  @override
  String get intakeFlagSupport => 'No regular support right now';

  @override
  String intakeOpenLevel(int level) {
    return 'Open level $level';
  }

  @override
  String get intakeOpenCoach => 'Open a coach scene';

  @override
  String get intakeLevelMissing => 'That level is not in this version yet.';

  @override
  String intakeWeeklyLine(int minutes) {
    return 'Suggested weekly target: $minutes minutes';
  }

  @override
  String intakeSummaryRated(int score, int level, int minutes) {
    return 'Your check is saved. A typical week is $score/8. We suggest starting at level $level and setting aside $minutes minutes a week.';
  }

  @override
  String intakeSummaryUnrated(int level, int minutes) {
    return 'Your check is saved. There is no severity rating. We suggest starting at level $level and setting aside $minutes minutes a week.';
  }

  @override
  String get intakeSummaryReferral =>
      'A visit with a doctor or neurologist would also help.';

  @override
  String get intakeSummaryDistress =>
      'If you are in distress, call 112 in Türkiye or your local emergency number.';

  @override
  String get intakeLoading => 'Loading your check…';

  @override
  String get intakeLoadError => 'The saved check could not be opened.';

  @override
  String intakePercent(int value) {
    return '$value%';
  }

  @override
  String get journeyMapLabel => 'Galaxy map';

  @override
  String get journeyLoading => 'Preparing your galaxy map…';

  @override
  String get journeyErrorTitle => 'The map couldn\'t load';

  @override
  String get journeyErrorBody =>
      'Something went wrong while reading the journey content. Trying again usually helps.';

  @override
  String get journeyEmptyTitle => 'No planets yet';

  @override
  String get journeyEmptyBody =>
      'The journey content looks empty right now. Update the app and try again.';

  @override
  String journeyGalaxyPlanets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planets',
      one: '1 planet',
    );
    return '$_temp0';
  }

  @override
  String journeyGalaxyProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String journeyGalaxyProgressSemantics(int done, int total) {
    return '$done of $total planets complete';
  }

  @override
  String get journeyGalaxyGoal => 'Goal';

  @override
  String journeyGalaxyLocked(int number) {
    return 'Complete level $number to unlock';
  }

  @override
  String get journeyGalaxyCompleted => 'Galaxy complete';

  @override
  String get journeyBubbleStart => 'Start';

  @override
  String get journeyBubbleContinue => 'Continue';

  @override
  String get journeyMarkerHere => 'You are here';

  @override
  String journeyLevelSemantics(int number, String title, String status) {
    return 'Level $number, $title, $status';
  }

  @override
  String get journeyStatusLocked => 'locked';

  @override
  String get journeyStatusAvailable => 'ready to start';

  @override
  String journeyStatusInProgress(int done, int total) {
    return 'in progress, $done of $total exercises done';
  }

  @override
  String journeyStatusCompleted(int stars, int max) {
    return 'completed, $stars of $max stars';
  }

  @override
  String get journeyJumpToCurrent => 'Back to my planet';

  @override
  String get journeyFinishPending => 'Final stop: complete every planet';

  @override
  String get journeyFinishDone => 'Journey complete!';

  @override
  String journeyHeaderStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get journeyHeaderStreakLabel => 'Streak';

  @override
  String journeyHeaderXp(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString XP';
  }

  @override
  String journeyHeaderXpSemantics(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString XP in total';
  }

  @override
  String get journeyHeaderXpLabel => 'Total';

  @override
  String journeyHeaderWeek(int minutes, int target) {
    return '$minutes/$target min';
  }

  @override
  String journeyHeaderWeekSemantics(int minutes, int target) {
    return 'Weekly goal: $minutes of $target minutes done';
  }

  @override
  String get journeyHeaderWeekLabel => 'This week';

  @override
  String get journeySheetExercises => 'Exercises';

  @override
  String journeySheetProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get journeySheetStartLevel => 'Start level';

  @override
  String get journeySheetStartNext => 'Start next exercise';

  @override
  String get journeySheetReplay => 'Play the level again';

  @override
  String journeySheetNextUp(String title) {
    return 'Next up: $title';
  }

  @override
  String journeySheetReplayHint(int max) {
    return 'Each full replay of the level earns another star (up to $max).';
  }

  @override
  String get journeySheetAllStars =>
      'You\'ve collected every star. Replays keep your skills fresh.';

  @override
  String journeySheetDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return '$_temp0';
  }

  @override
  String get journeySheetLockedTitle => 'This planet is still locked';

  @override
  String journeySheetLockedBody(int number) {
    return 'It opens once you complete level $number. Levels unlock in order so each skill builds on the one before.';
  }

  @override
  String journeyExerciseSemantics(
    String title,
    String kind,
    int minutes,
    int xp,
    String status,
  ) {
    return '$title, $kind, $minutes minutes, $xp XP, $status';
  }

  @override
  String journeyExerciseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'completed $count times',
      one: 'completed once',
    );
    return '$_temp0';
  }

  @override
  String get journeyExerciseTodo => 'not done yet';

  @override
  String get journeyKindLearn => 'Learn';

  @override
  String get journeyKindSelfRating => 'Self-rating';

  @override
  String get journeyKindBreathing => 'Breathing';

  @override
  String get journeyKindGuided => 'Guided practice';

  @override
  String get journeyKindOnset => 'Voice onset';

  @override
  String get journeyKindPacing => 'Pacing';

  @override
  String get journeyKindPhrasing => 'Phrasing';

  @override
  String get journeyKindReading => 'Reading aloud';

  @override
  String get journeyKindPicture => 'Picture talk';

  @override
  String get journeyKindVideo => 'Video model';

  @override
  String get journeyKindTechnique => 'Technique';

  @override
  String get journeyKindLadder => 'Fear ladder';

  @override
  String get journeyKindThoughtRecord => 'Thought record';

  @override
  String get journeyKindRoleplay => 'Role-play';

  @override
  String get journeyCelebrateComplete => 'Planet complete!';

  @override
  String get journeyCelebrateNewStar => 'You earned a new star!';

  @override
  String get journeyCelebrateAllStars => 'All three stars are yours!';

  @override
  String journeyCelebrateXp(int count) {
    return '+$count XP';
  }

  @override
  String journeyCelebrateStars(int stars, int max) {
    return '$stars of $max stars';
  }

  @override
  String get journeyCelebrateUnlockedPlanet => 'New planet unlocked';

  @override
  String journeyCelebrateUnlockedGalaxy(String title) {
    return 'New galaxy unlocked: $title';
  }

  @override
  String get journeyCelebrateJourneyDone =>
      'You finished the whole journey! Come back to any planet to keep your skills fresh.';

  @override
  String get journeyCelebrateFlyNext => 'Fly to the next planet';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String onboardingStepSemantics(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Welcome to söz.';

  @override
  String get onboardingWelcomeBody =>
      'A step-by-step, evidence-based journey for practising fluent speech.';

  @override
  String get onboardingWelcomeEvidenceTitle => 'Evidence-based';

  @override
  String get onboardingWelcomeEvidenceBody =>
      'The exercises are based on stuttering guidelines and research. You can see the sources in Settings.';

  @override
  String get onboardingWelcomeNotTherapyTitle => 'Not therapy or a diagnosis';

  @override
  String get onboardingWelcomeNotTherapyBody =>
      'söz. is not a treatment and does not diagnose. It does not replace a speech-language pathologist.';

  @override
  String get onboardingWelcomeSlpTitle => 'Alongside your therapist';

  @override
  String get onboardingWelcomeSlpBody =>
      'If you work with a therapist, you can use söz. alongside their guidance.';

  @override
  String get onboardingWelcomePaceTitle => 'At your own pace';

  @override
  String get onboardingWelcomePaceBody =>
      '10 to 15 minutes a day is enough. No account needed.';

  @override
  String get onboardingWelcomeAction => 'Let\'s begin';

  @override
  String get onboardingLanguageTitle => 'Which language should we use?';

  @override
  String get onboardingLanguageBody =>
      'Your choice applies right away. You can change it any time in Settings.';

  @override
  String get onboardingAgeTitle => 'Which age group are you in?';

  @override
  String get onboardingAgeBody =>
      'söz. is designed for adults aged 18 and over. We don\'t ask for your date of birth; just choose your age group.';

  @override
  String get onboardingAgeAdultHint =>
      'All practices, including voice ones if you allow them';

  @override
  String get onboardingAgeMinorHint => 'Written practices only';

  @override
  String get onboardingAgeMinorNotice =>
      'If you choose under 18 you can still continue: voice storage and speech analysis stay off. If possible, use söz. together with a trusted adult and your therapist.';

  @override
  String get onboardingGoalTitle => 'What would you like to practise first?';

  @override
  String get onboardingGoalBody =>
      'Pick a situation from your daily life. Your first suggestions follow it, and you can change it later.';

  @override
  String get onboardingPrivacyTitle => 'Your data, your decision';

  @override
  String get onboardingPrivacyBody =>
      'A short summary first. Details are in the privacy notice.';

  @override
  String get onboardingConsentTitle =>
      'I agree to my profile being stored on this device';

  @override
  String get onboardingConsentBody =>
      'Required to continue. It does not cover voice permissions.';

  @override
  String get onboardingConsentRequired => 'Tick the box to continue.';

  @override
  String get onboardingOptionalTitle => 'Optional permissions';

  @override
  String get onboardingOptionalBody =>
      'You don\'t have to turn these on now. You can change them in Settings any time.';

  @override
  String get onboardingTargetTitle => 'Your weekly target';

  @override
  String get onboardingTargetBody =>
      'Short, regular practice works best. You can change the target later.';

  @override
  String get onboardingFinishAction => 'Start my journey';

  @override
  String get onboardingSaveAction => 'Save preferences';

  @override
  String get onboardingSaving => 'Saving…';

  @override
  String get onboardingSaveError =>
      'Your preferences couldn\'t be saved. Nothing was lost; you can try again.';

  @override
  String get onboardingLoadErrorTitle => 'We couldn\'t open your profile';

  @override
  String get onboardingLoadErrorBody =>
      'The profile on this device couldn\'t be read. You can try again.';

  @override
  String get onboardingPortraitTitle => 'A little about you';

  @override
  String get onboardingPortraitBody =>
      'Add a photo, your name and your date of birth if you want. They stay on this device. You can skip this.';

  @override
  String get onboardingPortraitPick => 'Add a photo';

  @override
  String get onboardingPortraitClear => 'Remove photo';

  @override
  String get onboardingPortraitSkip => 'Skip';

  @override
  String get onboardingPortraitError =>
      'That photo couldn\'t be opened. Try another one.';

  @override
  String get practicePause => 'Pause';

  @override
  String get practiceResume => 'Resume';

  @override
  String get practicePaused => 'Paused';

  @override
  String get practiceBreathInhale => 'Breathe in';

  @override
  String get practiceBreathHold => 'Hold';

  @override
  String get practiceBreathExhale => 'Breathe out';

  @override
  String get practiceBreathRest => 'Rest';

  @override
  String get practiceBreathReady => 'Start when you are ready';

  @override
  String get practiceBreathDone => 'Well done, you are finished';

  @override
  String get practiceBreathAgain => 'Again';

  @override
  String practiceBreathRound(int round, int rounds) {
    return 'Round $round of $rounds';
  }

  @override
  String practiceBreathSay(String sound) {
    return 'Say: $sound';
  }

  @override
  String practiceBreathAnnounce(String phase, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$phase, $_temp0 left';
  }

  @override
  String practiceBreathPatternItem(String name, int seconds) {
    return '$name $seconds s';
  }

  @override
  String get practiceGuidedDone => 'All steps done';

  @override
  String practiceGuidedStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String practiceLearnCardPosition(int position, int total) {
    return 'Card $position/$total';
  }

  @override
  String get practiceLearnToQuiz => 'On to the quiz';

  @override
  String get practiceLearnFinishCards => 'Finish the cards';

  @override
  String get practiceLearnCheck => 'Check';

  @override
  String get practiceLearnSeeResult => 'See result';

  @override
  String get practiceLearnReviewCards => 'Back to the cards';

  @override
  String practiceLearnQuestionPosition(int position, int total) {
    return 'Question $position/$total';
  }

  @override
  String get practiceLearnRetryTag => 'Second try';

  @override
  String get practiceLearnCorrect => 'Correct!';

  @override
  String get practiceLearnIncorrect => 'Not quite';

  @override
  String get practiceLearnWillReturn =>
      'This question will come back once more at the end.';

  @override
  String practiceLearnSummaryScore(int correct, int total) {
    return 'You got $correct of $total right on the first try';
  }

  @override
  String get practiceLearnSummaryNoQuiz => 'You finished the cards';

  @override
  String get practiceLearnSummaryRetried =>
      'Rethinking the misses is part of learning.';

  @override
  String get practiceLearnSummaryKeepGoing =>
      'Good information is the first step of the journey. Keep going!';

  @override
  String get practiceRating0 => 'No stuttering';

  @override
  String get practiceRating1 => 'Extremely mild';

  @override
  String get practiceRating2 => 'Very mild';

  @override
  String get practiceRating3 => 'Mild';

  @override
  String get practiceRating4 => 'Mild to moderate';

  @override
  String get practiceRating5 => 'Moderate';

  @override
  String get practiceRating6 => 'Moderately severe';

  @override
  String get practiceRating7 => 'Severe';

  @override
  String get practiceRating8 => 'Extremely severe';

  @override
  String get practiceRatingScaleHint =>
      '0 = no stuttering, 8 = extremely severe. There is no right or wrong answer; rate your speech today honestly.';

  @override
  String get practiceRatingChoose => 'Pick a number';

  @override
  String practiceRatingSelected(int score, String label) {
    return '$score: $label';
  }

  @override
  String get practiceRatingSave => 'Save my rating';

  @override
  String get practiceRatingRecordTitle => 'A short recording first';

  @override
  String get practiceRatingRecordBody =>
      'If you like, speak a few sentences, record them and listen back. It helps you rate.';

  @override
  String practicePacingTempo(int count) {
    return '$count syll/min';
  }

  @override
  String get practicePacingStyleBeat => 'Metronome';

  @override
  String get practicePacingStyleStretch => 'Stretch bar';

  @override
  String practicePacingItemPosition(int current, int total) {
    return 'Item $current/$total';
  }

  @override
  String practicePacingProgress(int done, int total) {
    return 'Practise every item ($done/$total)';
  }

  @override
  String get practicePacingReady => 'Press start when you are ready';

  @override
  String get practicePacingGetReady => 'Get ready…';

  @override
  String get practicePacingSpeakWithBar =>
      'Stretch each syllable until its bar fills';

  @override
  String get practicePacingSpeakOnBeat => 'Say one syllable on every beat';

  @override
  String get practicePacingItemDone => 'Nice! Repeat it or move on';

  @override
  String get practicePacingAgain => 'Again';

  @override
  String get practicePacingPreviousItem => 'Previous item';

  @override
  String get practicePacingNextItem => 'Next item';

  @override
  String practicePacingItemLabel(String item) {
    return 'To say: $item';
  }

  @override
  String practicePhrasingPause(int ms) {
    return 'Pause: $ms ms';
  }

  @override
  String get practicePhrasingModeGuided => 'Guided';

  @override
  String get practicePhrasingModeFree => 'Free practice';

  @override
  String get practicePhrasingReady =>
      'Phrases light up one by one when you start';

  @override
  String practicePhrasingReadNow(int current, int total) {
    return 'Phrase $current of $total: read it aloud';
  }

  @override
  String get practicePhrasingPauseNow =>
      'Pause: breathe and get ready for the next phrase';

  @override
  String get practicePhrasingComplete =>
      'Done! You can practise freely if you like';

  @override
  String get practicePhrasingFreeHint =>
      'Go at your own pace and pause on purpose after each phrase';

  @override
  String get practicePhrasingFree => 'Practise freely';

  @override
  String get practicePhrasingBackToGuided => 'Back to guided';

  @override
  String get practicePhrasingNextPhrase => 'Next phrase';

  @override
  String get practicePhrasingPrevious => 'Previous phrase';

  @override
  String get practicePhrasingRestart => 'Restart';

  @override
  String get practicePhrasingAgain => 'Read again';

  @override
  String get practicePhrasingPauseBar => 'Pause bar';

  @override
  String get practiceRunnerGoal => 'Why it matters';

  @override
  String get practiceRunnerHowTo => 'How to do it';

  @override
  String get practiceRunnerCaution => 'Take care';

  @override
  String practiceRunnerSourcesCount(int count) {
    return 'Sources ($count)';
  }

  @override
  String get practiceRunnerSourcesNote =>
      'The references this exercise is based on. Copy a link to open it in your browser.';

  @override
  String get practiceRunnerPhaseIntro => 'Intro';

  @override
  String get practiceRunnerPhasePlay => 'Exercise';

  @override
  String get practiceRunnerPhaseDone => 'Result';

  @override
  String practiceRunnerPhaseAnnounce(int step, int total, String label) {
    return 'Step $step of $total: $label';
  }

  @override
  String get practiceRunnerCompleteTitle => 'Exercise complete!';

  @override
  String practiceRunnerXpGain(int count) {
    return '+$count XP';
  }

  @override
  String practiceRunnerXpEarned(int count) {
    return 'You earned $count XP';
  }

  @override
  String get practiceRunnerSaving => 'Saving…';

  @override
  String get practiceRunnerSaved => 'Your progress is saved';

  @override
  String get practiceRunnerSaveFailed =>
      'We could not save your progress. Your result is still here, try again.';

  @override
  String get practiceRunnerRetrySave => 'Try saving again';

  @override
  String get practiceRunnerLevelComplete => 'Level complete!';

  @override
  String practiceRunnerLevelProgress(int done, int total) {
    return '$done of $total exercises done in this level';
  }

  @override
  String get practiceRunnerLevelHint =>
      'Finish every exercise in the level to earn a star';

  @override
  String practiceRunnerRatingSummary(int score, int max, String label) {
    return 'Your rating: $score/$max ($label)';
  }

  @override
  String get practiceRunnerLeaveTitle => 'Leave this exercise?';

  @override
  String get practiceRunnerLeaveBody =>
      'If you leave now, your progress in this exercise will not be saved.';

  @override
  String get practiceRunnerLeaveUnsavedTitle => 'Result not saved yet';

  @override
  String get practiceRunnerLeaveUnsavedBody =>
      'If you leave now, the result of this exercise will be lost.';

  @override
  String get practiceRunnerStay => 'Stay';

  @override
  String get practiceRunnerLeave => 'Leave';

  @override
  String get practiceLadderIntro =>
      'You will order the speaking situations you find hard from easiest to hardest. Give every step a SUDS (distress) score from 0 to 100: 0 is no distress, 100 is unbearable.';

  @override
  String get practiceLadderSuggestions => 'Pick from suggestions';

  @override
  String get practiceLadderCustom => 'Add your own step';

  @override
  String get practiceLadderCustomHint => 'e.g. Asking a price in a shop';

  @override
  String get practiceLadderAdd => 'Add';

  @override
  String get practiceLadderAddEmpty => 'Write something first.';

  @override
  String practiceLadderAddTooLong(int max) {
    return 'At most $max characters.';
  }

  @override
  String get practiceLadderAddDuplicate =>
      'This step is already on your ladder.';

  @override
  String practiceLadderAddFull(int max) {
    return 'You can add up to $max steps.';
  }

  @override
  String practiceLadderYourSteps(int count, int min) {
    return 'Your steps ($count, at least $min)';
  }

  @override
  String get practiceLadderSort => 'Sort easiest first';

  @override
  String get practiceLadderEmpty =>
      'No steps yet. Pick a suggestion or write your own.';

  @override
  String get practiceLadderRateMe => 'Rate me';

  @override
  String practiceLadderRateStep(String step) {
    return 'SUDS score for $step';
  }

  @override
  String practiceLadderSuds(int value) {
    return 'SUDS $value';
  }

  @override
  String get practiceLadderUnrated => 'Not rated';

  @override
  String get practiceLadderSudsScale => '0 calm · 100 very hard';

  @override
  String get practiceLadderMoveUp => 'Move up';

  @override
  String get practiceLadderMoveDown => 'Move down';

  @override
  String practiceLadderNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count more steps',
      one: 'Add 1 more step',
    );
    return '$_temp0';
  }

  @override
  String practiceLadderNeedRatings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rate $count more steps',
      one: 'Rate 1 more step',
    );
    return '$_temp0';
  }

  @override
  String get practiceLadderSave => 'Save my ladder';

  @override
  String get practiceLadderSaveFailed =>
      'The ladder could not be saved. Try again.';

  @override
  String get practiceLadderSavedTitle => 'Your fear ladder';

  @override
  String get practiceLadderSavedBody =>
      'Ordered from easiest to hardest. Try the next step in real life, then mark it done.';

  @override
  String get practiceLadderAllDone => 'You completed every step. Wonderful!';

  @override
  String practiceLadderDoneCount(int done, int total) {
    return '$done/$total done';
  }

  @override
  String get practiceLadderNextStep => 'Next';

  @override
  String practiceLadderMarkDone(String step) {
    return 'Mark $step as done';
  }

  @override
  String get practiceLadderMarkDoneShort => 'Mark done';

  @override
  String get practiceLadderMarkUndone => 'Remove the mark';

  @override
  String get practiceLadderDoneFailed =>
      'The mark could not be saved. Try again.';

  @override
  String get practiceLadderEdit => 'Edit';

  @override
  String get practiceThoughtSituation => 'Situation';

  @override
  String get practiceThoughtAutomatic => 'Automatic thought';

  @override
  String get practiceThoughtBalanced => 'Balanced thought';

  @override
  String get practiceThoughtEvidenceFor => 'Evidence for the thought';

  @override
  String get practiceThoughtEvidenceAgainst => 'Evidence against the thought';

  @override
  String get practiceThoughtExampleTitle => 'A worked example';

  @override
  String get practiceThoughtExampleIntro =>
      'Look at the example first: how does the same event look with a balanced view?';

  @override
  String get practiceThoughtStart => 'Start my own record';

  @override
  String get practiceThoughtNew => 'New record';

  @override
  String get practiceThoughtPrivacy =>
      'Your records are stored on this device only.';

  @override
  String get practiceThoughtLoadFailed =>
      'Your earlier records could not be read.';

  @override
  String practiceThoughtStepPosition(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get practiceThoughtStepSituation => 'What happened?';

  @override
  String get practiceThoughtStepThought => 'What went through your mind?';

  @override
  String get practiceThoughtStepFeelings => 'How did you feel?';

  @override
  String get practiceThoughtStepEvidence => 'Look at the evidence';

  @override
  String get practiceThoughtStepBalanced => 'A more balanced thought';

  @override
  String get practiceThoughtStepRerate => 'How do you feel now?';

  @override
  String get practiceThoughtHintSituation =>
      'Describe it briefly: where, with whom, what were you doing?';

  @override
  String get practiceThoughtHintThought =>
      'Write the first thought that came to mind, just as it came.';

  @override
  String get practiceThoughtHintFeelings =>
      'Pick one or more feelings, then mark how intense they were.';

  @override
  String get practiceThoughtHintEvidence =>
      'Write the facts that support the thought and those that argue against it. Fill in at least one.';

  @override
  String get practiceThoughtHintBalanced =>
      'Given the evidence, what would a more realistic and kind thought be?';

  @override
  String get practiceThoughtHintRerate =>
      'Read the balanced thought and rate the intensity of the feeling again.';

  @override
  String get practiceThoughtPlaceholderSituation =>
      'e.g. I had to order at a café';

  @override
  String get practiceThoughtPlaceholderThought =>
      'e.g. If I get stuck everyone will laugh at me';

  @override
  String get practiceThoughtPlaceholderEvidenceFor =>
      'e.g. Once someone smiled';

  @override
  String get practiceThoughtPlaceholderEvidenceAgainst =>
      'e.g. Most people wait patiently';

  @override
  String get practiceThoughtPlaceholderBalanced =>
      'e.g. Even if I get stuck, most people will listen';

  @override
  String get practiceThoughtIntensityBefore =>
      'How intense was the feeling then?';

  @override
  String get practiceThoughtIntensityAfter => 'How intense is it now?';

  @override
  String practiceThoughtIntensityValue(int value) {
    return 'Intensity $value out of 100';
  }

  @override
  String practiceThoughtWasIntensity(int value) {
    return 'Intensity at the start: $value/100';
  }

  @override
  String practiceThoughtLower(int count) {
    return 'The intensity dropped by $count points.';
  }

  @override
  String practiceThoughtHigher(int count) {
    return 'The intensity rose by $count points. That can happen; try questioning the balanced thought a little more.';
  }

  @override
  String get practiceThoughtSame =>
      'The intensity stayed the same. Repeating the balanced thought a few times can help.';

  @override
  String get practiceThoughtSaved => 'Your thought record is saved.';

  @override
  String get practiceThoughtSaveFailed =>
      'The record could not be saved. Try again.';

  @override
  String get practiceThoughtHistoryTitle => 'My earlier records';

  @override
  String practiceThoughtHistoryButton(int count) {
    return 'My earlier records ($count)';
  }

  @override
  String get practiceThoughtHistoryEmpty => 'You have no records yet.';

  @override
  String practiceThoughtIntensityChange(int before, int after) {
    return '$before → $after';
  }

  @override
  String get practiceThoughtDeleteTitle => 'Delete this record?';

  @override
  String get practiceThoughtDeleteBody =>
      'This thought record will be permanently deleted from your device.';

  @override
  String get practiceThoughtDeleteFailed =>
      'The record could not be deleted. Try again.';

  @override
  String get practiceFeelingAnxious => 'Anxious';

  @override
  String get practiceFeelingEmbarrassed => 'Embarrassed';

  @override
  String get practiceFeelingFrustrated => 'Frustrated';

  @override
  String get practiceFeelingSad => 'Sad';

  @override
  String get practiceFeelingAngry => 'Angry';

  @override
  String get practiceFeelingTense => 'Tense';

  @override
  String get practiceVideoPlay => 'Play';

  @override
  String get practiceVideoReplay => 'Replay';

  @override
  String get practiceVideoNowYouTry => 'Now you try';

  @override
  String get practiceVideoSkip => 'Skip the video';

  @override
  String get practiceVideoPreviousSegment => 'Previous part';

  @override
  String get practiceVideoNextSegment => 'Next part';

  @override
  String get practiceVideoTimeline => 'Video timeline';

  @override
  String practiceVideoTimePosition(String position, String total) {
    return '$position / $total';
  }

  @override
  String get practiceVideoSpeedSlow => '0.75×';

  @override
  String get practiceVideoSpeedNormal => '1×';

  @override
  String practiceVideoStageLabel(String technique, String action) {
    return '$technique video. Now: $action';
  }

  @override
  String get practiceVideoRecap => 'Remember';

  @override
  String get practiceVideoTryItems => 'Try it';

  @override
  String get practiceVideoTryFree =>
      'Try the technique with your own sentences: pick one and say it now.';

  @override
  String practiceVideoTriedProgress(int tried, int total) {
    return 'Try them all ($tried/$total)';
  }

  @override
  String get practiceVideoWatchAgain => 'Watch again';

  @override
  String get practiceVideoTechniqueBreathFlow => 'Voice on the breath';

  @override
  String get practiceVideoTechniqueEasyOnset => 'Easy onset';

  @override
  String get practiceVideoTechniqueLightContact => 'Light contact';

  @override
  String get practiceVideoTechniqueContinuousPhonation => 'Continuous voicing';

  @override
  String get practiceVideoTechniqueProlongedSpeech => 'Prolonged speech';

  @override
  String get practiceVideoTechniquePausing => 'Pausing';

  @override
  String get practiceVideoTechniqueIdentification => 'Identifying the moment';

  @override
  String get practiceVideoTechniqueVoluntaryStuttering =>
      'Voluntary stuttering';

  @override
  String get practiceVideoTechniqueCancellation => 'Cancellation';

  @override
  String get practiceVideoTechniquePullOut => 'Pull-out';

  @override
  String get practiceVideoTechniquePreparatorySet => 'Preparatory set';

  @override
  String get practiceVideoTechniqueEyeContact => 'Eye contact';

  @override
  String get practiceVideoTechniqueSelfDisclosure => 'Self-disclosure';

  @override
  String get practiceVideoActionInhale => 'Breathe in';

  @override
  String get practiceVideoActionExhale => 'Breathe out';

  @override
  String get practiceVideoActionHum => 'Hum';

  @override
  String get practiceVideoActionVoiceOn => 'Voice on';

  @override
  String get practiceVideoActionSoftStart => 'Soft start';

  @override
  String get practiceVideoActionLightTouch => 'Light touch';

  @override
  String get practiceVideoActionStretch => 'Stretch';

  @override
  String get practiceVideoActionLink => 'Link';

  @override
  String get practiceVideoActionPause => 'Pause';

  @override
  String get practiceVideoActionTense => 'Tension';

  @override
  String get practiceVideoActionFreeze => 'Freeze';

  @override
  String get practiceVideoActionRelease => 'Release';

  @override
  String get practiceVideoActionSlide => 'Slide out';

  @override
  String get practiceVideoActionRepeat => 'Repeat';

  @override
  String get practiceVideoActionSpeak => 'Speak';

  @override
  String get practiceVideoActionSmile => 'Smile';

  @override
  String get practiceVideoActionLook => 'Look up';

  @override
  String get profileTitle => 'Profile & privacy';

  @override
  String get profileSubtitle =>
      'Manage your guest profile and permissions here.';

  @override
  String get profileGuestName => 'Guest';

  @override
  String get profileLoadError =>
      'We couldn\'t read your profile on this device.';

  @override
  String get profileAgeAdult => '18 or older';

  @override
  String get profileAgeMinor => 'Under 18';

  @override
  String profileAgeYears(int age) {
    return 'Age $age';
  }

  @override
  String get profileBirthLabel => 'Date of birth';

  @override
  String get profileBirthHelper =>
      'Choose a day on the calendar, or type the day, month and year. Dots are added for you. From age 13 to 120.';

  @override
  String get profileBirthInvalid =>
      'Enter the date as day.month.year, from age 13 to 120.';

  @override
  String get profileBirthCalendar => 'Open the calendar';

  @override
  String get profileBirthChangeYear => 'Choose the year';

  @override
  String profileBirthSummary(String date, int age) {
    return '$date · age $age';
  }

  @override
  String get profilePortraitPick => 'Add a photo';

  @override
  String get profilePortraitClear => 'Remove photo';

  @override
  String get profilePortraitError =>
      'That photo couldn\'t be opened. Try another one.';

  @override
  String get profilePortraitSaveError =>
      'The photo couldn\'t be saved on this device. Try again.';

  @override
  String get profileGoalPhone => 'Phone calls';

  @override
  String get profileGoalPhoneHint => 'Making calls or answering the phone';

  @override
  String get profileGoalWork => 'Speaking at work';

  @override
  String get profileGoalWorkHint =>
      'Speaking up in meetings and sharing your ideas';

  @override
  String get profileGoalDaily => 'Everyday conversations';

  @override
  String get profileGoalDailyHint =>
      'Meeting people, ordering, starting a chat';

  @override
  String get profileNameLabel => 'Name or nickname';

  @override
  String get profileNameHelper => 'Optional. Only stored on this device.';

  @override
  String get profileNameSave => 'Save';

  @override
  String get profileNameEmpty => 'Enter a name or nickname.';

  @override
  String profileNameTooLong(int max) {
    return 'Use $max characters or fewer.';
  }

  @override
  String get profileNameSaved => 'Your details were saved.';

  @override
  String get profileNameSaveError =>
      'Your details couldn\'t be saved. Please try again.';

  @override
  String get profilePrivacyTitle => 'Privacy preferences';

  @override
  String get profilePrivacyBody =>
      'You can turn optional permissions on or off at any time.';

  @override
  String get profileMinorNotice =>
      'Voice storage and speech analysis are off for under-18s. You can still use the written practices.';

  @override
  String get profileLocalAudioTitle => 'Keep recordings on this device';

  @override
  String get profileLocalAudioBody =>
      'Listen back to your recordings later. Nothing is uploaded to the cloud.';

  @override
  String get profileLocalAudioSaved => 'Your recording preference was updated.';

  @override
  String get profileLocalAudioError =>
      'Your recording preference couldn\'t be updated. Please try again.';

  @override
  String get profileAnalysisTitle => 'Allow speech analysis';

  @override
  String get profileAnalysisBody =>
      'You\'ll confirm each recording separately; only the recording you approve is sent to the analysis service.';

  @override
  String get profileAnalysisSaved =>
      'Your speech analysis preference was updated.';

  @override
  String get profileAnalysisError =>
      'Your speech analysis preference couldn\'t be updated. Please try again.';

  @override
  String get profileCloudTitle => 'Store audio in the cloud';

  @override
  String get profileCloudBody =>
      'Not available · This version has no cloud storage.';

  @override
  String get profileUsageLogsTitle => 'Usage logs';

  @override
  String get profileUsageLogsBody =>
      'This version collects no usage logs or analytics.';

  @override
  String profileConsentRecorded(String date, int version) {
    return 'Profile consent: $date · Notice version $version';
  }

  @override
  String get profileReadNotice => 'Read the full privacy notice';

  @override
  String get profileSetupMissingTitle => 'Setup not finished';

  @override
  String get profileSetupMissingBody =>
      'Finish the short setup to manage your profile and permissions. Voice storage and analysis are off for now.';

  @override
  String get profileOpenSetup => 'Open setup';

  @override
  String get profileWithdrawSectionTitle => 'Profile consent';

  @override
  String get profileWithdrawSectionBody =>
      'If you withdraw your consent, your profile details are deleted and you return to the setup screen.';

  @override
  String get profileWithdrawAction => 'Withdraw profile consent';

  @override
  String get profileWithdrawTitle => 'Withdraw profile consent?';

  @override
  String get profileWithdrawBody =>
      'Your name, age group and practice goal will be deleted and voice storage and analysis turned off. You\'ll then return to the setup screen. Your practice history and recordings stay on this device; remove them with \"Delete all local data\".';

  @override
  String get profileWithdrawConfirm => 'Withdraw consent';

  @override
  String get profileWithdrawDone => 'Your profile consent was withdrawn.';

  @override
  String get profileWithdrawError =>
      'Your profile consent couldn\'t be withdrawn. Please try again.';

  @override
  String get profileDeleteAllTitle => 'Delete all local data';

  @override
  String get profileDeleteAllBody =>
      'Permanently removes your profile, consent decisions, practice history, recordings and language preference from this device.';

  @override
  String get profileDeleteAllAction => 'Delete all data';

  @override
  String get profileDeleteAllConfirmTitle => 'Delete everything?';

  @override
  String get profileDeleteAllConfirmBody =>
      'Your profile, consent decisions, practice history, self-ratings, recordings and language preference will be permanently deleted. This can\'t be undone. söz. will then start as if it were opened for the first time.';

  @override
  String get profileDeleteAllConfirmAction => 'Yes, delete everything';

  @override
  String get profileDeleteAllDone => 'All local data was deleted.';

  @override
  String get profileDeleteAllError =>
      'Your data couldn\'t be deleted. Nothing was lost; please try again.';

  @override
  String get profileSummaryDeviceTitle => 'Your data stays on your device';

  @override
  String get profileSummaryDeviceBody =>
      'Your age group, goal, progress and consent decisions are stored only on this device. We never ask for an account, email or date of birth.';

  @override
  String get profileSummaryAudioTitle => 'Recordings only with your permission';

  @override
  String get profileSummaryAudioBody =>
      'Recordings are kept on your device only if you allow it, and are never uploaded to the cloud. Speech analysis is a separate permission.';

  @override
  String get profileSummaryCoachTitle => 'AI coach';

  @override
  String get profileSummaryCoachBody =>
      'What you type to the coach is sent to the coach service only after you give separate consent on the coach screen.';

  @override
  String get profileSummaryTrackingTitle => 'No tracking';

  @override
  String get profileSummaryTrackingBody => 'No ads, analytics or usage logs.';

  @override
  String get profileSummaryControlTitle => 'You stay in control';

  @override
  String get profileSummaryControlBody =>
      'Withdraw permissions in Settings and delete all your local data whenever you like.';

  @override
  String get profileNoticeTitle => 'Privacy notice (KVKK & GDPR)';

  @override
  String get profileNoticeIntro =>
      'söz. processes as little data as possible, and only on your device. This notice follows the principles of Türkiye\'s Personal Data Protection Law No. 6698 (KVKK) and the EU General Data Protection Regulation (GDPR).';

  @override
  String get profileNoticeDataTitle => 'What we store';

  @override
  String get profileNoticeDataBody =>
      'A randomly generated guest ID, your age group (not your date of birth), practice goal, weekly target, practice history and self-ratings, your consent decisions and, if you add one, a nickname. We never ask for an account, email address or phone number.';

  @override
  String get profileNoticePurposeTitle => 'Why';

  @override
  String get profileNoticePurposeBody =>
      'To show you your journey, progress and preferences. The legal basis is the explicit consent you give during setup. Your data is never used for advertising, profiling or sale, and this version collects no usage logs or analytics.';

  @override
  String get profileNoticeWhereTitle => 'Where and for how long';

  @override
  String get profileNoticeWhereBody =>
      'Only on this device (on the web, in this browser) and until you delete it. Deleting all local data in Settings, or uninstalling the app, removes everything.';

  @override
  String get profileNoticeAudioTitle => 'Recordings and speech analysis';

  @override
  String get profileNoticeAudioBody =>
      'Recordings are kept only if you turn on \"Keep recordings on this device\" and are never uploaded to the cloud. Speech analysis is a separate permission: when it\'s on, you confirm each recording again and only the recording you approve is sent to the analysis service. If no analysis service is configured, nothing is sent.';

  @override
  String get profileNoticeCoachTitle => 'AI coach';

  @override
  String get profileNoticeCoachBody =>
      'What you type to the coach is sent to the coach service only after you give separate consent on the coach screen, and only to generate replies. Without that consent, nothing you type leaves your device. Please don\'t share your name, address or health details with the coach.';

  @override
  String get profileNoticeMinorsTitle => 'Under 18';

  @override
  String get profileNoticeMinorsBody =>
      'söz. is designed for adults. If you choose under 18, voice storage and speech analysis stay off and you can use the written practices.';

  @override
  String get profileNoticeRightsTitle => 'Your rights';

  @override
  String get profileNoticeRightsBody =>
      'Under Article 11 of the KVKK and the GDPR, you have the right to access, correct and delete your data and to withdraw your consent. Because your data lives on your device, you do this directly in the app: in Settings › Profile & privacy you can switch off permissions, withdraw your profile consent or delete all local data.';

  @override
  String profileNoticeVersion(int version) {
    return 'Notice version $version';
  }

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressSubtitle => 'The steps you take, at your own pace.';

  @override
  String get progressLoadErrorTitle => 'We couldn\'t read your progress';

  @override
  String get progressLoadErrorBody => 'Nothing was deleted. Please try again.';

  @override
  String get progressEmptyTitle => 'Ready for your first step?';

  @override
  String get progressEmptyBody =>
      'Finish Level 1 and your streak, XP and weekly minutes will show up here. Short, regular practice beats long, rare sessions.';

  @override
  String get progressEmptyAction => 'Start Level 1';

  @override
  String progressStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String get progressStreakHint =>
      'Keep it going. Taking a day off is fine too.';

  @override
  String get progressStreakStart =>
      'Start a new streak with a short practice today.';

  @override
  String progressXpTotal(int count) {
    return '$count XP';
  }

  @override
  String progressWeekRingLabel(int minutes, int target) {
    return 'This week $minutes minutes, target $target minutes';
  }

  @override
  String get progressLevelsLabel => 'Levels completed';

  @override
  String get progressStarsLabel => 'Total stars';

  @override
  String get progressWeekTitle => 'Last 7 days';

  @override
  String progressWeekLegend(int minutes) {
    return 'Dashed line: your daily share (about $minutes min)';
  }

  @override
  String get progressWeekChartEmpty => 'No practice in the last seven days.';

  @override
  String progressWeekChartSummary(int total, int days) {
    return '$total minutes in the last seven days, practising on $days days.';
  }

  @override
  String progressWeekChartBest(String day, int minutes) {
    return 'Most practice: $day, $minutes minutes.';
  }

  @override
  String progressDayMinutes(String day, int minutes) {
    return '$day: $minutes minutes.';
  }

  @override
  String get progressRatingTitle => 'Your speech self-ratings';

  @override
  String get progressRatingEmpty =>
      'No self-ratings yet. They appear here once you finish a rating exercise on the journey.';

  @override
  String progressRatingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '1 rating',
    );
    return '$_temp0';
  }

  @override
  String progressRatingBaseline(int rating) {
    return 'First rating: $rating';
  }

  @override
  String progressRatingLatest(int rating) {
    return 'Latest rating: $rating';
  }

  @override
  String progressRatingEasier(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0 lower than your first rating: speaking feels easier to you.';
  }

  @override
  String get progressRatingSame =>
      'Same as your first rating. Ups and downs are normal.';

  @override
  String progressRatingHarder(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0 higher than your first rating. Harder stretches happen; that\'s okay, keep going slowly and at your own pace.';
  }

  @override
  String get progressRatingExplain =>
      'The Camperdown scale runs from 0 to 8: a lower number means speaking feels easier. This is not a medical score or a diagnosis; it\'s only your own observation.';

  @override
  String get progressRecentTitle => 'Recent activity';

  @override
  String get progressEntryCoach => 'Chat with the AI coach';

  @override
  String get progressEntryRecording => 'Voice recording';

  @override
  String get progressKindExercise => 'Exercise';

  @override
  String get progressKindCoach => 'Coach';

  @override
  String get progressKindRecording => 'Recording';

  @override
  String get progressKindLegacy => 'Earlier practice';

  @override
  String get progressToday => 'Today';

  @override
  String get progressYesterday => 'Yesterday';

  @override
  String progressDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get progressTargetTitle => 'Weekly target';

  @override
  String progressTargetValue(int minutes) {
    return '$minutes minutes';
  }

  @override
  String progressTargetPerDay(int minutes) {
    return 'per week · about $minutes min a day';
  }

  @override
  String progressTargetSummary(int minutes, int perDay) {
    return '$minutes minutes a week · about $perDay min a day';
  }

  @override
  String get progressTargetRecommended => 'Recommended';

  @override
  String get progressTargetPickerTitle => 'Choose your weekly target';

  @override
  String get progressTargetPickerBody =>
      'Short, regular practice of 10 to 15 minutes a day is enough for most people. You can change your target at any time.';

  @override
  String get progressTargetSaveError =>
      'Your target couldn\'t be saved. Please try again.';

  @override
  String get progressTargetLoadError =>
      'Couldn\'t read your target. Tap to retry.';

  @override
  String get progressCoachNotesTitle => 'Coach notes';

  @override
  String get progressCoachNoteDisclaimer =>
      'This is not therapy and it is not a diagnosis. The note does not keep what you wrote; it only keeps the situation it noticed and one practice step, on this device.';

  @override
  String progressCoachNoteFocus(String focus) {
    return 'Focus: $focus';
  }

  @override
  String get progressCoachNotePracticeTitle => 'You want to practise';

  @override
  String get progressCoachNotePracticeBody =>
      'Fluency does not change with one trick. The strongest evidence is for reshaping speech: easy onset, light contact, continuous voicing and pausing. Say one sentence slowly and start the first sound gently. Galaxies 2 and 3 of the journey train this step by step.';

  @override
  String get progressCoachNoteBlockTitle => 'Getting stuck';

  @override
  String get progressCoachNoteBlockBody =>
      'If a word will not come out, stop forcing it. While you are in the block, soften the contact and ease out through the word. If that does not work, pause and say the word again with an easy onset. Galaxy 4 teaches this in order, and it settles best alongside a therapist.';

  @override
  String get progressCoachNoteFearTitle => 'Fear and avoidance';

  @override
  String get progressCoachNoteFearBody =>
      'Fear does not directly change fluency, but it shrinks speaking. Pick one short sentence in the situation you fear. Voluntary stuttering and a thought record are the practices that reduce this fear. Galaxy 5 is where they live.';

  @override
  String get progressCoachNotePhoneTitle => 'The phone';

  @override
  String get progressCoachNotePhoneBody =>
      'On the phone, you open with the first sentence. Prepare a short line such as \'Hello, I would like to make an appointment\', and pause between phrases. There is no hurry. The phone practice in Galaxy 6 is for this.';

  @override
  String get progressCoachNoteInterviewTitle => 'A job interview';

  @override
  String get progressCoachNoteInterviewBody =>
      'In an interview, clarity matters more than speed. Prepare a few sentences with pauses in them. You can disclose if you want to: \'I stutter, and I\'m taking my time.\' That is a choice, not a requirement.';

  @override
  String get progressCoachNotePresentationTitle => 'A presentation';

  @override
  String get progressCoachNotePresentationBody =>
      'Split the talk into meaning phrases. Say one phrase, pause, then continue. An easy onset on the first word is enough. You do not have to memorise the text.';

  @override
  String get progressCoachNoteRushTitle => 'Rushing';

  @override
  String get progressCoachNoteRushBody =>
      'Rushing makes a stutter bigger. Drop your rate by one step: keep the sentence, and leave a short pause between phrases. Breath carries the voice; a deep breath before every word is not a technique.';

  @override
  String get recordingsTitle => 'Recordings';

  @override
  String get recordingsHeading => 'Recordings and results';

  @override
  String get recordingsIntro =>
      'Listen to, open and delete the recordings and results you kept.';

  @override
  String get recordingsWebNotice =>
      'In the browser recordings are kept only while this tab is open; closing the tab deletes them.';

  @override
  String get recordingsEmptyTitle => 'No recordings yet';

  @override
  String get recordingsEmptyBody =>
      'Recordings from exercises or a new recording appear here.';

  @override
  String get recordingsGenericTake => 'Recording';

  @override
  String get recordingsKindExample => 'Example result';

  @override
  String get recordingsKindAnalysis => 'Analysis result';

  @override
  String get recordingsOpenResult => 'Open result';

  @override
  String get recordingsDeleteOne => 'Delete';

  @override
  String get recordingsDeleteTitle => 'Delete this item?';

  @override
  String get recordingsDeleteBody =>
      'The recording and its result, if any, are permanently deleted from your device.';

  @override
  String get recordingsDeleteAll => 'Delete all';

  @override
  String get recordingsDeleteAllTitle => 'Delete all recordings?';

  @override
  String get recordingsDeleteAllBody =>
      'All recordings and assessment results are permanently deleted from this device.';

  @override
  String get recordingsDeleteFailed => 'Could not delete. Try again.';

  @override
  String get recordingsNewBaseline => 'New starting recording';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Language, target, privacy and sources.';

  @override
  String get settingsLanguageTitle => 'App language';

  @override
  String get settingsLanguageHint =>
      'The interface and exercise text appear in the language you choose.';

  @override
  String get settingsProfileTitle => 'Profile & privacy';

  @override
  String get settingsProfileBody =>
      'Permissions, withdrawing consent and deleting your data';

  @override
  String get settingsRecordingsTitle => 'Recordings';

  @override
  String get settingsRecordingsBody =>
      'Listen to, open or delete your recordings';

  @override
  String get settingsRedoTitle => 'Redo setup';

  @override
  String get settingsRedoBody => 'Update your age group, goal and permissions';

  @override
  String get settingsSourcesTitle => 'Sources & method';

  @override
  String get settingsSourcesBody =>
      'The guidelines and articles behind the exercises';

  @override
  String get settingsSafetyTitle => 'Safety & not therapy';

  @override
  String get settingsSafetyBody => 'When to see a specialist, and emergencies';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String settingsAboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAboutLicenses => 'Open-source licences';

  @override
  String get settingsAboutLicensesBody =>
      'The typeface and software packages we use';

  @override
  String get settingsAboutLegalese =>
      'Your data stays on this device. No ads, analytics or tracking.';

  @override
  String get settingsSourcesIntroTitle => 'Our approach';

  @override
  String get settingsSourcesIntroLead =>
      'söz. includes only practices that have evidence or are widely accepted in clinical work. The sources below are the basis for the exercises.';

  @override
  String get settingsMethodRestructuringTitle => 'Speech restructuring';

  @override
  String get settingsMethodRestructuringBody =>
      'Easy onset, light contact, continuous voicing, prolonged speech, rate control and pausing. It has the strongest evidence in adults and forms the backbone of the journey.';

  @override
  String get settingsMethodModificationTitle => 'Stuttering modification';

  @override
  String get settingsMethodModificationBody =>
      'Recognising your stutter, desensitisation and stuttering more easily (cancellation, pull-out, preparatory set). We recommend practising these techniques with a therapist.';

  @override
  String get settingsMethodCbtTitle => 'Cognitive behavioural work';

  @override
  String get settingsMethodCbtBody =>
      'It helps reduce anxiety and avoidance. It doesn\'t directly change fluency, so it\'s offered together with speech techniques.';

  @override
  String get settingsMethodExcludedTitle => 'Why no mouth and tongue drills?';

  @override
  String get settingsMethodExcludedBody =>
      'Oral-motor drills such as blowing through a straw or jaw and tongue gymnastics have no evidence in adult stuttering. Breathing alone is not a treatment; it\'s used sparingly, only as the carrier of voice. Miracle-cure claims and electronic devices are out of scope.';

  @override
  String get settingsMethodMeasureTitle => 'Measuring progress';

  @override
  String get settingsMethodMeasureBody =>
      'You rate yourself on the Camperdown 0 to 8 scale. It isn\'t a diagnosis or a medical score, just your own observation.';

  @override
  String settingsSourcesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sources',
      one: '1 source',
    );
    return '$_temp0';
  }

  @override
  String get settingsSourceTypeGuideline => 'Guidelines';

  @override
  String get settingsSourceTypeResearch => 'Research';

  @override
  String get settingsSourceTypeOrganization => 'Organisations';

  @override
  String get settingsSourceTypeClinic => 'Clinics and hospitals';

  @override
  String get settingsSourceTypeArticle => 'Articles';

  @override
  String get settingsSourceOpen => 'Open';

  @override
  String settingsSourceOpenLabel(String title) {
    return 'Open the source $title in your browser';
  }

  @override
  String get settingsSourceOpenError =>
      'The link couldn\'t be opened. Please try again later.';

  @override
  String get settingsSourcesLoadErrorTitle => 'Sources couldn\'t be loaded';

  @override
  String get settingsSourcesEmpty => 'No sources yet.';

  @override
  String get settingsSafetyLead =>
      'söz. is not a treatment and doesn\'t diagnose; it doesn\'t replace a speech-language pathologist (SLP). It\'s a tool that supports speech practice.';

  @override
  String get settingsSafetySlpTitle => 'When should you see a therapist?';

  @override
  String get settingsSafetySlpBody1 =>
      'If stuttering started or suddenly changed in adulthood.';

  @override
  String get settingsSafetySlpBody2 =>
      'If your speech clearly affects work, study or relationships, or you avoid speaking.';

  @override
  String get settingsSafetySlpBody3 =>
      'If you want a personal plan, help applying techniques correctly or regular feedback.';

  @override
  String get settingsSafetyMedicalTitle =>
      'Get medical help straight away with these signs';

  @override
  String get settingsSafetyMedicalBody =>
      'If a change in speech comes with weakness or numbness in the face, arm or leg, a sudden headache, vision problems or a head injury, seek emergency help.';

  @override
  String get settingsSafetyStopTitle => 'During exercises';

  @override
  String get settingsSafetyStopBody =>
      'If you feel dizzy, in pain, short of breath or clearly distressed, stop and rest. No exercise has to be finished.';

  @override
  String get settingsSafetyCrisisTitle => 'Emergencies and crisis';

  @override
  String get settingsSafetyCrisisBody =>
      'If you have thoughts of harming yourself or you aren\'t safe: in Türkiye call 112. If you\'re in another country, call your local emergency number. If you can, ask someone you trust to be with you now. The AI coach cannot provide emergency support.';

  @override
  String get settingsShareTitle => 'Open it to everyone';

  @override
  String get settingsShareBody =>
      'This cannot be changed from inside the app. On the page that opens, go to Access and choose Public under Who can access. If Public is missing, a team admin has to allow public apps in the Apps dashboard.';

  @override
  String get settingsShareAction => 'Open the access page';

  @override
  String get settingsShareFailed =>
      'The page could not be opened. Go to cursor.com/dashboard/apps in a browser.';

  @override
  String get voiceTitle => 'Voice take';

  @override
  String get voicePlay => 'Play recording';

  @override
  String get voicePause => 'Pause';

  @override
  String voicePlaybackClock(String position, String total) {
    return '$position of $total';
  }

  @override
  String get voicePlaybackMissing => 'This recording can no longer be found.';

  @override
  String get voicePlaybackFailed =>
      'The recording could not be played. Try again.';

  @override
  String get voiceRecordStart => 'Start recording';

  @override
  String get voiceRecordStop => 'Stop recording';

  @override
  String get voiceRecordAgain => 'Record again';

  @override
  String get voiceDelete => 'Delete recording';

  @override
  String get voiceDeleteTitle => 'Delete this recording?';

  @override
  String get voiceDeleteBody =>
      'The recording is permanently removed from this device.';

  @override
  String get voiceDeleteFailed =>
      'The recording could not be deleted. Try again.';

  @override
  String get voiceSaveFailed =>
      'The recording could not be saved. Try recording again.';

  @override
  String voiceIdleHint(String maxLength) {
    return 'Record when you are ready, then listen back. Recordings last up to $maxLength.';
  }

  @override
  String get voiceRequesting => 'Waiting for microphone permission…';

  @override
  String get voiceSaving => 'Saving the recording…';

  @override
  String voiceRecordingStatus(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Recording, $seconds seconds',
      one: 'Recording, 1 second',
    );
    return '$_temp0';
  }

  @override
  String get voiceMeterLabel => 'Sound level';

  @override
  String get voiceReadyTitle => 'Your recording is ready';

  @override
  String get voiceStoredOnDevice =>
      'Recordings are stored only on this device.';

  @override
  String get voiceStoredInTab =>
      'Recordings are kept until you close this tab, then they are deleted.';

  @override
  String get voiceConsentTitle => 'Permission needed to record';

  @override
  String get voiceConsentBody =>
      'Your recordings stay on this device and are never sent anywhere. You can turn this off any time in Settings.';

  @override
  String get voiceConsentEnable => 'Allow saving on this device';

  @override
  String get voiceConsentFailed => 'The setting could not be saved. Try again.';

  @override
  String get voiceMinorTitle => 'Voice recording is off';

  @override
  String get voiceMinorBody =>
      'Voice recording is not available under 18. You can still do the exercise and listen to yourself as you go.';

  @override
  String get voiceOpenSettings => 'Open settings';

  @override
  String get voiceIssueDenied =>
      'Microphone permission was not granted. You can try again whenever you are ready.';

  @override
  String get voiceIssueBlocked =>
      'Microphone access is blocked. Allow the microphone in your browser or device settings to record.';

  @override
  String get voiceIssueUnsupported =>
      'The microphone is not available here. On the web it needs a secure (https) connection.';

  @override
  String get voiceIssueStartFailed =>
      'The microphone could not be opened. Another app may be using it; check and try again.';

  @override
  String get voiceIssueCaptureFailed =>
      'The recording did not finish. Check the microphone and record again.';

  @override
  String get voiceIssueTooShort =>
      'That recording was too short. Record a little longer.';

  @override
  String get voiceOnsetModeVowel => 'Easy onset';

  @override
  String get voiceOnsetModeContact => 'Light contact';

  @override
  String voiceOnsetStep(int current, int total) {
    return '$current of $total';
  }

  @override
  String voiceOnsetRepetition(int current, int total) {
    return 'Round $current/$total';
  }

  @override
  String get voiceOnsetHowVowel =>
      'Let a little breath out first, then grow your voice slowly. Start the vowel stretched out.';

  @override
  String get voiceOnsetHowContact =>
      'Do not press your lips or tongue hard; touch lightly and let the voice start softly.';

  @override
  String get voiceOnsetMicNote =>
      'The microphone only measures loudness; nothing is recorded.';

  @override
  String get voiceOnsetReadyHint =>
      'Press “Try” when you are ready, then say the word.';

  @override
  String get voiceOnsetCalibrating => 'Stay quiet for a moment…';

  @override
  String get voiceOnsetSpeakNow => 'Say it now!';

  @override
  String get voiceOnsetListening => 'Listening…';

  @override
  String get voiceOnsetTry => 'Try';

  @override
  String get voiceOnsetTryAgain => 'Try again';

  @override
  String get voiceOnsetNext => 'Next';

  @override
  String get voiceOnsetManual => 'I did it';

  @override
  String get voiceOnsetManualDone => 'Nice, you practised this word.';

  @override
  String get voiceOnsetUseMic => 'Try with the microphone';

  @override
  String get voiceOnsetNoMic =>
      'The microphone is not available. You can still practise: say the word, then mark it below.';

  @override
  String get voiceOnsetNoMicMinor =>
      'The microphone is off under 18. Say the word, then mark it below.';

  @override
  String get voiceOnsetHistory => 'Your attempts';

  @override
  String get voiceOnsetHistorySoft => 'Soft';

  @override
  String get voiceOnsetHistoryHard => 'Abrupt';

  @override
  String get voiceOnsetHistoryUnmeasured => 'Not measured';

  @override
  String get voiceOnsetHistoryManual => 'Marked';

  @override
  String get voiceOnsetSoftTitle => 'A soft start, well done!';

  @override
  String get voiceOnsetHardTitle => 'That started a little abruptly';

  @override
  String voiceOnsetRise(int ms, int target) {
    return 'Your voice rose over $ms ms (aim for at least $target ms).';
  }

  @override
  String get voiceOnsetHardTipVowel =>
      'Let the breath out first, then bring the voice in slowly.';

  @override
  String get voiceOnsetHardTipContact =>
      'Touch lips or tongue more lightly and start the voice softly.';

  @override
  String get voiceOnsetNoVoiceTitle => 'No voice heard';

  @override
  String get voiceOnsetNoVoiceBody =>
      'Move a little closer to the microphone and say the word again.';

  @override
  String get voiceOnsetTooQuietTitle => 'Too quiet to measure';

  @override
  String get voiceOnsetTooQuietBody =>
      'Try a little louder and closer to the microphone.';

  @override
  String get voiceOnsetNoisyTitle => 'The room is too noisy';

  @override
  String get voiceOnsetNoisyBody => 'Move somewhere quieter and try again.';

  @override
  String get voiceOnsetClippedTitle => 'The microphone was overloaded';

  @override
  String get voiceOnsetClippedBody =>
      'Move a little away from the microphone and try again.';

  @override
  String voiceReadingFocus(String focus) {
    return 'Focus: $focus';
  }

  @override
  String get voiceReadingSmaller => 'Smaller text';

  @override
  String get voiceReadingLarger => 'Larger text';

  @override
  String get voiceReadingLineMode => 'Line by line';

  @override
  String get voiceReadingPreviousLine => 'Previous';

  @override
  String get voiceReadingNextLine => 'Next';

  @override
  String voiceReadingLineCounter(int current, int total) {
    return 'Line $current of $total';
  }

  @override
  String get voiceTechniqueSteps => 'Steps';

  @override
  String get voiceTechniquePractise => 'Practise now';

  @override
  String voiceTechniqueProgress(int done, int total) {
    return '$done of $total practised';
  }

  @override
  String get voiceTechniqueMark => 'Tick when you have practised it';
}
