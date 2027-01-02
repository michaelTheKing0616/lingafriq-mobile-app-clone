// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LingAfriq';

  @override
  String get welcomeMessage => 'Welcome to LingAfriq';

  @override
  String get continueButton => 'Continue';

  @override
  String get startLearning => 'Start Learning';

  @override
  String get loading => 'Loading...';

  @override
  String get errorOccurred =>
      'Something went wrong on our side. The app lost the last step. Try again or restart the lesson.';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get home => 'Home';

  @override
  String get learn => 'Learn';

  @override
  String get games => 'Games';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get lessons => 'Lessons';

  @override
  String get quizzes => 'Quizzes';

  @override
  String get takeQuiz => 'Take a Quiz';

  @override
  String get takeLesson => 'Take a Lesson';

  @override
  String get dailyStreak => 'Daily Streak';

  @override
  String daysStreak(int count) {
    return '$count days';
  }

  @override
  String xpEarned(int count) {
    return '$count XP';
  }

  @override
  String get level => 'Level';

  @override
  String get beginner => 'Beginner';

  @override
  String get intermediate => 'Intermediate';

  @override
  String get advanced => 'Advanced';

  @override
  String get correct => 'Correct!';

  @override
  String get incorrect => 'Incorrect';

  @override
  String get next => 'Go on';

  @override
  String get back => 'Go back';

  @override
  String get skip => 'Skip';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get done => 'Finish';

  @override
  String get submit => 'Submit';

  @override
  String get logout => 'Log Out';

  @override
  String get login => 'Log In';

  @override
  String get signup => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get congratulations => 'Congratulations!';

  @override
  String get lessonComplete => 'Lesson Complete!';

  @override
  String get quizComplete => 'Quiz Complete!';

  @override
  String get accuracy => 'Accuracy';

  @override
  String get score => 'Score';

  @override
  String get aiTutor => 'AI Tutor';

  @override
  String get cultureMagazine => 'Culture Magazine';

  @override
  String get tribes => 'Tribes';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get flbHeritageTitle => 'FLB Heritage';

  @override
  String get flbHeritageSearchHint => 'Search title, country, or tags';

  @override
  String get flbHeritageEmptyMessage =>
      'No entries match your search. Try another keyword or pull to refresh.';

  @override
  String get flbHeritageLoadError =>
      'Could not load the heritage archive. The network or server timed out. Pull to retry.';

  @override
  String get flbHeritageRefresh => 'Refresh';

  @override
  String get flbHeritageDetailTitle => 'Heritage';

  @override
  String get flbHeritageMissingContent =>
      'This heritage page is missing. The link did not include an item. Go back and pick another entry.';

  @override
  String get tooltipFlbHeritageArchive => 'FLB Heritage archive';

  @override
  String get tooltipTribeDiscovery => 'Tribe discovery';

  @override
  String get drawerFlbHeritageArchive => 'FLB Heritage Archive';

  @override
  String get tooltipTribes => 'Tribes';

  @override
  String get magazineKeyTakeaways => 'Key takeaways';

  @override
  String get magazineRelatedTopics => 'Related topics';

  @override
  String get magazineSourceAndLicense => 'Source & license';

  @override
  String magazineReadingTime(int minutes) {
    return '$minutes min read';
  }

  @override
  String get gameTutorialGotIt => 'Got it';

  @override
  String get gameTutorialHowToPlay => 'How to play';

  @override
  String get gamekitFeedbackTitle => 'Your answer';

  @override
  String get gamekitFeedbackInstructions => 'Tap an answer when you are ready.';

  @override
  String get gamekitFeedbackCorrect => 'Nice one!';

  @override
  String get gamekitFeedbackWrong => 'Not quite — try the next one.';

  @override
  String get gamekitFeedbackPending => 'Checking your answer…';

  @override
  String get gamekitFeedbackWhyWrong => 'Why was I wrong?';

  @override
  String get gamekitFeedbackPracticeLabel => 'Practice mode';

  @override
  String get gamekitPracticeModeTitle => 'Practice round';

  @override
  String get gamekitPracticeModeInstructions =>
      'Listen, repeat, and compare. Nothing here is scored.';

  @override
  String get gamekitPracticeModeWhyWrong => 'Tips';

  @override
  String get gamekitPracticeModePracticeLabel => 'Practice, not scored';

  @override
  String get gamekitPracticeModeError =>
      'Audio is not ready yet. You can still read the phrase.';

  @override
  String get gamesGreetingGauntletTitle => 'Greeting Gauntlet';

  @override
  String get gamesGreetingGauntletInstructions =>
      'Read the scene, pick the greeting and gesture that fit — before the timer runs out.';

  @override
  String get gamesGreetingGauntletWhyWrong =>
      'Listen to why that greeting or gesture did not match the moment.';

  @override
  String get gamesGreetingGauntletPracticeLabel =>
      'Practice — cultural rounds do not affect rank until scoring is verified.';

  @override
  String get gamesGreetingGauntletError =>
      'We could not load greeting scenarios for this language yet. Try again when you are online.';

  @override
  String get gamesGameMasteryResultsTitle => 'Round complete';

  @override
  String get gamesGameMasteryResultsInstructions =>
      'Here is how this round touched your skills in the learner model.';

  @override
  String get gamesGameMasteryResultsSkillsHeading => 'Skills this round';

  @override
  String get gamesGameMasteryResultsNoChange => 'No change';

  @override
  String get gamesGameMasteryResultsImproved => 'Improved';

  @override
  String get gamesGameMasteryResultsDeclined => 'Needs practice';

  @override
  String get gamesGameMasteryResultsPracticeLabel => 'Practice, not scored';

  @override
  String get gamesGameMasteryResultsError =>
      'Skill details are still syncing. Your practice was saved.';

  @override
  String get gamesGameMasteryResultsDone => 'Back to Play';

  @override
  String get gamesMasteryMapTitle => 'Mastery map';

  @override
  String get gamesMasteryMapInstructions =>
      'See which arcade games moved each skill in your learner model.';

  @override
  String get gamesMasteryMapGamesHeading => 'Games that moved this skill';

  @override
  String get gamesMasteryMapNotMeasured => 'Not measured';

  @override
  String get gamesMasteryMapUnsure => 'Unsure';

  @override
  String get gamesMasteryMapPracticeLabel => 'Practice, not scored';

  @override
  String get gamesMasteryMapError =>
      'We could not load your mastery map. Finish a scored arcade round and try again.';

  @override
  String get gamekitFeedbackError => 'We could not score that turn. Try again.';

  @override
  String gamekitFeedbackStreak(int count) {
    return '$count in a row!';
  }

  @override
  String chatPeerTyping(String name) {
    return '$name is typing…';
  }

  @override
  String get polieTranslationSourceLabel => 'From';

  @override
  String get polieTranslationTargetLabel => 'To';

  @override
  String get polieConversationIncludeEnglishTranslations =>
      'English translations';

  @override
  String get polieTutorSavedCards => 'Saved cards';

  @override
  String get polieTutorSaveCard => 'Save';

  @override
  String get polieTutorRemoveSavedCard => 'Remove';

  @override
  String get polieTutorNoSavedCardsYet => 'No saved cards yet.';

  @override
  String get liveTranslateTitle => 'Live translate';

  @override
  String get liveTranslateEndSession => 'End session';

  @override
  String liveTranslateStatus(Object status) {
    return 'Status: $status';
  }

  @override
  String get liveTranslateSource => 'Source';

  @override
  String get liveTranslateTranslation => 'Translation';

  @override
  String get liveTranslateSourceLanguageLabel =>
      'Source language (e.g. english)';

  @override
  String get liveTranslateTargetLanguageLabel =>
      'Target language (e.g. yoruba)';

  @override
  String get liveTranslateStartSession => 'Start session';

  @override
  String get liveTranslateStarting => 'Starting…';

  @override
  String get liveTranslateReconnect => 'Reconnect';

  @override
  String get liveTranslateListen => 'Listen';

  @override
  String get liveTranslateStopListening => 'Stop listening';

  @override
  String get liveTranslateInterruptBargeIn => 'Interrupt / barge-in';

  @override
  String get liveTranslatePlaceholderDash => '…';

  @override
  String get liveTranslateSpeechUnavailable =>
      'Speech input did not start. This phone cannot run live speech here. Type your phrase or use another device.';

  @override
  String get liveTranslateMicPermissionRequired =>
      'The mic is blocked. LingAfriq needs the mic to hear you. Open Settings and allow the mic.';

  @override
  String get liveTranslateInvalidSession =>
      'Could not start live translate. The server sent an invalid session. Tap Reconnect and try again.';

  @override
  String get liveTranslateStartSessionFirst =>
      'Listening is not active yet. You have not started a session. Tap Start session, then speak.';

  @override
  String get liveTranslateConnectionLost =>
      'Connection lost. Your network cut out. Tap reconnect to try again.';

  @override
  String liveTranslateSocketError(Object error) {
    return 'Could not connect for live translate. The socket failed: $error. Check your network and tap Reconnect.';
  }

  @override
  String get liveTranslateSessionFailed =>
      'Could not start a live translate session. The server rejected the request. Wait a moment and try again.';

  @override
  String liveTranslateCouldNotPlayAudio(Object error) {
    return 'Could not play the translation audio. Playback failed: $error. Tap Hear it again or check your volume.';
  }

  @override
  String get liveTranslateSessionError =>
      'Live translate hit a session error. Something went wrong on the connection. Leave the session and start again.';

  @override
  String get liveTranslateDefaultAudioMime => 'audio/wav';

  @override
  String get gameWordMatchConnectMeaningTitle => 'Connect the Meaning';

  @override
  String get gameWordMatchConnectMeaningSubtitle =>
      'Tap a word to hear its voice, then match it to its anchor.';

  @override
  String get gameWordMatchEnglishLabel => 'English';

  @override
  String get content_coming_soon => 'Coming Soon';

  @override
  String get content_not_available_yet => 'This content is not available yet.';

  @override
  String get content_coming_soon_badge => 'Soon';

  @override
  String get pron_practice_mode => 'Practice mode';

  @override
  String get pron_scoring_soon =>
      'No score is shown until scoring returns a result.';

  @override
  String get pron_unavailable =>
      'We could not score your speech. The scorer is temporarily unavailable. Try again in a moment; no score is shown.';

  @override
  String get contentPublishAction => 'Publish';

  @override
  String get contentPublishDone => 'Published';

  @override
  String get persona_ai_disclosure =>
      'This is an AI recreation based on sources.';

  @override
  String get personaBadgeAiRecreation => 'AI recreation';

  @override
  String personaOpeningHowBuilt(String personaName, String sourceSummary) {
    return 'AI version of $personaName from $sourceSummary.';
  }

  @override
  String get personaVoiceSynthesised => 'Synthesised voice';

  @override
  String get persona_error_retry =>
      'Couldn\'t reach the persona. The network or server timed out. Retry when you\'re ready.';

  @override
  String get personaChipSource => 'Source';

  @override
  String get personaChipInferred => 'Inferred';

  @override
  String get personaChipLegend => 'Legend';

  @override
  String get personaChipLoading => 'Checking sources';

  @override
  String get personaChipNoSource => 'Source unavailable';

  @override
  String get personaChipSourceSemantics =>
      'Documented claim. Source card ready. Double tap to open it.';

  @override
  String get personaChipInferredSemantics =>
      'Inferred claim. Drawn from context, not a direct citation.';

  @override
  String get personaChipLegendSemantics =>
      'Legend claim. Oral tradition, not one document.';

  @override
  String get personaChipNoSourceSemantics =>
      'Documented claim. Source card is not ready yet.';

  @override
  String get persona_dialogue_welcome =>
      'Eh, welcome back, friend. The path waits for you today.';

  @override
  String get labelBetaCopy =>
      'AI-assisted, machine-checked. Spotted a problem? Tell us.';

  @override
  String get labelNative => 'Native-verified';

  @override
  String get labelExpert => 'Expert-reviewed';

  @override
  String get audioSynthetic => 'Synthetic voice';

  @override
  String avatarSemanticsExpression(String name, String expression) {
    return '$name looks $expression';
  }

  @override
  String avatarSemanticsExpressionActivity(
    String name,
    String expression,
    String activity,
  ) {
    return '$name looks $expression and is $activity';
  }

  @override
  String get avatarEditorTitle => 'Your avatar';

  @override
  String get avatarEditorLoadError =>
      'We could not load avatar styles. Try again shortly.';

  @override
  String get avatarEditorSkinTone => 'Skin tone';

  @override
  String get avatarEditorSlotHair => 'Hair';

  @override
  String get avatarEditorSlotHeadwear => 'Headwear';

  @override
  String get avatarEditorSlotTop => 'Top';

  @override
  String get avatarEditorSlotBottom => 'Bottom';

  @override
  String get avatarEditorSlotAccessory => 'Accessory';

  @override
  String get avatarEditorSlotProp => 'Prop';

  @override
  String avatarItemLocked(String reason) {
    return 'Locked — $reason';
  }

  @override
  String get avatarItemLockedTitle => 'This look is still locked';

  @override
  String avatarItemNote(String note) {
    return '$note';
  }

  @override
  String get avatarItemLockedReasonGreetings =>
      'Finish the Greetings & respect can-do to unlock this headwear.';

  @override
  String get avatarItemLockedReasonTone =>
      'Pass a tone checkpoint to unlock this prop.';

  @override
  String get avatarItemLockedReasonCulturalReview =>
      'This garment unlocks after our cultural review gate clears.';

  @override
  String get avatarItemLockedReasonIsicholo =>
      'Isicholo needs cultural context — unlock with guided quest content.';

  @override
  String get avatarItemLockedReasonMastery =>
      'Earn this look through a mastery milestone, not the shop.';

  @override
  String get avatarItemLockedReasonStreamPack =>
      'Extra styles unlock when you complete a chapter can-do.';

  @override
  String get gamesArcadeHeadlinersTitle => 'Headliners';

  @override
  String get gamesArcadeHeadlinersInstructions =>
      'Tap a flagship to play — more are on the way.';

  @override
  String get gamesArcadeHeadlinersFeatured => 'Featured';

  @override
  String get gamesArcadeHeadlinersComingSoon => 'Coming soon';

  @override
  String get gamesArcadeHeadlinersError =>
      'This game is not ready yet. Try another headliner.';

  @override
  String get gamesArcadeHeadlinersWhyWrong =>
      'We will add a short tip here after you play.';

  @override
  String get duetStart => 'Start duet';

  @override
  String get duetBlocked => 'Duet unavailable';

  @override
  String get stitchLabel => 'Native correction';

  @override
  String get aiDisclosureLabel =>
      'AI-generated: replies and voice come from an AI tutor and can be wrong.';

  @override
  String get aiDisclosureShort => 'AI-generated content';

  @override
  String get aiDisclosureMoreHint => 'Learn how AI is used here';

  @override
  String get aiDisclosureSheetTitle => 'About AI in LingAfriq';

  @override
  String get aiDisclosureSheetBody =>
      'LingAI, the tutors and AI personas are not people. Their text and voices are generated by AI. They can be wrong, so check important facts. Avoid sharing private information in chats.';

  @override
  String get aiDisclosureGotIt => 'Got it';

  @override
  String get voiceRetentionTitle => 'Recordings on this device';

  @override
  String get voiceRetentionBody =>
      'Your voice is recorded only while you practice, to score pronunciation and turn speech into text. Recordings saved on this phone are deleted automatically.';

  @override
  String get voiceRetentionSelectLabel => 'Delete recordings automatically';

  @override
  String get voiceRetentionImmediate => 'Right after scoring';

  @override
  String get voiceRetention24h => 'After 24 hours';

  @override
  String get voiceRetention7d => 'After 7 days';

  @override
  String get voiceRetention30d => 'After 30 days';

  @override
  String get voiceRetentionDeleteNow => 'Delete my recordings now';

  @override
  String get voiceRetentionConfirmTitle => 'Delete recordings on this device?';

  @override
  String get voiceRetentionConfirmBody =>
      'Practice recordings saved on this phone will be removed. This can\'t be undone. Recordings you chose to save to your account are not affected.';

  @override
  String get voiceRetentionConfirmDelete => 'Delete';

  @override
  String voiceRetentionDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings deleted from this device.',
      one: '1 recording deleted from this device.',
      zero: 'No recordings to delete.',
    );
    return '$_temp0';
  }

  @override
  String get paywallTermsTitle => 'Subscription terms';

  @override
  String get paywallRowPrice => 'Price';

  @override
  String get paywallRowRenews => 'Renews';

  @override
  String get paywallRowTrial => 'Free trial';

  @override
  String get paywallRowCancel => 'Cancel';

  @override
  String paywallPriceValue(String premium, String family, String lifetime) {
    return 'Plus Monthly $premium/month\nPlus Family $family/month\nPlus Lifetime $lifetime, paid once';
  }

  @override
  String paywallChargedTo(String store) {
    return 'Charged to your $store account.';
  }

  @override
  String get paywallRenewsAuto =>
      'Plus Monthly and Plus Family renew automatically at the same price until you cancel. Plus Lifetime does not renew.';

  @override
  String paywallRenewsOn(String date) {
    return 'Your plan renews on $date.';
  }

  @override
  String paywallTrialOffered(int days, String price) {
    return '$days-day free trial of Plus Monthly, then $price/month unless you cancel at least 24 hours before it ends.';
  }

  @override
  String get paywallTrialGeneric =>
      'If a trial is offered, you pay the plan price when it ends unless you cancel at least 24 hours before.';

  @override
  String get paywallCancelApple =>
      'Any time in Settings › your name › Subscriptions. You keep access until the paid period ends.';

  @override
  String get paywallCancelGoogle =>
      'Any time in Google Play › Payments & subscriptions › Subscriptions. You keep access until the paid period ends.';

  @override
  String get paywallFreeStays =>
      'Free features stay available if you don\'t subscribe or you cancel.';

  @override
  String get paywallManage => 'Manage subscription';

  @override
  String get paywallTerms => 'Terms of Service';

  @override
  String get paywallPrivacy => 'Privacy Policy';

  @override
  String get reportReasonHarassment => 'Harassment or bullying';

  @override
  String get reportReasonSpam => 'Spam or scam';

  @override
  String get reportReasonHate => 'Hate speech';

  @override
  String get reportReasonCopyright => 'Copyright infringement';

  @override
  String get reportReasonCopyrightHint =>
      'Someone posted your work without permission';

  @override
  String get reportReasonOther => 'Something else';

  @override
  String get settingsCopyright => 'Copyright & takedown';

  @override
  String get cpTitle => 'Copyright & takedown';

  @override
  String get cpIntro =>
      'If something on LingAfriq uses your work without permission, tell us. A person reviews every notice.';

  @override
  String get cpHowTitle => 'How it works';

  @override
  String get cpStep1 => 'You send a notice with the details below.';

  @override
  String get cpStep2 =>
      'We remove or hide the content quickly and tell the uploader.';

  @override
  String get cpStep3 =>
      'The uploader can send a counter-notice if it was a mistake. Unless you start a court case, the content may return after 10–14 business days.';

  @override
  String get cpRepeatTitle => 'Repeat infringers';

  @override
  String get cpRepeatBody =>
      'Accounts with 3 upheld copyright notices are closed. False notices or counter-notices can have legal consequences.';

  @override
  String get cpAgentTitle => 'Designated copyright agent';

  @override
  String get cpAgentPending =>
      'Agent registration in progress. Until then, use this form.';

  @override
  String get cpKindNotice => 'Report copyright';

  @override
  String get cpKindCounter => 'Counter-notice';

  @override
  String get cpFormTitle => 'Your notice';

  @override
  String get cpFieldTarget => 'Content ID or link on LingAfriq';

  @override
  String get cpFieldWork => 'Describe your original work';

  @override
  String get cpFieldWorkCounter => 'Describe the removed content';

  @override
  String get cpFieldWorkHelp =>
      'For example: title, where it was first published, and a link.';

  @override
  String get cpFieldName => 'Full legal name';

  @override
  String get cpFieldEmail => 'Email for our reply';

  @override
  String get cpFieldSignature => 'Signature: type your full name';

  @override
  String get cpStatementsTitle => 'Statements';

  @override
  String get cpStmtGoodFaith =>
      'I believe in good faith this use is not authorised by the owner, its agent or the law.';

  @override
  String get cpStmtAccurate =>
      'This notice is accurate and, under penalty of perjury, I am the owner or authorised to act for the owner.';

  @override
  String get cpStmtMistake =>
      'Under penalty of perjury, I believe the content was removed by mistake or misidentification.';

  @override
  String get cpStmtJurisdiction =>
      'I consent to the jurisdiction of the appropriate court and accept service from the claimant.';

  @override
  String get cpRequired => 'Required';

  @override
  String get cpEmailInvalid => 'Enter a valid email';

  @override
  String get cpWorkTooShort => 'Add a little more detail';

  @override
  String get cpStatementsMissing => 'Tick both statements to continue';

  @override
  String get cpSend => 'Send notice';

  @override
  String get cpSending => 'Sending…';

  @override
  String get cpErrorTitle => 'We couldn\'t send your notice';

  @override
  String get cpErrorBody =>
      'Check your connection and try again. Nothing you typed was lost.';

  @override
  String get cpRetry => 'Try again';

  @override
  String get cpSuccessTitle => 'Notice received';

  @override
  String cpSuccessBody(String reference) {
    return 'A person will review it and email you. Keep this reference: $reference';
  }

  @override
  String get cpDone => 'Done';

  @override
  String get reportReasonTitle => 'Why are you reporting this?';

  @override
  String get settingsSecAppearance => 'Appearance';

  @override
  String get settingsSecNotifications => 'Notifications';

  @override
  String get settingsSecAudio => 'Audio';

  @override
  String get settingsSecSecurity => 'Security';

  @override
  String get settingsSecAccount => 'Account';

  @override
  String get settingsSecLearning => 'Learning';

  @override
  String get settingsSecOffline => 'Offline & Sync';

  @override
  String get settingsSecAbout => 'About';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsDarkModeSub => 'Switch between light and dark theme';

  @override
  String get settingsPush => 'Push notifications';

  @override
  String get settingsPushSub => 'Receive push notifications';

  @override
  String get settingsDailyReminders => 'Daily reminders';

  @override
  String get settingsDailyRemindersSub => 'Get reminded to practice daily';

  @override
  String get settingsSoundEffects => 'Sound effects';

  @override
  String get settingsSoundEffectsSub => 'Play sound effects during lessons';

  @override
  String get settingsVoiceStyles => 'Tutor voice styles';

  @override
  String get settingsVoiceStylesSub =>
      'Synthetic, non-identifying voices (opt-in)';

  @override
  String get settingsAppLanguage => 'App language';

  @override
  String get settingsBiometric => 'Biometric sign-in';

  @override
  String get settingsBiometricSub => 'Use biometrics to sign in quickly';

  @override
  String get settingsEncryptCache => 'Encrypt cached data';

  @override
  String get settingsEncryptCacheSub =>
      'Encrypt sensitive data stored on this device';

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsEditProfileSub => 'Update your personal information';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsChangePasswordSub => 'Update your account password';

  @override
  String get settingsPrivacy => 'Privacy settings';

  @override
  String get settingsPrivacySub => 'Manage your privacy preferences';

  @override
  String get settingsMentorReports => 'Micro-mentor reports';

  @override
  String get settingsMentorReportsSub => 'Review safety reports (staff)';

  @override
  String get settingsGoals => 'Learning goals';

  @override
  String get settingsGoalsSub => 'Set your daily learning goals';

  @override
  String get settingsStudyReminders => 'Study reminders';

  @override
  String get settingsStudyRemindersSub => 'Choose when to be reminded';

  @override
  String get settingsSync => 'Sync settings';

  @override
  String get settingsSyncSub => 'Choose what to sync';

  @override
  String get settingsCache => 'Cache management';

  @override
  String get settingsCacheSub => 'View and manage cached data';

  @override
  String get settingsDownloads => 'Downloads';

  @override
  String get settingsDownloadsSub => 'Unit size, Wi-Fi and delete';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get settingsTerms => 'Terms of Service';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsHelp => 'Help & Support';

  @override
  String get settingsLogoutConfirm => 'Are you sure you want to log out?';

  @override
  String get settingsFeaturesGuide => 'Features guide';

  @override
  String get settingsGamesTour => 'How games work';

  @override
  String get lowBandwidthTitle => 'Low bandwidth';

  @override
  String get lowBandwidthAutoOn => 'On because Data Saver is on';

  @override
  String get lowBandwidthManualOn => 'On until you turn it off';

  @override
  String get lowBandwidthOff => 'Off';

  @override
  String get lessonExit => 'Exit lesson';

  @override
  String get lessonQuitTitle => 'Leave this lesson?';

  @override
  String get lessonQuitBody =>
      'You\'re doing well. A few more minutes finishes this lesson.';

  @override
  String get lessonKeepLearning => 'Keep learning';

  @override
  String get lessonEndSession => 'End lesson';

  @override
  String get lessonPreparing => 'Preparing your lesson';

  @override
  String get lessonLoadFailedTitle => 'Let\'s try that again';

  @override
  String get lessonRetry => 'Retry';

  @override
  String lessonProgressLabel(int current, int total, int percent) {
    return 'Lesson progress. Section $current of $total. $percent percent complete.';
  }

  @override
  String lessonSectionLabel(int current, int total) {
    return 'Section $current of $total';
  }

  @override
  String get lessonContinueNext => 'Continue to next section';

  @override
  String pointsCount(int count) {
    return '$count Points';
  }

  @override
  String lessonQuitRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sections left',
      one: '1 section left',
    );
    return '$_temp0';
  }

  @override
  String get homeSearchLanguagesLabel => 'Search languages';

  @override
  String get homeSearchLanguagesAction => 'Search Languages';

  @override
  String get homeOpenMenu => 'Open menu';

  @override
  String get homeMenu => 'Menu';

  @override
  String get homeFeaturedLanguages => 'Featured Languages';

  @override
  String get homeNoLanguagesTitle => 'No languages yet';

  @override
  String get homeNoLanguagesBody =>
      'We\'re still adding languages for your region. Search to see what\'s available, or check back soon.';

  @override
  String homeComingSoonSnack(String name) {
    return '$name is coming soon. We\'re putting the finishing touches on it.';
  }

  @override
  String get homeOfflineTitle => 'You\'re offline';

  @override
  String get homeOfflineBody =>
      'Check your connection. We\'ll reload your languages as soon as you\'re back online.';

  @override
  String get homeTryAgain => 'Try Again';

  @override
  String get homeLoadingLanguages => 'Loading your languages...';

  @override
  String get homeComingSoon => 'Coming soon';

  @override
  String homePercentComplete(int percent) {
    return '$percent% Complete';
  }

  @override
  String get homeStartLearning => 'Start Learning';

  @override
  String homeCardLocked(String name) {
    return '$name language card, coming soon, not available yet';
  }

  @override
  String homeCardProgress(String name, int percent) {
    return '$name language card, $percent% complete';
  }

  @override
  String homeCardStart(String name) {
    return '$name language card, start learning';
  }

  @override
  String homeFlag(String name) {
    return '$name picture';
  }

  @override
  String get homeGuardianTitle => 'Waiting for a guardian';

  @override
  String get homeGuardianBody =>
      'Lessons are open. Chat, Village, and purchases stay paused until a guardian approves.';

  @override
  String get homeGuardianLabel =>
      'Waiting for a guardian. Lessons are open, but chat, Village, and purchases stay paused until a guardian approves.';

  @override
  String homeWelcomeBack(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get homeLearner => 'Learner';

  @override
  String get homeStreakNone => 'Pick a language and start your streak today.';

  @override
  String get homeStreakOne =>
      'You\'re one day in, keep your streak alive today.';

  @override
  String homeStreakMany(int count) {
    return 'You\'re on a $count-day streak, keep it going!';
  }

  @override
  String homeStreakBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String homeStreakSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyGoals => 'Daily goals';

  @override
  String homeGoalRing(int percent) {
    return 'Today\'s goal progress: $percent%';
  }

  @override
  String get homeGoalCaption => 'today';

  @override
  String homeWordOfDay(String word, String language) {
    return 'Today\'s word: $word, “welcome” in $language';
  }

  @override
  String get homeLangHausa => 'Hausa';

  @override
  String get homeLangPidgin => 'Pidgin';

  @override
  String get homeLangSwahili => 'Swahili';

  @override
  String get homeLangYoruba => 'Yorùbá';

  @override
  String get homeLangZulu => 'Zulu';

  @override
  String get homeLangIgbo => 'Igbo';

  @override
  String homeContinueTitle(String name) {
    return 'Continue $name';
  }

  @override
  String homeContinueLabel(String name, int percent) {
    return 'Continue $name, $percent% complete';
  }

  @override
  String get homeErrorTitle => 'We couldn\'t load your languages';

  @override
  String get homeErrorBody =>
      'That one\'s on us. Your progress is safe, so try again in a moment.';

  @override
  String get homeKidsTitle => 'Kids mode is on';

  @override
  String get homeKidsBody =>
      'Every lesson is open. Chat, Village and purchases are switched off.';

  @override
  String get homeKidsLabel =>
      'Kids mode is on. Every lesson is open. Chat, Village and purchases are switched off.';

  @override
  String get lessonNewPhrase => 'New phrase';

  @override
  String get lessonExampleLabel => 'Example';

  @override
  String get lessonListen => 'Listen';

  @override
  String get lessonListenSlowly => 'Listen slowly';

  @override
  String get lessonTutorialAudio => 'Tutorial audio';

  @override
  String get lessonTutorialVideo => 'Tutorial video';

  @override
  String lessonQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String lessonQuestionProgress(int current, int total, int percent) {
    return 'Question $current of $total. $percent percent complete.';
  }

  @override
  String get lessonPrevious => 'Previous';

  @override
  String get lessonPreviousQuestion => 'Previous question';

  @override
  String get lessonCheck => 'Check';

  @override
  String get lessonCheckAnswer => 'Check answer';

  @override
  String get lessonNext => 'Next';

  @override
  String get lessonNextQuestion => 'Next question';

  @override
  String get lessonFinish => 'Finish';

  @override
  String get lessonFinishQuiz => 'Finish quiz';

  @override
  String get lessonPickFirst =>
      'Pick an answer first, then we\'ll check it together.';

  @override
  String get lessonCorrectTitle => 'Nice work!';

  @override
  String get lessonCorrectBody => 'That\'s right. Keep the streak going.';

  @override
  String get lessonIncorrectTitle => 'Not quite';

  @override
  String lessonCorrectAnswer(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String lessonOptionLabel(String letter, String text) {
    return 'Answer option $letter: $text.';
  }

  @override
  String get lessonOptionSelected => 'Selected';

  @override
  String lessonQuestionLabel(String question) {
    return 'Question. $question';
  }

  @override
  String lessonHintLabel(String hint) {
    return 'Hint: $hint';
  }

  @override
  String get lessonFunFact => 'Fun fact';

  @override
  String get lessonNotReadyTitle => 'This part isn\'t ready yet';

  @override
  String get lessonNotReadyBody =>
      'We\'re still preparing these questions. Please check back in a moment.';

  @override
  String get lessonLoadFailedBody =>
      'Check your connection and try again. Your progress is saved.';

  @override
  String lessonAvatarLabel(String points) {
    return 'Your profile, $points';
  }

  @override
  String get lcMsgGreat => 'You\'re building real conversational confidence.';

  @override
  String get lcMsgGood => 'That lesson moved you forward. Well done.';

  @override
  String get lcMsgSteady => 'Every session strengthens memory. Keep going.';

  @override
  String get lcMsgReview => 'A short review next time will lock these in.';

  @override
  String get lcMsgNoQuiz =>
      'You met new phrases today. They\'ll come back in your next quiz.';

  @override
  String get lcStatXp => 'XP earned';

  @override
  String get lcStatAccuracy => 'Accuracy';

  @override
  String get lcStatTime => 'Time';

  @override
  String get lcNoQuizValue => 'Not quizzed';

  @override
  String lcPercent(int value) {
    return '$value%';
  }

  @override
  String lcTimeMinSec(int m, int s) {
    return '${m}m ${s}s';
  }

  @override
  String lcTimeSec(int s) {
    return '${s}s';
  }

  @override
  String lcBestRun(int count) {
    return 'Best run: $count in a row';
  }

  @override
  String lcComboBonus(int xp) {
    return 'Combo bonus +$xp XP';
  }

  @override
  String get lcContinue => 'Continue';

  @override
  String get lcShare => 'Share';

  @override
  String get lcContinueA11y => 'Continue to next lesson';

  @override
  String get lcShareA11y => 'Share your result';

  @override
  String get lcOffline =>
      'You\'re offline. Your progress is saved on this phone, and sharing will be back when you reconnect.';

  @override
  String lcSummaryA11y(int xp, String accuracy, String time) {
    return 'Lesson complete. $xp XP earned. Accuracy $accuracy. Time $time.';
  }

  @override
  String get lcHeroA11y => 'Amara and Kofi cheering';

  @override
  String get profOverview => 'Overview';

  @override
  String get profAccount => 'Account';

  @override
  String get profWallet => 'Wallet';

  @override
  String profStreakDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get profStreakLabel => 'Day streak';

  @override
  String get profStreakZero => 'Start today';

  @override
  String profXpValue(int count) {
    return '$count XP';
  }

  @override
  String get profXpLabel => 'Total XP';

  @override
  String profRankValue(int rank) {
    return '#$rank';
  }

  @override
  String get profRankLabel => 'Global rank';

  @override
  String get profRankNone => 'Not ranked yet';

  @override
  String get profLevelLabel => 'Level';

  @override
  String get profLevelNone => 'Just starting';

  @override
  String get profPrivateValue => 'Private';

  @override
  String get profPrivateHint =>
      'Your profile is private, so your rank stays hidden from others.';

  @override
  String profLearning(String language) {
    return 'Learning $language';
  }

  @override
  String get profEdit => 'Edit profile';

  @override
  String get profChangePassword => 'Change password';

  @override
  String get profFeedback => 'Give us feedback';

  @override
  String get profAbout => 'Who we are';

  @override
  String get profPolicy => 'Privacy and user policy';

  @override
  String get profDelete => 'Delete your account';

  @override
  String get profDeleted => 'Account deleted';

  @override
  String get profLoading => 'Loading your profile…';

  @override
  String get profErrorTitle => 'We couldn\'t load your profile';

  @override
  String get profErrorBody =>
      'Check your connection and try again. Nothing you\'ve learned is lost.';

  @override
  String get profRetry => 'Try again';

  @override
  String get profOffline => 'You\'re offline. Showing your saved profile.';

  @override
  String get profNgwenya => 'Ngwenya';

  @override
  String get profCowries => 'Cowries';

  @override
  String get profBeads => 'Beads';

  @override
  String get profOpenLeaderboard => 'Open the leaderboard';

  @override
  String get pgTitle => 'Your progress';

  @override
  String get pgThisWeek => 'This week';

  @override
  String pgMinutes(int count) {
    return '$count min';
  }

  @override
  String pgVsUp(int count) {
    return '$count min more than last week';
  }

  @override
  String pgVsDown(int count) {
    return '$count min less than last week';
  }

  @override
  String get pgVsSame => 'Same as last week';

  @override
  String get pgWordsLearned => 'Words learned';

  @override
  String get pgKnownWords => 'Words you know';

  @override
  String get pgListening => 'Listening';

  @override
  String get pgSpeaking => 'Speaking';

  @override
  String pgHours(String value) {
    return '$value h';
  }

  @override
  String get pgDaily => 'Minutes per day';

  @override
  String get pgCalendar => 'Last 4 weeks';

  @override
  String pgActiveDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days',
      one: '1 active day',
      zero: 'No active days yet',
    );
    return '$_temp0';
  }

  @override
  String get pgActivities => 'Time by activity';

  @override
  String get pgActLessons => 'Lessons';

  @override
  String get pgActQuizzes => 'Quizzes';

  @override
  String get pgActGames => 'Games';

  @override
  String get pgActChat => 'Chat practice';

  @override
  String get pgActStories => 'Stories';

  @override
  String get pgActReading => 'Reading';

  @override
  String get pgActWriting => 'Writing';

  @override
  String get pgActOther => 'Other practice';

  @override
  String get pgOfflineCount => 'Offline days count too.';

  @override
  String get pgOffline =>
      'You\'re offline. Showing progress saved on this device.';

  @override
  String get pgEmptyTitle => 'Your progress starts here';

  @override
  String get pgEmptyBody =>
      'Finish a lesson and your minutes, words and active days will appear here.';

  @override
  String get pgLoading => 'Loading your progress…';

  @override
  String get pgErrorTitle => 'We couldn\'t load your progress';

  @override
  String get pgErrorBody =>
      'Your progress is safe on this device. Try again in a moment.';

  @override
  String get pgRetry => 'Try again';

  @override
  String get pgPrivate => 'Your progress is private. Only you can see it.';

  @override
  String pgDayA11y(String day, int count) {
    return '$day: $count minutes';
  }

  @override
  String pgCalA11y(String summary) {
    return 'Activity calendar: $summary';
  }

  @override
  String get pgOverviewTitle => 'Totals';

  @override
  String get profTitle => 'Profile';

  @override
  String get profClose => 'Close';

  @override
  String get profThisWeek => 'This week';

  @override
  String get profSeeProgress => 'See all progress';

  @override
  String profDayA11y(String day, String status) {
    return '$day: $status';
  }

  @override
  String get profDayDone => 'practiced';

  @override
  String get profDayMissed => 'no practice';

  @override
  String get profLanguages => 'Languages';

  @override
  String profLangProgress(String level, int percent) {
    return 'Level $level · $percent%';
  }

  @override
  String get profLangEmpty => 'Pick a language on Home to start your journey.';

  @override
  String get profBadges => 'Achievements';

  @override
  String profBadgesCount(int done, int total) {
    return '$done of $total unlocked';
  }

  @override
  String get profViewAll => 'View all';

  @override
  String profBadgeLocked(String name) {
    return '$name, locked';
  }

  @override
  String get profShareTitle => 'Share your progress';

  @override
  String get profShareBody => 'Send a card with your streak and XP.';

  @override
  String get profShare => 'Share';

  @override
  String profShareText(String language, int streak, int xp) {
    return 'I\'m learning $language on LingAfriq: $streak-day streak and $xp XP!';
  }

  @override
  String get profHelpLegal => 'Help and legal';

  @override
  String get profAboutApp => 'About LingAfriq';

  @override
  String get profSecurity => 'Account and security';

  @override
  String get profTeenBadge => 'Private profile';

  @override
  String get profTeenTitle => 'Your profile stays private';

  @override
  String get profTeenHidden =>
      'Your rank and name are hidden from leaderboards.';

  @override
  String get profTeenNoDm => 'Adults can\'t send you direct messages.';

  @override
  String get profTeenParent =>
      'Your account is linked to a parent or guardian, who gave consent.';

  @override
  String get pgClose => 'Close';

  @override
  String get pgStreakTitle => 'Current streak';

  @override
  String pgStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String pgNextGoal(int left, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left more days to your $goal-day goal',
      one: '1 more day to your $goal-day goal',
    );
    return '$_temp0';
  }

  @override
  String pgMilestoneHit(int goal) {
    return 'Milestone! $goal days in a row';
  }

  @override
  String get pgStreakStart => 'Practice today to light your streak.';

  @override
  String get pgErrorSaved => 'Your streak and practice days are not affected.';

  @override
  String get subTitle => 'LingAfriq Plus';

  @override
  String get subClose => 'Close';

  @override
  String get subPlusBadge => 'PLUS';

  @override
  String get subHeadline => 'Learn faster with optional extras';

  @override
  String get subFreeForever =>
      'Every lesson, game and story stays free forever. Plus only adds extras.';

  @override
  String get subOffline =>
      'You\'re offline. Buying needs a connection, but all your lessons still work.';

  @override
  String get subWhatYouGet => 'What Plus adds';

  @override
  String get subBenefitOffline => 'Download every unit to learn offline';

  @override
  String get subBenefitChat => 'Unlimited practice chats with your tutor';

  @override
  String get subBenefitSpeaking => 'Detailed speaking and tone scores';

  @override
  String get subBenefitNoAds => 'No ads, ever';

  @override
  String subYouHavePlus(String plan) {
    return 'You have $plan. Thank you for supporting African languages!';
  }

  @override
  String get subChoosePlan => 'Choose a plan';

  @override
  String get subPriceError =>
      'We couldn\'t load store prices. Retry to try again.';

  @override
  String get subPlanMonthly => 'Plus Monthly';

  @override
  String get subPlanMonthlyDetail => 'Billed every month. Cancel anytime.';

  @override
  String get subPlanFamily => 'Plus Family';

  @override
  String get subPlanFamilyDetail => 'Up to 4 learners. Billed every month.';

  @override
  String get subPlanLifetime => 'Plus Lifetime';

  @override
  String get subPlanLifetimeDetail => 'Pay once. No renewals.';

  @override
  String get subMostPopular => 'Most popular';

  @override
  String subPerMonth(String price) {
    return '$price / month';
  }

  @override
  String subOnce(String price) {
    return '$price once';
  }

  @override
  String get subHowTrialWorks => 'How your free trial works';

  @override
  String get subStepToday => 'Today';

  @override
  String get subStepTodayBody => 'All Plus extras unlocked.';

  @override
  String subStepDay(int day) {
    return 'Day $day';
  }

  @override
  String get subStepRemindBody => 'We remind you before the trial ends.';

  @override
  String subStepChargeBody(String price) {
    return 'You\'re charged $price unless you cancel before.';
  }

  @override
  String subStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Start $days-day free trial',
    );
    return '$_temp0';
  }

  @override
  String get subGetPlus => 'Get Plus Monthly';

  @override
  String get subGetFamily => 'Get Plus Family';

  @override
  String get subGetLifetime => 'Get Plus Lifetime';

  @override
  String subFineTrial(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Free for $days days, then $price/month. Cancel anytime in your store settings.',
      one:
          'Free for 1 day, then $price/month. Cancel anytime in your store settings.',
    );
    return '$_temp0';
  }

  @override
  String subFineMonthly(String price) {
    return '$price/month, renews automatically. Cancel anytime in your store settings.';
  }

  @override
  String subFineOnce(String price) {
    return 'One payment of $price. Nothing renews.';
  }

  @override
  String get subKeepFree => 'Keep learning for free';

  @override
  String get subRestore => 'Restore purchases';

  @override
  String get subRestored => 'Purchases restored';

  @override
  String get subRestoreNone => 'No purchases found to restore';

  @override
  String get subLoading => 'Loading plans';

  @override
  String get subParentTitle => 'Plus needs a grown-up';

  @override
  String get subParentBody =>
      'Everything you\'re learning stays free. Ask a parent or guardian if you\'d like Plus extras.';

  @override
  String get subAskParent => 'A grown-up is here';

  @override
  String get subGateTitle => 'For grown-ups';

  @override
  String subGateQuestion(int a, int b) {
    return 'What is $a × $b?';
  }

  @override
  String get subGateWrong => 'That\'s not right. Try again.';

  @override
  String get subGateContinue => 'Continue';

  @override
  String get subCancel => 'Cancel';

  @override
  String get lsTitle => 'Find a language';

  @override
  String get lsAsk => 'Which language do you want to explore today?';

  @override
  String get lsAskChild => 'Which language shall we play with today?';

  @override
  String get lsHint => 'Search Yoruba, Swahili, Zulu…';

  @override
  String get lsContinue => 'Continue learning';

  @override
  String get lsAll => 'All languages';

  @override
  String get lsSoon => 'Coming soon';

  @override
  String get lsNew => 'Start from zero';

  @override
  String lsPercent(int p) {
    return '$p% done';
  }

  @override
  String lsNoMatch(String q) {
    return 'No language matches “$q”';
  }

  @override
  String get lsNoMatchBody =>
      'Check the spelling, or try the language\'s own name.';

  @override
  String get lsClear => 'Clear search';

  @override
  String get lsEmptyTitle => 'No languages yet';

  @override
  String get lsEmptyBody => 'New courses are on the way. Check back soon.';

  @override
  String get lsOfflineTitle => 'You\'re offline';

  @override
  String get lsOfflineBody => 'Connect to the internet to see every language.';

  @override
  String get lsErrorTitle => 'We couldn\'t load languages';

  @override
  String get lsErrorBody => 'Your progress is safe. Try again in a moment.';

  @override
  String get lsRetry => 'Try again';

  @override
  String get lsBack => 'Back';

  @override
  String get lsLoading => 'Loading languages';

  @override
  String get lbTitle => 'Leaderboard';

  @override
  String get lbBack => 'Back';

  @override
  String get lbGlobal => 'Global';

  @override
  String get lbTribe => 'My tribe';

  @override
  String get lbCountry => 'My country';

  @override
  String get lbWeek => 'This week';

  @override
  String get lbLeader => 'Top of the week';

  @override
  String get lbColRank => 'RANK';

  @override
  String get lbColLearner => 'LEARNER';

  @override
  String get lbColXp => 'XP';

  @override
  String lbXp(int xp) {
    return '$xp XP';
  }

  @override
  String lbStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String lbUp(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Up $n places',
      one: 'Up 1 place',
    );
    return '$_temp0';
  }

  @override
  String lbDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Down $n places',
      one: 'Down 1 place',
    );
    return '$_temp0';
  }

  @override
  String lbRankN(int n) {
    return 'Rank $n';
  }

  @override
  String get lbYou => 'You';

  @override
  String lbYourRank(int n) {
    return 'Your rank: #$n';
  }

  @override
  String get lbUnranked => 'Finish a lesson to join this week\'s board';

  @override
  String get lbFriendly =>
      'Everyone starts fresh each Monday. Practice is what counts, not speed.';

  @override
  String lbLearner(int n) {
    return 'Learner $n';
  }

  @override
  String get lbMinorTeen =>
      'Your profile is private: others see you as \"Learner\", never your name.';

  @override
  String get lbMinorChild =>
      'Names are hidden to keep everyone safe. You can still see how you\'re doing!';

  @override
  String get lbNoTribeTitle => 'Pick a tribe first';

  @override
  String get lbNoTribeBody =>
      'Join a tribe to see how your group is doing this week.';

  @override
  String get lbPickTribe => 'Choose a tribe';

  @override
  String get lbNoCountryTitle => 'Add your country';

  @override
  String get lbNoCountryBody =>
      'Set your country in your profile to see learners near you.';

  @override
  String get lbEmptyTitle => 'No rankings yet this week';

  @override
  String get lbEmptyBody =>
      'Finish a lesson and you could be first on the board.';

  @override
  String get lbErrorTitle => 'We couldn\'t load the board';

  @override
  String get lbErrorBody => 'Your XP is safe. Try again in a moment.';

  @override
  String get lbOfflineTitle => 'You\'re offline';

  @override
  String get lbOfflineBody =>
      'Rankings update when you\'re back online. Lessons you finish offline still count.';

  @override
  String get lbRetry => 'Try again';

  @override
  String get lbLoading => 'Loading leaderboard';

  @override
  String get lbMore => 'Loading more';

  @override
  String get rmTitle => 'Study reminders';

  @override
  String get rmBack => 'Back';

  @override
  String get rmPreviewApp => 'LingAfriq · now';

  @override
  String get rmPreviewBody => 'Ẹ kú àárọ̀! 5 minutes of Yoruba?';

  @override
  String get rmPreviewOff =>
      'Reminders are off. Turn them on to get one gentle nudge a day.';

  @override
  String get rmMaster => 'Daily practice nudge';

  @override
  String get rmMasterSub => 'At most one a day, never at night.';

  @override
  String get rmWhen => 'When should we remind you?';

  @override
  String get rmMorning => 'Morning';

  @override
  String get rmLunch => 'Lunch';

  @override
  String get rmEvening => 'Evening';

  @override
  String get rmCustom => 'Other time';

  @override
  String rmQuiet(String start, String end) {
    return 'We never send anything in quiet hours ($start–$end).';
  }

  @override
  String rmQuietClash(String time) {
    return 'That\'s in quiet hours, so we set it to $time.';
  }

  @override
  String get rmTimezone => 'Timezone';

  @override
  String get rmUseDevice => 'Use this phone\'s';

  @override
  String get rmAbout => 'What we remind you about';

  @override
  String get rmGoal => 'Daily goal';

  @override
  String get rmGoalSub => 'A warm nudge to finish today\'s goal.';

  @override
  String get rmRhythm => 'Practice milestones';

  @override
  String get rmRhythmSub => 'We celebrate milestones. We never guilt you.';

  @override
  String get rmSync =>
      'Saved to your account, so it comes back after reinstalling.';

  @override
  String get rmBlockedTitle => 'Notifications are blocked';

  @override
  String get rmBlockedBody =>
      'Your phone is blocking LingAfriq. Allow notifications in Settings to get reminders.';

  @override
  String get rmOpenSettings => 'Open Settings';

  @override
  String get rmOffline =>
      'You\'re offline. Changes are saved on this phone and sync later.';

  @override
  String get rmCheckError => 'We couldn\'t check notification permission.';

  @override
  String get rmRetry => 'Try again';

  @override
  String get rmLoading => 'Checking notification settings';

  @override
  String get rmChild =>
      'Reminders for young learners never arrive at night, and a grown-up can turn them off any time.';

  @override
  String get rmMasterA11y => 'Study reminders master switch';

  @override
  String get gmTitle => 'Games';

  @override
  String get gmBack => 'Back';

  @override
  String get gmWelcome => 'Welcome to your place to play.';

  @override
  String gmWelcomeSub(String language) {
    return 'Every game practices $language.';
  }

  @override
  String get gmLanguage => 'Practice language';

  @override
  String get gmFeatured => 'Today\'s pick';

  @override
  String get gmPlay => 'Play';

  @override
  String get gmCore => 'Core';

  @override
  String get gmCultural => 'Cultural';

  @override
  String gmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0';
  }

  @override
  String get gmCatAll => 'All';

  @override
  String get gmCatVocabulary => 'Vocabulary';

  @override
  String get gmCatGrammar => 'Grammar';

  @override
  String get gmCatPronunciation => 'Pronunciation';

  @override
  String get gmCatCultural => 'Culture';

  @override
  String get gmCatTraditional => 'Traditional';

  @override
  String get gmEmpty => 'No games here yet.';

  @override
  String get gmShowAll => 'Show all games';

  @override
  String get gmOffline =>
      'You\'re offline, so these are the games saved on this phone.';

  @override
  String get gmSyncing => 'Checking for new games';

  @override
  String get gmOpening => 'Opening game…';

  @override
  String get gmLoadError => 'This game could not load.';

  @override
  String get gmRule1 => 'Learn and have fun with this game mode.';

  @override
  String get gmRule2 => 'Focus on accuracy first, then speed.';

  @override
  String gmPlayA11y(String name, String category, String description) {
    return '$name, $category. $description';
  }

  @override
  String get peTitle => 'Edit profile';

  @override
  String get peBack => 'Back';

  @override
  String get peAvatarEdit => 'Edit avatar';

  @override
  String get peAvatarHint => 'Make your avatar look like you, or not at all.';

  @override
  String get peAbout => 'About you';

  @override
  String get peFirst => 'First name';

  @override
  String get peLast => 'Last name';

  @override
  String peRequired(String field) {
    return 'Please add your $field.';
  }

  @override
  String get peHandle => 'Handle';

  @override
  String get peHandleNone => 'Pick a handle so friends can find you';

  @override
  String get peHandleEdit => 'Change handle';

  @override
  String get peCountry => 'Country';

  @override
  String get peCountryLocked =>
      'Set when you signed up. Contact support to change it.';

  @override
  String get peEmail => 'Email';

  @override
  String get peSave => 'Save changes';

  @override
  String get peSaving => 'Saving…';

  @override
  String get peSaved => 'Profile saved';

  @override
  String get peSaveError =>
      'We couldn\'t save. Your changes are still here, so try again.';

  @override
  String get peMinorTip =>
      'Tip: use a nickname for your handle, not your full name.';

  @override
  String get peDanger => 'Account';

  @override
  String get peDelete => 'Delete account';

  @override
  String get peDeleteSub =>
      'Permanently removes your progress. This can\'t be undone.';

  @override
  String get peDeleteError =>
      'We couldn\'t delete your account. Please try again.';

  @override
  String get peLoading => 'Loading your profile';

  @override
  String get dgTitle => 'Daily goals';

  @override
  String dgStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get dgStreakOn => 'Keep it going — practice today to add a day.';

  @override
  String get dgStreakZero => 'Finish one goal today to start a streak.';

  @override
  String dgRing(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total goals done',
      one: '$done of 1 goal done',
    );
    return '$_temp0';
  }

  @override
  String get dgToday => 'Today';

  @override
  String get dgLessons => 'Complete lessons';

  @override
  String get dgQuizzes => 'Take quizzes';

  @override
  String get dgGames => 'Play games';

  @override
  String get dgChat => 'Chat with LingAI';

  @override
  String get dgWords => 'Learn words';

  @override
  String get dgGoal => 'Goal';

  @override
  String dgCount(int current, int target) {
    return '$current of $target';
  }

  @override
  String dgMinutes(int current, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$current of $target min',
      one: '$current of 1 min',
    );
    return '$_temp0';
  }

  @override
  String get dgDone => 'Done';

  @override
  String get dgStart => 'Start';

  @override
  String get dgAllDone => 'All of today\'s goals are done. See you tomorrow!';

  @override
  String get dgEmptyTitle => 'No goals yet today';

  @override
  String get dgEmptyBody => 'Pull down or tap refresh to set today\'s goals.';

  @override
  String get dgRefresh => 'Refresh';

  @override
  String get dgSyncing => 'Syncing your progress…';

  @override
  String get dgError =>
      'Couldn\'t sync goals. Showing progress saved on this device.';

  @override
  String get dgRetry => 'Retry';

  @override
  String get dgPickLessons => 'Choose a language for lessons';

  @override
  String get dgPickQuiz => 'Choose a language for the quiz';

  @override
  String get dgLangError => 'Couldn\'t load languages.';

  @override
  String dgGoalA11y(String title, String progress, String status) {
    return '$title, $progress, $status';
  }

  @override
  String get gmNameWordMatchAudio => 'Word Match Audio';

  @override
  String get gmDescWordMatchAudio => 'Match words with audio';

  @override
  String get gmNamePronunciationDuel => 'Pronunciation Duel';

  @override
  String get gmDescPronunciationDuel => 'Master pronunciation';

  @override
  String get gmNameSpeedRoundRemix => 'Speed Round';

  @override
  String get gmDescSpeedRoundRemix => 'Fast-paced vocabulary';

  @override
  String get gmNameStoryBuilder => 'Story Builder';

  @override
  String get gmDescStoryBuilder => 'Build stories';

  @override
  String get gmNameRoleplayAdventure => 'Roleplay Adventure';

  @override
  String get gmDescRoleplayAdventure => 'Interactive conversations';

  @override
  String get gmNameGrammarDetective => 'Grammar Detective';

  @override
  String get gmDescGrammarDetective => 'Solve grammar mysteries';

  @override
  String get gmNameListenAndSketch => 'Listen & Sketch';

  @override
  String get gmDescListenAndSketch => 'Draw what you hear';

  @override
  String get gmNamePictureWordAssociation => 'Picture Word Match';

  @override
  String get gmDescPictureWordAssociation => 'Match words with images';

  @override
  String get gmNameMemoryMap => 'Memory Map';

  @override
  String get gmDescMemoryMap => 'Memory challenge';

  @override
  String get gmNameConversationRelay => 'Conversation Relay';

  @override
  String get gmDescConversationRelay => 'Chain conversations';

  @override
  String get gmNameGrammarJam => 'Grammar Jam';

  @override
  String get gmDescGrammarJam => 'Grammar rhythm game';

  @override
  String get gmNamePronunciationKaraoke => 'Pronunciation Karaoke';

  @override
  String get gmDescPronunciationKaraoke => 'Sing and pronounce';

  @override
  String get gmNameQuizChef => 'Quiz Chef';

  @override
  String get gmDescQuizChef => 'Cook up answers';

  @override
  String get gmNameToneTrainer => 'Tone Trainer';

  @override
  String get gmDescToneTrainer => 'Master tonal pronunciation';

  @override
  String get gmNameScrabbleSprintArena => 'Scrabble Sprint';

  @override
  String get gmDescScrabbleSprintArena => 'Build words under pressure';

  @override
  String get gmNameProverbUnlocker => 'Proverb Unlocker';

  @override
  String get gmDescProverbUnlocker => 'Unlock wisdom';

  @override
  String get gmNameDrumRhythmShadowing => 'Drum Rhythm';

  @override
  String get gmDescDrumRhythmShadowing => 'Follow the rhythm';

  @override
  String get gmNameClanLineageStoryBuilder => 'Clan Story Builder';

  @override
  String get gmDescClanLineageStoryBuilder => 'Build clan stories';

  @override
  String get gmNameMarketBargainingSimulator => 'Market Bargaining';

  @override
  String get gmDescMarketBargainingSimulator => 'Practice bargaining';

  @override
  String get gmNameTaxiBusStopSurvival => 'Taxi Survival';

  @override
  String get gmDescTaxiBusStopSurvival => 'Navigate transportation';

  @override
  String get gmNameFoodQuest => 'Food Quest';

  @override
  String get gmDescFoodQuest => 'Explore cuisine';

  @override
  String get gmNameCallAndResponse => 'Call & Response';

  @override
  String get gmDescCallAndResponse => 'Traditional patterns';

  @override
  String get gmNameGreetingDiplomacyChallenge => 'Greeting Diplomacy';

  @override
  String get gmDescGreetingDiplomacyChallenge => 'Master greetings';

  @override
  String get gmNameFolktaleReconstruction => 'Folktale Builder';

  @override
  String get gmDescFolktaleReconstruction => 'Rebuild stories';

  @override
  String get gmNamePhraseSniper => 'Phrase Sniper';

  @override
  String get gmDescPhraseSniper => 'Target phrases';

  @override
  String get gmNameLiarLiar => 'Liar Liar';

  @override
  String get gmDescLiarLiar => 'Detect truth';

  @override
  String get gmNameVillageQuest => 'Village Quest';

  @override
  String get gmDescVillageQuest => 'Adventure quest';

  @override
  String get gmNameAccentDecodingPuzzle => 'Accent Puzzle';

  @override
  String get gmDescAccentDecodingPuzzle => 'Decode accents';

  @override
  String get gmNameFlashcardSafari => 'Flashcard Safari';

  @override
  String get gmDescFlashcardSafari => 'Safari vocabulary';

  @override
  String get gmNameRapidTongueTwisterRace => 'Tongue Twister';

  @override
  String get gmDescRapidTongueTwisterRace => 'Master twisters';

  @override
  String get gmNameEmojiTranslator => 'Emoji Translator';

  @override
  String get gmDescEmojiTranslator => 'Translate emojis';

  @override
  String get gmNameRhythmTyping => 'Rhythm Typing';

  @override
  String get gmDescRhythmTyping => 'Type to rhythm';

  @override
  String get gmNameEldersBlessingsChallenge => 'Elders Blessings';

  @override
  String get gmDescEldersBlessingsChallenge => 'Learn blessings';

  @override
  String get gmNameMultilingualRelayRace => 'Multilingual Relay';

  @override
  String get gmDescMultilingualRelayRace => 'Language relay';

  @override
  String get gmNameCulturalEtiquetteScenarios => 'Cultural Etiquette';

  @override
  String get gmDescCulturalEtiquetteScenarios => 'Learn etiquette';

  @override
  String get gmNameDrumToWordMatching => 'Drum Word Match';

  @override
  String get gmDescDrumToWordMatching => 'Match drum patterns';

  @override
  String get gmNameMarketMonopolyChallenge => 'Market Monopoly';

  @override
  String get gmDescMarketMonopolyChallenge => 'Strategic market negotiations';

  @override
  String get gmNameAyoMancala => 'Ayo (Mancala)';

  @override
  String get gmDescAyoMancala => 'Traditional board game with vocab triggers';

  @override
  String get gmNameSuweHopscotch => 'Suwe (Hopscotch)';

  @override
  String get gmDescSuweHopscotch => 'Stone toss and tone patterns on the grid';

  @override
  String get gmNameLudoLanguage => 'Language Ludo';

  @override
  String get gmDescLudoLanguage => 'African Ludo with MCQ-gated moves';

  @override
  String get gmNameSnakesAndLaddersCultural => 'Snakes & Ladders (Cultural)';

  @override
  String get gmDescSnakesAndLaddersCultural =>
      'Proverb ladders and mistake-correction snakes';

  @override
  String get gmNameWhotCardGame => 'Whot (Nigerian Cards)';

  @override
  String get gmDescWhotCardGame => 'Full Whot rules with vocab per card';

  @override
  String get gcTitle => 'Global chat';

  @override
  String get gcChannelGeneral => 'General';

  @override
  String get gcChannels => 'Channels';

  @override
  String get gcSwitchChannel => 'Switch channel';

  @override
  String get gcRefresh => 'Refresh';

  @override
  String get gcFindUser => 'Find someone';

  @override
  String get gcMore => 'More';

  @override
  String get gcGuidelines => 'Community guidelines';

  @override
  String get gcMutedBlocked => 'Muted and blocked';

  @override
  String get gcPolieTitle => 'Practice privately with LingAI (AI)';

  @override
  String get gcPolieSub => 'Your turns are not posted to channels';

  @override
  String get gcEmptyTitle => 'No messages yet';

  @override
  String get gcEmptyBody => 'Say hello and start the conversation.';

  @override
  String get gcSayHello => 'Say hello';

  @override
  String get gcHelloText => 'Hello everyone! Excited to learn together.';

  @override
  String get gcErrorTitle => 'Couldn’t load messages';

  @override
  String get gcErrorBody => 'Check your connection and try again.';

  @override
  String get gcRetry => 'Retry';

  @override
  String get gcOffline => 'Offline · showing saved messages';

  @override
  String gcHidden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n messages hidden from muted or blocked people',
      one: '1 message hidden from muted or blocked people',
    );
    return '$_temp0';
  }

  @override
  String get gcManage => 'Manage';

  @override
  String get gcHint => 'Write a message… (@LingAI for help)';

  @override
  String get gcSend => 'Send';

  @override
  String get gcSending => 'Sending…';

  @override
  String get gcYou => 'You';

  @override
  String get gcNow => 'now';

  @override
  String gcMinAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n min',
    );
    return '$_temp0';
  }

  @override
  String gcHourAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n h');
    return '$_temp0';
  }

  @override
  String get gcFlagged => 'Hidden by moderation';

  @override
  String get gcShow => 'Show';

  @override
  String get gcSendFailed => 'Message not sent. Check your connection.';

  @override
  String get gcPolieBusy =>
      'Too many @LingAI requests. Try again in about a minute.';

  @override
  String get gcSignIn => 'Sign in to send messages.';

  @override
  String gcActionsFor(String name) {
    return 'Message from $name';
  }

  @override
  String get gcMute => 'Mute';

  @override
  String get gcMuteSub =>
      'Hide their messages on this device. They aren’t told.';

  @override
  String get gcUnmute => 'Unmute';

  @override
  String get gcReport => 'Report';

  @override
  String get gcReportSub => 'Our moderators review every report.';

  @override
  String get gcBlock => 'Block';

  @override
  String get gcBlockSub => 'Stop seeing their messages and snaps everywhere.';

  @override
  String gcBlockConfirm(String name) {
    return 'Block $name?';
  }

  @override
  String get gcBlockConfirmBody =>
      'You won’t see their new messages or snaps. You can unblock later.';

  @override
  String get gcCancel => 'Cancel';

  @override
  String get gcReasonTitle => 'Why are you reporting this?';

  @override
  String get gcReasonHarassment => 'Harassment';

  @override
  String get gcReasonSpam => 'Spam';

  @override
  String get gcReasonHate => 'Hate speech';

  @override
  String get gcReasonOther => 'Something else';

  @override
  String gcReportSent(String ref) {
    return 'Report sent. Reference $ref';
  }

  @override
  String get gcReportFailed => 'Couldn’t send the report. Try again.';

  @override
  String gcBlockedNote(String name) {
    return '$name is blocked';
  }

  @override
  String get gcBlockFailed => 'Couldn’t block. Try again.';

  @override
  String gcMutedNote(String name) {
    return '$name is muted';
  }

  @override
  String get gcMutedTitle => 'Muted';

  @override
  String get gcBlockedTitle => 'Blocked';

  @override
  String get gcNobody => 'Nobody here';

  @override
  String get gcUnblock => 'Unblock';

  @override
  String get gcProfileUnavailable => 'Profile unavailable for this message.';

  @override
  String get gcLockedTeenTitle => 'Global chat opens at 18';

  @override
  String get gcLockedTeenBody =>
      'To keep you safe, open chat with strangers is for adults. You can still practice with LingAI and your class.';

  @override
  String get gcLockedChildTitle => 'Global chat isn’t available';

  @override
  String get gcLockedChildBody =>
      'Child accounts can’t use open chat. Keep learning with lessons, games and LingAI.';

  @override
  String get gcLockedUnknownTitle => 'We need your age first';

  @override
  String get gcLockedUnknownBody =>
      'Global chat is for adults. It will appear here once your account’s age is confirmed.';

  @override
  String get gcPracticePolie => 'Practice with LingAI';

  @override
  String get gcChecking => 'Checking access…';

  @override
  String gcMessagesLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n messages',
      one: '1 message',
      zero: 'No messages',
    );
    return '$_temp0';
  }

  @override
  String gcOpenProfile(String name) {
    return 'Open $name’s profile';
  }

  @override
  String get rbReasons => 'Report reasons';

  @override
  String get rbSendReport => 'Send report';

  @override
  String get rbSending => 'Sending report';

  @override
  String rbReceived(String ref) {
    return 'Report received. Reference $ref';
  }

  @override
  String get rbSendFailed => 'Could not send that. Try again.';

  @override
  String get rbBlockConfirm =>
      'Block this person? You will not see their new messages or snaps.';

  @override
  String get rbConfirmBlock => 'Confirm block';

  @override
  String get rbBlockUser => 'Block user';

  @override
  String get rbBlockedNote => 'Blocked. You will not see their new messages.';

  @override
  String get rbBlockFailed => 'Could not block this person. Try again.';

  @override
  String get rbBlockedPeople => 'Blocked people';

  @override
  String get rbNoBlocked => 'No blocked people';

  @override
  String get rbHate => 'Hate';

  @override
  String get rbOther => 'Other';

  @override
  String gcHeroTitle(String channel) {
    return 'Welcome to #$channel';
  }

  @override
  String gcHeroBody(String channel) {
    return 'This is the start of #$channel. Be kind: moderators review every report.';
  }

  @override
  String gcGreetingIn(String greeting) {
    return 'Say it like a local: $greeting';
  }

  @override
  String get gcHintShort => 'Message';

  @override
  String get gcErrorServerTitle => 'Global chat didn\'t load';

  @override
  String get gcErrorServerBody =>
      'Something went wrong on our side. Nothing you wrote was lost. Try again in a moment.';

  @override
  String get gfamToolsTitle => 'Family tools';

  @override
  String get gfamToolsApprovals => 'Group approvals';

  @override
  String get gfamToolsApprovalsSub => 'Circles and classrooms waiting for you';

  @override
  String get gfamToolsGuide => 'How messaging works';

  @override
  String get gfamToolsGuideSub => 'What is checked, and who can message';

  @override
  String get gfamToolsCircles => 'Circles';

  @override
  String get gfamToolsCirclesSub => 'Study circles you belong to';

  @override
  String gfamWhoMessages(int id) {
    return 'Who messages learner #$id';
  }

  @override
  String get gdmTitle => 'Who is messaging your learner';

  @override
  String get gdmIntro =>
      'You see who, when and any reports. You never see message text.';

  @override
  String get gdmEmptyTitle => 'No direct messages yet';

  @override
  String get gdmEmptyBody =>
      'Only teachers and members of groups you approved can message your learner.';

  @override
  String get gdmError => 'We could not load messages. Try again.';

  @override
  String get gdmRetry => 'Try again';

  @override
  String get gdmRoleTeacher => 'Teacher';

  @override
  String get gdmRoleClassmate => 'Classmate';

  @override
  String get gdmRoleContact => 'Contact';

  @override
  String gdmLastActive(String when) {
    return 'Last message $when';
  }

  @override
  String gdmMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String gdmReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
      zero: 'No reports',
    );
    return '$_temp0';
  }

  @override
  String gdmBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages stopped by safety checks',
      one: '1 message stopped by safety checks',
    );
    return '$_temp0';
  }

  @override
  String gdmHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos or voice notes waiting for a moderator',
      one: '1 photo or voice note waiting for a moderator',
    );
    return '$_temp0';
  }

  @override
  String get gdmStop => 'Stop messages';

  @override
  String get gdmAllow => 'Allow again';

  @override
  String get gdmStopped => 'Messages stopped';

  @override
  String gdmStopConfirmTitle(String name) {
    return 'Stop messages from $name?';
  }

  @override
  String get gdmStopConfirmBody =>
      'They will not be able to message your learner, and your learner cannot message them. You can allow it again later.';

  @override
  String get gdmCancel => 'Cancel';

  @override
  String get gdmActionFailed => 'That did not work. Try again.';

  @override
  String get gdmUnknownName => 'Unknown user';

  @override
  String get gccJoinButton => 'Enter class code';

  @override
  String get gccTitle => 'Join a class';

  @override
  String get gccHint => 'Ask your teacher for the class code.';

  @override
  String get gccLabel => 'Class code';

  @override
  String get gccSubmit => 'Join';

  @override
  String get gccJoined => 'You joined the class.';

  @override
  String get gccWaitingTitle => 'Waiting for your guardian';

  @override
  String get gccWaitingBody =>
      'We asked your guardian to approve this class. You can join once they say yes.';

  @override
  String get gccNeedLink =>
      'Ask a parent or guardian to link to your account in Family hub first.';

  @override
  String get gccNeedAge =>
      'Confirm your age in settings before joining a class.';

  @override
  String get gccNotFound =>
      'No class has that code. Check it with your teacher.';

  @override
  String get gccAlready => 'You are already in this class.';

  @override
  String get gccError => 'Could not join right now. Try again.';

  @override
  String get gccEmpty => 'Enter the code first.';

  @override
  String get gccDone => 'Done';

  @override
  String get gtpTitle => 'Student requests';

  @override
  String get gtpOpen => 'Student requests';

  @override
  String get gtpWaitingSection => 'Waiting for a guardian';

  @override
  String get gtpWaitingHelp =>
      'These students used your class code. Their guardian decides; you do not need to do anything.';

  @override
  String get gtpWaitingEmpty => 'No one is waiting.';

  @override
  String get gtpSchoolSection => 'School accounts';

  @override
  String get gtpSchoolHelp =>
      'Teacher messages are off until you turn them on for each student. Only you can message them, and every message is checked.';

  @override
  String get gtpSchoolEmpty => 'No school accounts in this class.';

  @override
  String get gtpTeacherDm => 'Teacher messages';

  @override
  String get gtpPendingConsent => 'School consent pending';

  @override
  String gtpStudent(int id) {
    return 'Student #$id';
  }

  @override
  String gtpSince(String when) {
    return 'Asked $when';
  }

  @override
  String get gtpError => 'We could not load requests. Try again.';

  @override
  String get gtpNotTeacher => 'Only this class\'s teacher can see requests.';

  @override
  String get gccClose => 'Close';

  @override
  String get gccOpenFamilyHub => 'Open Family hub';

  @override
  String get gtpEmptyTitle => 'No student requests yet';

  @override
  String get gtpEmptyBody =>
      'Share your class code. Students who join will show up here.';

  @override
  String get gtpLocked => 'Locked until the school confirms consent';

  @override
  String get gmeTitle => 'How messages work for young learners';

  @override
  String get gmeBody =>
      'Messages from learners under 18 are not end-to-end encrypted so automated checks and moderators can help before harmful content is delivered.';

  @override
  String get gmeModHeading => 'What moderators may review';

  @override
  String get gmeMod1 => 'Message text in chats you approved';

  @override
  String get gmeMod2 => 'Safety signals from automated screening';

  @override
  String get gmeMod3 => 'Reports from learners or guardians';

  @override
  String get gmeTradeoff =>
      'Adult encrypted chats hide content from moderation; child accounts stay on moderated messaging.';

  @override
  String get gmeLoadError =>
      'We could not load this guide right now. Pull to refresh or try again when you are online.';

  @override
  String get gmeOffline =>
      'You are offline. Showing the last saved explanation.';

  @override
  String get gmeLoading => 'Loading messaging guide';

  @override
  String get gmeRetry => 'Try again';

  @override
  String get gmeTileTitle => 'How learner messages stay safe';

  @override
  String get gmeTileSubtitle => 'Why chats are moderated and not encrypted';

  @override
  String get gcirTitle => 'Your circles';

  @override
  String get gcirLoadError => 'We could not load your circles right now.';

  @override
  String get gcirOffline =>
      'You are offline. Your circles will appear when you reconnect.';

  @override
  String get gcirRetry => 'Retry';

  @override
  String get gcirEmpty =>
      'Start a study circle or join a language village to learn together.';

  @override
  String get gcirEmptyTitle => 'No circles yet';

  @override
  String gcirOpen(int count, int max) {
    return '$count of $max members · Open';
  }

  @override
  String gcirFull(int count) {
    return 'Full · $count members';
  }

  @override
  String gcirOpensAt(int count, int min) {
    return '$count members · Opens at $min';
  }

  @override
  String get gcirFallbackName => 'Circle';

  @override
  String get gapTitle => 'Group approvals';

  @override
  String get gapLearnerFallback => 'Your learner';

  @override
  String get gapDenyConfirmTitle => 'Deny this request?';

  @override
  String gapDenyConfirmBody(String child, String group) {
    return '$child will not join $group. They can ask again later.';
  }

  @override
  String get gapCancel => 'Cancel';

  @override
  String get gapDeny => 'Deny';

  @override
  String get gapApprove => 'Approve';

  @override
  String get gapRevoke => 'Revoke';

  @override
  String gapApprovedToast(String group) {
    return 'Approved: $group';
  }

  @override
  String gapDeniedToast(String group) {
    return 'Denied: $group';
  }

  @override
  String gapRevokedToast(String group) {
    return 'Approval revoked: $group';
  }

  @override
  String get gapActionFailed => 'That did not go through. Please try again.';

  @override
  String get gapReview => 'Needs your review';

  @override
  String get gapDecided => 'Decided';

  @override
  String get gapLoadError =>
      'Approvals could not load. Check your connection and try again.';

  @override
  String get gapEmptyTitle => 'No requests right now';

  @override
  String get gapEmptyBody =>
      'When your learner asks to join a circle or class, it will appear here for you to approve or deny.';

  @override
  String get gapRefresh => 'Refresh';

  @override
  String get gapOffline => 'You are offline. Showing the last list we loaded.';

  @override
  String get gapLoading => 'Loading approvals';

  @override
  String get gapRetry => 'Try again';

  @override
  String get gapStatusApproved => 'Approved';

  @override
  String get gapStatusExpired => 'Expired';

  @override
  String get gapStatusRevoked => 'Revoked';

  @override
  String get gapStatusDenied => 'Denied';

  @override
  String get gapStatusReapprove => 'Approve again';

  @override
  String get gapStatusWaiting => 'Waiting for you';

  @override
  String get gapModerated => 'Messages are checked by moderators';

  @override
  String get gapApprovalRequired => 'Joining needs your approval';

  @override
  String get gapOpenCommunity => 'Open community';

  @override
  String get gapKindCircle => 'Circle';

  @override
  String get gapKindClassroom => 'Class';

  @override
  String gapWhyCircle(String child, String group) {
    return '$child wants to join the circle $group';
  }

  @override
  String gapWhyClass(String child, String group) {
    return '$child wants to join the class $group';
  }

  @override
  String gapMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String gapAdults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adults',
      one: '1 adult',
    );
    return '$_temp0';
  }

  @override
  String gapExpires(String date) {
    return 'Approval ends $date';
  }

  @override
  String get gccFormatHint => '6–8 letters or numbers, from your teacher';

  @override
  String get gccChecking => 'Checking the code…';

  @override
  String get gcirLoading => 'Loading circles';

  @override
  String get gcirUseInviteLink => 'Use invite link';

  @override
  String get gcirJoinWithCode => 'Join with a class code';

  @override
  String get gcirExplore => 'Explore villages';

  @override
  String get gcirPillOpen => 'Open';

  @override
  String get gcirPillFull => 'Full';

  @override
  String get gcirPillSoon => 'Starting soon';

  @override
  String get gcirJoined => 'Joined';

  @override
  String get gcirSuggested => 'Suggested';

  @override
  String gcirMemberCount(int count) {
    return '$count members';
  }

  @override
  String get gdmLoading => 'Loading contacts';

  @override
  String gdmTitleFor(String name) {
    return 'Who is messaging $name';
  }

  @override
  String get gfamHubTitle => 'Family hub';

  @override
  String get gfamModeHub => 'Guardian hub';

  @override
  String get gfamModeInvite => 'Learner invite';

  @override
  String get gfamStatusActive => 'Approved';

  @override
  String get gfamStatusVerifying => 'Needs your consent';

  @override
  String get gfamStatusWithdrawn => 'Consent withdrawn';

  @override
  String gfamWhoMessagesName(String name) {
    return 'Who messages $name';
  }

  @override
  String get gfamWhoMessagesYours => 'Who messages your learner';

  @override
  String get gmeSecCheckedTitle => 'Messages are checked first';

  @override
  String get gmeSecHeldTitle => 'Photos, voice notes and links wait for review';

  @override
  String get gmeSecHeldBody =>
      'When an adult sends a photo, voice note or link to a young learner, it is held until a moderator checks it. Your learner sees it only after it is cleared.';

  @override
  String get gmeSecStopTitle => 'You can stop a contact';

  @override
  String get gmeSecStopBody =>
      'In Family hub, open Messages and choose Stop. That person can no longer message your learner.';

  @override
  String get gmeSecTeacherTitle => 'Teachers need your approval';

  @override
  String get gmeSecTeacherBody =>
      'A teacher can message your learner only in a class you approved, or when the school has consent and the teacher turns on messages. That permission ends on its expiry date.';

  @override
  String gtpDmOnTitle(String name) {
    return 'Turn on messages with $name?';
  }

  @override
  String gtpDmOffTitle(String name) {
    return 'Turn off messages with $name?';
  }

  @override
  String get gtpDmOnBody =>
      'The school\'s consent covers this. Messages stay moderated, and this lasts one year unless you turn it off.';

  @override
  String get gtpDmOffBody =>
      'You will no longer be able to message this student directly.';

  @override
  String get gtpDmOnAction => 'Turn on';

  @override
  String get gtpDmOffAction => 'Turn off';

  @override
  String gtpDmUntil(String date) {
    return 'Messages on until $date';
  }

  @override
  String get gtpLoading => 'Loading students';

  @override
  String get gfamModeHubLabel => 'Guardian hub, show linked learners';

  @override
  String get gfamModeInviteLabel => 'Learner invite, create a code to share';

  @override
  String get gfamInviteSectionTitle => 'Learner waiting for you?';

  @override
  String get gfamAcceptInviteHint =>
      'Paste the invite code from their LingAfriq app.';

  @override
  String get gfamInviteCodeLabel => 'Invite code';

  @override
  String get gfamYourNameHint => 'Your name (shown to the learner)';

  @override
  String get gfamLinkedLearners => 'Linked learners';

  @override
  String get gfamLinkLearner => 'Link learner';

  @override
  String get gdmEmptyAction => 'How messaging works';

  @override
  String gccJoinedNamed(String className) {
    return 'You joined $className';
  }

  @override
  String get gccJoinedNext =>
      'Your teacher can now share lessons and messages with you here.';

  @override
  String gcirLastActivity(String date) {
    return 'Last activity $date';
  }

  @override
  String get gfamRegimeNdpa => 'Nigeria data protection law (NDPA 2023)';

  @override
  String get gfamRegimeOther => 'Child privacy rules';

  @override
  String get gfamMembersTitle => 'Your family';

  @override
  String get gfamYou => 'You';

  @override
  String get gfamYouInitial => 'Y';

  @override
  String get gfamRoleGuardian => 'Guardian';

  @override
  String get gfamRoleLearner => 'Learner';

  @override
  String gfamNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests need you',
      one: '1 request needs you',
    );
    return '$_temp0';
  }

  @override
  String get gfamNeedsYouAction => 'Review';

  @override
  String get gapNotNow => 'Not now';

  @override
  String get gapNotNowToast => 'Saved for later. It stays in your list.';

  @override
  String get gapShowAgain => 'Show';

  @override
  String gapApprovingAs(String name) {
    return 'You\'re approving as $name (Parent)';
  }

  @override
  String get gapApprovingAsYou =>
      'You\'re approving as the parent on this account';

  @override
  String gapAudit(String status, String time) {
    return '$status by you · $time';
  }

  @override
  String gapAuditThisPhone(String status, String time) {
    return '$status by you · $time · this phone';
  }

  @override
  String get gapPendingSync => 'Pending sync';

  @override
  String get gapSavedOffline =>
      'Saved offline. We\'ll send it when you\'re back online.';

  @override
  String gdmSummary(int count, int fresh) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts',
      one: '1 contact',
    );
    return '$_temp0 · $fresh new this week';
  }

  @override
  String get gdmFilterAll => 'All';

  @override
  String get gdmFilterNew => 'New';

  @override
  String get gdmFilterStopped => 'Stopped';

  @override
  String get gdmFilterMedia => 'Media waiting';

  @override
  String get gdmFilterEmpty => 'No contacts match this filter.';

  @override
  String gdmStoppedToast(String name) {
    return '$name can\'t message your learner now';
  }

  @override
  String get gdmUndo => 'Undo';

  @override
  String get gccCheck => 'Check code';

  @override
  String get gccPreviewTitle => 'Is this your class?';

  @override
  String gccPreviewTeacher(String name) {
    return 'Teacher: $name';
  }

  @override
  String gccPreviewMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count learners',
      one: '1 learner',
      zero: 'No learners yet',
    );
    return '$_temp0';
  }

  @override
  String get gccPreviewChange => 'Use a different code';

  @override
  String get gtpVerified => 'Verified by school';

  @override
  String gtpAllowUntil(String date) {
    return 'Allow until $date';
  }

  @override
  String gtpExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expires in $count days',
      one: 'Expires in 1 day',
      zero: 'Expires today',
    );
    return '$_temp0';
  }

  @override
  String get commonActionContinue => 'Continue';

  @override
  String get commonActionSave => 'Save';

  @override
  String get commonActionTryAgain => 'Try again';

  @override
  String get commonActionClose => 'Close';

  @override
  String get commonActionShowMore => 'Show more';

  @override
  String get commonStateUnavailable => 'Unavailable';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSelectBirthYear => 'Select birth year';

  @override
  String onboardingBirthYearValue(String value) {
    return 'Birth year, $value';
  }

  @override
  String get onboardingContinueToLessons => 'Continue to lessons';

  @override
  String get onboardingWeCouldNotSaveThatYear =>
      'We could not save that year. Try again.';

  @override
  String get onboardingChooseTheYearYouWereBorn =>
      'Choose the year you were born to continue.';

  @override
  String get onboardingYourAccountIsReadyForLessons =>
      'Your account is ready for lessons, but chat, Village, and purchases stay paused until a guardian approves.';

  @override
  String get onboardingWeNeedAGuardian => 'We need a guardian';

  @override
  String get onboardingYouAlreadyEnteredABirthYear =>
      'You already entered a birth year on this device. If something looks wrong, ask a guardian to help from their account.';

  @override
  String get onboardingWeUseThisToKeepLearners =>
      'We use this to keep learners safe and unlock the right features for your age. We only ask for the year, and we store your age group, not the year itself.';

  @override
  String get onboardingWhatYearWereYouBorn => 'What year were you born?';

  @override
  String onboardingPendingsyncsPendingSyncValue(
    String pendingSyncs,
    String value,
  ) {
    return '$pendingSyncs pending sync$value';
  }

  @override
  String get onboardingCouldNotVerifyAvailabilityYouCan =>
      'Could not verify availability. You can still continue.';

  @override
  String get onboardingOnlyLettersNumbersAndUnderscoresAre =>
      'Only letters, numbers, and underscores are allowed';

  @override
  String get onboardingUsernameMustBe30CharactersOr =>
      'Username must be 30 characters or less';

  @override
  String get onboardingUsernameMustBeAtLeast3 =>
      'Username must be at least 3 characters';

  @override
  String get onboardingUsernameIsAlreadyTaken => '✗ Username is already taken';

  @override
  String get onboardingUsernameIsAvailable => '✓ Username is available';

  @override
  String get onboardingCheckingAvailability => 'Checking availability...';

  @override
  String get onboardingEnterAUsername330Characters =>
      'Enter a username (3-30 characters, letters, numbers, and underscores only)';

  @override
  String get onboardingCompleteOnboarding => 'Complete Onboarding';

  @override
  String get onboardingChooseAUniqueUsername => 'Choose a unique username';

  @override
  String get onboardingUsername => 'Username';

  @override
  String get onboardingChangeAvatar => 'Change Avatar';

  @override
  String get onboardingSetYourUsernameAvatarIsOptional =>
      'Set your username (avatar is optional)';

  @override
  String get onboardingCompleteYourProfile => 'Complete Your Profile';

  @override
  String get onboardingEnableReminders => 'Enable Reminders';

  @override
  String get onboardingPreferredTimeOfDay => 'Preferred Time of Day';

  @override
  String onboardingValueMinutesPerDay(String value) {
    return '$value minutes per day';
  }

  @override
  String onboardingValueMinutes(String value) {
    return '$value minutes';
  }

  @override
  String get onboardingDailyDurationMinutes => 'Daily Duration (minutes)';

  @override
  String get onboardingWhenAndHowLongDoYou =>
      'When and how long do you want to learn?';

  @override
  String get onboardingSetYourLearningSchedule => 'Set your learning schedule';

  @override
  String get onboardingHowShouldPolieCommunicateWithYou =>
      'How should LingAI communicate with you?';

  @override
  String get onboardingWhatToneDoYouPrefer => 'What tone do you prefer?';

  @override
  String get onboardingHowFastDoYouWantTo => 'How fast do you want to learn?';

  @override
  String get onboardingWhatPaceDoYouPrefer => 'What pace do you prefer?';

  @override
  String get onboardingSelectYourPreferredLearningStyle =>
      'Select your preferred learning style';

  @override
  String get onboardingHowDoYouLearnBest => 'How do you learn best?';

  @override
  String get onboardingChooseYourMainLearningObjective =>
      'Choose your main learning objective';

  @override
  String get onboardingWhatSYourPrimaryGoal => 'What\'s your primary goal?';

  @override
  String get onboardingChooseYourDailyLearningGoal =>
      'Choose your daily learning goal';

  @override
  String get onboardingHowMuchTimeCanYouCommit =>
      'How much time can you commit daily?';

  @override
  String get onboardingDedicatedStudy => 'Dedicated study';

  @override
  String get onboardingText20Min => '20 min';

  @override
  String get onboardingBalanced => 'Balanced';

  @override
  String get onboardingText15Min => '15 min';

  @override
  String get onboardingLightLearning => 'Light learning';

  @override
  String get onboardingText10Min => '10 min';

  @override
  String get onboardingQuickPractice => 'Quick practice';

  @override
  String get onboardingText5Min => '5 min';

  @override
  String get onboardingSelectAllThatApply => 'Select all that apply';

  @override
  String get onboardingWhyAreYouLearning => 'Why are you learning?';

  @override
  String get onboardingThisHelpsUsPersonalizeYourExperience =>
      'This helps us personalize your experience';

  @override
  String get onboardingWhatSYourAgeCategory => 'What\'s your age category?';

  @override
  String get onboardingSelectTheLanguageYouWantTo =>
      'Select the language you want to learn';

  @override
  String get onboardingWhatLanguageDoYouWishTo =>
      'What language do you wish to learn first?';

  @override
  String get onboardingXhosa => 'Xhosa';

  @override
  String get onboardingZulu => 'Zulu';

  @override
  String get onboardingSwahili => 'Swahili';

  @override
  String get onboardingNigerianPidginEnglish => 'Nigerian Pidgin English';

  @override
  String get onboardingIgbo => 'Igbo';

  @override
  String get onboardingHausa => 'Hausa';

  @override
  String get onboardingYoruba => 'Yoruba';

  @override
  String get onboardingHelpUsPersonalizeYourLearningExperienc =>
      'Help us personalize your learning experience';

  @override
  String get onboardingWhatSYourCurrentLevel => 'What\'s your current level?';

  @override
  String get onboardingISpeakThisLanguageNatively =>
      'I speak this language natively';

  @override
  String get onboardingNative => 'Native';

  @override
  String get onboardingIMQuiteFluent => 'I\'m quite fluent';

  @override
  String get onboardingAdvanced => 'Advanced';

  @override
  String get onboardingICanHaveBasicConversations =>
      'I can have basic conversations';

  @override
  String get onboardingIntermediate => 'Intermediate';

  @override
  String get onboardingIKnowAFewWords => 'I know a few words';

  @override
  String get onboardingElementary => 'Elementary';

  @override
  String get onboardingIMJustStartingOut => 'I\'m just starting out';

  @override
  String get onboardingBeginner => 'Beginner';

  @override
  String get onboardingContinueToNextStep => 'Continue to next step';

  @override
  String get onboardingSearchLanguages => 'Search languages...';

  @override
  String get onboardingSearchLanguagesea93 => 'Search languages';

  @override
  String get onboardingAllLanguages => 'All Languages';

  @override
  String onboardingShowAllLanguagesValueMore(String value) {
    return 'Show All Languages ($value more)';
  }

  @override
  String onboardingShowAllLanguagesValueMoreLanguages(String value) {
    return 'Show all languages. $value more languages available.';
  }

  @override
  String onboardingSelectValueAsProficiencyLanguageValue2(
    String value,
    String value2,
  ) {
    return 'Select $value as proficiency language. $value2';
  }

  @override
  String get onboardingPopularLanguages => 'Popular Languages';

  @override
  String get onboardingWeLlTranslateAllInApp =>
      'We\'ll translate all in-app content to this language';

  @override
  String get onboardingWhatLanguageDoYouSpeak => 'What language do you speak?';

  @override
  String get onboardingPolish => 'Polish';

  @override
  String get onboardingDutch => 'Dutch';

  @override
  String get onboardingTurkish => 'Turkish';

  @override
  String get onboardingRussian => 'Russian';

  @override
  String get onboardingHindi => 'Hindi';

  @override
  String get onboardingKorean => 'Korean';

  @override
  String get onboardingJapanese => 'Japanese';

  @override
  String get onboardingChinese => 'Chinese';

  @override
  String get onboardingItalian => 'Italian';

  @override
  String get onboardingGerman => 'German';

  @override
  String get onboardingBerber => 'Berber';

  @override
  String get onboardingArabic => 'Arabic';

  @override
  String get onboardingSango => 'Sango';

  @override
  String get onboardingKongo => 'Kongo';

  @override
  String get onboardingLingala => 'Lingala';

  @override
  String get onboardingChichewa => 'Chichewa';

  @override
  String get onboardingNdebele => 'Ndebele';

  @override
  String get onboardingSwati => 'Swati';

  @override
  String get onboardingTsonga => 'Tsonga';

  @override
  String get onboardingVenda => 'Venda';

  @override
  String get onboardingSetswana => 'Setswana';

  @override
  String get onboardingSesotho => 'Sesotho';

  @override
  String get onboardingAfrikaans => 'Afrikaans';

  @override
  String get onboardingSomali => 'Somali';

  @override
  String get onboardingOromo => 'Oromo';

  @override
  String get onboardingTigrinya => 'Tigrinya';

  @override
  String get onboardingAmharic => 'Amharic';

  @override
  String get onboardingKirundi => 'Kirundi';

  @override
  String get onboardingKinyarwanda => 'Kinyarwanda';

  @override
  String get onboardingLuganda => 'Luganda';

  @override
  String get onboardingLuo => 'Luo';

  @override
  String get onboardingKikuyu => 'Kikuyu';

  @override
  String get onboardingFon => 'Fon';

  @override
  String get onboardingEwe => 'Ewe';

  @override
  String get onboardingAkan => 'Akan';

  @override
  String get onboardingBambara => 'Bambara';

  @override
  String get onboardingFulfulde => 'Fulfulde';

  @override
  String get onboardingTwi => 'Twi';

  @override
  String get onboardingWolof => 'Wolof';

  @override
  String get onboardingNigerianPidgin => 'Nigerian Pidgin';

  @override
  String get onboardingSpanish => 'Spanish';

  @override
  String get onboardingPortuguese => 'Portuguese';

  @override
  String get onboardingFrench => 'French';

  @override
  String get onboardingEnglish => 'English';

  @override
  String get onboardingTakeTest => 'Take Test';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String onboardingWouldYouLikeToTakeA(String learningLanguage) {
    return 'Would you like to take a placement test to assess your current level in $learningLanguage? You can skip this and take it later.';
  }

  @override
  String get onboardingTakePlacementTest => 'Take Placement Test?';

  @override
  String onboardingProgresspercent(String progressPercent) {
    return '$progressPercent%';
  }

  @override
  String onboardingStepValueOfTotalsteps(String value, String totalSteps) {
    return 'Step $value of $totalSteps';
  }

  @override
  String get onboardingSkipOnboarding => 'Skip onboarding';

  @override
  String get onboardingOnboarding => 'Onboarding';

  @override
  String get onboardingGoBackToPreviousStep => 'Go back to previous step';

  @override
  String onboardingOnboardingProgressStepValueOfTotalstep(
    String value,
    String totalSteps,
    String progressPercent,
  ) {
    return 'Onboarding progress. Step $value of $totalSteps. $progressPercent percent complete.';
  }

  @override
  String get onboardingSkipTest => 'Skip test';

  @override
  String onboardingQuestionValueOfTotalquestions(
    String value,
    String totalQuestions,
  ) {
    return 'Question $value of $totalQuestions';
  }

  @override
  String get onboardingSkipForNowStartAsBeginner =>
      'Skip for now (start as beginner)';

  @override
  String get onboardingStartAssessment => 'Start Assessment';

  @override
  String get onboardingAnswer3QuickQuestionsToHelp =>
      'Answer 3 quick questions to help us personalize your learning journey.';

  @override
  String get onboardingLetUsSeeWhereYouStand =>
      'Let us see where you stand, traveler.';

  @override
  String get onboardingUnderstandComplexDiscussions =>
      'Understand complex discussions';

  @override
  String get onboardingUnderstandMostEverydayConversations =>
      'Understand most everyday conversations';

  @override
  String get onboardingUnderstandShortSimpleConversations =>
      'Understand short, simple conversations';

  @override
  String get onboardingUnderstandGreetingsAndSimpleWords =>
      'Understand greetings and simple words';

  @override
  String get onboardingCannotUnderstandAnything => 'Cannot understand anything';

  @override
  String get onboardingHowConfidentAreYouInUnderstanding =>
      'How confident are you in understanding spoken African languages?';

  @override
  String get onboardingICanReadFluently => 'I can read fluently';

  @override
  String get onboardingICanReadSentences => 'I can read sentences';

  @override
  String get onboardingICanReadSimpleWords => 'I can read simple words';

  @override
  String get onboardingICanRecognizeSomeLettersCharacters =>
      'I can recognize some letters/characters';

  @override
  String get onboardingNotAtAll => 'Not at all';

  @override
  String get onboardingCanYouReadOrWriteIn =>
      'Can you read or write in the African language you want to learn?';

  @override
  String get onboardingAdvancedSpeakFluently => 'Advanced - speak fluently';

  @override
  String get onboardingIntermediateCanHoldConversations =>
      'Intermediate - can hold conversations';

  @override
  String get onboardingBasicCanIntroduceMyself =>
      'Basic - can introduce myself';

  @override
  String get onboardingSomeExposureKnowAFewWords =>
      'Some exposure - know a few words';

  @override
  String get onboardingCompleteBeginnerNeverLearnedOne =>
      'Complete beginner - never learned one';

  @override
  String get onboardingHowWouldYouDescribeYourFamiliarity =>
      'How would you describe your familiarity with African languages?';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingEnterYourUsername => 'Enter your username';

  @override
  String get onboardingALearnerWithoutANameIs =>
      'A learner without a name is a drum without a rhythm!\nTell us what you wish to be called.';

  @override
  String get onboardingBuildYourClan => 'Build your clan.';

  @override
  String get onboardingIAmTheHealerLetMe =>
      'I am the Healer.\nLet me make your journey smooth.';

  @override
  String get onboardingGamification => 'Gamification';

  @override
  String get onboardingTonePreference => 'Tone Preference';

  @override
  String get onboardingIAmAminaTheGriotHow =>
      'I am Amina the Griot.\nHow shall I speak to you?';

  @override
  String get onboardingChooseYourPath => 'Choose your path.';

  @override
  String get onboardingBrainTraining => 'Brain Training';

  @override
  String get onboardingConfidence => 'Confidence';

  @override
  String get onboardingAcademic => 'Academic';

  @override
  String get onboardingBusiness => 'Business';

  @override
  String get onboardingHeritage => 'Heritage';

  @override
  String get onboardingTravel => 'Travel';

  @override
  String get onboardingIAmZawadiKeeperOfTime =>
      'I am Zawadi, keeper of time.\nWhen shall we train your tongue?';

  @override
  String get onboardingIAmNuruTheRhythmMaster =>
      'I am Nuru the Rhythm Master.\nTap the drum that sings to your spirit.';

  @override
  String get onboardingWhatSYourLevel => 'What\'s your level?';

  @override
  String get onboardingSelectLanguage => 'Select Language';

  @override
  String get onboardingIAmAdisaTheWeaverChoose =>
      'I am Adisa, the Weaver.\nChoose the threads of your voice.';

  @override
  String get onboardingTellMeWhoAreYou => 'Tell me: who are you?';

  @override
  String get onboardingWelcomeTravelerIAmPaLingafriq =>
      'Welcome, traveler. I am Pa LingAfriq,\nkeeper of the village memory.';

  @override
  String get onboardingBeginJourney => 'Begin Journey';

  @override
  String get onboardingTheLanguageVillageYourJourneyBegins =>
      'The Language Village\nYour journey begins here';

  @override
  String get onboardingWelcomeToKijijiChaLugha =>
      'Welcome to\nKijiji cha Lugha';

  @override
  String get onboardingLoading => 'Loading...';

  @override
  String get onboardingAlreadyLearningLogIn => 'Already learning? Log in';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingChooseYourPathAndUnlockNew =>
      'Choose your path and unlock new opportunities';

  @override
  String get onboardingYourLanguageJourneyStartsHere =>
      'Your Language Journey\nStarts Here!';

  @override
  String get onboardingPrioritizeHowYourCommunityReallySpeaks =>
      'Prioritize how your community really speaks';

  @override
  String get onboardingLocalDialectHeritage => 'Local Dialect & Heritage';

  @override
  String get onboardingPrepareForStudiesAndBroadenKnowledge =>
      'Prepare for studies and broaden knowledge';

  @override
  String get onboardingExcelAcademically => 'Excel Academically';

  @override
  String get onboardingOpenDoorsToInternationalOpportunities =>
      'Open doors to international opportunities';

  @override
  String get onboardingBoostYourCareer => 'Boost Your Career';

  @override
  String get onboardingDiscoverTheRichHeritageOfAfrican =>
      'Discover the rich heritage of African languages';

  @override
  String get onboardingExploreCultures => 'Explore Cultures';

  @override
  String get onboardingExplore54Countries2000LanguagesAnd =>
      'Explore 54 countries, 2000+ languages,\nand connect with 1+ billion voices';

  @override
  String get onboardingReadyForAPanAfricanAdventure =>
      'Ready for a\npan-African adventure?';

  @override
  String get onboardingLearnANewLanguageTheFun =>
      'Learn a new language,\nthe fun way';

  @override
  String get onboardingLearnAboutHistoryTraditionsAndCultural =>
      'Learn about history, traditions, and cultural expressions';

  @override
  String get onboardingConnectWithCulture => 'Connect with culture';

  @override
  String get onboardingStayMotivatedWithPersonalizedChallenge =>
      'Stay motivated with personalized challenges and daily goals';

  @override
  String get onboardingTrackYourProgress => 'Track your progress';

  @override
  String get onboardingFunBiteSizedLessonsMakeLearning =>
      'Fun, bite-sized lessons make learning addictive and effective';

  @override
  String get onboardingLearnLanguagesPlayGames => 'Learn languages, play games';

  @override
  String get onboardingDiscoverTheBeautyOfAfricanLanguages =>
      'Discover the beauty of African languages';

  @override
  String get onboardingYourJourneyToFluencyStartsNow =>
      'Your journey to fluency\nstarts now!';

  @override
  String get onboardingWhatDoWeOfferUniqely => 'What Do We Offer Uniqely';

  @override
  String get onboardingText54Countries2000Languages1Billion =>
      '54 countries, 2000+ languages, 1+ billion voices. One origin. ';

  @override
  String onboardingValueValue2(String value, String value2) {
    return '$value / $value2';
  }

  @override
  String get onboardingPlacementTest => 'Placement Test';

  @override
  String get onboardingGoBack => 'Go Back';

  @override
  String get onboardingPleaseTryAgainLater => 'Please try again later.';

  @override
  String get onboardingPlacementQuestionsAreNotAvailableRight =>
      'Placement questions are not available right now.';

  @override
  String get onboardingLoadingPlacementTest => 'Loading placement test...';

  @override
  String get onboardingAreasForImprovement => 'Areas for Improvement';

  @override
  String get onboardingYourProficiencyLevel => 'Your Proficiency Level';

  @override
  String get onboardingPlacementTestComplete => 'Placement Test Complete!';

  @override
  String get onboardingPrevious => 'Previous';

  @override
  String get onboardingYourAnswer => 'Your Answer';

  @override
  String get onboardingSelected => 'Selected';

  @override
  String onboardingAnswerOptionOptionValue(String option, String value) {
    return 'Answer option: $option$value';
  }

  @override
  String onboardingQuestionValueOfValue2(String value, String value2) {
    return 'Question $value of $value2';
  }

  @override
  String onboardingValueOfValue2(String value, String value2) {
    return '$value of $value2';
  }

  @override
  String onboardingProgressQuestionValueOfValue2(String value, String value2) {
    return 'Progress: question $value of $value2';
  }

  @override
  String get onboardingLoadingTest => 'Loading test...';

  @override
  String get onboardingTryAgain => 'Try Again';

  @override
  String get onboardingContinueWithoutTest => 'Continue Without Test';

  @override
  String get onboardingWeCouldnTConnectToThe =>
      'We couldn\'t connect to the server to generate your placement test. You can continue without it and take it later from your profile.';

  @override
  String get onboardingUnableToGeneratePlacementTest =>
      'Unable to Generate Placement Test';

  @override
  String get onboardingGeneratingYourPlacementTest =>
      'Generating your placement test...';

  @override
  String get onboardingPleaseAnswerAllQuestions =>
      'Please answer all questions';

  @override
  String get onboardingEngageWithNativeContent => 'Engage with native content';

  @override
  String get onboardingFocusOnFluencyAndNuance => 'Focus on fluency and nuance';

  @override
  String get onboardingAdvancedLessonsRecommended =>
      'Advanced lessons recommended';

  @override
  String get onboardingExpandVocabularyInSpecificTopics =>
      'Expand vocabulary in specific topics';

  @override
  String get onboardingPracticeConversationSkills =>
      'Practice conversation skills';

  @override
  String get onboardingContinueWithIntermediateContent =>
      'Continue with intermediate content';

  @override
  String get onboardingPracticePronunciationDaily =>
      'Practice pronunciation daily';

  @override
  String get onboardingFocusOnVocabularyBuilding =>
      'Focus on vocabulary building';

  @override
  String get onboardingStartWithBeginnerLessons =>
      'Start with beginner lessons';

  @override
  String get onboardingStartWithTheFirstLessonsA =>
      'Start with the first lessons. A level waits until calibrated items are available.';

  @override
  String get onboardingSomeGrammarConceptsNeedReview =>
      'Some grammar concepts need review';

  @override
  String get onboardingGrammarFundamentalsNeeded =>
      'Grammar fundamentals needed';

  @override
  String get onboardingNeedToBuildVocabulary => 'Need to build vocabulary';

  @override
  String get onboardingWillingnessToLearn => 'Willingness to learn';

  @override
  String get onboardingBasicVocabularyKnowledge => 'Basic vocabulary knowledge';

  @override
  String get onboardingGoodUnderstandingOfBasicGrammar =>
      'Good understanding of basic grammar';

  @override
  String get onboardingStrongVocabularyFoundation =>
      'Strong vocabulary foundation';

  @override
  String get onboardingAPreciseLevelNeedsMoreCalibrated =>
      'A precise level needs more calibrated items';

  @override
  String get onboardingKeepLearningMyParentWillAdd =>
      'Keep learning. My parent will add it later';

  @override
  String get onboardingParentSEmail => 'Parent\'s email';

  @override
  String get onboardingAParentOrGuardianSaysYes =>
      'A parent or guardian says yes before you chat or share. Add their email so they can approve your account.';

  @override
  String get onboardingAskAParent => 'Ask a parent';

  @override
  String get onboardingYourProfileStaysPrivateAndAdults =>
      'Your profile stays private, and adults cannot send you direct messages.';

  @override
  String get onboardingTypeItInstead => 'Type it instead';

  @override
  String onboardingValue(String value) {
    return '$value';
  }

  @override
  String get onboardingSwipeUpOrDownToChange =>
      'Swipe up or down to change the year';

  @override
  String get onboardingBirthYear => 'Birth year';

  @override
  String get onboardingUseTheYearWheel => 'Use the year wheel';

  @override
  String onboardingForExampleValue(String value) {
    return 'For example $value';
  }

  @override
  String get onboardingThisHelpsUsKeepLingafriqRight =>
      'This helps us keep LingAfriq right for you. We only ask for the year.';

  @override
  String onboardingMinutesMin(String minutes) {
    return '$minutes min';
  }

  @override
  String get onboardingYouCanChangeThisAnyTime =>
      'You can change this any time in Settings.';

  @override
  String get onboardingHowMuchTimeADayFeels =>
      'How much time a day feels right?';

  @override
  String get onboardingForATripOrABig => 'For a trip or a big day soon';

  @override
  String get onboardingHoldAShortChatInWeeks => 'Hold a short chat in weeks';

  @override
  String get onboardingAGoodDailyStart => 'A good daily start';

  @override
  String get onboardingAGreetingADay => 'A greeting a day';

  @override
  String get onboardingCanTSpeakNow => 'Can\'t speak now';

  @override
  String get onboardingISaidIt => 'I said it';

  @override
  String onboardingMarkThatYouSaidValue(String value) {
    return 'Mark that you said $value';
  }

  @override
  String get onboardingSayItWithPolie => 'Say it with LingAI';

  @override
  String get onboardingTapTheGreeting => 'Tap the greeting';

  @override
  String get onboardingWeCouldNotPlaySoundRight =>
      'We could not play sound right now. You can still continue.';

  @override
  String get onboardingPlayGreeting => 'Play greeting';

  @override
  String get onboardingAudioUnavailable => 'Audio unavailable';

  @override
  String get onboardingHeardIt => 'Heard it';

  @override
  String onboardingPlayGreetingValue(String value) {
    return 'Play greeting $value';
  }

  @override
  String get onboardingPlayingGreeting => 'Playing greeting';

  @override
  String get onboardingGreetingPlayed => 'Greeting played';

  @override
  String onboardingHearValue(String value) {
    return 'Hear: $value';
  }

  @override
  String onboardingA60SecondTasteOfValue(String value) {
    return 'A 60-second taste of $value. Hear, tap, say.';
  }

  @override
  String get onboardingYourFirstWin => 'Your first win';

  @override
  String get onboardingLessonDone => 'Lesson done';

  @override
  String get onboardingNewWord => 'New word';

  @override
  String get onboardingCelebrateProgressNotPerfection =>
      'Celebrate progress, not perfection.';

  @override
  String get onboardingYouDidIt => 'You did it!';

  @override
  String get onboardingKeepGoing => 'Keep going';

  @override
  String get onboardingInaKwana => 'Ina kwana';

  @override
  String onboardingWordsWordsInYourBasket(String words) {
    return '$words words in your basket';
  }

  @override
  String get onboardingPolieIsKeepingYourSeatIn =>
      'LingAI is keeping your seat in the village.';

  @override
  String get onboardingKB => 'Ẹ kú àbọ̀';

  @override
  String get onboardingText => 'እንኳን ደህና መጡ';

  @override
  String get onboardingHowFar => 'How far?';

  @override
  String get onboardingDalalAkJMm => 'Dalal ak jàmm';

  @override
  String onboardingValueValue26468(String value, String value2) {
    return '$value · $value2';
  }

  @override
  String get onboardingTryARegionAScriptName =>
      'Try a region, a script name, or clear the box.';

  @override
  String get onboardingNoLanguagesMatchThatSearch =>
      'No languages match that search.';

  @override
  String get onboardingNoLanguagesMatchYourSearch =>
      'No languages match your search';

  @override
  String get onboardingISpeak => 'I speak';

  @override
  String get onboardingWhatDoYouWantToLearn => 'What do you want to learn?';

  @override
  String get onboardingNorthAfrica => 'North Africa';

  @override
  String get onboardingText526f => 'ⵜⴰⵎⴰⵣⵉⵖⵜ';

  @override
  String get onboardingTamazight => 'Tamazight';

  @override
  String get onboardingTextd271 => 'الدارجة';

  @override
  String get onboardingDarija => 'Darija';

  @override
  String get onboardingSouthernAfrica => 'Southern Africa';

  @override
  String get onboardingIsixhosa => 'isiXhosa';

  @override
  String get onboardingIsizulu => 'isiZulu';

  @override
  String get onboardingEastAfrica => 'East Africa';

  @override
  String get onboardingText91cf => 'አማርኛ';

  @override
  String get onboardingKiswahili => 'Kiswahili';

  @override
  String get onboardingWestAfrica => 'West Africa';

  @override
  String get onboardingNaij => 'Naijá';

  @override
  String get onboardingAsSIgbo => 'Asụsụ Igbo';

  @override
  String get onboardingDYorB => 'Èdè Yorùbá';

  @override
  String get onboardingText9970 => 'العربية';

  @override
  String get onboardingPortuguS => 'Português';

  @override
  String get onboardingFranAis => 'Français';

  @override
  String get onboardingPickTheStyleThatFeelsMost =>
      'Pick the style that feels most natural.';

  @override
  String get onboardingVarietyOfMethods => 'Variety of methods';

  @override
  String get onboardingMixed => 'Mixed';

  @override
  String get onboardingTalkToLearn => 'Talk to learn';

  @override
  String get onboardingConversation => 'Conversation';

  @override
  String get onboardingRepetitionDrills => 'Repetition & drills';

  @override
  String get onboardingPractice => 'Practice';

  @override
  String get onboardingNarrativeLearning => 'Narrative learning';

  @override
  String get onboardingStories => 'Stories';

  @override
  String get onboardingSeeToRemember => 'See to remember';

  @override
  String get onboardingVisual => 'Visual';

  @override
  String get onboardingLearnByEar => 'Learn by ear';

  @override
  String get onboardingListening => 'Listening';

  @override
  String get onboardingKR => 'Ẹ káàárọ̀';

  @override
  String get onboardingNaGode => 'Na gode';

  @override
  String get onboardingQuickCheckTapEachWordYou =>
      'Quick check: tap each word you recognize.';

  @override
  String get onboardingNotSureTakeA1Minute => 'Not sure? Take a 1‑minute check';

  @override
  String onboardingHowMuchLangnameDoYouKnow(String langName) {
    return 'How much $langName do you know?';
  }

  @override
  String get onboardingThisLanguage => 'this language';

  @override
  String get onboardingICanHoldAConversation => 'I can hold a conversation';

  @override
  String get onboardingICanTalkAboutVariousTopics =>
      'I can talk about various topics';

  @override
  String get onboardingIKnowSomeCommonWords => 'I know some common words';

  @override
  String get onboardingIMNew => 'I\'m new';

  @override
  String get onboardingBestTime => 'Best time';

  @override
  String get onboardingSeeTheReminderBelowTurnIt =>
      'See the reminder below. Turn it on only if it helps you keep your streak. You pick the time.';

  @override
  String get onboardingASoftNudgeWhenItMatters =>
      'A soft nudge when it matters';

  @override
  String get onboardingNotNow => 'Not now';

  @override
  String get onboardingTurnOnReminders => 'Turn on reminders';

  @override
  String onboardingDailyminutesMinutes(String dailyMinutes) {
    return '$dailyMinutes minutes';
  }

  @override
  String get onboardingText5Minutes => '5 minutes';

  @override
  String get onboardingText810Pm => '8–10 PM';

  @override
  String get onboardingNight => 'Night';

  @override
  String get onboardingText57Pm => '5–7 PM';

  @override
  String get onboardingSunset => 'Sunset';

  @override
  String get onboardingText122Pm => '12–2 PM';

  @override
  String get onboardingMidday => 'Midday';

  @override
  String get onboardingText69Am => '6–9 AM';

  @override
  String get onboardingSunrise => 'Sunrise';

  @override
  String onboardingPreviewHowYouAppearInThe(String shown) {
    return 'Preview: how you appear in the village, $shown';
  }

  @override
  String get onboardingYourName => 'Your name';

  @override
  String get onboardingWeCouldnTCheckThatJust =>
      'We couldn\'t check that just now, but you can still continue';

  @override
  String get onboardingOnlyLettersNumbersAndUnderscoresPlease =>
      'Only letters, numbers, and underscores, please';

  @override
  String get onboardingKeepItTo30CharactersOr =>
      'Keep it to 30 characters or fewer';

  @override
  String get onboardingNeedsAtLeast3Characters => 'Needs at least 3 characters';

  @override
  String get onboardingSomeoneSAlreadyUsingThatOne =>
      'Someone\'s already using that one, try another';

  @override
  String get onboardingThatNameIsYours => 'That name is yours';

  @override
  String get onboardingCheckingIfThatNameIsFree =>
      'Checking if that name is free…';

  @override
  String get onboardingUse3To30LettersNumbers =>
      'Use 3 to 30 letters, numbers, or underscores';

  @override
  String onboardingUseTheNameIdea(String idea) {
    return 'Use the name $idea';
  }

  @override
  String get onboardingIdeasFromYourLanguage => 'Ideas from your language';

  @override
  String get onboardingAddAPhotoOptional => 'Add a photo (optional)';

  @override
  String get onboardingAddAProfilePhotoOptional =>
      'Add a profile photo, optional';

  @override
  String get onboardingALearnerWithoutANameIs56f4 =>
      'A learner without a name is a drum without a rhythm.';

  @override
  String get onboardingPickAName => 'Pick a name';

  @override
  String get onboardingSkipForNow => 'Skip for now';

  @override
  String get onboardingCompleteSetup => 'Complete setup';

  @override
  String get onboardingPickAllThatFitYourFirst =>
      'Pick all that fit. Your first lessons follow your answer.';

  @override
  String onboardingWhyAreYouLearningLanguagename(String languageName) {
    return 'Why are you learning $languageName?';
  }

  @override
  String get onboardingColleaguesClientsAndCommunity =>
      'Colleagues, clients and community';

  @override
  String get onboardingMarketsDirectionsAndSmallTalk =>
      'Markets, directions and small talk';

  @override
  String get onboardingProverbsNamesMusicAndStories =>
      'Proverbs, names, music and stories';

  @override
  String get onboardingHeritageAndCulture => 'Heritage and culture';

  @override
  String get onboardingGreetEldersAndKeepUpAt =>
      'Greet elders and keep up at gatherings';

  @override
  String get onboardingTalkToFamily => 'Talk to family';

  @override
  String get onboardingRetry => 'Retry';

  @override
  String get onboardingYouReOfflineYourAnswersAre =>
      'You\'re offline. Your answers are saved on this phone. Connect, then try again.';

  @override
  String get onboardingCouldnTReachSignIn => 'Couldn\'t reach sign-in';

  @override
  String get onboardingError => 'Error';

  @override
  String get onboardingSavingYourProgress => 'Saving your progress…';

  @override
  String get onboardingIAlreadyHaveAnAccount => 'I already have an account';

  @override
  String get onboardingSignUpWithEmail => 'Sign up with email';

  @override
  String get onboardingContinueWithApple => 'Continue with Apple';

  @override
  String get onboardingContinueWithGoogle => 'Continue with Google';

  @override
  String onboardingYouFinishedYourFirstLessonAnd(String words) {
    return 'You finished your first lesson and learned $words. An account keeps your progress safe if you change phones.';
  }

  @override
  String get onboardingSaveYourProgress => 'Save your progress?';

  @override
  String get onboardingLaterMyAnswersStayOnThis =>
      'Later. My answers stay on this phone';

  @override
  String onboardingWordslearnedWords(String wordsLearned) {
    return '$wordsLearned words';
  }

  @override
  String get onboardingYouReOfflineKeepGoingYour =>
      'You\'re offline. Keep going: your answers are saved on this phone and sync when you reconnect.';

  @override
  String get onboardingDoubleTapToChoose => 'Double tap to choose';

  @override
  String get onboardingSaving => 'Saving…';

  @override
  String get onboardingHowMuchGameFeel => 'How much game feel?';

  @override
  String get onboardingPickTheVoiceThatFeelsLike =>
      'Pick the voice that feels like a good study buddy.';

  @override
  String get onboardingHowShouldPolieSound => 'How should LingAI sound?';

  @override
  String get onboardingJustLearning => 'Just learning';

  @override
  String get onboardingMinimal => 'Minimal';

  @override
  String get onboardingProgressTracking => 'Progress tracking';

  @override
  String get onboardingModerate => 'Moderate';

  @override
  String get onboardingXpBadgesStreaks => 'XP, badges, streaks';

  @override
  String get onboardingFull => 'Full';

  @override
  String get onboardingWarmCasual => 'Warm & casual';

  @override
  String get onboardingFriendly => 'Friendly';

  @override
  String get onboardingDirectEfficient => 'Direct & efficient';

  @override
  String get onboardingFocused => 'Focused';

  @override
  String get onboardingSupportive => 'Supportive';

  @override
  String get onboardingEncouraging => 'Encouraging';

  @override
  String get onboardingFunLight => 'Fun & light';

  @override
  String get onboardingPlayful => 'Playful';

  @override
  String get onboardingGetStarted90e4 => 'Get started';

  @override
  String get onboardingWorksOfflineAbout2MbPer =>
      'Works offline · about 2 MB per unit';

  @override
  String get onboardingWorksOfflineAbout2MegabytesPer =>
      'Works offline, about 2 megabytes per unit';

  @override
  String get onboardingShortLessonsWithPolieHearTap =>
      'Short lessons with LingAI. Hear, tap, and say real phrases.';

  @override
  String get onboardingTheLanguageVillageThatGetsYou =>
      'The language village that gets you speaking.';

  @override
  String get onboardingLingafriq => 'LingAfriq';

  @override
  String get onboardingWelcomeTo => 'Welcome to';

  @override
  String get onboardingKBSannuNnKaribuAkwaaba =>
      'Ẹ kú àbọ̀ · Sannu · Nnọọ · Karibu · Akwaaba';

  @override
  String get onboardingPolieGreetsYouWelcomeInYoruba =>
      'LingAI greets you: welcome, in Yoruba, Hausa, Igbo, Swahili and Twi.';

  @override
  String get onboardingLingafriqSpeakAfricanLanguagesWithConf =>
      'LingAfriq. Speak African languages with confidence. Learn with LingAI. Works offline.';

  @override
  String onboardingStepValueOfTotal(String value, String total) {
    return 'Step $value of $total';
  }

  @override
  String get onboardingOnboardingProgress => 'Onboarding progress';

  @override
  String get onboardingGoBackToThePreviousStep =>
      'Go back to the previous step';

  @override
  String get onboardingTakeTheTest => 'Take the test';

  @override
  String get onboardingMaybeLater => 'Maybe later';

  @override
  String onboardingWeLlAskAFewShort(String learningLanguage) {
    return 'We\'ll ask a few short questions to find your starting level in $learningLanguage. You can always take it later from your profile.';
  }

  @override
  String get onboardingTakeAQuickPlacementTest =>
      'Take a quick placement test?';

  @override
  String get onboardingYouReOfflineRightNowBut =>
      'You\'re offline right now, but we\'ve saved your answers and will sync them the moment you reconnect.';

  @override
  String get onboardingKR5MinutesOfYoruba => 'Ẹ kú àárọ̀! 5 minutes of Yoruba?';

  @override
  String get onboardingBWoHello => 'Báwo, Hello';

  @override
  String get onboardingBWoNi => 'Báwo ni';

  @override
  String get onboardingSawubona5MinutesOfZulu => 'Sawubona! 5 minutes of Zulu?';

  @override
  String get onboardingSawubonaHello => 'Sawubona, Hello';

  @override
  String get onboardingText5MinutesOfAmharic => 'ሰላም! 5 minutes of Amharic?';

  @override
  String get onboardingHello => 'ሰላም, Hello';

  @override
  String get onboardingHabari5MinutesOfSwahili =>
      'Habari! 5 minutes of Swahili?';

  @override
  String get onboardingHabariHello => 'Habari, Hello';

  @override
  String get onboardingNdewo5MinutesOfIgbo => 'Ndewo! 5 minutes of Igbo?';

  @override
  String get onboardingNdewoHello => 'Ndewo, Hello';

  @override
  String get onboardingSannu5MinutesOfHausa => 'Sannu! 5 minutes of Hausa?';

  @override
  String get onboardingSannuHello => 'Sannu, Hello';

  @override
  String get onboardingTheAncestorsSmileUponYourDedication =>
      'The ancestors smile upon your dedication.';

  @override
  String get onboardingMayYourJourneyBeFilledWith =>
      'May your journey be filled with discovery.';

  @override
  String get onboardingVillageElder => 'Village Elder';

  @override
  String get onboardingPaLingafriq => 'Pa LingAfriq';

  @override
  String get onboardingChooseWiselyItWillBeKnown =>
      'Choose wisely — it will be known across the village.';

  @override
  String get onboardingEveryVillagerMustHaveAName =>
      'Every villager must have a name.';

  @override
  String get onboardingNowItIsTimeForYour =>
      'Now it is time for your naming ceremony.';

  @override
  String get onboardingHowDoesYourSpiritBestReceive =>
      'How does your spirit best receive knowledge?';

  @override
  String get onboardingEachSoulDancesDifferentlyToThe =>
      'Each soul dances differently to the rhythm of words.';

  @override
  String get onboardingLanguageIsMusicTraveler =>
      'Language is music, traveler!';

  @override
  String get onboardingTheRhythmMaster => 'The Rhythm Master';

  @override
  String get onboardingForInEveryWordLiesThe =>
      'For in every word lies the wisdom of generations.';

  @override
  String get onboardingLetMeTellYouTheStory =>
      'Let me tell you the story of our languages...';

  @override
  String get onboardingAhANewStudentIAm =>
      'Ah, a new student! I am Amara, the griot.';

  @override
  String get onboardingTheGriot => 'The Griot';

  @override
  String get onboardingHowMuchTimeCanYouDedicate =>
      'How much time can you dedicate each day?';

  @override
  String get onboardingConsistencyIsTheHeartbeatOfLearning =>
      'Consistency is the heartbeat of learning.';

  @override
  String get onboardingIAmKofiKeeperOfTime =>
      'I am Kofi, keeper of time and rhythm.';

  @override
  String get onboardingTheTimekeeper => 'The Timekeeper';

  @override
  String get onboardingWhatBringsYouToLearnThis =>
      'What brings you to learn this beautiful language?';

  @override
  String get onboardingEveryGreatJourneyNeedsADestination =>
      'Every great journey needs a destination.';

  @override
  String get onboardingGreetingsTravelerIAmZuriYour =>
      'Greetings, traveler! I am Zuri, your pathfinder.';

  @override
  String get onboardingThePathfinder => 'The Pathfinder';

  @override
  String get onboardingWhichThreadShallWeWeaveInto =>
      'Which thread shall we weave into your story?';

  @override
  String get onboardingEachLanguageIsAThreadIn =>
      'Each language is a thread in the tapestry of Africa.';

  @override
  String get onboardingIAmAdisaWeaverOfWords =>
      'I am Adisa, weaver of words and keeper of tongues.';

  @override
  String get onboardingTheWeaver => 'The Weaver';

  @override
  String get onboardingYourJourneyToConnectWithYour =>
      'Your journey to connect with your roots begins here.';

  @override
  String get onboardingIAmPaLingafriqGuardianOf =>
      'I am Pa LingAfriq, guardian of our ancestral tongues.';

  @override
  String get onboardingWelcomeYoungOneToOurVillage =>
      'Welcome, young one, to our village of languages.';

  @override
  String get shellLogout => 'Logout';

  @override
  String get shellCancel => 'Cancel';

  @override
  String get shellAreYouSureYouWantTo => 'Are you sure you want to logout?';

  @override
  String get shellSwitchBetweenLightAndDarkTheme =>
      'Switch between light and dark theme';

  @override
  String get shellDarkMode => 'Dark Mode';

  @override
  String get shellFriendQuests => 'Friend Quests';

  @override
  String get shellSocialHub => 'Social Hub';

  @override
  String get shellMicroMentorReports => 'Micro-mentor reports';

  @override
  String get shellPersonaMissions => 'Persona Missions';

  @override
  String get shellHistoricalPersonas => 'Historical Personas';

  @override
  String get shellMyTribes => 'My Tribes';

  @override
  String get shellLanguageVillages => 'Language Villages';

  @override
  String get shellPrivateChat => 'Private Chat';

  @override
  String get shellCommunityFeed => 'Community Feed';

  @override
  String get shellGlobalChat => 'Global Chat';

  @override
  String get shellCreateContent => 'Create Content';

  @override
  String get shellLiveTranslate => 'Live translate';

  @override
  String get shellPointSay => 'Point & Say';

  @override
  String get shellImportMedia => 'Import Media';

  @override
  String get shellCulturalMagazine => 'Cultural Magazine';

  @override
  String get shellCulturalHub => 'Cultural Hub';

  @override
  String get shellAddWordsInVocabularyBuilderTo =>
      'Add words in Vocabulary Builder to start flashcard review.';

  @override
  String get shellPleaseSelectALanguageFirst =>
      'Please select a language first';

  @override
  String get shellFlashcardReview => 'Flashcard Review';

  @override
  String get shellWritingPractice => 'Writing Practice';

  @override
  String get shellListeningPractice => 'Listening Practice';

  @override
  String get shellConversationScenarios => 'Conversation Scenarios';

  @override
  String get shellVocabularyBuilder => 'Vocabulary Builder';

  @override
  String get shellLearningPath => 'Learning Path';

  @override
  String get shellGrammarHub => 'Grammar Hub';

  @override
  String get shellAiChat => 'AI Chat';

  @override
  String get shellTutorMode => 'Tutor Mode';

  @override
  String get shellNativeContentReview => 'Native content review';

  @override
  String get shellAuthenticPathA1C1 => 'Authentic Path (A1–C1)';

  @override
  String get shellToggleDarkMode => 'Toggle Dark Mode';

  @override
  String shellDarkModeValue(String value) {
    return 'Dark mode $value';
  }

  @override
  String shellTitleSection(String title) {
    return '$title section';
  }

  @override
  String get shellToggleTheme => 'Toggle theme';

  @override
  String get shellDarkMode9cf8 => 'Dark mode';

  @override
  String get shellPracticeRooms => 'Practice Rooms';

  @override
  String get shellLiveClassroom => 'Live Classroom';

  @override
  String get shellDialectPreference => 'Dialect preference';

  @override
  String get shellHeritageMilestones => 'Heritage milestones';

  @override
  String get shellLivingDictionary => 'Living Dictionary';

  @override
  String get shellToneRhythm => 'Tone & Rhythm';

  @override
  String get shellPhraseDna => 'Phrase DNA';

  @override
  String get shellPolieTutor => 'LingAI Tutor';

  @override
  String shellEmailValue(String value) {
    return 'Email: $value';
  }

  @override
  String shellUsernameValue(String value) {
    return 'Username: $value';
  }

  @override
  String get shellUserAvatar => 'User avatar';

  @override
  String shellLessonsCompletedValuePointsEarnedValue2(
    String value,
    String value2,
  ) {
    return 'Lessons completed: $value • Points earned: $value2';
  }

  @override
  String get shellLoadingCourses => 'Loading Courses ...';

  @override
  String get shellStartACourseToSeeYour =>
      'Start a course to see your progress';

  @override
  String get shellNoCourseStartedYet => 'No Course started yet';

  @override
  String shellHiValue(String value) {
    return 'Hi $value';
  }

  @override
  String get shellYourCourses => 'Your Courses!';

  @override
  String shellValue(String value) {
    return '$value%';
  }

  @override
  String get shellProgress => 'Progress';

  @override
  String shellProgressValue(String value) {
    return 'Progress $value%';
  }

  @override
  String shellLessonsCompletedValuePointsValue2(String value, String value2) {
    return 'Lessons completed: $value • Points: $value2';
  }

  @override
  String shellValueValue2CompleteTapToOpen(String value, String value2) {
    return '$value, $value2% complete. Tap to open.';
  }

  @override
  String get shellLoadingCourses7098 => 'Loading Courses...';

  @override
  String get shellNoLanguagesAvailable => 'No languages available';

  @override
  String get shellYourProgress => 'Your Progress';

  @override
  String get shellMenu => 'Menu';

  @override
  String get shellOpenMenu => 'Open menu';

  @override
  String get shellYourCourses9648 => 'Your Courses';

  @override
  String get shellNangaDef => 'Nanga def';

  @override
  String get shellHowFar => 'How far';

  @override
  String get shellAsSIgbo => 'Asụsụ Igbo';

  @override
  String get shellHarshenHausa => 'Harshen Hausa';

  @override
  String get shellKB => 'Ẹ káàbọ̀';

  @override
  String shellValueTapToOpen(String value) {
    return '$value. Tap to open.';
  }

  @override
  String shellLabelValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String shellTitleSubtitle(String title, String subtitle) {
    return '$title. $subtitle';
  }

  @override
  String get shellViewDashboard => 'View dashboard';

  @override
  String get shellConversationWithPolie => 'Conversation with LingAI';

  @override
  String get shellPolieModesSkills => 'LingAI modes & skills';

  @override
  String get shellAiTutor => 'AI Tutor';

  @override
  String get shellQuickActions => 'Quick Actions';

  @override
  String shellValueLanguages(String value) {
    return '$value languages';
  }

  @override
  String shellValueBadges(String value) {
    return '$value badges';
  }

  @override
  String shellValueDayStreak(String value) {
    return '$value day streak';
  }

  @override
  String shellValueXpToNextLevel(String value) {
    return '$value XP to next level';
  }

  @override
  String shellXpValue(String value) {
    return 'XP $value';
  }

  @override
  String get shellLevel => 'Level';

  @override
  String shellValue75ce(String value) {
    return '$value';
  }

  @override
  String shellLevelValueXpValue2Value3Xp(
    String value,
    String value2,
    String value3,
    String value4,
    String value5,
    String value6,
  ) {
    return 'Level $value. XP $value2. $value3 XP to next level. $value4 day streak. $value5 badges. $value6 languages.';
  }

  @override
  String shellTitleValue(String title, String value) {
    return '$title$value';
  }

  @override
  String get shellLoadingLanguages => 'Loading Languages ...';

  @override
  String get shellSearchLanguages => 'Search languages';

  @override
  String get shellExploreMore => 'Explore More';

  @override
  String get shellFeaturedLanguages => 'Featured Languages';

  @override
  String get shellKBd95e => 'Ẹ Káàbọ';

  @override
  String get shellWehcomeO => 'Wehcome o';

  @override
  String get shellSannuDaZuwa => 'Sannu da zuwa';

  @override
  String shellPercent(String percent) {
    return '$percent%';
  }

  @override
  String get shellKBf733 => 'Ẹ Káàbọ̀';

  @override
  String get shellWelcomeO => 'Welcome o';

  @override
  String get shellConnectionTimedOut => 'connection timed out';

  @override
  String get shellConnectionRefused => 'connection refused';

  @override
  String get shellFailedHostLookup => 'failed host lookup';

  @override
  String get shellNetworkIsUnreachable => 'network is unreachable';

  @override
  String get shellNoInternet => 'no internet';

  @override
  String get shellAuthenticPath => 'Authentic Path';

  @override
  String get shellTakeQuiz => 'Take Quiz';

  @override
  String get shellBack => 'Back';

  @override
  String get shellPickWhereYouWantToLearn => 'Pick where you want to learn';

  @override
  String get shellStartLearning => 'Start learning';

  @override
  String shellValuePts(String value) {
    return '$value pts';
  }

  @override
  String get shellTryADifferentSearchTerm => 'Try a different search term';

  @override
  String get shellNoLanguagesFound => 'No languages found';

  @override
  String get shellClearSearch => 'Clear search';

  @override
  String get shellSearchLanguages2580 => 'Search languages...';

  @override
  String shellValuea1d1(String value) {
    return '$value ';
  }

  @override
  String get shellRetry => 'Retry';

  @override
  String get shellFailedToLoadQuizzesPleaseTry =>
      'Failed to load quizzes. Please try again.';

  @override
  String get shellConnectionTimedOut52c8 => 'Connection timed out';

  @override
  String shellWeReWorkingToAddRandom(String value) {
    return 'We\'re working to add random quizzes for $value!';
  }

  @override
  String shellLoadingQuizzesForValue(String value) {
    return 'Loading quizzes for $value...';
  }

  @override
  String get shellChooseAQuizType => 'Choose a quiz type';

  @override
  String get shellAppPolicy => 'App Policy';

  @override
  String get shellChangePassword => 'Change Password';

  @override
  String get shellPasswordChanged => 'Password Changed';

  @override
  String get shellConfirmYourNewPassword => 'Confirm your new password';

  @override
  String get shellConfirmPassword => 'Confirm Password';

  @override
  String get shellEnterNewPassword => 'Enter new password';

  @override
  String get shellNewPassword => 'New Password';

  @override
  String get shellEnterYourCurrentPassword => 'Enter your current password';

  @override
  String get shellCurrentPassword => 'Current Password';

  @override
  String get shellDeleteNow => 'Delete Now';

  @override
  String get shellEnterCurrentPassword => 'Enter Current Password';

  @override
  String get shellConfirmation => 'Confirmation';

  @override
  String get shellYes => 'Yes';

  @override
  String get shellNo => 'No';

  @override
  String get shellAreYouSureYouWantToecc5 =>
      'Are you sure you want to DELETE account?';

  @override
  String get shellAccountDeleted => 'Account Deleted';

  @override
  String get shellThisActionIsPermanent => 'This action is permanent';

  @override
  String get shellDeleteYourAccount => 'Delete your account';

  @override
  String get shellReadHowYourDataIsProtected =>
      'Read how your data is protected';

  @override
  String get shellPrivacyUserPolicy => 'Privacy & User Policy';

  @override
  String get shellLearnAboutTheLingafriqMission =>
      'Learn about the LingAfriq mission';

  @override
  String get shellWhoAreWe => 'Who are we?';

  @override
  String get shellHelpUsImproveLingafriq => 'Help us improve LingAfriq';

  @override
  String get shellGiveUsFeedback => 'Give us Feedback';

  @override
  String get shellUpdateYourCredentialsSecurely =>
      'Update your credentials securely';

  @override
  String shellValue12bd(String value) {
    return '#$value';
  }

  @override
  String shellGlobalRankValue(String value) {
    return 'Global rank: $value';
  }

  @override
  String get shellGlobalRanking => 'Global Ranking';

  @override
  String shellStreakValue(String value) {
    return 'Streak $value';
  }

  @override
  String shellValueXp(String value) {
    return '$value XP';
  }

  @override
  String shellAchievementProgressUnlockedbadgesOutOfTotal(
    String unlockedBadges,
    String totalBadges,
  ) {
    return 'Achievement progress: $unlockedBadges out of $totalBadges badges unlocked';
  }

  @override
  String shellUnlockedbadgesTotalbadges(
    String unlockedBadges,
    String totalBadges,
  ) {
    return '$unlockedBadges/$totalBadges';
  }

  @override
  String get shellAchievements => 'Achievements';

  @override
  String shellLevelValue(String value) {
    return 'Level $value';
  }

  @override
  String shellProfileValueValue2LevelValue3Streak(
    String value,
    String value2,
    String value3,
    String value4,
  ) {
    return 'Profile: $value, $value2, Level $value3, Streak $value4';
  }

  @override
  String get shellProfileAvatarTapToEditProfile =>
      'Profile avatar. Tap to edit profile';

  @override
  String get shellProfile => 'Profile';

  @override
  String get shellSubmit => 'Submit';

  @override
  String get shellFeedbackFormOnMobileApp => 'Feedback Form on Mobile App';

  @override
  String shellLanguageCountryCountry(String country) {
    return 'Language Country:\n$country\n\n';
  }

  @override
  String shellWouldYouLikeToSuggestA(String suggestion) {
    return 'Would you like to suggest a language? If yes, enter language below:\n$suggestion\n\n';
  }

  @override
  String shellWhatWouldYouLikeUsTo(String reason) {
    return 'What would you like us to know:\n$reason\n\n';
  }

  @override
  String get shellPleaseFillInSomeFields => 'Please fill in some fields';

  @override
  String get shellLanguageCountry => 'Language Country';

  @override
  String get shellWriteYourSuggestionHere => 'Write your suggestion here';

  @override
  String get shellWouldYouLikeToSuggestAb06a =>
      'Would you like to suggest a language? If yes, enter language below';

  @override
  String get shellPleaseExplainWhatWouldYouLike =>
      'Please explain What would you like us to know?';

  @override
  String get shellWhatWouldYouLikeUsTo0de8 => 'What would you like us to know?';

  @override
  String get shellStartACourseToSeeYoure3fc =>
      'Start a course to see your country ranking';

  @override
  String get shellNoPointsEarnedYet => 'No points earned yet';

  @override
  String shellSpaceTextSpace2(String space, String text, String space2) {
    return '$space$text$space2';
  }

  @override
  String get shellLoadingLeaderboard => 'Loading Leaderboard...';

  @override
  String get shellCountry => 'Country';

  @override
  String get shellGlobal => 'Global';

  @override
  String shellLeaderboardViewValueSwitchBetweenGlobal(String value) {
    return 'Leaderboard view: $value. Switch between Global and Country.';
  }

  @override
  String get shellLeaderboard => 'Leaderboard';

  @override
  String get shellProfileTab => 'Profile tab';

  @override
  String get shellSocial => 'Social';

  @override
  String get shellSocialTab => 'Social tab';

  @override
  String get shellAi => 'AI';

  @override
  String get shellAiTutorTab => 'AI Tutor tab';

  @override
  String get shellCourses => 'Courses';

  @override
  String get shellCoursesTab => 'Courses tab';

  @override
  String get shellHome => 'Home';

  @override
  String get shellHomeTab => 'Home tab';

  @override
  String get shellBackToLearning => 'Back to learning';

  @override
  String get shellBackToLearningHome => 'Back to learning home';

  @override
  String get shellNotAvailableYet => 'Not available yet';

  @override
  String get shellPrivateMessagesCallsSnapsAndThe =>
      'Private messages, calls, snaps, and the public feed unlock when you are 18 and your age is verified. Until then, keep going on lessons, games, and LingAI.';

  @override
  String get shellLearningComesFirst => 'Learning comes first';

  @override
  String onboardingWordsInYourBasket(int words) {
    String _temp0 = intl.Intl.pluralLogic(
      words,
      locale: localeName,
      other: '$words words in your basket',
      one: '1 word in your basket',
    );
    return '$_temp0';
  }

  @override
  String get onboardingNotSelected => 'not selected';

  @override
  String get onboardingAddAvatarOptional => 'Add Avatar (Optional)';

  @override
  String get onboardingLevelNotPreciseYet => 'Level not precise yet';

  @override
  String get onboardingSelectedd7a1 => ', selected';

  @override
  String onboardingUseAYearBetween1900And(String nowYear) {
    return 'Use a year between 1900 and $nowYear.';
  }

  @override
  String get onboardingNiceYouSaidIt => 'Nice, you said it';

  @override
  String get onboardingYouMarkedThePhraseAsSaid =>
      'You marked the phrase as said';

  @override
  String get onboardingFinishLesson => 'Finish lesson';

  @override
  String get onboardingText1Word => '1 word';

  @override
  String shellUsername(String username) {
    return ', $username';
  }

  @override
  String get shellTabToday => 'Today';

  @override
  String get shellTabLearn => 'Learn';

  @override
  String get shellTabSpeak => 'Speak';

  @override
  String get shellTabPlay => 'Play';

  @override
  String get shellTabVillage => 'Village';

  @override
  String get shellMe => 'Me';

  @override
  String get shellSearch => 'Search';

  @override
  String get shellLens => 'Lens';

  @override
  String shellOpenSection(String tab) {
    return 'Open $tab';
  }

  @override
  String shellSectionOpen(String tab) {
    return '$tab is open';
  }

  @override
  String shellSectionLine(int index, String tab) {
    return 'Line $index in $tab';
  }

  @override
  String get shellLinkMissedWhat => 'This link did not open.';

  @override
  String shellLinkMissedWhy(String link) {
    return 'Nothing in the app matches $link.';
  }

  @override
  String shellLinkMissedWhyWithDetail(String link, String detail) {
    return 'Nothing in the app matches $link. $detail';
  }

  @override
  String get shellLinkMissedNext => 'Go back to Today.';

  @override
  String get shellLinkMissedAction => 'Go to Today';

  @override
  String get shellLinkWasEmpty => 'The link was empty.';

  @override
  String get shellOfflineWhat => 'The phone has no network.';

  @override
  String get shellOfflineWhy => 'These tabs are not saved offline.';

  @override
  String get shellOfflineNext => 'Connect, then try again.';

  @override
  String get searchFieldLabel => 'Search words, features, and content';

  @override
  String get searchWords => 'Words';

  @override
  String get searchFeatures => 'Features';

  @override
  String get searchContent => 'Content';

  @override
  String get searchIdleWhat => 'Search is ready.';

  @override
  String get searchIdleWhy => 'The box is empty.';

  @override
  String get searchIdleNext => 'Type a word or a feature name.';

  @override
  String get searchEmptyTitle => 'No match';

  @override
  String searchEmptyWhat(String query) {
    return 'Nothing matches $query.';
  }

  @override
  String get searchEmptyWhy =>
      'That name is not in words, features, or content on this phone.';

  @override
  String get searchEmptyNext => 'Open the directory to see every feature.';

  @override
  String get searchEmptyAction => 'Open the directory';

  @override
  String get searchOfflineLabel =>
      'Offline. Showing results saved on this phone.';

  @override
  String searchUnlockWhat(String feature) {
    return '$feature is not open yet.';
  }

  @override
  String searchUnlockWhy(String stage) {
    return 'It unlocks at $stage.';
  }

  @override
  String get searchUnlockNext => 'Read this preview, then go back.';

  @override
  String get searchPreviewLabel => 'Preview';

  @override
  String get searchBack => 'Back';

  @override
  String searchOpenWord(String word) {
    return 'Open Word Card for $word';
  }

  @override
  String searchOpenFeature(String feature) {
    return 'Open $feature';
  }

  @override
  String searchOpenContent(String title) {
    return 'Open $title';
  }

  @override
  String get hubTodayTitle => 'Today';

  @override
  String get hubTodayLead => 'One plan for today.';

  @override
  String get hubTodayDailyPlan => 'Daily plan';

  @override
  String get hubTodayDailyChallenges => 'Daily Challenges';

  @override
  String get hubTodayQuests => 'Quests';

  @override
  String get hubTodayEvents => 'Events and Festivals';

  @override
  String get hubTodayStreaks => 'Streaks';

  @override
  String get hubTodayBack => 'Back to Today';

  @override
  String hubTodayMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String hubTodayMinutesAbout(int minutes) {
    return 'About $minutes minutes';
  }

  @override
  String get hubTodayDueReviews => 'Due reviews';

  @override
  String get hubTodayNextLesson => 'Next lesson';

  @override
  String get hubTodayStart => 'Start';

  @override
  String hubTodayStartPlan(int minutes) {
    return 'Start the $minutes minute plan';
  }

  @override
  String get hubTodayEmptyTitle => 'No plan yet';

  @override
  String get hubTodayEmptyWhat => 'Today has nothing queued.';

  @override
  String get hubTodayEmptyWhy =>
      'There is no review due, and no lesson is chosen.';

  @override
  String get hubTodayEmptyNext => 'Open Path and start the first lesson.';

  @override
  String get hubTodayOpenPath => 'Open Path';

  @override
  String get hubTodayNotBuiltWhat => 'This part is not available yet.';

  @override
  String get hubTodayNotBuiltWhy => 'It is not built yet.';

  @override
  String get hubTodayNotBuiltNext => 'Go back to Today.';

  @override
  String get hubTodayProviderWhat => 'The daily plan is not available.';

  @override
  String get hubTodayProviderWhy => 'The plan provider is not here.';

  @override
  String get hubTodayProviderNext => 'Come back when the plan is ready.';

  @override
  String get hubTodayRangeWhat => 'This plan cannot be shown.';

  @override
  String get hubTodayRangeWhy =>
      'A shown plan is 10 to 15 minutes and lists due reviews and the next lesson.';

  @override
  String get hubTodayRangeNext => 'Come back when the plan is ready.';

  @override
  String get hubTodayErrorWhat => 'The plan did not open.';

  @override
  String get hubTodayErrorWhy => 'The lesson list did not come back.';

  @override
  String get hubTodayErrorNext => 'Try again.';

  @override
  String get hubTodayOfflineWhat => 'The phone has no network.';

  @override
  String get hubTodayOfflineWhy => 'This plan is not saved on the phone.';

  @override
  String get hubTodayOfflineNext => 'Connect, then try again.';

  @override
  String get hubLearnPathAndLessons => 'Path and lessons';

  @override
  String get hubLearnLessonRecap => 'Lesson Recap';

  @override
  String get hubLearnWordsAndReview => 'Words and Review';

  @override
  String get hubLearnReviewRush => 'Review Rush';

  @override
  String get hubLearnGrammar => 'Grammar';

  @override
  String get hubLearnPhraseDna => 'Phrase DNA';

  @override
  String get hubLearnListening => 'Listening';

  @override
  String get hubLearnWriting => 'Writing';

  @override
  String get hubLearnToneGym => 'Tone Gym';

  @override
  String get hubLearnCultureShelf => 'Culture shelf';

  @override
  String get hubLearnMagazine => 'Magazine';

  @override
  String get hubLearnHeritage => 'Heritage';

  @override
  String get hubLearnHistory => 'History';

  @override
  String get hubLearnMannerisms => 'Mannerisms';

  @override
  String get culturalHub025Proverbs => 'Proverbs';

  @override
  String get culturalHub025Music => 'Music';

  @override
  String get stewardMute => 'Mute sender';

  @override
  String get stewardTimeoutHour => 'Time out sender for 1 hour';

  @override
  String get stewardSlowMode30 => 'Slow mode: 30 seconds';

  @override
  String get stewardEscalate => 'Escalate to staff';

  @override
  String get stewardEscalated => 'Escalated to staff.';

  @override
  String get stewardActionSaved => 'Saved on the server.';

  @override
  String get stewardActionFailed => 'The action was not saved. Try again.';

  @override
  String get hubLearnCulturalHub => 'Cultural Hub';

  @override
  String get hubLearnPassport => 'Passport';

  @override
  String get hubLearnDownloads => 'Downloads';

  @override
  String get hubLearnBack => 'Back to Learn';

  @override
  String get hubLearnNotAvailableWhat => 'This part is not built yet.';

  @override
  String get hubLearnNotAvailableWhy => 'There is nothing to show.';

  @override
  String get hubLearnNotAvailableNext => 'Go back to Learn.';

  @override
  String get hubLearnEmptyTitle => 'Nothing is here yet';

  @override
  String get hubLearnEmptyWhat => 'Learn has no lessons yet.';

  @override
  String get hubLearnEmptyWhy => 'No units came back.';

  @override
  String get hubLearnEmptyNext => 'Open Path and start the first lesson.';

  @override
  String get hubLearnOpenPath => 'Open Path';

  @override
  String get hubLearnPathEmptyTitle => 'This path has no lessons';

  @override
  String get hubLearnPathEmptyWhat => 'No units are on this path.';

  @override
  String get hubLearnPathEmptyWhy => 'No units came back to group.';

  @override
  String get hubLearnPathEmptyNext => 'Try again later.';

  @override
  String get hubLearnGrammarEmptyTitle => 'No pattern yet';

  @override
  String get hubLearnGrammarEmptyWhat => 'Grammar has no pattern yet.';

  @override
  String get hubLearnGrammarEmptyWhy => 'No drill came back.';

  @override
  String get hubLearnGrammarEmptyNext => 'Open Path and start a lesson.';

  @override
  String hubLearnLevel(String level) {
    return 'Level $level';
  }

  @override
  String get hubLearnLevelNotSet => 'Level not set';

  @override
  String get hubLearnErrorWhat => 'Learn did not open.';

  @override
  String get hubLearnErrorWhy => 'The lesson list did not come back.';

  @override
  String get hubLearnErrorNext => 'Try again.';

  @override
  String get hubLearnOfflineWhy => 'This path is not saved on the phone.';

  @override
  String get hubLearnOfflineNext => 'Connect, then try again.';

  @override
  String get hubHSpeakTitle => 'Speak';

  @override
  String get hubHSpeakPolie => 'LingAI';

  @override
  String get hubHSpeakScenarios => 'Scenarios';

  @override
  String get hubHSpeakPersonas => 'Personas and Missions';

  @override
  String get hubHSpeakShadowing => 'Shadowing';

  @override
  String get hubHSpeakCodeSwitch => 'Code-Switch and Respect';

  @override
  String get hubHSpeakMissions => 'Speak Missions';

  @override
  String get hubHSpeakCoach => 'Coach insights';

  @override
  String get hubHSpeakBack => 'Back to Speak';

  @override
  String get hubHSpeakNotAvailableTitle => 'Not available yet';

  @override
  String hubHSpeakNotAvailableWhat(String name) {
    return '$name is not available yet.';
  }

  @override
  String get hubHSpeakNotAvailableWhy => 'This screen is not built yet.';

  @override
  String get hubHSpeakNotAvailableNext => 'Go back to Speak.';

  @override
  String get hubHSpeakEmptyWhat => 'Speak has nothing to open yet.';

  @override
  String get hubHSpeakEmptyWhy => 'No speaking place is listed.';

  @override
  String get hubHSpeakEmptyNext => 'Open LingAI and hold to talk.';

  @override
  String get hubHSpeakOpenPolie => 'Open LingAI';

  @override
  String get hubHSpeakErrorWhat => 'Speak did not open.';

  @override
  String get hubHSpeakErrorWhy => 'The list did not come back.';

  @override
  String get hubHSpeakErrorNext => 'Try again.';

  @override
  String get hubHSpeakOfflineWhy => 'Speak is not saved on the phone.';

  @override
  String get hubHSpeakTalk => 'Talk with LingAI.';

  @override
  String get hubHSpeakModeChat => 'Chat';

  @override
  String get hubHSpeakModeExplain => 'Explain';

  @override
  String get hubHSpeakModeCorrect => 'Correct me';

  @override
  String get hubHSpeakModeRoleplay => 'Roleplay';

  @override
  String get hubHSpeakModeStory => 'Story';

  @override
  String get hubHSpeakModeTranslate => 'Translate';

  @override
  String get hubHSpeakOn => 'On';

  @override
  String hubHSpeakModeOn(String mode) {
    return '$mode, on';
  }

  @override
  String get hubHSpeakNoReply => 'No reply yet';

  @override
  String get hubHSpeakPolieEmptyWhat => 'LingAI has not spoken.';

  @override
  String get hubHSpeakPolieEmptyWhy => 'You have not held to talk.';

  @override
  String get hubHSpeakPolieEmptyNext => 'Hold to talk when you are ready.';

  @override
  String get hubHSpeakHoldToTalk => 'Hold to talk';

  @override
  String get hubHSpeakPolieErrorWhat => 'The voice screen did not load.';

  @override
  String get hubHSpeakPolieErrorWhy => 'The tutor screen did not come back.';

  @override
  String get hubHSpeakPolieOfflineWhy => 'LingAI needs the network to answer.';

  @override
  String get hubHPlayTitle => 'Play';

  @override
  String get hubHPlaySubtitle => 'Games sit on skill shelves.';

  @override
  String get hubHPlayShelfTone => 'Tone & Sound';

  @override
  String get hubHPlayShelfWords => 'Words';

  @override
  String get hubHPlayShelfGrammar => 'Grammar';

  @override
  String get hubHPlayShelfSpeaking => 'Speaking';

  @override
  String get hubHPlayShelfCulture => 'Culture';

  @override
  String get hubHPlayShelfTraditional => 'Traditional';

  @override
  String get hubHPlayShelfMultiplayer => 'Multiplayer';

  @override
  String get hubHPlayToneForge => 'Tone Forge';

  @override
  String get hubHPlayGameGames => 'Games';

  @override
  String get hubHPlayGameChallengeFriend => 'Challenge Friend';

  @override
  String get hubHPlayGameFlashcardFocus => 'Flashcard Focus';

  @override
  String get hubHPlayGameApiLanguages => 'Games API Languages';

  @override
  String get hubHPlayGameEnhancedCatalog => 'Games Enhanced Catalog';

  @override
  String get hubHPlayGameMatchingPairs => 'Matching Pairs';

  @override
  String get hubHPlayBack => 'Back to Play';

  @override
  String get hubHPlayNotAvailableTitle => 'Not available yet';

  @override
  String hubHPlayNotAvailableWhat(String name) {
    return '$name is not available yet.';
  }

  @override
  String get hubHPlayNotAvailableWhy => 'This screen is not built yet.';

  @override
  String get hubHPlayNotAvailableNext => 'Go back to Play.';

  @override
  String get hubHPlayEmptyWhat => 'The shelves have no games.';

  @override
  String get hubHPlayEmptyWhy => 'No game came back.';

  @override
  String get hubHPlayEmptyNext => 'Try again.';

  @override
  String get hubHPlayErrorWhat => 'The game list did not open.';

  @override
  String get hubHPlayErrorWhy => 'The list did not come back.';

  @override
  String get hubHPlayErrorNext => 'Try again.';

  @override
  String get hubHPlayOfflineWhy => 'These games are not saved on the phone.';

  @override
  String get hubHPlayShelfEmptyWhat => 'This shelf has no game.';

  @override
  String get hubHPlayShelfEmptyWhy => 'No game is listed on this shelf.';

  @override
  String get hubHPlayShelfEmptyNext => 'Open the Arcade.';

  @override
  String get hubHPlayOpenArcade => 'Open the Arcade';

  @override
  String get hubHVillageTitle => 'Village';

  @override
  String get hubHVillageMap => 'Village map';

  @override
  String get hubHVillageCircles => 'Circles';

  @override
  String get hubHVillageSquare => 'Square';

  @override
  String get hubHVillageChats => 'Chats';

  @override
  String get hubHVillageStatus => 'Status';

  @override
  String get hubHVillageClips => 'Clips';

  @override
  String get hubHVillageRadio => 'Radio';

  @override
  String get hubHVillageSchool => 'School';

  @override
  String get hubHVillageElderHut => 'Elder Hut';

  @override
  String get hubHVillageCorrections => 'Corrections';

  @override
  String get hubHVillageCreate => 'Create';

  @override
  String get hubHVillageVerify => 'Verify';

  @override
  String get hubHVillageBack => 'Back to Village';

  @override
  String get hubHVillageLocked => 'Locked';

  @override
  String get hubHVillagePreview => 'Preview';

  @override
  String get hubHVillageOpenAnyway => 'Open anyway';

  @override
  String get hubHVillageGuardian => 'A guardian must open this.';

  @override
  String get hubHVillageUnlocksA2 => 'Unlocks at A2.';

  @override
  String get hubHVillageUnlocksB1 => 'Unlocks at B1.';

  @override
  String hubHVillageLockedSemantics(String name, String line) {
    return '$name, Locked. $line';
  }

  @override
  String get hubHVillageNotAvailableTitle => 'Not available yet';

  @override
  String hubHVillageNotAvailableWhat(String name) {
    return '$name is not available yet.';
  }

  @override
  String get hubHVillageNotAvailableWhy => 'This screen is not built yet.';

  @override
  String get hubHVillageNotAvailableNext => 'Go back to Village.';

  @override
  String get hubHVillageEmptyWhat => 'No places yet.';

  @override
  String get hubHVillageEmptyWhy => 'The place list is empty.';

  @override
  String get hubHVillageEmptyNext => 'Try again.';

  @override
  String get hubHVillageErrorWhat => 'Village did not open.';

  @override
  String get hubHVillageErrorWhy => 'The place list did not come back.';

  @override
  String get hubHVillageErrorNext => 'Try again.';

  @override
  String get hubHVillageOfflineWhy => 'Village is not saved on the phone.';

  @override
  String get hubHMeTitle => 'Me';

  @override
  String get hubHMeProfile => 'Profile and avatar';

  @override
  String get hubHMeProgress => 'Progress';

  @override
  String get hubHMeAchievements => 'Achievements';

  @override
  String get hubHMeLeagues => 'Leagues';

  @override
  String get hubHMeFamily => 'Family';

  @override
  String get hubHMePlus => 'Plus';

  @override
  String get hubHMeSettings => 'Settings';

  @override
  String get hubHMeAbout => 'About';

  @override
  String get hubHMeBack => 'Back to Me';

  @override
  String get hubHMeLeave => 'Back';

  @override
  String get hubHMeNotAvailableTitle => 'Not available yet';

  @override
  String hubHMeNotAvailableWhat(String name) {
    return '$name is not available yet.';
  }

  @override
  String get hubHMeNotAvailableWhy => 'This screen is not built yet.';

  @override
  String get hubHMeNotAvailableNext => 'Go back to Me.';

  @override
  String get hubHMeEmptyWhat => 'Me has nothing to open yet.';

  @override
  String get hubHMeEmptyWhy => 'No profile is saved.';

  @override
  String get hubHMeEmptyNext => 'Open Profile and avatar.';

  @override
  String get hubHMeOpenProfile => 'Open Profile';

  @override
  String get hubHMeErrorWhat => 'Me did not open.';

  @override
  String get hubHMeErrorWhy => 'The list did not come back.';

  @override
  String get hubHMeErrorNext => 'Try again.';

  @override
  String get hubHMeOfflineWhy => 'Me is not saved on the phone.';

  @override
  String get hubHMeNoName => 'No name is saved.';

  @override
  String get hubHMeNoAvatar => 'No avatar is saved.';

  @override
  String get hubHMeAvatar => 'Avatar';

  @override
  String get hubHMeProfileEmptyWhat => 'No profile is saved on this phone.';

  @override
  String get hubHMeProfileEmptyWhy => 'A name and avatar have not been saved.';

  @override
  String get hubHMeProfileEmptyNext => 'Go back to Me.';

  @override
  String get lensBridge => 'Conversation Bridge';

  @override
  String get lensPermissionWhat => 'The camera is blocked.';

  @override
  String get lensPermissionWhy =>
      'LingAfriq does not have permission to use the camera.';

  @override
  String get lensPermissionNext => 'Open Settings and allow the camera.';

  @override
  String get lensOfflineTranslateWhy =>
      'Live Translate needs the network to listen and translate.';

  @override
  String get lensRecognizerMissingWhat =>
      'Point & Say cannot name this offline.';

  @override
  String get lensRecognizerMissingWhy =>
      'The on-device recognizer is not on this phone.';

  @override
  String get lensRecognizerMissingNext =>
      'Connect, then open Point & Say again. This phone has no on-device recognizer.';

  @override
  String get lensNoWordWhat => 'No word is open.';

  @override
  String get lensNoWordWhy => 'Point & Say has not named a word.';

  @override
  String get lensNoWordNext =>
      'Point at one thing, then open Living Dictionary.';

  @override
  String get practiceGamePlayingLabel => 'Practice game';

  @override
  String get practiceGameSaveFailedWhat => 'This round was not saved.';

  @override
  String get practiceGameSaveFailedWhy =>
      'The learner record did not reach the outbox.';

  @override
  String get practiceGameSaveFailedNext =>
      'Try again. This round is not marked saved.';

  @override
  String get practiceGameRetry => 'Try again';

  @override
  String get practiceGameSaved => 'Saved to your learner record.';

  @override
  String get practiceGameUnavailable => 'Unavailable';

  @override
  String get directoryTitle => 'All features';

  @override
  String get directoryOpenSemantics => 'Open all features';

  @override
  String get directorySearchLabel => 'Search features';

  @override
  String get directoryLocked => 'Locked';

  @override
  String directoryUnlocksAt(String stage) {
    return 'Unlocks at $stage.';
  }

  @override
  String get directoryPreview => 'Preview';

  @override
  String directoryOpenFeature(String feature) {
    return 'Open $feature';
  }

  @override
  String directoryLockedSemantics(
    String feature,
    String stage,
    String preview,
  ) {
    return '$feature, Locked. Unlocks at $stage. $preview';
  }

  @override
  String get directoryEmptyTitle => 'No match';

  @override
  String directoryEmptyWhat(String query) {
    return 'Nothing matches $query.';
  }

  @override
  String get directoryEmptyWhy => 'That name is not in the directory.';

  @override
  String get directoryEmptyNext => 'Try another name.';

  @override
  String get directoryEmptyAction => 'Clear search';

  @override
  String get directoryBack => 'Back to Me';

  @override
  String get revRvMeHandleTitle => 'Global handle';

  @override
  String get revRvMeHandleEmptyWhat => 'No handle is saved.';

  @override
  String get revRvMeHandleEmptyWhy =>
      'Friends cannot find you by a handle yet.';

  @override
  String get revRvMeHandleEmptyNext => 'Choose a handle.';

  @override
  String get revRvMeHandleChoose => 'Choose a handle';

  @override
  String get revRvMeHandleErrorWhat => 'The handle did not open.';

  @override
  String get revRvMeHandleErrorWhy => 'The saved handle did not come back.';

  @override
  String get revRvMeHandleErrorNext => 'Try again.';

  @override
  String get revRvMeHandleOfflineWhy => 'The handle is not saved on the phone.';

  @override
  String get revRvMeHandleCurrent => 'Current handle';

  @override
  String get revRvMeHandleField => 'Handle';

  @override
  String get revRvMeHandleHint => 'Type the handle you want.';

  @override
  String get revRvMeHandleServer =>
      'The server checks that this handle is unique and not profane.';

  @override
  String get revRvMeHandleSave => 'Save handle';

  @override
  String get revRvMeHandleSaved => 'Handle saved.';

  @override
  String get revRvMeHandleNeeded => 'Enter a handle before saving.';

  @override
  String callHistory115TargetMinutes(int count) {
    return '$count target-language min';
  }

  @override
  String callHistory115WordsLearned(int count) {
    return '$count words learned';
  }

  @override
  String get revRvMeHandleRejected => 'The server rejected this handle.';

  @override
  String get handleAvailableInline => 'This handle is available.';

  @override
  String get revRvMeHandleCheckWhat => 'The handle was not saved.';

  @override
  String get revRvMeHandleCheckWhy =>
      'Uniqueness and profanity could not be checked.';

  @override
  String get revRvMeHandleCheckNext => 'Try again. Nothing was saved.';

  @override
  String get revRvMeHandleSaveWhat => 'The handle was not saved.';

  @override
  String get revRvMeHandleSaveWhy => 'The server did not keep this handle.';

  @override
  String get revRvMeHandleSaveNext => 'Try again. Nothing was saved.';

  @override
  String get revRvMeAboutEmptyWhat => 'No story is saved.';

  @override
  String get revRvMeAboutEmptyWhy => 'About has nothing to show.';

  @override
  String get revRvMeAboutEmptyNext => 'Go back to Me.';

  @override
  String get revRvMeAboutErrorWhat => 'About did not open.';

  @override
  String get revRvMeAboutErrorWhy => 'The story did not come back.';

  @override
  String get revRvMeAboutErrorNext => 'Try again.';

  @override
  String get revRvMeAboutOfflineWhy => 'About is not saved on the phone.';

  @override
  String get revRvTodayChallengesEmptyWhat => 'No challenges are saved.';

  @override
  String get revRvTodayChallengesEmptyWhy => 'Today has no challenge list yet.';

  @override
  String get revRvTodayChallengesEmptyNext => 'Go back to Today.';

  @override
  String get revRvTodayChallengesErrorWhat => 'Challenges did not open.';

  @override
  String get revRvTodayChallengesErrorWhy =>
      'The challenge list did not come back.';

  @override
  String get revRvTodayChallengesErrorNext => 'Try again.';

  @override
  String get revRvTodayChallengesOfflineWhy =>
      'Challenges are not saved on the phone.';

  @override
  String revRvTodayChallengesProgress(int current, int target) {
    return '$current of $target';
  }

  @override
  String get revRvLearnReviewDashboard => 'Review dashboard';

  @override
  String get revRvLearnReviewEmptyWhat => 'No review is saved.';

  @override
  String get revRvLearnReviewEmptyWhy => 'There is no review to show.';

  @override
  String get revRvLearnReviewEmptyNext => 'Open Path and start a lesson.';

  @override
  String get revRvLearnReviewFailWhat => 'The review did not open.';

  @override
  String get revRvLearnReviewFailWhy => 'The review list did not come back.';

  @override
  String get revRvLearnReviewFailNext => 'Try again.';

  @override
  String get revRvLearnReviewOfflineWhy =>
      'This review is not saved on the phone.';

  @override
  String get revRvLearnVocabDashboard => 'Vocabulary dashboard';

  @override
  String get revRvLearnVocabEmptyWhat => 'No saved word yet.';

  @override
  String get revRvLearnVocabEmptyWhy => 'Words you save show up here.';

  @override
  String get revRvLearnVocabEmptyNext =>
      'Long-press a target-language word and save it.';

  @override
  String get revRvLearnVocabFailWhat => 'The word list did not open.';

  @override
  String get revRvLearnVocabFailWhy => 'The saved words did not come back.';

  @override
  String get revRvLearnVocabFailNext => 'Try again.';

  @override
  String get revRvLearnVocabOfflineWhy =>
      'These words are not saved on the phone.';

  @override
  String get revRvLearnRecapEmptyTitle => 'No recap yet';

  @override
  String get revRvLearnRecapEmptyWhat => 'This lesson has no recap.';

  @override
  String get revRvLearnRecapEmptyWhy => 'The lesson has not been finished.';

  @override
  String get revRvLearnRecapEmptyNext => 'Open Path and start a lesson.';

  @override
  String get revRvLearnRecapFailWhat => 'The recap did not open.';

  @override
  String get revRvLearnRecapFailWhy => 'The lesson recap did not come back.';

  @override
  String get revRvLearnRecapFailNext => 'Try again.';

  @override
  String get revRvLearnRecapOfflineWhy =>
      'This recap is not saved on the phone.';

  @override
  String get revRvLearnRecapWords => 'Words from this lesson';

  @override
  String get revRvLearnDownloadsEmptyTitle => 'Nothing is saved';

  @override
  String get revRvLearnDownloadsEmptyWhat => 'Nothing is saved on the phone.';

  @override
  String get revRvLearnDownloadsEmptyWhy => 'No lesson pack is on this phone.';

  @override
  String get revRvLearnDownloadsEmptyNext =>
      'Open Path and choose a lesson to save.';

  @override
  String get revRvLearnDownloadsFailWhat => 'The download did not finish.';

  @override
  String get revRvLearnDownloadsFailWhy => 'The lesson pack did not come back.';

  @override
  String get revRvLearnDownloadsFailNext => 'Try again.';

  @override
  String get revRvLearnDownloadsStorageUnknown => 'Storage use is unknown.';

  @override
  String revRvLearnDownloadsStorage(String size) {
    return 'Storage use: $size';
  }

  @override
  String get revRvLearnDownloadsInProgress => 'Download in progress.';

  @override
  String get revRvShadowEmptyWhat => 'No clip is ready.';

  @override
  String get revRvShadowEmptyWhy => 'Shadowing has nothing to play.';

  @override
  String get revRvShadowEmptyNext => 'Go back to Speak.';

  @override
  String get revRvShadowNoAttemptWhat => 'No attempt yet.';

  @override
  String get revRvShadowNoAttemptWhy => 'You have not spoken this clip.';

  @override
  String get revRvShadowNoAttemptNext => 'Record when you are ready.';

  @override
  String get revRvShadowRecord => 'Record';

  @override
  String get revRvShadowErrorWhat => 'Shadowing did not open.';

  @override
  String get revRvShadowErrorWhy => 'The clip did not come back.';

  @override
  String get revRvShadowScoreErrorWhat => 'The attempt was not scored.';

  @override
  String get revRvShadowScoreErrorWhy =>
      'Nothing from that attempt is still on screen.';

  @override
  String get revRvShadowErrorNext => 'Try again.';

  @override
  String get revRvShadowPractice =>
      'Pronunciation scoring is unavailable. You can keep practicing without a ranked score.';

  @override
  String get revRvShadowUnsure =>
      'We could not score this clearly. No score is shown.';

  @override
  String get revRvShadowScoreLabel => 'Score';

  @override
  String revRvShadowScoreValue(int percent) {
    return '$percent%';
  }

  @override
  String get revRvShadowOfflineWhy => 'Shadowing is not saved on the phone.';

  @override
  String get revRvAudioFollowing => 'Following';

  @override
  String get revRvAudioFollowers => 'Followers';

  @override
  String get revRvAudioScheduled => 'Scheduled sessions';

  @override
  String get revRvAudioSpeak => 'Speak';

  @override
  String get revRvAudioHost => 'Host';

  @override
  String get revRvAudioBack => 'Back to Radio';

  @override
  String get revRvAudioFollowingEmptyWhat => 'No one is on this list.';

  @override
  String get revRvAudioFollowingEmptyWhy => 'There is no one to show.';

  @override
  String get revRvAudioFollowingEmptyNext => 'Go back to Radio.';

  @override
  String get revRvAudioFollowingFailWhat => 'The list did not open.';

  @override
  String get revRvAudioFollowingFailWhy => 'The list did not come back.';

  @override
  String get revRvAudioFollowingFailNext => 'Try again.';

  @override
  String get revRvAudioFollowingOfflineWhy =>
      'This list is not saved on the phone.';

  @override
  String get revRvAudioScheduledEmptyWhat => 'No session is scheduled.';

  @override
  String get revRvAudioScheduledEmptyWhy => 'There is no session to show.';

  @override
  String get revRvAudioScheduledEmptyNext => 'Go back to Radio.';

  @override
  String get revRvAudioScheduledFailWhat => 'The sessions did not open.';

  @override
  String get revRvAudioScheduledFailWhy =>
      'The session list did not come back.';

  @override
  String get revRvAudioScheduledFailNext => 'Try again.';

  @override
  String get revRvAudioScheduledOfflineWhy =>
      'These sessions are not saved on the phone.';

  @override
  String revRvAudioHostedBy(String name) {
    return 'Hosted by $name';
  }

  @override
  String revRvAudioSessionSemantics(String name) {
    return 'Scheduled session: $name.';
  }

  @override
  String revRvAudioSessionWhen(String date, String time) {
    return '$date $time';
  }

  @override
  String get unlockLocked => 'Locked';

  @override
  String unlockUnlocksAt(String stage) {
    return 'Unlocks at $stage.';
  }

  @override
  String get unlockStageDay1 => 'Day 1';

  @override
  String get unlockStageAccount => 'Account created';

  @override
  String get unlockStageWeek1 => 'Week 1 or A1 unit 3';

  @override
  String get unlockStageA2 => 'A2';

  @override
  String get unlockStageB1 => 'B1';

  @override
  String get unlockNative => 'Unlocks for native speakers.';

  @override
  String get unlockPreview => 'Preview';

  @override
  String get unlockOpenAnyway => 'Open anyway';

  @override
  String get unlockPreviewNote => 'This preview does not mark a lesson done.';

  @override
  String unlockOpened(String name) {
    return '$name is open.';
  }

  @override
  String get unlockSafety => 'A guardian must open this.';

  @override
  String unlockSemantics(String name, String line) {
    return '$name, Locked. $line';
  }

  @override
  String get unlockBack => 'Back';

  @override
  String get unlockFeatureToday => 'Today';

  @override
  String get unlockFeatureFirstUnit => 'First unit';

  @override
  String get unlockFeaturePolieBasic => 'LingAI basic';

  @override
  String get unlockFeatureLens => 'Lens';

  @override
  String get unlockFeatureGames => 'Games';

  @override
  String get unlockFeatureWordCard => 'Word Card';

  @override
  String get unlockFeatureMagazine => 'Magazine';

  @override
  String get unlockFeatureEvents => 'Events';

  @override
  String get unlockFeatureStreaks => 'Streaks';

  @override
  String get unlockFeatureCircles => 'Circles';

  @override
  String get unlockFeatureSquare => 'Square';

  @override
  String get unlockFeatureGlobalHandle => 'Global handle';

  @override
  String get unlockFeaturePersonas => 'Personas';

  @override
  String get unlockFeatureScenarios => 'Scenarios';

  @override
  String get unlockFeatureChats => 'Chats';

  @override
  String get unlockFeatureStatus => 'Status';

  @override
  String get unlockFeaturePractice => 'Practice';

  @override
  String get unlockFeatureClips => 'Clips';

  @override
  String get unlockFeatureNativeCorrections => 'Native Corrections';

  @override
  String get unlockFeaturePassport => 'Passport';

  @override
  String get unlockFeatureCodeSwitch => 'Code-Switch';

  @override
  String get unlockFeatureRespect => 'Respect';

  @override
  String get unlockFeatureRadio => 'Radio';

  @override
  String get unlockFeatureCreate => 'Create';

  @override
  String get unlockFeatureHostRooms => 'Host rooms';

  @override
  String get unlockFeatureMentoring => 'Mentoring';

  @override
  String get unlockFeatureContribute => 'Contribute';

  @override
  String get unlockFeatureVerify => 'Verify';

  @override
  String get unlockFeatureCalls => 'Calls';

  @override
  String get unlockFeaturePublicPost => 'Public post';

  @override
  String get unlockFeatureUnknown => 'This feature';

  @override
  String get hubHSpeakRoleplaySummary => 'Scenario summary';

  @override
  String get hubHSpeakRoleplayProgress => 'Roleplay progress';

  @override
  String get revRvSpeakCoachEmptyWhat => 'No conversation is saved.';

  @override
  String get revRvSpeakCoachEmptyWhy =>
      'There is no conversation story to show.';

  @override
  String get revRvSpeakCoachEmptyNext => 'Go back to Speak.';

  @override
  String get revRvSpeakCoachErrorWhat => 'Coach insights did not open.';

  @override
  String get revRvSpeakCoachErrorWhy =>
      'The conversation story did not come back.';

  @override
  String get revRvSpeakCoachErrorNext => 'Try again.';

  @override
  String get revRvSpeakCoachOfflineWhy =>
      'Coach insights are not saved on the phone.';

  @override
  String get revRvSpeakSummaryEmptyWhat => 'No scenario summary is ready.';

  @override
  String get revRvSpeakSummaryEmptyWhy => 'No completed scenario is saved.';

  @override
  String get revRvSpeakSummaryEmptyNext => 'Go back to Speak.';

  @override
  String get revRvSpeakSummaryErrorWhat => 'The scenario summary did not open.';

  @override
  String get revRvSpeakSummaryErrorWhy =>
      'Nothing from that scenario is still on screen.';

  @override
  String get revRvSpeakSummaryErrorNext => 'Try again.';

  @override
  String get revRvSpeakSummaryOfflineWhy =>
      'This summary is not saved on the phone.';

  @override
  String get revRvSpeakProgressEmptyWhat => 'No scenarios are listed.';

  @override
  String get revRvSpeakProgressEmptyWhy => 'No completed scenario is saved.';

  @override
  String get revRvSpeakProgressEmptyNext => 'Go back to Speak.';

  @override
  String get revRvSpeakProgressErrorWhat => 'Roleplay progress did not open.';

  @override
  String get revRvSpeakProgressErrorWhy =>
      'The scenario list did not come back.';

  @override
  String get revRvSpeakProgressErrorNext => 'Try again.';

  @override
  String get revRvSpeakProgressOfflineWhy =>
      'Roleplay progress is not saved on the phone.';

  @override
  String get revRvSpeakPronunciation => 'Pronunciation';

  @override
  String get revRvSpeakTone => 'Tone';

  @override
  String revRvSpeakScoreValue(int percent) {
    return '$percent%';
  }

  @override
  String get revRvSpeakUnsure =>
      'We could not score this clearly. No score is shown.';

  @override
  String get revRvSpeakPractice =>
      'Pronunciation scoring is unavailable. You can keep practicing without a ranked score.';

  @override
  String get revRvSpeakTopics => 'Topics';

  @override
  String get revRvSpeakVocabulary => 'Words from this scenario';

  @override
  String get revRvSpeakGrammar => 'Grammar from this scenario';

  @override
  String get revRvSpeakCorrections => 'Corrections';

  @override
  String get revRvSpeakRefresh => 'Refresh';

  @override
  String revRvSpeakSessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String revRvSpeakMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String revRvSpeakWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String revRvSpeakTurnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turns',
      one: '1 turn',
    );
    return '$_temp0';
  }

  @override
  String revRvSpeakCompletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Completed $count times',
      one: 'Completed 1 time',
    );
    return '$_temp0';
  }

  @override
  String revRvSpeakSceneSemantics(String name) {
    return 'Scenario: $name.';
  }

  @override
  String get revRvPlayEmptyWhat => 'No word is ready.';

  @override
  String get revRvPlayEmptyWhy => 'Tone Forge has nothing to play.';

  @override
  String get revRvPlayEmptyNext => 'Go back to Play.';

  @override
  String get revRvPlayErrorWhat => 'Tone Forge did not open.';

  @override
  String get revRvPlayErrorWhy => 'The word did not come back.';

  @override
  String get revRvPlayErrorNext => 'Try again.';

  @override
  String get revRvPlayScoreErrorWhat => 'The attempt was not scored.';

  @override
  String get revRvPlayScoreErrorWhy =>
      'Nothing from that attempt is still on screen.';

  @override
  String get revRvPlayUnsure =>
      'We could not score this clearly. No score is shown.';

  @override
  String get revRvPlayPractice =>
      'Practice mode. Tone scores are for learning only until the live scorer is enabled.';

  @override
  String get revRvPlayScoreLabel => 'Score';

  @override
  String revRvPlayScoreValue(int percent) {
    return '$percent%';
  }

  @override
  String revRvPlayScoreReturned(int percent) {
    return 'The scorer returned $percent%.';
  }

  @override
  String get revRvPlayOfflineWhy => 'Tone Forge is not saved on the phone.';

  @override
  String get revRvPlayMasteryTitle => 'Round results';

  @override
  String get revRvPlayMasteryEmptyWhat => 'No round is ready.';

  @override
  String get revRvPlayMasteryEmptyWhy => 'There is no result to show.';

  @override
  String get revRvPlayMasteryEmptyNext => 'Go back to Play.';

  @override
  String get revRvPlayMasteryErrorWhat => 'The results did not open.';

  @override
  String get revRvPlayMasteryErrorWhy => 'The round did not come back.';

  @override
  String get revRvPlayMasteryScoreErrorWhat => 'The round was not scored.';

  @override
  String get revRvPlayMasteryScoreErrorWhy =>
      'Nothing from that round is still on screen.';

  @override
  String get revRvPlayMasteryOfflineWhy =>
      'Round results are not saved on the phone.';

  @override
  String get gamesMasteryResultsUnavailableWhat =>
      'Mastery details are not available for this round.';

  @override
  String get gamesMasteryResultsUnavailableWhy =>
      'This session finished without measured skill changes.';

  @override
  String get gamesMasteryResultsUnavailableNext => 'Go back to Play.';

  @override
  String get revRvContribTitle => 'Contribute';

  @override
  String get revRvContribVerifyTitle => 'Verify';

  @override
  String get revRvContribTeacherTitle => 'Teacher';

  @override
  String get revRvContribVerifyEmptyWhat => 'No lesson item is waiting.';

  @override
  String get revRvContribVerifyEmptyWhy => 'There is nothing to check.';

  @override
  String get revRvContribVerifyEmptyNext => 'Go back to Village.';

  @override
  String get revRvContribVerifyFailWhat => 'The queue did not open.';

  @override
  String get revRvContribVerifyFailWhy => 'The lesson items did not come back.';

  @override
  String get revRvContribVerifyFailNext => 'Try again.';

  @override
  String get revRvContribVerifyOfflineWhy =>
      'This queue is not saved on the phone.';

  @override
  String get revRvContribVerifyLimitedWhat => 'Verify is limited.';

  @override
  String get revRvContribVerifyLimitedWhy =>
      'This account is not a verified native speaker.';

  @override
  String get revRvContribVerifyLimitedNext =>
      'A verified native speaker can check lesson items.';

  @override
  String get revRvContribEmptyWhat => 'No prompt is ready.';

  @override
  String get revRvContribEmptyWhy => 'There is nothing to record.';

  @override
  String get revRvContribEmptyNext => 'Go back to Village.';

  @override
  String get revRvContribFailWhat => 'The prompts did not open.';

  @override
  String get revRvContribFailWhy => 'The prompt list did not come back.';

  @override
  String get revRvContribFailNext => 'Try again.';

  @override
  String get revRvContribOfflineWhy =>
      'These prompts are not saved on the phone.';

  @override
  String get revRvContribTeacherDeniedWhat => 'This dashboard is closed.';

  @override
  String get revRvContribTeacherDeniedWhy => 'This account is not a teacher.';

  @override
  String get revRvContribTeacherDeniedNext => 'Go back to Village.';

  @override
  String get polieSurpriseMe => 'Surprise Me';

  @override
  String get polieAutoCorrectionOn =>
      'Auto-correction on. Double tap to turn off.';

  @override
  String get polieAutoCorrectionOff =>
      'Auto-correction off. Double tap to turn on.';

  @override
  String polieLetsTalkAbout(String topic) {
    return 'Let\'s talk about $topic';
  }

  @override
  String get polieTopicGreetings => 'Greetings';

  @override
  String get polieTopicFood => 'Food & Dining';

  @override
  String get polieTopicShopping => 'Shopping';

  @override
  String get polieTopicWeather => 'Weather';

  @override
  String get polieTopicHobbies => 'Hobbies';

  @override
  String get polieTopicWork => 'Work';

  @override
  String get polieTopicHealth => 'Health';

  @override
  String get polieTutorPracticeTopic => 'Tutor Practice';

  @override
  String get polieGrammarTense => 'Tense';

  @override
  String get polieGrammarVerb => 'Verb usage';

  @override
  String get polieGrammarAgreement => 'Agreement';

  @override
  String get polieGrammarWordOrder => 'Word order';

  @override
  String get revChatToolsTitle => 'Chat tools';

  @override
  String get revChatSearchTitle => 'Search chats';

  @override
  String get revChatSearchEmptyTitle => 'No messages';

  @override
  String get revChatSearchEmptyWhat => 'Nothing matched that search.';

  @override
  String get revChatSearchEmptyWhy => 'The search returned no messages.';

  @override
  String get revChatSearchEmptyDo => 'Try another word.';

  @override
  String get revChatSearchEmptyAction => 'Search again';

  @override
  String get revChatErrorWhat => 'That did not finish.';

  @override
  String get revChatErrorWhy => 'The server did not return a result.';

  @override
  String get revChatErrorDo => 'Try again.';

  @override
  String get revChatErrorAction => 'Try again';

  @override
  String get revChatLockedTitle => 'Locked';

  @override
  String get revChatLockedBody => 'A guardian must open this.';

  @override
  String get revChatBlock => 'Block';

  @override
  String get revChatReport => 'Report';

  @override
  String get revChatRetry => 'Try again';

  @override
  String get revChatBlocked => 'Blocked on the server.';

  @override
  String get revChatReported => 'Report sent to the server.';

  @override
  String get revChatActionFailed =>
      'The server did not accept that. Try again.';

  @override
  String get revChatModerationTitle => 'Moderation';

  @override
  String get revChatNotModerator => 'You are not a moderator.';

  @override
  String get revChatWelcomeTitle => 'Chat guidelines';

  @override
  String get revChatWelcomeBody =>
      'Be kind. Do not share private information. Report a problem if someone is unsafe.';

  @override
  String get revChatWelcomeAccept => 'I agree';

  @override
  String get revChatWelcomeAccepted => 'Guidelines accepted.';

  @override
  String get revFamilyTitle => 'Family';

  @override
  String get revFamilyEmptyTitle => 'No linked children';

  @override
  String get revFamilyEmptyWhat =>
      'This guardian has no linked child accounts.';

  @override
  String get revFamilyEmptyWhy => 'The server returned an empty list.';

  @override
  String get revFamilyEmptyDo => 'Link a child from the family hub.';

  @override
  String get revFamilyEmptyAction => 'Refresh';

  @override
  String get revFamilyDenied => 'This dashboard is for a guardian.';

  @override
  String get revFamilyErrorWhat => 'The family list did not load.';

  @override
  String get revPlusTitle => 'Plus';

  @override
  String get revPlusUnavailableTitle => 'Payments are unavailable';

  @override
  String get revPlusUnavailableBody =>
      'The store is not configured. A purchase was not started.';

  @override
  String get revPlusUnconfirmed =>
      'Plus was not confirmed by the server. Nothing was unlocked.';

  @override
  String get revPlusEntitled => 'Plus is confirmed by the server.';

  @override
  String get revPlusBuy => 'Buy Plus';

  @override
  String get onboardingTheSavedAnswersCouldNotBeRead =>
      'The saved answers could not be read.';

  @override
  String get gamekitBrand => 'LingAfriq';

  @override
  String get gamekitDidYouKnow => 'Did You Know?';

  @override
  String get gamekitSkip => 'Skip';

  @override
  String get gamekitMissionObjective => 'Mission Objective';

  @override
  String get gamekitHowToPlay => 'How to Play';

  @override
  String get gamekitCulturalTip => 'Cultural Tip';

  @override
  String get gamekitStartMission => 'Start Mission';

  @override
  String get gamekitReviewVocabulary => 'Review Vocabulary';

  @override
  String get gamekitMissionComplete => 'Mission complete';

  @override
  String get gamekitMissionCompleteTitle => 'Mission Complete!';

  @override
  String get gamekitRewardsEarned => 'You\'ve earned your rewards';

  @override
  String get gamekitXp => 'XP';

  @override
  String get gamekitVocabulary => 'Vocabulary';

  @override
  String get gamekitScore => 'Score';

  @override
  String get gamekitMasteryInsights => 'Mastery Insights';

  @override
  String get gamekitIdiomsLearnt => 'Idioms Learnt';

  @override
  String get gamekitGriotRank => 'Griot Rank';

  @override
  String get gamekitClaimRewards => 'Claim Rewards';

  @override
  String get gamekitReplayMission => 'Replay Mission';

  @override
  String gamekitStepLine(int number, String step) {
    return '$number. $step';
  }

  @override
  String get learnWordsReviewRushSubtitle => 'Open Review Rush';

  @override
  String get practiceNativeAudioUnavailableWord =>
      'Native audio is not available for this word.';

  @override
  String get practiceNativeAudioUnavailableItem =>
      'Native audio is not available for this item.';

  @override
  String get practiceStatusEmptyTitle => 'Nothing to show yet';

  @override
  String get practiceStatusEmptyWhat => 'No reviewed items came back.';

  @override
  String get practiceStatusEmptyWhy =>
      'This screen does not invent practice content.';

  @override
  String get practiceStatusEmptyNext => 'Try again after content is published.';

  @override
  String get practiceStatusOfflineWhy =>
      'This practice list is not saved on the phone.';

  @override
  String get practiceStatusErrorWhat => 'This practice list did not load.';

  @override
  String get practiceStatusErrorWhy =>
      'The request failed or returned unreadable data.';

  @override
  String get practiceGrammarEmptyTitle => 'No grammar topics yet';

  @override
  String get practiceGrammarEmptyWhat =>
      'No reviewed grammar topics came back.';

  @override
  String get practiceGrammarEmptyWhy =>
      'This hub does not invent grammar explanations.';

  @override
  String get practiceGrammarEmptyNext =>
      'Try again after grammar content is published.';

  @override
  String get practiceVocabEmptyTitle => 'No vocabulary packs yet';

  @override
  String get practiceVocabEmptyWhat => 'No reviewed words came back.';

  @override
  String get practiceVocabEmptyWhy =>
      'This screen does not invent words, images, or audio.';

  @override
  String get practiceVocabEmptyNext =>
      'Try again after vocabulary is published.';

  @override
  String get practiceListeningEmptyTitle => 'No listening exercises yet';

  @override
  String get practiceListeningEmptyWhat =>
      'No reviewed listening items came back.';

  @override
  String get practiceListeningEmptyWhy =>
      'This screen does not invent audio or transcripts.';

  @override
  String get practiceListeningEmptyNext =>
      'Try again after listening audio is published.';

  @override
  String get practiceWritingEmptyTitle => 'No writing exercises yet';

  @override
  String get practiceWritingEmptyWhat => 'No reviewed writing items came back.';

  @override
  String get practiceWritingEmptyWhy =>
      'This screen does not invent translations or prompts.';

  @override
  String get practiceWritingEmptyNext =>
      'Try again after writing content is published.';

  @override
  String get practiceCultureEmptyTitle => 'No cultural articles yet';

  @override
  String get practiceCultureEmptyWhat => 'No reviewed culture items came back.';

  @override
  String get practiceCultureEmptyWhy =>
      'This hub does not invent culture articles.';

  @override
  String get practiceCultureEmptyNext =>
      'Open Magazine, Heritage, History, or Mannerisms, or try again.';

  @override
  String get writingAiFeedbackUnavailable =>
      'AI writing feedback is not available on this device. Your text was kept exactly as typed.';

  @override
  String get writingKeepToneMarks =>
      'Keep your spelling and tone marks as you wrote them.';

  @override
  String get writingAnswerCorrect => 'Correct! Well done.';

  @override
  String get writingAnswerNotQuite => 'Not quite right. Try again.';

  @override
  String get writingCheckToneMarks =>
      'Check tone marks and spelling. Your text was not rewritten.';

  @override
  String writingReviewedAnswer(String answer) {
    return 'Reviewed answer: $answer';
  }

  @override
  String get magazineNoReviewedArticles =>
      'No reviewed culture articles are available yet.';

  @override
  String get magazineLoadFailed =>
      'Unable to load cultural magazine. Please check your connection and try again.';

  @override
  String get magazineNoReviewedTranslation =>
      'No reviewed translation is available for this article.';

  @override
  String get cultureHistoryNeedsLanguage =>
      'History needs a selected language. No language list came back.';

  @override
  String get cultureMannerismsNeedsLanguage =>
      'Mannerisms need a selected language. No language list came back.';

  @override
  String get cultureHistoryOpenFailed => 'History could not open. Try again.';

  @override
  String get cultureMannerismsOpenFailed =>
      'Mannerisms could not open. Try again.';

  @override
  String get magazineCheckBackSoon => 'Check back soon for cultural content.';

  @override
  String get learnF012SkipBeginner => 'Skip, I\'m a beginner';

  @override
  String get learnF012EmptyTitle => 'Placement is not ready';

  @override
  String get learnF012EmptyWhat => 'No reviewed placement items came back.';

  @override
  String get learnF012EmptyWhy =>
      'This screen does not invent questions, audio, or a level.';

  @override
  String get learnF012EmptyNext =>
      'Skip to start at A1, or try again after items are published.';

  @override
  String get learnF012LoadFailedTitle => 'Placement could not load';

  @override
  String get learnF012LoadFailedWhat =>
      'The placement items did not come back.';

  @override
  String get learnF012LoadFailedWhy =>
      'The request failed before a reviewed item list arrived.';

  @override
  String get learnF012LoadFailedNext => 'Try again, or skip to start at A1.';

  @override
  String get learnF012OfflineTitle => 'You are offline';

  @override
  String get learnF012OfflineWhat =>
      'Placement items are not saved on this phone.';

  @override
  String get learnF012OfflineWhy => 'A reviewed item list needs a connection.';

  @override
  String get learnF012OfflineNext =>
      'Connect, then try again. You can also skip to start at A1.';

  @override
  String get learnF012Retry => 'Try again';

  @override
  String get learnF012BeginnerStart =>
      'You will start at A1. No score was recorded.';

  @override
  String get learnF012NoLevelYet =>
      'No level or score is shown. Reviewed calibrated items are not available.';

  @override
  String get learnF012SpeakingUnavailable =>
      'A reviewed speaking prompt is not available. No speaking score was recorded.';

  @override
  String get learnF012ListeningUnavailable =>
      'This listening item has no reviewed audio, so it is not used.';

  @override
  String get learnF012PathNotUpdated =>
      'Path was not updated. A server result did not come back.';

  @override
  String get learnF012PathUpdated => 'Path was updated from the server result.';

  @override
  String get learnF012Continue => 'Continue';

  @override
  String get learnF012PlayAudio => 'Play audio';

  @override
  String get learnF012SpeakingPrompt =>
      'Say this out loud. This prompt is not scored.';

  @override
  String get learnF012SpeakingDone => 'I said it';

  @override
  String wordMatch057Title(String language) {
    return 'Word Match - $language';
  }

  @override
  String get wordMatch057Loading => 'Loading due and reviewed words.';

  @override
  String get wordMatch057EmptyTitle => 'No due or reviewed words';

  @override
  String get wordMatch057EmptyWhat =>
      'Word Match has no due or reviewed words for this language.';

  @override
  String get wordMatch057EmptyWhy =>
      'This game uses only words already saved for review. It does not invent a sample word list.';

  @override
  String get wordMatch057EmptyNext => 'Review some words, then try again.';

  @override
  String get wordMatch057UnavailableWhat =>
      'Due and reviewed words could not be loaded.';

  @override
  String get wordMatch057UnavailableWhy =>
      'The local vocabulary store did not open.';

  @override
  String get wordMatch057UnavailableNext => 'Try again to reload your words.';

  @override
  String get wordMatch057AudioMissing => 'Audio is unavailable for this word.';

  @override
  String get wordMatch057Matches => 'Matches';

  @override
  String get wordMatch057Matched => 'Matched';

  @override
  String wordMatch057MatchedWord(String word) {
    return 'Matched word: $word';
  }

  @override
  String wordMatch057WordOption(String word) {
    return 'Word option: $word';
  }

  @override
  String get wordMatch058EmptyTitle => 'No due or reviewed words';

  @override
  String get wordMatch058EmptyWhat =>
      'Word Match Audio has no due or reviewed words, and no loaded cards, for this language.';

  @override
  String get wordMatch058EmptyWhy =>
      'This game uses only words already saved for review or cards already loaded for the session. It does not invent a sample word list.';

  @override
  String get wordMatch058EmptyNext => 'Review some words, then try again.';

  @override
  String get wordMatch058UnavailableWhat =>
      'Due and reviewed words could not be loaded.';

  @override
  String get wordMatch058UnavailableWhy =>
      'The local vocabulary store did not open.';

  @override
  String get wordMatch058UnavailableNext => 'Try again to reload your words.';

  @override
  String get wordMatch058AudioUnavailableWhat =>
      'This round has no real audio for the target-language words.';

  @override
  String get wordMatch058AudioUnavailableWhy =>
      'Word Match Audio plays only existing recordings. It does not invent speech.';

  @override
  String get wordMatch058AudioMissing => 'Audio is unavailable for this word.';

  @override
  String get wordMatch058CheckPairs => 'Check pairs';

  @override
  String get wordMatch058PerfectStreak => 'Perfect streak';

  @override
  String fillBlank059Title(String language) {
    return 'Fill in the Blank - $language';
  }

  @override
  String get fillBlank059Loading => 'Loading reviewed cloze items.';

  @override
  String get fillBlank059EmptyTitle => 'No reviewed cloze items';

  @override
  String get fillBlank059EmptyWhat =>
      'Fill in the Blank has no reviewed dialogue or cloze items for this language.';

  @override
  String get fillBlank059EmptyWhy =>
      'This game uses only reviewed cloze or dialogue items. It does not invent a sample word list.';

  @override
  String get fillBlank059EmptyNext =>
      'Try again after reviewed cloze items are available.';

  @override
  String get fillBlank059UnavailableWhat =>
      'Reviewed cloze items could not be loaded.';

  @override
  String get fillBlank059UnavailableWhy =>
      'The cloze item source did not open.';

  @override
  String get fillBlank059UnavailableNext =>
      'Try again to reload reviewed cloze items.';

  @override
  String get fillBlank059Prompt => 'Complete the sentence:';

  @override
  String get fillBlank059AnswerLabel => 'Type the missing word';

  @override
  String get fillBlank059Check => 'Check answer';

  @override
  String get fillBlank059Hint => 'Play hint audio';

  @override
  String get fillBlank059AudioMissing =>
      'Hint audio is unavailable for this line.';

  @override
  String get fillBlank059Correct => 'That matches the expected answer.';

  @override
  String fillBlank059Incorrect(String typed, String expected) {
    return 'You typed \"$typed\". The expected answer is \"$expected\".';
  }

  @override
  String get fillBlank059Next => 'Next';

  @override
  String fillBlank059QuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String pictureWord060Progress(int current, int total) {
    return 'Picture-Word ($current/$total)';
  }

  @override
  String get pictureWord060PracticeMode =>
      'Practice mode. Pronunciation scoring is unavailable, so no score is shown.';

  @override
  String get pictureWord060UnderReview => 'Content under review';

  @override
  String get pictureWord060UnderReviewDetail =>
      'A reviewed illustration is not available for this word.';

  @override
  String get pictureWord060EmptyTitle => 'No reviewed illustrations';

  @override
  String get pictureWord060EmptyWhat =>
      'Picture-Word Association has no reviewed illustrations for this language.';

  @override
  String get pictureWord060EmptyWhy =>
      'This game uses only reviewed illustrations. It does not invent placeholder or sample images.';

  @override
  String get pictureWord060EmptyNext =>
      'Try again after reviewed illustrations are available.';

  @override
  String get pictureWord060UnavailableWhat =>
      'Reviewed illustrations could not be loaded.';

  @override
  String get pictureWord060UnavailableWhy =>
      'The illustration source did not open.';

  @override
  String get pictureWord060UnavailableNext =>
      'Try again to reload reviewed illustrations.';

  @override
  String get pictureWord060SayIt => 'Say it';

  @override
  String get pictureWord060SayItStop => 'Stop recording';

  @override
  String pictureWord060SayItVerifiedScore(String score) {
    return 'Server pronunciation score: $score';
  }

  @override
  String get pictureWord060Check => 'Check selection';

  @override
  String get pictureWord060Correct => 'Correct!';

  @override
  String get pictureWord060Incorrect =>
      'Not quite. The matching illustration is highlighted.';

  @override
  String memoryMap061Progress(int found, int total) {
    return 'Memory Map ($found/$total)';
  }

  @override
  String get memoryMap061EmptyTitle => 'No reviewed words';

  @override
  String get memoryMap061EmptyWhat =>
      'Memory Map has no reviewed words, and no loaded cards, for this language.';

  @override
  String get memoryMap061EmptyWhy =>
      'This game uses only words already saved for review or cards already loaded for the session. It does not invent a sample or fallback word list.';

  @override
  String get memoryMap061EmptyNext => 'Review some words, then try again.';

  @override
  String get memoryMap061UnavailableWhat =>
      'Reviewed words could not be loaded.';

  @override
  String get memoryMap061UnavailableWhy =>
      'The local vocabulary store did not open.';

  @override
  String get memoryMap061UnavailableNext => 'Try again to reload your words.';

  @override
  String get memoryMap061FamilyUnavailableTitle => 'Family deck unavailable';

  @override
  String get memoryMap061FamilyUnavailableWhat =>
      'The family deck has no reviewed kinship words for this language.';

  @override
  String get memoryMap061FamilyUnavailableWhy =>
      'Memory Map does not invent a family or kinship word list.';

  @override
  String get memoryMap061FamilyUnavailableNext =>
      'Review family words, then try again.';

  @override
  String get memoryMap061AudioMissing => 'Audio is unavailable for this word.';

  @override
  String get memoryMap061Time => 'Time';

  @override
  String get memoryMap061Pairs => 'Pairs';

  @override
  String get memoryMap061Moves => 'Moves';

  @override
  String get memoryMap061Reset => 'Reset Map';

  @override
  String get memoryMap061Finish => 'See results';

  @override
  String get memoryMap061Close => 'Close';

  @override
  String speedChallenge062Title(String language) {
    return 'Speed Challenge - $language';
  }

  @override
  String get speedChallenge062Headline => 'Speed Challenge';

  @override
  String get speedChallenge062Loading => 'Loading due and reviewed words.';

  @override
  String get speedChallenge062EmptyTitle => 'No due or reviewed words';

  @override
  String get speedChallenge062EmptyWhat =>
      'Speed Challenge has no due or reviewed words for this language.';

  @override
  String get speedChallenge062EmptyWhy =>
      'This game uses only words already saved for review. It does not invent a sample word list.';

  @override
  String get speedChallenge062EmptyNext => 'Review some words, then try again.';

  @override
  String get speedChallenge062UnavailableWhat =>
      'Due and reviewed words could not be loaded.';

  @override
  String get speedChallenge062UnavailableWhy =>
      'The local vocabulary store did not open.';

  @override
  String get speedChallenge062UnavailableNext =>
      'Try again to reload your words.';

  @override
  String get speedChallenge062Intro =>
      'Answer as many reviewed words as you can before the countdown ends.';

  @override
  String get speedChallenge062ModeSprint => 'Sprint';

  @override
  String get speedChallenge062ModeRounds => 'Rounds';

  @override
  String get speedChallenge062CalmMode => 'Calm mode (no timer)';

  @override
  String get speedChallenge062AdaptiveMode => 'Adaptive pace';

  @override
  String get speedChallenge062Start => 'Start Game';

  @override
  String speedChallenge062Prompt(String word) {
    return 'What is \"$word\"?';
  }

  @override
  String get speedChallenge062Timer => 'Timer';

  @override
  String speedChallenge062TimeRemaining(int seconds) {
    return 'Time remaining: $seconds seconds';
  }

  @override
  String speedChallenge062AnswerOption(String word) {
    return 'Answer option: $word';
  }

  @override
  String get speedChallenge062Back => 'Back';

  @override
  String get speedChallenge062Close => 'Close and exit game';

  @override
  String get speedChallenge062ExitTitle => 'Exit Game?';

  @override
  String get speedChallenge062ExitBody =>
      'Are you sure you want to exit? Your progress will not be saved.';

  @override
  String get speedChallenge062Exit => 'Exit';

  @override
  String speedRound063Progress(int current, int total) {
    return 'Speed Round ($current/$total)';
  }

  @override
  String get speedRound063EmptyTitle => 'No reviewed words';

  @override
  String get speedRound063EmptyWhat =>
      'Speed Round has no reviewed words, and no loaded cards, for this language.';

  @override
  String get speedRound063EmptyWhy =>
      'This game uses only words already saved for review or cards already loaded for the session. It does not invent a sample or fallback word list.';

  @override
  String get speedRound063EmptyNext => 'Review some words, then try again.';

  @override
  String get speedRound063UnavailableWhat =>
      'Reviewed words could not be loaded.';

  @override
  String get speedRound063UnavailableWhy =>
      'The local vocabulary store did not open.';

  @override
  String get speedRound063UnavailableNext => 'Try again to reload your words.';

  @override
  String get speedRound063AudioMissing => 'Audio is unavailable for this word.';

  @override
  String get speedRound063Correct => 'Correct';

  @override
  String get speedRound063Incorrect => 'Incorrect';

  @override
  String get speedRound063Close => 'Close';

  @override
  String speedRound063Phonetic(String ipa) {
    return 'Phonetic: $ipa';
  }

  @override
  String get storyBuilder064Title => 'Story Builder';

  @override
  String get storyBuilder064Canvas => 'Story Canvas';

  @override
  String get gamesLearnerProgressNotSaved =>
      'Your learning progress from this round could not be saved.';

  @override
  String get storyBuilder064ShareToCircle => 'Share to a circle';

  @override
  String get storyBuilder064ShareBlockedUnder18 =>
      'Sharing stories to a circle is not available for learners under 18, so nothing was sent. Your story stays private.';

  @override
  String get storyBuilder064SharePolicyUnavailable =>
      'We could not check sharing rules, so nothing was sent.';

  @override
  String get storyBuilder064ShareCirclesFailed =>
      'We could not load your circles.';

  @override
  String get storyBuilder064ShareNoCircles =>
      'You have not joined a circle yet, so there is nowhere to share this story.';

  @override
  String get storyBuilder064SharePickCircle => 'Choose a circle';

  @override
  String get storyBuilder064ShareSent => 'Story shared with your circle.';

  @override
  String get storyBuilder064ShareSendFailed => 'Your story was not shared.';

  @override
  String get storyBuilder064Insight => 'Griot\'s Insight';

  @override
  String get storyBuilder064ReadAloud => 'Read aloud';

  @override
  String get storyBuilder064EmptyTitle => 'No reviewed stories';

  @override
  String get storyBuilder064EmptyWhat =>
      'Story Builder has no reviewed dialogue or story items for this language.';

  @override
  String get storyBuilder064EmptyWhy =>
      'This game uses only reviewed dialogue or story items already in the learner store. It does not invent a sample, fallback, or unreviewed bundled story pool.';

  @override
  String get storyBuilder064EmptyNext =>
      'Try again after reviewed dialogue or story items are available.';

  @override
  String get storyBuilder064UnavailableWhat =>
      'Reviewed story items could not be loaded.';

  @override
  String get storyBuilder064UnavailableWhy => 'The learner store did not open.';

  @override
  String get storyBuilder064UnavailableNext =>
      'Try again to reload reviewed story items.';

  @override
  String get storyBuilder064AudioMissing =>
      'Audio is unavailable for this story line.';

  @override
  String get grammarDetective065Title => 'Grammar Detective';

  @override
  String get grammarDetective065FindErrors => 'Find the errors';

  @override
  String get grammarDetective065Submit => 'Submit Corrections';

  @override
  String get grammarDetective065Next => 'Next Sentence';

  @override
  String get grammarDetective065Finish => 'Finish';

  @override
  String get grammarDetective065Guide => 'Griot\'s Guide';

  @override
  String get grammarDetective065Error => 'Error';

  @override
  String get grammarDetective065Correction => 'Correction';

  @override
  String get grammarDetective065Insight => 'Heritage Insight';

  @override
  String get grammarDetective065PlayAudio => 'Play audio';

  @override
  String get grammarDetective065EmptyTitle => 'No reviewed grammar cases';

  @override
  String get grammarDetective065EmptyWhat =>
      'Grammar Detective has no reviewed grammar cases for this language.';

  @override
  String get grammarDetective065EmptyWhy =>
      'This game uses only reviewed grammar cases already in the learner store. It does not invent sample, fallback, or unreviewed bundled sentences, and it does not mangle words to create errors.';

  @override
  String get grammarDetective065EmptyNext =>
      'Try again after reviewed grammar cases are available.';

  @override
  String get grammarDetective065UnavailableWhat =>
      'Reviewed grammar cases could not be loaded.';

  @override
  String get grammarDetective065UnavailableWhy =>
      'The learner store did not open.';

  @override
  String get grammarDetective065UnavailableNext =>
      'Try again to reload reviewed grammar cases.';

  @override
  String get grammarDetective065AudioMissing =>
      'Audio is unavailable for this grammar case.';

  @override
  String get grammarDetective065MistakeAudioMissing =>
      'Mistake audio is unavailable because no recording exists for this case.';

  @override
  String get grammarJam066Back => 'Back';

  @override
  String get grammarJam066RhythmUnavailable =>
      'Rhythm audio is unavailable. Licensed beat files are not in this build.';

  @override
  String get grammarJam066EmptyTitle => 'Grammar Jam unavailable';

  @override
  String get grammarJam066EmptyWhat =>
      'Word Forge cannot start for this language.';

  @override
  String get grammarJam066EmptyWhy =>
      'Grammar Jam uses expert-reviewed Word Forge items for Yoruba, Swahili, and Zulu. It does not load sample grammar rounds.';

  @override
  String get grammarJam066EmptyNext =>
      'Retry, or pick Yoruba, Swahili, or Zulu.';

  @override
  String get grammarJam066Retry => 'Retry';

  @override
  String get greetingDiplomacy067Back => 'Back';

  @override
  String get greetingDiplomacy067AudioMissing =>
      'Audio is missing. This build has no recordings for these greeting lines.';

  @override
  String get greetingDiplomacy067EmptyTitle => 'Greeting Diplomacy unavailable';

  @override
  String get greetingDiplomacy067EmptyWhat =>
      'Reviewed greeting rounds cannot load for this language.';

  @override
  String get greetingDiplomacy067EmptyWhy =>
      'Greeting Diplomacy uses expert-reviewed register greetings. It does not load sample greetings or unreviewed bundled scenarios.';

  @override
  String get greetingDiplomacy067EmptyNext =>
      'Retry, or pick a language that has reviewed greeting rounds.';

  @override
  String get greetingDiplomacy067Retry => 'Retry';

  @override
  String get marketBargaining068Title => 'Market Bargaining';

  @override
  String get marketBargaining068Back => 'Back';

  @override
  String get marketBargaining068EmptyTitle => 'Market Bargaining unavailable';

  @override
  String get marketBargaining068EmptyWhat =>
      'Reviewed market phrases cannot load for this language.';

  @override
  String get marketBargaining068EmptyWhy =>
      'Market Bargaining uses expert-reviewed register phrases. It does not load fallback market scenarios or unreviewed bundled MarketBargaining content.';

  @override
  String get marketBargaining068EmptyNext =>
      'Retry, or pick a language that has reviewed market phrases.';

  @override
  String get marketBargaining068Retry => 'Retry';

  @override
  String get marketBargaining068LoadError =>
      'We could not load this market round. Check your connection and try again.';

  @override
  String get marketBargaining068PolitenessUnavailable =>
      'Politeness is not scored while the scorer is unavailable.';

  @override
  String get marketBargaining068ScoresUnavailable =>
      'Practice mode. Goal, politeness, and correctness percents are not shown while the scorer is unavailable.';

  @override
  String get marketBargaining068PriceUnavailable =>
      'The price step is unavailable. This build has no reviewed market price list.';

  @override
  String get marketBargaining068PracticeInstructions =>
      'Greet the trader respectfully. Price bargaining stays closed until a reviewed price list is available.';

  @override
  String get marketBargaining068ContinuePractice => 'Continue practice';

  @override
  String get quizChef069Title => 'Quiz Chef';

  @override
  String get quizChef069EmptyTitle => 'No reviewed recipes';

  @override
  String get quizChef069EmptyWhat =>
      'Quiz Chef has no expert-reviewed recipe or listening items for this language.';

  @override
  String get quizChef069EmptyWhy =>
      'This game uses only expert-reviewed recipe or listening items already in the repo. It does not load unreviewed bundled QuizChef scenarios, hardcoded recipe templates, padded options, or invented notes.';

  @override
  String get quizChef069EmptyNext =>
      'Retry after reviewed recipe or listening items are available.';

  @override
  String get quizChef069Retry => 'Retry';

  @override
  String get quizChef069UnavailableWhat =>
      'Reviewed recipe or listening items could not be loaded.';

  @override
  String get quizChef069UnavailableWhy =>
      'The reviewed recipe pack did not open.';

  @override
  String get quizChef069UnavailableNext =>
      'Retry to reload reviewed recipe or listening items.';

  @override
  String get quizChef069AudioMissing =>
      'Recipe-step audio is missing. This build has no real recording for this reviewed step.';

  @override
  String get quizChef069PlayAudio => 'Play audio';

  @override
  String get quizChef069Correct => 'That matches the reviewed step.';

  @override
  String quizChef069WrongFeedback(String step) {
    return 'That choice does not match the reviewed step: $step';
  }

  @override
  String get quizChef069Next => 'Next step';

  @override
  String get quizChef069Finish => 'Finish';

  @override
  String get quizChef069ReviewedNote => 'Reviewed note';

  @override
  String quizChef069Progress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get roleplayAdventure070Title => 'Roleplay Adventure';

  @override
  String get roleplayAdventure070EmptyTitle => 'No reviewed adventure scenes';

  @override
  String get roleplayAdventure070EmptyWhat =>
      'Roleplay Adventure has no expert-reviewed adventure or roleplay scenes for this language.';

  @override
  String get roleplayAdventure070EmptyWhy =>
      'This game uses only expert-reviewed adventure or roleplay scenes already in the repo. It does not load unreviewed bundled RoleplayAdventure scenarios, hardcoded fallback scenes, invented options, invented cultural notes, respect points, or a respect percent.';

  @override
  String get roleplayAdventure070EmptyNext =>
      'Retry after reviewed adventure or roleplay scenes are available.';

  @override
  String get roleplayAdventure070Retry => 'Retry';

  @override
  String get roleplayAdventure070UnavailableWhat =>
      'Reviewed adventure or roleplay scenes could not be loaded.';

  @override
  String get roleplayAdventure070UnavailableWhy =>
      'The reviewed scene pack did not open.';

  @override
  String get roleplayAdventure070UnavailableNext =>
      'Retry to reload reviewed adventure or roleplay scenes.';

  @override
  String get roleplayAdventure070AudioMissing =>
      'Scene audio is missing. This build has no real recording for this reviewed scene.';

  @override
  String get roleplayAdventure070PlayAudio => 'Play audio';

  @override
  String get roleplayAdventure070Correct => 'That matches the reviewed scene.';

  @override
  String roleplayAdventure070WrongFeedback(String choice) {
    return 'That choice does not match the reviewed scene: $choice';
  }

  @override
  String get roleplayAdventure070Next => 'Next scene';

  @override
  String get roleplayAdventure070Finish => 'Finish';

  @override
  String get roleplayAdventure070ReviewedNote => 'Reviewed note';

  @override
  String roleplayAdventure070Progress(int current, int total) {
    return 'Scene $current of $total';
  }

  @override
  String get taxiSurvival071Title => 'Taxi Survival';

  @override
  String get taxiSurvival071EmptyTitle => 'No reviewed conductor calls';

  @override
  String get taxiSurvival071EmptyWhat =>
      'Taxi Survival has no expert-reviewed conductor calls with a real human recording for this language.';

  @override
  String get taxiSurvival071EmptyWhy =>
      'This game uses only expert-reviewed conductor calls that already have a real human recording in the repo. It does not play unreviewed hardcoded stop names, invented phrases, or synthetic voice.';

  @override
  String get taxiSurvival071EmptyNext =>
      'Retry after reviewed conductor recordings are available.';

  @override
  String get taxiSurvival071Retry => 'Retry';

  @override
  String get taxiSurvival071UnavailableWhat =>
      'Reviewed conductor calls could not be loaded.';

  @override
  String get taxiSurvival071UnavailableWhy =>
      'The conductor call list did not open.';

  @override
  String get taxiSurvival071UnavailableNext =>
      'Retry to reload reviewed conductor calls.';

  @override
  String get taxiSurvival071AudioMissing =>
      'This conductor call has no real human recording. Synthetic voice is not used.';

  @override
  String get taxiSurvival071Complete =>
      'Round finished. Listening progress is not updated until GameKit writeback is available.';

  @override
  String get taxiSurvival071Back => 'Back to Arcade';

  @override
  String get toneTrainer072Title => 'Tone Trainer';

  @override
  String toneTrainer072Progress(int current, int total) {
    return 'Tone Trainer ($current/$total)';
  }

  @override
  String get toneTrainer072EmptyTitle => 'No verified tonal words';

  @override
  String get toneTrainer072EmptyWhat =>
      'Tone Trainer has no verified tonal words ready for this language.';

  @override
  String get toneTrainer072EmptyWhy =>
      'This game uses only verified tonal lexemes from the existing tone game pool. It does not invent words, tones, minimal pairs, cultural notes, audio, or scores.';

  @override
  String get toneTrainer072EmptyNext =>
      'Retry after verified tonal words are available.';

  @override
  String get toneTrainer072Retry => 'Retry';

  @override
  String get toneTrainer072UnavailableWhat =>
      'Tone Trainer could not load a verified tone inventory for this language.';

  @override
  String get toneTrainer072UnavailableWhy =>
      'The language is not a Stage 1 tonal trainer language, or the tone catalog or verified lexicon request failed.';

  @override
  String get toneTrainer072UnavailableNext =>
      'Retry to reload the tone inventory and verified words.';

  @override
  String get toneTrainer072AudioMissing =>
      'This word has no real recording. Synthetic voice is not used.';

  @override
  String get toneTrainer072PlayAudio => 'Play audio';

  @override
  String get toneTrainer072SelectTone => 'Select the correct tone pattern:';

  @override
  String get toneTrainer072CheckSelection => 'Check Selection';

  @override
  String get toneTrainer072NextWord => 'Next Word';

  @override
  String get toneTrainer072Finish => 'Finish Game';

  @override
  String toneTrainer072Syllable(int index) {
    return 'Syllable $index';
  }

  @override
  String toneTrainer072SyllableNamed(int index, String syllable) {
    return 'Syllable $index: $syllable';
  }

  @override
  String get pronunciationDuel073Title => 'Pronunciation Duel';

  @override
  String pronunciationDuel073Progress(int current, int total) {
    return 'Pronunciation ($current/$total)';
  }

  @override
  String get pronunciationDuel073EmptyTitle =>
      'No verified pronunciation cards';

  @override
  String get pronunciationDuel073EmptyWhat =>
      'Pronunciation Duel has no real learner cards or verified cards ready for this session.';

  @override
  String get pronunciationDuel073EmptyWhy =>
      'This game uses only real learner cards or verified cards already available to the session. It does not use universal-fallback or language-words cards, and it does not invent audio or scores.';

  @override
  String get pronunciationDuel073EmptyNext =>
      'Retry after real learner cards or verified cards are available.';

  @override
  String get pronunciationDuel073Retry => 'Retry';

  @override
  String get pronunciationDuel073AudioMissing =>
      'This word has no real recording. Synthetic voice is not used.';

  @override
  String get pronunciationDuel073PlayRecording => 'Play recording';

  @override
  String get pronunciationDuel073NativeSpeaker => 'Native Speaker';

  @override
  String get pronunciationDuel073YourAttempt => 'Your Attempt';

  @override
  String get pronunciationDuel073TapToRecord =>
      'Tap the record button to begin';

  @override
  String get pronunciationDuel073NextWord => 'Next Word';

  @override
  String get pronunciationDuel073Finish => 'Finish Game';

  @override
  String get pronunciationDuel073Tip => 'Pronunciation Tip';

  @override
  String get pronunciationDuel073ScoringResult =>
      'Scoring returned a result for this attempt.';

  @override
  String pronunciationGame074Title(String language) {
    return 'Pronunciation Practice - $language';
  }

  @override
  String get pronunciationGame074Loading =>
      'Loading reviewed pronunciation words.';

  @override
  String get pronunciationGame074EmptyTitle =>
      'No reviewed pronunciation words';

  @override
  String get pronunciationGame074EmptyWhat =>
      'Pronunciation Practice has no real learner cards or reviewed words ready for this language.';

  @override
  String get pronunciationGame074EmptyWhy =>
      'This game uses only real learner cards or reviewed words already available. It does not use the static word pool, universal-fallback, or language-words cards, and it does not invent audio, scores, or points.';

  @override
  String get pronunciationGame074EmptyNext =>
      'Retry after real learner cards or reviewed words are available.';

  @override
  String get pronunciationGame074Retry => 'Retry';

  @override
  String get pronunciationGame074UnavailableWhat =>
      'Reviewed pronunciation words could not be loaded.';

  @override
  String get pronunciationGame074UnavailableWhy =>
      'The local vocabulary store or loaded cards did not open.';

  @override
  String get pronunciationGame074UnavailableNext =>
      'Retry to reload reviewed words.';

  @override
  String get pronunciationGame074AudioMissing =>
      'This word has no real recording. Synthetic voice is not used.';

  @override
  String get pronunciationGame074PlayRecording => 'Play recording';

  @override
  String get pronunciationGame074HearPrompt => 'Tap to hear the recording';

  @override
  String get pronunciationGame074WhatWord => 'What word is this?';

  @override
  String pronunciationGame074Progress(int current, int total) {
    return 'Word $current of $total';
  }

  @override
  String get pronunciationGame074Next => 'Next';

  @override
  String get pronunciationGame074Finish => 'Finish';

  @override
  String get pronunciationGame074ExitTitle => 'Exit game?';

  @override
  String get pronunciationGame074ExitBody =>
      'Leave this practice round? No score will be saved.';

  @override
  String get pronunciationGame074Cancel => 'Cancel';

  @override
  String get pronunciationGame074Exit => 'Exit';

  @override
  String get pronunciationGame074Close => 'Close';

  @override
  String pronunciationGame074AnswerOption(String word) {
    return 'Answer option: $word';
  }

  @override
  String get echoKaraoke075Title => 'Echo Karaoke';

  @override
  String get echoKaraoke075Instructions =>
      'Follow the pitch line and sing the phrase with the scrolling words.';

  @override
  String get echoKaraoke075WhyWrong =>
      'Your pitch drifted from the target contour — listen and try a smoother line.';

  @override
  String get echoKaraoke075Practice =>
      'Practice — ranked scores need a verified pronunciation check.';

  @override
  String get echoKaraoke075Error =>
      'We could not load songs for this language yet. Check your connection and try again.';

  @override
  String get echoKaraoke075Empty =>
      'No licensed karaoke pieces are ready for this language.';

  @override
  String get echoKaraoke075UnderReview => 'Content under review';

  @override
  String get echoKaraoke075Offline =>
      'Pronunciation scoring is offline. Practice only — no ranked score.';

  @override
  String get echoKaraoke075Retry => 'Retry';

  @override
  String get echoKaraoke075TryAgain => 'Try again';

  @override
  String get echoKaraoke075MicNeeded =>
      'Microphone access is needed to sing along.';

  @override
  String get echoKaraoke075StartPhrase => 'Start phrase';

  @override
  String get echoKaraoke075HoldToSing => 'Hold to sing';

  @override
  String get echoKaraoke075HoldToSingAlong => 'Hold to sing along';

  @override
  String get echoKaraoke075SeeResults => 'See results';

  @override
  String get echoKaraoke075PhraseComplete => 'Phrase complete';

  @override
  String get echoKaraoke075Done => 'Done';

  @override
  String get echoKaraoke075Tone => 'Tone';

  @override
  String get echoKaraoke075Rhythm => 'Rhythm';

  @override
  String get echoKaraoke075Fluency => 'Fluency';

  @override
  String get emojiTranslator076EmptyTitle => 'No reviewed emoji items';

  @override
  String get emojiTranslator076EmptyWhat =>
      'Emoji Translator has no reviewed emoji-to-sentence items for this language.';

  @override
  String get emojiTranslator076EmptyWhy =>
      'This game uses only reviewed emoji mappings already in the repo, or learner cards that already carry a reviewed emoji mapping. It does not invent emoji sets, English fallback riddles, scores, or audio.';

  @override
  String get emojiTranslator076EmptyNext =>
      'Retry after reviewed emoji items are available.';

  @override
  String get emojiTranslator076Retry => 'Retry';

  @override
  String get emojiTranslator076UnavailableWhat =>
      'Reviewed emoji items could not be loaded.';

  @override
  String get emojiTranslator076UnavailableWhy =>
      'The reviewed emoji source or loaded cards did not open.';

  @override
  String get emojiTranslator076UnavailableNext =>
      'Retry to reload reviewed emoji items.';

  @override
  String get emojiTranslator076AudioMissing =>
      'This item has no real recording. Synthetic voice is not used.';

  @override
  String get emojiTranslator076PlayRecording => 'Play recording';

  @override
  String get emojiTranslator076DecodePrompt => 'Translate this emoji sequence';

  @override
  String get emojiTranslator076AnswerHint => 'Type the sentence';

  @override
  String get emojiTranslator076Correct => 'That matches the reviewed sentence.';

  @override
  String emojiTranslator076Incorrect(String sentence) {
    return 'The reviewed sentence is: $sentence';
  }

  @override
  String emojiTranslator076Progress(int current, int total) {
    return 'Item $current of $total';
  }

  @override
  String get eldersBlessings077Title => 'Elders\' Blessings';

  @override
  String get eldersBlessings077UnderReview => 'Content under review';

  @override
  String get eldersBlessings077EmptyWhat =>
      'Elders\' Blessings has no expert-reviewed blessing or etiquette scenarios for this language.';

  @override
  String get eldersBlessings077EmptyWhy =>
      'This game uses only expert-reviewed blessing or etiquette scenarios already in the repo. It does not load unreviewed bundled EldersBlessings scenarios, hardcoded fallback scenes, invented answers, invented cultural notes, respect points, or ranks.';

  @override
  String get eldersBlessings077EmptyNext =>
      'Retry after reviewed blessing or etiquette scenarios are available.';

  @override
  String get eldersBlessings077Retry => 'Retry';

  @override
  String get eldersBlessings077UnavailableWhat =>
      'Reviewed blessing or etiquette scenarios could not be loaded.';

  @override
  String get eldersBlessings077UnavailableWhy =>
      'The reviewed scenario pack did not open.';

  @override
  String get eldersBlessings077UnavailableNext =>
      'Retry to reload reviewed blessing or etiquette scenarios.';

  @override
  String get eldersBlessings077AudioMissing =>
      'Audio is missing. This build has no real recording for these blessing or etiquette lines. Synthetic voice is not used.';

  @override
  String get eldersBlessings077PlayAudio => 'Play audio';

  @override
  String get eldersBlessings077Correct => 'That matches the reviewed response.';

  @override
  String eldersBlessings077WrongFeedback(String choice) {
    return 'That choice does not match the reviewed response: $choice';
  }

  @override
  String get eldersBlessings077Next => 'Next scenario';

  @override
  String get eldersBlessings077Finish => 'Finish';

  @override
  String get eldersBlessings077ReviewedNote => 'Reviewed note';

  @override
  String eldersBlessings077Progress(int current, int total) {
    return 'Scenario $current of $total';
  }

  @override
  String get folktale078Title => 'Folktale Reconstruction';

  @override
  String get folktale078UnderReview => 'Content under review';

  @override
  String get folktale078EmptyWhat =>
      'Folktale Reconstruction has no expert-reviewed folktale scenes with a stored order for this language.';

  @override
  String get folktale078EmptyWhy =>
      'This game uses only expert-reviewed folktale scenes already in the repo. It does not load fallback cards, unreviewed available cards, invented captions, invented scene order, invented illustrations, or TTS as a recording.';

  @override
  String get folktale078EmptyNext =>
      'Retry after reviewed folktale scenes are available.';

  @override
  String get folktale078Retry => 'Retry';

  @override
  String get folktale078UnavailableWhat =>
      'Reviewed folktale scenes could not be loaded.';

  @override
  String get folktale078UnavailableWhy =>
      'The reviewed folktale pack did not open.';

  @override
  String get folktale078UnavailableNext =>
      'Retry to reload reviewed folktale scenes.';

  @override
  String get folktale078AudioMissing =>
      'Audio is missing. This build has no real recording for these folktale scenes. Synthetic voice is not used.';

  @override
  String get folktale078IllustrationMissing =>
      'Illustration is missing. This build has no stored illustration for these folktale scenes.';

  @override
  String get folktale078PlayAudio => 'Play audio';

  @override
  String get folktale078CheckOrder => 'Check order';

  @override
  String get folktale078TryAgain => 'Try again';

  @override
  String get folktale078Next => 'Next tale';

  @override
  String get folktale078Finish => 'Finish';

  @override
  String get folktale078ThreadOfTime => 'Thread of time';

  @override
  String folktale078DropScene(int index) {
    return 'Drop scene $index here';
  }

  @override
  String get folktale078Restored => 'The reviewed folktale order is restored.';

  @override
  String get folktale078NotQuite =>
      'The timeline does not match the stored folktale order. Try rearranging the scenes.';

  @override
  String get clanLineage079Title => 'Clan Lineage Story Builder';

  @override
  String get clanLineage079UnderReview => 'Content under review';

  @override
  String get clanLineage079EmptyWhat =>
      'Clan Lineage has no expert-reviewed clan, kinship, or lineage pack for this language.';

  @override
  String get clanLineage079EmptyWhy =>
      'This game uses only expert-reviewed clan, kinship, or lineage packs already in the repo. It does not load VillageQuest scenarios, fallback cards, unreviewed available cards, invented ancestors, invented roles, invented narrative choices, invented journal lines, or TTS as a recording.';

  @override
  String get clanLineage079EmptyNext =>
      'Retry after a reviewed clan lineage pack is available.';

  @override
  String get clanLineage079Retry => 'Retry';

  @override
  String get clanLineage079UnavailableWhat =>
      'Reviewed clan lineage content could not be loaded.';

  @override
  String get clanLineage079UnavailableWhy =>
      'The reviewed clan lineage pack did not open.';

  @override
  String get clanLineage079UnavailableNext =>
      'Retry to reload reviewed clan lineage content.';

  @override
  String get clanLineage079AudioMissing =>
      'Audio is missing. This build has no real recording for this clan lineage item. Synthetic voice is not used.';

  @override
  String get clanLineage079PlayAudio => 'Play audio';

  @override
  String get clanLineage079Choose => 'Choose the stored lineage line';

  @override
  String get clanLineage079Correct => 'That matches the stored lineage line.';

  @override
  String get clanLineage079Incorrect =>
      'That does not match the stored lineage line.';

  @override
  String get clanLineage079Next => 'Next item';

  @override
  String get clanLineage079Finish => 'Finish';

  @override
  String clanLineage079Progress(int current, int total) {
    return 'Item $current of $total';
  }

  @override
  String get conversationRelay080Title => 'Conversation Relay';

  @override
  String get conversationRelay080UnderReview => 'Content under review';

  @override
  String get conversationRelay080EmptyWhat =>
      'Conversation Relay has no expert-reviewed Conversation Relay pack for this language.';

  @override
  String get conversationRelay080EmptyWhy =>
      'This game uses only expert-reviewed Conversation Relay packs already in the repo. It does not load unreviewed bundled ConversationRelay rows, fallback cards, unreviewed available cards, invented greeting chains, invented partner replies, or TTS as a recording.';

  @override
  String get conversationRelay080EmptyNext =>
      'Retry after a reviewed Conversation Relay pack is available.';

  @override
  String get conversationRelay080Retry => 'Retry';

  @override
  String get conversationRelay080UnavailableWhat =>
      'Reviewed Conversation Relay content could not be loaded.';

  @override
  String get conversationRelay080UnavailableWhy =>
      'The reviewed Conversation Relay pack did not open.';

  @override
  String get conversationRelay080UnavailableNext =>
      'Retry to reload reviewed Conversation Relay content.';

  @override
  String get conversationRelay080AudioMissing =>
      'Audio is missing. This build has no real recording for this Conversation Relay prompt. Synthetic voice is not used.';

  @override
  String get conversationRelay080PlayAudio => 'Play audio';

  @override
  String get conversationRelay080YourTurn => 'Your turn';

  @override
  String get conversationRelay080Send => 'Send turn';

  @override
  String get conversationRelay080CheckUnavailable =>
      'The check is unavailable. A partner reply is not shown.';

  @override
  String conversationRelay080Progress(int current, int total) {
    return 'Turn $current of $total';
  }

  @override
  String get boardWord081MarketTitle => 'Market Monopoly Challenge';

  @override
  String get boardWord081ScrabbleTitle => 'Scrabble Sprint Arena';

  @override
  String get boardWord081UnderReview => 'Content under review';

  @override
  String get boardWord081MarketEmptyWhat =>
      'Market Monopoly Challenge has no expert-reviewed market pack for this language.';

  @override
  String get boardWord081MarketEmptyWhy =>
      'This game uses only expert-reviewed market packs already in the repo. It does not invent market events, bids, cowrie banks, profit, scores, or TTS as a recording.';

  @override
  String get boardWord081ScrabbleEmptyWhat =>
      'Scrabble Sprint Arena has no expert-reviewed board-word pack for this language.';

  @override
  String get boardWord081ScrabbleEmptyWhy =>
      'This game uses only expert-reviewed board-word packs already in the repo. It does not load hardcoded word banks, a Swahili fallback bank, unreviewed hints, fallback cards, or TTS as a recording.';

  @override
  String get boardWord081EmptyNext =>
      'Retry after a reviewed board-word or market pack is available.';

  @override
  String get boardWord081Retry => 'Retry';

  @override
  String get boardWord081MarketUnavailableWhat =>
      'Reviewed Market Monopoly content could not be loaded.';

  @override
  String get boardWord081ScrabbleUnavailableWhat =>
      'Reviewed Scrabble Sprint content could not be loaded.';

  @override
  String get boardWord081UnavailableWhy =>
      'The reviewed board-word or market pack did not open.';

  @override
  String get boardWord081UnavailableNext =>
      'Retry to reload reviewed board-word or market content.';

  @override
  String get boardWord081AudioMissing =>
      'Audio is missing. This build has no real recording for this board-word or market item. Synthetic voice is not used.';

  @override
  String get boardWord081PlayAudio => 'Play audio';

  @override
  String boardWord081Progress(int current, int total) {
    return 'Round $current of $total';
  }

  @override
  String get boardWord081MarketEventLabel => 'Market event';

  @override
  String boardWord081MarketBank(int bank) {
    return 'Market bank: $bank';
  }

  @override
  String get boardWord081MarketBidLabel => 'Your bid';

  @override
  String get boardWord081MarketPlaceBid => 'Place bid';

  @override
  String get boardWord081MarketMatch =>
      'Your bid matches the stored reviewed target.';

  @override
  String get boardWord081MarketMiss =>
      'Your bid does not match the stored reviewed target.';

  @override
  String get boardWord081ScrabbleLettersLabel => 'Board letters';

  @override
  String get boardWord081ScrabbleInputLabel => 'Build the stored word';

  @override
  String get boardWord081ScrabbleCheck => 'Check word';

  @override
  String get boardWord081ScrabbleMatch =>
      'That matches the stored reviewed word.';

  @override
  String get boardWord081ScrabbleMiss =>
      'That does not match the stored reviewed word.';

  @override
  String get boardWord081NextRound => 'Next round';

  @override
  String get boardWord081NextBoard => 'Next board';

  @override
  String get boardWord081Finish => 'Finish game';

  @override
  String get culturalGames082Title => 'Cultural Games';

  @override
  String get culturalGames082LoadMore => 'Load More Cultural Games';

  @override
  String get culturalGames082Honesty =>
      'This shelf lists launchable cultural games. It does not show scores, accuracy, reviewed packs, or recordings.';

  @override
  String get culturalGames082UnderReview => 'Content under review';

  @override
  String get culturalGames082EmptyWhat =>
      'The Cultural Games collection has no launchable games right now.';

  @override
  String get culturalGames082EmptyWhy =>
      'This collection lists only catalog cultural games the Play hub can open. It does not invent scores, accuracy percents, reviewed packs, recordings, or mastery.';

  @override
  String get culturalGames082EmptyNext =>
      'Retry after launchable cultural games are available.';

  @override
  String get culturalGames082Retry => 'Retry';

  @override
  String get culturalGames082UnavailableWhat =>
      'The Cultural Games collection could not be loaded.';

  @override
  String get culturalGames082UnavailableWhy =>
      'Launchable cultural games did not open.';

  @override
  String get culturalGames082UnavailableNext =>
      'Retry to reload the Cultural Games collection.';

  @override
  String get accentPuzzle083Title => 'Accent Decoding Puzzle';

  @override
  String get accentPuzzle083UnderReview => 'Content under review';

  @override
  String get accentPuzzle083EmptyWhat =>
      'Accent Decoding Puzzle has no expert-reviewed accent pack with a stored phrase, stored regional options, stored correct region, and a real recording for this language.';

  @override
  String get accentPuzzle083EmptyWhy =>
      'This game uses only expert-reviewed accent puzzles already in the repo. It does not load WordMatch bundled words, LingAI-generated puzzles, fallback words, invented regions, fallback cards, unreviewed available cards, invented accuracy percents, or TTS as a recording.';

  @override
  String get accentPuzzle083EmptyNext =>
      'Retry after a reviewed accent pack is available.';

  @override
  String get accentPuzzle083Retry => 'Retry';

  @override
  String get accentPuzzle083UnavailableWhat =>
      'Reviewed accent puzzles could not be loaded.';

  @override
  String get accentPuzzle083UnavailableWhy =>
      'The reviewed accent pack did not open.';

  @override
  String get accentPuzzle083UnavailableNext =>
      'Retry to reload reviewed accent puzzles.';

  @override
  String get accentPuzzle083AudioMissing =>
      'Audio is missing. This build has no real recording for these accent puzzles. Synthetic voice is not used.';

  @override
  String get accentPuzzle083PlayAudio => 'Play recording';

  @override
  String get accentPuzzle083ListenPrompt =>
      'Listen to the stored recording and match the accent to its stored region.';

  @override
  String get accentPuzzle083SelectRegion => 'Select the stored region:';

  @override
  String get accentPuzzle083Correct => 'That matches the stored region.';

  @override
  String accentPuzzle083WrongFeedback(String region) {
    return 'That choice does not match the stored region: $region';
  }

  @override
  String get accentPuzzle083Next => 'Next puzzle';

  @override
  String get accentPuzzle083Finish => 'Finish';

  @override
  String accentPuzzle083Progress(int current, int total) {
    return 'Puzzle $current of $total';
  }

  @override
  String get callResponse084Title => 'Call & Response';

  @override
  String get callResponse084UnderReview => 'Content under review';

  @override
  String get callResponse084EmptyWhat =>
      'Call & Response has no expert-reviewed pack with a stored call, stored response options, stored correct response, and a real recording for this language.';

  @override
  String get callResponse084EmptyWhy =>
      'This game uses only expert-reviewed call-and-response packs already in the repo. It does not load unreviewed bundled CallAndResponse rows, LingAI-generated content, fallback calls, fallback responses, fallback cards, unreviewed available cards, invented accuracy percents, or TTS as a recording.';

  @override
  String get callResponse084EmptyNext =>
      'Retry after a reviewed call-and-response pack is available.';

  @override
  String get callResponse084Retry => 'Retry';

  @override
  String get callResponse084UnavailableWhat =>
      'Reviewed call-and-response packs could not be loaded.';

  @override
  String get callResponse084UnavailableWhy =>
      'The reviewed call-and-response pack did not open.';

  @override
  String get callResponse084UnavailableNext =>
      'Retry to reload reviewed call-and-response packs.';

  @override
  String get callResponse084AudioMissing =>
      'Audio is missing. This build has no real recording for these call-and-response items. Synthetic voice is not used.';

  @override
  String get callResponse084PlayAudio => 'Play recording';

  @override
  String get callResponse084ListenPrompt =>
      'Listen to the stored recording and choose the stored response.';

  @override
  String get callResponse084SelectResponse => 'Select the stored response:';

  @override
  String get callResponse084MatchesStored =>
      'That matches the stored response.';

  @override
  String callResponse084DoesNotMatchStored(String response) {
    return 'That choice does not match the stored response: $response';
  }

  @override
  String get callResponse084ScorerUnavailable =>
      'The scorer is unavailable. No rhythm or tone score is shown.';

  @override
  String get callResponse084Next => 'Next call';

  @override
  String get callResponse084Finish => 'Finish';

  @override
  String callResponse084Progress(int current, int total) {
    return 'Call $current of $total';
  }

  @override
  String get culturalEtiquette085Title => 'Cultural Etiquette';

  @override
  String get culturalEtiquette085UnderReview => 'Content under review';

  @override
  String get culturalEtiquette085EmptyWhat =>
      'Cultural Etiquette has no expert-reviewed pack with a stored scenario, stored response options, stored correct response, stored kind consequence copy, and a real recording for this language.';

  @override
  String get culturalEtiquette085EmptyWhy =>
      'This game uses only expert-reviewed cultural etiquette packs already in the repo. It does not load unreviewed bundled CulturalEtiquette rows, LingAI-generated content, fallback scenarios, fallback options, fallback cards, unreviewed available cards, invented accuracy percents, or TTS as a recording.';

  @override
  String get culturalEtiquette085EmptyNext =>
      'Retry after a reviewed cultural etiquette pack is available.';

  @override
  String get culturalEtiquette085Retry => 'Retry';

  @override
  String get culturalEtiquette085UnavailableWhat =>
      'Reviewed cultural etiquette packs could not be loaded.';

  @override
  String get culturalEtiquette085UnavailableWhy =>
      'The reviewed cultural etiquette pack did not open.';

  @override
  String get culturalEtiquette085UnavailableNext =>
      'Retry to reload reviewed cultural etiquette packs.';

  @override
  String get culturalEtiquette085AudioMissing =>
      'Audio is missing. This build has no real recording for these cultural etiquette scenarios. Synthetic voice is not used.';

  @override
  String get culturalEtiquette085PlayAudio => 'Play recording';

  @override
  String get culturalEtiquette085ListenPrompt =>
      'Listen to the stored recording and choose the stored response.';

  @override
  String get culturalEtiquette085SelectResponse =>
      'Select the stored response:';

  @override
  String get culturalEtiquette085MatchesStored =>
      'That matches the stored response.';

  @override
  String culturalEtiquette085DoesNotMatchStored(String response) {
    return 'That choice does not match the stored response: $response';
  }

  @override
  String get culturalEtiquette085Next => 'Next scenario';

  @override
  String get culturalEtiquette085Finish => 'Finish';

  @override
  String culturalEtiquette085Progress(int current, int total) {
    return 'Scenario $current of $total';
  }

  @override
  String get talkingDrum920Title => 'Talking Drum';

  @override
  String talkingDrum920Progress(int current, int total) {
    return 'Talking Drum ($current/$total)';
  }

  @override
  String get talkingDrum920UnderReview => 'Content under review';

  @override
  String get talkingDrum920EmptyWhat =>
      'Talking Drum has no verified tone-marked phrases ready for this language.';

  @override
  String get talkingDrum920EmptyWhy =>
      'This game uses only verified tone-marked lexemes from the existing tone pool. It does not invent words, contours, scores, or audio.';

  @override
  String get talkingDrum920EmptyNext =>
      'Retry after verified tone-marked phrases are available.';

  @override
  String get talkingDrum920Retry => 'Retry';

  @override
  String get talkingDrum920UnavailableWhat =>
      'Talking Drum could not load a verified tone inventory for this language.';

  @override
  String get talkingDrum920UnavailableWhy =>
      'The language is not a Stage 1 tonal language, or the tone catalog is missing.';

  @override
  String get talkingDrum920UnavailableNext =>
      'Retry to reload the tone inventory and verified phrases.';

  @override
  String get talkingDrum920LoadErrorWhat =>
      'Talking Drum could not load verified tone content.';

  @override
  String get talkingDrum920LoadErrorWhy =>
      'The tone catalog or verified lexicon request failed.';

  @override
  String get talkingDrum920LoadErrorNext => 'Retry to reload Talking Drum.';

  @override
  String get talkingDrum920MatchPrompt =>
      'Which phrase matches the drum tones?';

  @override
  String get talkingDrum920SpeakPhrase => 'Speak the phrase';

  @override
  String get talkingDrum920DrumAskedFor => 'The drum was asking for:';

  @override
  String get talkingDrum920TryAnother => 'Try another contour';

  @override
  String get talkingDrum920HoldToSpeak => 'Hold to speak';

  @override
  String get talkingDrum920HoldToSpeakSemantics => 'Hold to speak the phrase';

  @override
  String get talkingDrum920NextDrum => 'Next drum';

  @override
  String get talkingDrum920PracticeBanner =>
      'Practice mode — ranked scores unlock when the live scorer is on.';

  @override
  String get talkingDrum920ScorerUnsure =>
      'We could not score this clearly. Practice mode — try again when you are ready.';

  @override
  String get talkingDrum920ScorerUnavailableWhat =>
      'Pronunciation scoring is unavailable. Practice mode only — no ranked score.';

  @override
  String get talkingDrum920ScorerUnavailableWhy =>
      'The live pronunciation scorer did not return a contour.';

  @override
  String get talkingDrum920ScorerUnavailableNext =>
      'Continue in practice mode. A ranked score is not shown.';

  @override
  String get talkingDrum920Continue => 'Continue';

  @override
  String get talkingDrum920HeardContour => 'You heard the contour.';

  @override
  String get talkingDrum920ListenAgain => 'Listen to the drum tones again.';

  @override
  String get talkingDrum920HonestPractice =>
      'Practice — scores are not ranked yet.';

  @override
  String get talkingDrum920ContourSemantics =>
      'Talking drum contour with your pitch line';

  @override
  String get talkingDrum920ContourUnavailableSemantics =>
      'Pitch comparison unavailable';

  @override
  String get flashcardSafari087Title => 'Flashcard Safari';

  @override
  String get flashcardSafari087UnderReview => 'Content under review';

  @override
  String get flashcardSafari087EmptyWhat =>
      'Flashcard Safari has no expert-reviewed pack with a stored word, stored translation options, stored correct translation, and a real recording for this language.';

  @override
  String get flashcardSafari087EmptyWhy =>
      'This game uses only expert-reviewed Flashcard Safari packs already in the repo. It does not load unreviewed bundled FlashcardSafari words, LingAI-generated content, fallback words, fallback translations, padded options, fallback cards, unreviewed available cards, invented accuracy percents, or TTS as a recording.';

  @override
  String get flashcardSafari087EmptyNext =>
      'Retry after a reviewed Flashcard Safari pack is available.';

  @override
  String get flashcardSafari087Retry => 'Retry';

  @override
  String get flashcardSafari087UnavailableWhat =>
      'Reviewed Flashcard Safari packs could not be loaded.';

  @override
  String get flashcardSafari087UnavailableWhy =>
      'The reviewed Flashcard Safari pack did not open.';

  @override
  String get flashcardSafari087UnavailableNext =>
      'Retry to reload reviewed Flashcard Safari packs.';

  @override
  String get flashcardSafari087AudioMissing =>
      'Audio is missing. This build has no real recording for these Flashcard Safari cards. Synthetic voice is not used.';

  @override
  String get flashcardSafari087PlayAudio => 'Play recording';

  @override
  String get flashcardSafari087ListenPrompt =>
      'Listen to the stored recording and choose the stored translation.';

  @override
  String get flashcardSafari087SelectTranslation =>
      'Select the stored translation:';

  @override
  String get flashcardSafari087MatchesStored =>
      'That matches the stored translation.';

  @override
  String flashcardSafari087DoesNotMatchStored(String translation) {
    return 'That choice does not match the stored translation: $translation';
  }

  @override
  String get flashcardSafari087Next => 'Next card';

  @override
  String get flashcardSafari087Finish => 'Finish';

  @override
  String flashcardSafari087Progress(int current, int total) {
    return 'Card $current of $total';
  }

  @override
  String get foodQuest088Title => 'Food Quest';

  @override
  String get foodQuest088UnderReview => 'Content under review';

  @override
  String get foodQuest088EmptyWhat =>
      'Food Quest has no expert-reviewed pack with a stored food name, stored description, stored options, and stored correct answer for this language.';

  @override
  String get foodQuest088EmptyWhy =>
      'This game uses only expert-reviewed Food Quest packs already in the repo. It does not load unreviewed bundled FoodQuest rows, LingAI-generated content, fallback foods, padded options, invented scores, invented accuracy percents, or TTS as a recording.';

  @override
  String get foodQuest088EmptyNext =>
      'Retry after a reviewed Food Quest pack is available.';

  @override
  String get foodQuest088Retry => 'Retry';

  @override
  String get foodQuest088UnavailableWhat =>
      'Reviewed Food Quest packs could not be loaded.';

  @override
  String get foodQuest088UnavailableWhy =>
      'The reviewed Food Quest pack did not open.';

  @override
  String get foodQuest088UnavailableNext =>
      'Retry to reload reviewed Food Quest packs.';

  @override
  String get foodQuest088ReadPrompt =>
      'Read the stored description and choose the stored food.';

  @override
  String get foodQuest088SelectFood => 'Select the stored food:';

  @override
  String get foodQuest088MatchesStored => 'That matches the stored food.';

  @override
  String foodQuest088DoesNotMatchStored(String food) {
    return 'That choice does not match the stored food: $food';
  }

  @override
  String get foodQuest088Next => 'Next food';

  @override
  String get foodQuest088Finish => 'Finish';

  @override
  String foodQuest088Progress(int current, int total) {
    return 'Food $current of $total';
  }

  @override
  String get liarLiar089Title => 'Liar Liar';

  @override
  String get liarLiar089UnderReview => 'Content under review';

  @override
  String get liarLiar089EmptyWhat =>
      'Liar Liar has no expert-reviewed pack with a stored sentence, stored error flag, and stored explanation for this language.';

  @override
  String get liarLiar089EmptyWhy =>
      'This game uses only expert-reviewed Liar Liar packs already in the repo. It does not load unreviewed bundled rounds, LingAI-generated content, fallback sentences, random error flags, invented scores, or invented accuracy percents.';

  @override
  String get liarLiar089EmptyNext =>
      'Retry after a reviewed Liar Liar pack is available.';

  @override
  String get liarLiar089Retry => 'Retry';

  @override
  String get liarLiar089UnavailableWhat =>
      'Reviewed Liar Liar packs could not be loaded.';

  @override
  String get liarLiar089UnavailableWhy =>
      'The reviewed Liar Liar pack did not open.';

  @override
  String get liarLiar089UnavailableNext =>
      'Retry to reload reviewed Liar Liar packs.';

  @override
  String get liarLiar089Prompt =>
      'Does this stored sentence have a grammatical error?';

  @override
  String get liarLiar089HasError => 'Has error';

  @override
  String get liarLiar089NoError => 'No error';

  @override
  String get liarLiar089MatchesStored => 'That matches the stored error flag.';

  @override
  String get liarLiar089DoesNotMatchStored =>
      'That choice does not match the stored error flag.';

  @override
  String get liarLiar089Next => 'Next sentence';

  @override
  String get liarLiar089Finish => 'Finish';

  @override
  String liarLiar089Progress(int current, int total) {
    return 'Sentence $current of $total';
  }

  @override
  String get multilingualRelay090Title => 'Multilingual Relay';

  @override
  String get multilingualRelay090UnderReview => 'Content under review';

  @override
  String get multilingualRelay090EmptyWhat =>
      'Multilingual Relay has no expert-reviewed pack with a stored source phrase, stored intermediate phrase, stored target options, and stored correct target for this language.';

  @override
  String get multilingualRelay090EmptyWhy =>
      'This game uses only expert-reviewed Multilingual Relay packs already in the repo. It does not load GreetingDiplomacy scenarios, unreviewed bundled rows, LingAI-generated content, fallback phrases, padded options, invented scores, or invented accuracy percents.';

  @override
  String get multilingualRelay090EmptyNext =>
      'Retry after a reviewed Multilingual Relay pack is available.';

  @override
  String get multilingualRelay090Retry => 'Retry';

  @override
  String get multilingualRelay090UnavailableWhat =>
      'Reviewed Multilingual Relay packs could not be loaded.';

  @override
  String get multilingualRelay090UnavailableWhy =>
      'The reviewed Multilingual Relay pack did not open.';

  @override
  String get multilingualRelay090UnavailableNext =>
      'Retry to reload reviewed Multilingual Relay packs.';

  @override
  String get multilingualRelay090SourceLabel => 'Source';

  @override
  String get multilingualRelay090IntermediateLabel => 'Intermediate';

  @override
  String get multilingualRelay090Prompt =>
      'Choose the stored target for this relay.';

  @override
  String get multilingualRelay090MatchesStored =>
      'That matches the stored correct target.';

  @override
  String get multilingualRelay090DoesNotMatchStored =>
      'That choice does not match the stored correct target.';

  @override
  String get multilingualRelay090Next => 'Next relay';

  @override
  String get multilingualRelay090Finish => 'Finish';

  @override
  String multilingualRelay090Progress(int current, int total) {
    return 'Relay $current of $total';
  }

  @override
  String get phraseSniper091Title => 'Phrase Sniper';

  @override
  String get phraseSniper091UnderReview => 'Content under review';

  @override
  String get phraseSniper091EmptyWhat =>
      'Phrase Sniper has no expert-reviewed pack with a stored phrase, stored correct translation, and stored translation options for this language.';

  @override
  String get phraseSniper091EmptyWhy =>
      'This game uses only expert-reviewed Phrase Sniper packs already in the repo. It does not load unreviewed bundled rows, LingAI-generated content, fallback phrases, padded options, invented scores, or invented accuracy percents.';

  @override
  String get phraseSniper091EmptyNext =>
      'Retry after a reviewed Phrase Sniper pack is available.';

  @override
  String get phraseSniper091Retry => 'Retry';

  @override
  String get phraseSniper091UnavailableWhat =>
      'Reviewed Phrase Sniper packs could not be loaded.';

  @override
  String get phraseSniper091UnavailableWhy =>
      'The reviewed Phrase Sniper pack did not open.';

  @override
  String get phraseSniper091UnavailableNext =>
      'Retry to reload reviewed Phrase Sniper packs.';

  @override
  String get phraseSniper091PhraseLabel => 'Phrase';

  @override
  String get phraseSniper091Prompt =>
      'Choose the stored translation for this phrase.';

  @override
  String get phraseSniper091MatchesStored =>
      'That matches the stored correct translation.';

  @override
  String get phraseSniper091DoesNotMatchStored =>
      'That choice does not match the stored correct translation.';

  @override
  String get phraseSniper091Next => 'Next phrase';

  @override
  String get phraseSniper091Finish => 'Finish';

  @override
  String phraseSniper091Progress(int current, int total) {
    return 'Phrase $current of $total';
  }

  @override
  String get seasonalEventsEmptyTitle => 'No events right now.';

  @override
  String get seasonalEventsEmptyBody =>
      'When a live event is published, it will appear here.';

  @override
  String get seasonalEventsLoadError => 'Could not load events right now.';

  @override
  String get seasonalEventsRetry => 'Retry';

  @override
  String get rhythmTyping093Title => 'Rhythm Typing';

  @override
  String get rhythmTyping093UnderReview => 'Content under review';

  @override
  String get rhythmTyping093EmptyWhat =>
      'Rhythm Typing has no expert-reviewed pack with a stored target text and stored rhythm pattern for this language.';

  @override
  String get rhythmTyping093EmptyWhy =>
      'This game uses only expert-reviewed Rhythm Typing packs already in the repo. It does not load unreviewed bundled SpeedRound words, LingAI-generated content, fallback phrases, default rhythms, invented scores, or invented accuracy percents.';

  @override
  String get rhythmTyping093EmptyNext =>
      'Retry after a reviewed Rhythm Typing pack is available.';

  @override
  String get rhythmTyping093Retry => 'Retry';

  @override
  String get rhythmTyping093UnavailableWhat =>
      'Reviewed Rhythm Typing packs could not be loaded.';

  @override
  String get rhythmTyping093UnavailableWhy =>
      'The reviewed Rhythm Typing pack did not open.';

  @override
  String get rhythmTyping093UnavailableNext =>
      'Retry to reload reviewed Rhythm Typing packs.';

  @override
  String get rhythmTyping093RhythmLabel => 'Stored rhythm';

  @override
  String get rhythmTyping093TargetLabel => 'Stored text';

  @override
  String get rhythmTyping093Prompt => 'Type the stored text for this rhythm.';

  @override
  String get rhythmTyping093InputLabel => 'Type the stored text';

  @override
  String get rhythmTyping093Check => 'Check';

  @override
  String get rhythmTyping093MatchesStored =>
      'That matches the stored target text.';

  @override
  String get rhythmTyping093DoesNotMatchStored =>
      'That typing does not match the stored target text.';

  @override
  String get rhythmTyping093Next => 'Next rhythm';

  @override
  String get rhythmTyping093Finish => 'Finish';

  @override
  String rhythmTyping093Progress(int current, int total) {
    return 'Rhythm $current of $total';
  }

  @override
  String get tongueTwister094Title => 'Tongue Twister';

  @override
  String get tongueTwister094UnderReview => 'Content under review';

  @override
  String get tongueTwister094EmptyWhat =>
      'Tongue Twister Race has no expert-reviewed pack with a stored twister and stored pronunciation guide for this language.';

  @override
  String get tongueTwister094EmptyWhy =>
      'This game uses only expert-reviewed Tongue Twister packs already in the repo. It does not load unreviewed bundled proverb rows, LingAI-generated content, fallback twisters, fallback pronunciation guides, invented scores, or invented accuracy percents.';

  @override
  String get tongueTwister094EmptyNext =>
      'Retry after a reviewed Tongue Twister pack is available.';

  @override
  String get tongueTwister094Retry => 'Retry';

  @override
  String get tongueTwister094UnavailableWhat =>
      'Reviewed Tongue Twister packs could not be loaded.';

  @override
  String get tongueTwister094UnavailableWhy =>
      'The reviewed Tongue Twister pack did not open.';

  @override
  String get tongueTwister094UnavailableNext =>
      'Retry to reload reviewed Tongue Twister packs.';

  @override
  String get tongueTwister094TwisterLabel => 'Stored twister';

  @override
  String get tongueTwister094GuideLabel => 'Stored pronunciation guide';

  @override
  String get tongueTwister094Prompt =>
      'Say the stored twister using the stored pronunciation guide.';

  @override
  String get tongueTwister094Complete => 'Mark complete';

  @override
  String get tongueTwister094MarkedComplete =>
      'This stored twister is marked complete.';

  @override
  String get tongueTwister094Next => 'Next twister';

  @override
  String get tongueTwister094Finish => 'Finish';

  @override
  String tongueTwister094Progress(int current, int total) {
    return 'Twister $current of $total';
  }

  @override
  String get villageQuest095Title => 'Village Quest';

  @override
  String get villageQuest095UnderReview => 'Content under review';

  @override
  String get villageQuest095EmptyWhat =>
      'Village Quest has no expert-reviewed pack with a stored NPC name, stored NPC line, stored response options, and stored correct response for this language.';

  @override
  String get villageQuest095EmptyWhy =>
      'This game uses only expert-reviewed Village Quest packs already in the repo. It does not load unreviewed bundled VillageQuest scenario rows, LingAI-generated content, fallback NPC lines, fallback responses, padded options, invented scores, or invented accuracy percents.';

  @override
  String get villageQuest095EmptyNext =>
      'Retry after a reviewed Village Quest pack is available.';

  @override
  String get villageQuest095Retry => 'Retry';

  @override
  String get villageQuest095UnavailableWhat =>
      'Reviewed Village Quest packs could not be loaded.';

  @override
  String get villageQuest095UnavailableWhy =>
      'The reviewed Village Quest pack did not open.';

  @override
  String get villageQuest095UnavailableNext =>
      'Retry to reload reviewed Village Quest packs.';

  @override
  String get villageQuest095NpcLabel => 'Stored NPC';

  @override
  String get villageQuest095LineLabel => 'Stored NPC line';

  @override
  String get villageQuest095SelectResponse => 'Choose the stored response:';

  @override
  String get villageQuest095MatchesStored =>
      'That matches the stored response.';

  @override
  String villageQuest095DoesNotMatchStored(String response) {
    return 'That choice does not match the stored response: $response';
  }

  @override
  String get villageQuest095Next => 'Next scenario';

  @override
  String get villageQuest095Finish => 'Finish';

  @override
  String villageQuest095Progress(int current, int total) {
    return 'Scenario $current of $total';
  }

  @override
  String get ayoMancala096Title => 'Ayo (Mancala)';

  @override
  String get ayoMancala096UnderReview => 'Content under review';

  @override
  String get ayoMancala096EmptyWhat =>
      'Ayo has no expert-reviewed pack with a stored word and stored gloss for this language.';

  @override
  String get ayoMancala096EmptyWhy =>
      'This game uses only expert-reviewed Ayo packs already in the repo. It does not load bundled game_content.json mancala or vocabulary words, LanguageWords, invented glosses, invented distractors, invented scores, or invented accuracy percents.';

  @override
  String get ayoMancala096EmptyNext =>
      'Retry after a reviewed Ayo pack is available.';

  @override
  String get ayoMancala096Retry => 'Retry';

  @override
  String get ayoMancala096UnavailableWhat =>
      'Reviewed Ayo packs could not be loaded.';

  @override
  String get ayoMancala096UnavailableWhy =>
      'The reviewed Ayo pack did not open.';

  @override
  String get ayoMancala096UnavailableNext =>
      'Retry to reload reviewed Ayo packs.';

  @override
  String get ayoMancala096EmptyPit => 'That pit is empty. Choose another.';

  @override
  String get ayoMancala096CaptureChallenge => 'Capture challenge';

  @override
  String ayoMancala096CapturePrompt(String word) {
    return 'Tap the stored gloss of \"$word\" to keep your capture.';
  }

  @override
  String get ayoMancala096MissedGloss =>
      'Missed gloss. Capture forfeited to the opponent.';

  @override
  String get ayoMancala096You => 'You';

  @override
  String get ayoMancala096Ai => 'AI';

  @override
  String get ayoMancala096Captures => 'Captures';

  @override
  String get ayoMancala096YourStore => 'Your store';

  @override
  String get ayoMancala096AiStore => 'AI store';

  @override
  String get snakesLadders097Title => 'Snakes and Ladders';

  @override
  String get snakesLadders097UnderReview => 'Content under review';

  @override
  String get snakesLadders097EmptyWhat =>
      'Snakes and Ladders has no expert-reviewed pack with stored proverb or word text and a stored gloss or translation for this language.';

  @override
  String get snakesLadders097EmptyWhy =>
      'This game uses only expert-reviewed Snakes and Ladders packs already in the repo. It does not load bundled game_content.json proverbs or snakes_ladders words, LanguageWords, invented distractors, invented scores, or invented accuracy percents.';

  @override
  String get snakesLadders097EmptyNext =>
      'Retry after a reviewed Snakes and Ladders pack is available.';

  @override
  String get snakesLadders097Retry => 'Retry';

  @override
  String get snakesLadders097UnavailableWhat =>
      'Reviewed Snakes and Ladders packs could not be loaded.';

  @override
  String get snakesLadders097UnavailableWhy =>
      'The reviewed Snakes and Ladders pack did not open.';

  @override
  String get snakesLadders097UnavailableNext =>
      'Retry to reload reviewed Snakes and Ladders packs.';

  @override
  String snakesLadders097Score(int player, int ai) {
    return 'You $player · AI $ai';
  }

  @override
  String snakesLadders097YouRolled(int roll) {
    return 'You rolled $roll';
  }

  @override
  String get snakesLadders097RollTooHigh =>
      'Roll too high. Try again next turn.';

  @override
  String snakesLadders097LadderClimbed(int player) {
    return 'Wisdom ladder. Climbed to $player.';
  }

  @override
  String snakesLadders097LadderSlipped(int player) {
    return 'Ladder slipped. You stop at $player.';
  }

  @override
  String snakesLadders097SnakeDodged(int player) {
    return 'Snake dodged. You stay at $player.';
  }

  @override
  String snakesLadders097SnakeBite(int player) {
    return 'Snake bite. Slid down to $player.';
  }

  @override
  String snakesLadders097MovedTo(int player) {
    return 'Moved to $player.';
  }

  @override
  String snakesLadders097AiRolled(int roll) {
    return 'AI rolled $roll';
  }

  @override
  String snakesLadders097AiRolledTooHigh(int ai) {
    return 'AI rolled too high. Stays at $ai.';
  }

  @override
  String snakesLadders097AiClimbed(int target) {
    return 'AI climbed a ladder to $target.';
  }

  @override
  String snakesLadders097AiSnake(int target) {
    return 'AI hit a snake. Slid to $target.';
  }

  @override
  String get snakesLadders097WisdomLadder => 'Wisdom ladder';

  @override
  String snakesLadders097LadderPrompt(String text) {
    return 'Pick the stored meaning of \"$text\" to climb the ladder.';
  }

  @override
  String get snakesLadders097MistakeCorrection => 'Mistake correction';

  @override
  String snakesLadders097SnakePrompt(String text) {
    return 'Pick the stored meaning of \"$text\" to dodge the snake.';
  }

  @override
  String get snakesLadders097YourTurn => 'Your turn. Roll the die.';

  @override
  String get snakesLadders097AiThinking => 'AI is thinking.';

  @override
  String get snakesLadders097Roll => 'Roll';

  @override
  String snakesLadders097Rolled(int roll) {
    return 'Rolled $roll';
  }

  @override
  String get languageLudo098Title => 'Language Ludo';

  @override
  String get languageLudo098UnderReview => 'Content under review';

  @override
  String get languageLudo098EmptyWhat =>
      'Language Ludo has no expert-reviewed pack with stored word text and a stored gloss or translation for this language.';

  @override
  String get languageLudo098EmptyWhy =>
      'This game uses only expert-reviewed Language Ludo packs already in the repo. It does not load bundled game_content.json ludo or vocabulary words, LanguageWords, invented distractors, invented scores, or invented accuracy percents.';

  @override
  String get languageLudo098EmptyNext =>
      'Retry after a reviewed Language Ludo pack is available.';

  @override
  String get languageLudo098Retry => 'Retry';

  @override
  String get languageLudo098UnavailableWhat =>
      'Reviewed Language Ludo packs could not be loaded.';

  @override
  String get languageLudo098UnavailableWhy =>
      'The reviewed Language Ludo pack did not open.';

  @override
  String get languageLudo098UnavailableNext =>
      'Retry to reload reviewed Language Ludo packs.';

  @override
  String languageLudo098Score(int finished) {
    return 'You $finished/4';
  }

  @override
  String languageLudo098YouRolled(int roll) {
    return 'You rolled $roll';
  }

  @override
  String get languageLudo098NoLegalMoves => 'No legal moves. Turn passes.';

  @override
  String get languageLudo098IllegalToken => 'That token cannot move this roll.';

  @override
  String get languageLudo098WrongGloss => 'Wrong gloss. Token does not move.';

  @override
  String languageLudo098Captured(String color) {
    return 'Captured a $color token.';
  }

  @override
  String languageLudo098OpponentRolled(String color, int roll) {
    return '$color rolled $roll';
  }

  @override
  String languageLudo098TokenSentHome(String color) {
    return 'Your token was sent home by $color.';
  }

  @override
  String get languageLudo098MoveGate => 'Move gate';

  @override
  String languageLudo098MovePrompt(String text) {
    return 'Pick the stored meaning of \"$text\" to move.';
  }

  @override
  String get languageLudo098YourTurn => 'Your turn. Tap the die to roll.';

  @override
  String languageLudo098WaitingOn(String color) {
    return 'Waiting on $color.';
  }

  @override
  String get languageLudo098Roll => 'Roll';

  @override
  String languageLudo098Rolled(int roll) {
    return 'You rolled $roll';
  }

  @override
  String get languageLudo098Home => 'Home';

  @override
  String get languageLudo098Base => 'Base';

  @override
  String languageLudo098HomeColumn(int step) {
    return 'Col $step';
  }

  @override
  String languageLudo098TrackPosition(int position) {
    return '#$position';
  }

  @override
  String languageLudo098TokenLabel(int index) {
    return 'T$index';
  }

  @override
  String get languageLudo098ColorRed => 'red';

  @override
  String get languageLudo098ColorGreen => 'green';

  @override
  String get languageLudo098ColorYellow => 'yellow';

  @override
  String get languageLudo098ColorBlue => 'blue';

  @override
  String get languageLudo098AudioMissing =>
      'This word has no real recording. Synthetic voice is not used.';

  @override
  String get suwe099Title => 'Suwe (Hopscotch)';

  @override
  String get suwe099UnderReview => 'Content under review';

  @override
  String get suwe099EmptyWhat =>
      'Suwe has no expert-reviewed pack with stored word text and a stored gloss or translation for this language.';

  @override
  String get suwe099EmptyWhy =>
      'This game uses only expert-reviewed Suwe packs already in the repo. It does not load bundled game_content.json hopscotch or vocabulary words, LanguageWords, invented distractors, invented scores, or invented accuracy percents.';

  @override
  String get suwe099EmptyNext =>
      'Retry after a reviewed Suwe pack is available.';

  @override
  String get suwe099Retry => 'Retry';

  @override
  String get suwe099UnavailableWhat =>
      'Reviewed Suwe packs could not be loaded.';

  @override
  String get suwe099UnavailableWhy => 'The reviewed Suwe pack did not open.';

  @override
  String get suwe099UnavailableNext => 'Retry to reload reviewed Suwe packs.';

  @override
  String suwe099Progress(int round, int total) {
    return 'Round $round/$total';
  }

  @override
  String suwe099TossPrompt(int round) {
    return 'Round $round. Tap square $round to toss the stone.';
  }

  @override
  String suwe099HopPrompt(int round) {
    return 'Tap each square to hop. Avoid square $round, where the stone sits. Pick up the stone to advance.';
  }

  @override
  String suwe099AimSquare(int round) {
    return 'Aim for square $round in this round.';
  }

  @override
  String suwe099TossFirst(int round) {
    return 'Toss the stone first onto square $round.';
  }

  @override
  String get suwe099CannotHopStone =>
      'The stone square stays empty until the other squares are hopped.';

  @override
  String get suwe099AlreadyHopped =>
      'That square is already hopped. Pick another.';

  @override
  String suwe099RoundCleared(int round) {
    return 'Round $round cleared.';
  }

  @override
  String suwe099LostBalance(int round) {
    return 'Lost balance. Restarting round $round.';
  }

  @override
  String get suwe099HopChallenge => 'Hop challenge';

  @override
  String suwe099HopMeaningPrompt(String text) {
    return 'Pick the stored meaning of \"$text\" to stay balanced.';
  }

  @override
  String get suwe099AudioMissing =>
      'This word has no real recording. Synthetic voice is not used.';

  @override
  String get whot100Title => 'Whot';

  @override
  String get whot100UnderReview => 'Content under review';

  @override
  String get whot100EmptyWhat =>
      'Whot has no expert-reviewed pack with stored word text and a stored gloss or translation for this language.';

  @override
  String get whot100EmptyWhy =>
      'This game uses only expert-reviewed Whot packs already in the repo. It does not load bundled game_content.json greetings, market, travel, numbers, or vocabulary words, LanguageWords, invented distractors, invented scores, or invented accuracy percents.';

  @override
  String get whot100EmptyNext =>
      'Retry after a reviewed Whot pack is available.';

  @override
  String get whot100Retry => 'Retry';

  @override
  String get whot100UnavailableWhat =>
      'Reviewed Whot packs could not be loaded.';

  @override
  String get whot100UnavailableWhy => 'The reviewed Whot pack did not open.';

  @override
  String get whot100UnavailableNext => 'Retry to reload reviewed Whot packs.';

  @override
  String whot100Score(int hand, int market) {
    return 'Hand $hand · Market $market';
  }

  @override
  String get whot100IllegalCard =>
      'That card cannot be played on the current top.';

  @override
  String get whot100WrongGloss => 'Wrong gloss. You draw from market instead.';

  @override
  String get whot100DemandSuit => 'Demand a suit';

  @override
  String get whot100CardGate => 'Card gate';

  @override
  String whot100CardPrompt(String text) {
    return 'Pick the stored meaning of \"$text\" to play this card.';
  }

  @override
  String whot100PlayerDrew(int player) {
    return 'Player $player drew from market.';
  }

  @override
  String whot100PlayerPlayed(int player) {
    return 'Player $player played a card.';
  }

  @override
  String whot100Player(int player) {
    return 'P$player';
  }

  @override
  String get whot100Pile => 'Pile';

  @override
  String get whot100Market => 'Market';

  @override
  String whot100DemandLabel(String suit) {
    return 'Demand: $suit';
  }

  @override
  String whot100PickStack(int count) {
    return 'Pick $count';
  }

  @override
  String get whot100Wild => 'WHOT';

  @override
  String get whot100SuitCircle => 'Circle';

  @override
  String get whot100SuitCross => 'Cross';

  @override
  String get whot100SuitSquare => 'Square';

  @override
  String get whot100SuitStar => 'Star';

  @override
  String get whot100SuitWhot => 'Whot';

  @override
  String get whot100AudioMissing =>
      'This word has no real recording. Synthetic voice is not used.';

  @override
  String get microMentor124Title => 'Micro-Mentors';

  @override
  String get microMentor124FindMentors => 'Find mentors';

  @override
  String get microMentor124MySessions => 'My sessions';

  @override
  String get microMentor124Intro =>
      'Short, structured 1:1 practice with a community mentor. Sessions are scheduled and can include optional consented recordings.';

  @override
  String get microMentor124FilterLanguage => 'Filter language';

  @override
  String get microMentor124LanguageHint => 'Language';

  @override
  String get microMentor124Search => 'Search';

  @override
  String get microMentor124BecomeMentor => 'Become a mentor';

  @override
  String get microMentor124DisplayName => 'Display name';

  @override
  String get microMentor124Bio => 'Bio';

  @override
  String get microMentor124Languages => 'Languages (comma-separated)';

  @override
  String get microMentor124Save => 'Save';

  @override
  String get microMentor124ProfileSaved => 'Mentor profile saved';

  @override
  String get microMentor124Unavailable => 'Unavailable';

  @override
  String get microMentor124UnavailableWhy =>
      'No stored learner language is available, so mentors are not searched.';

  @override
  String get microMentor124Retry => 'Retry';

  @override
  String get microMentor124LoadFailed => 'Mentors could not be loaded.';

  @override
  String get microMentor124SessionsLoadFailed =>
      'Sessions could not be loaded.';

  @override
  String get microMentor124SessionLoadFailed =>
      'This session could not be loaded.';

  @override
  String get microMentor124NoMentors => 'No mentors found';

  @override
  String get microMentor124NoSessions => 'No sessions yet';

  @override
  String get microMentor124Queued =>
      'Request queued. This is not a confirmed booking.';

  @override
  String microMentor124Requested(String id) {
    return 'Requested session: $id';
  }

  @override
  String get microMentor124Verified => 'Verified';

  @override
  String microMentor124Rating(String rating) {
    return 'Rating $rating';
  }

  @override
  String get microMentor124SessionTitle => 'Session';

  @override
  String get microMentor124RatingUnset => 'Not chosen';

  @override
  String get microMentor124ChooseRatings => 'Choose each rating before saving.';

  @override
  String get microMentor124Comprehensibility => 'Comprehensibility';

  @override
  String get microMentor124Confidence => 'Confidence';

  @override
  String get microMentor124Politeness => 'Politeness/register';

  @override
  String get gamesMasteryResultsMatchedHeading => 'Matched words';

  @override
  String get gamesMasteryResultsMistakesHeading => 'Mistakes';

  @override
  String get gamesMasteryResultsPlayMistakeAudio => 'Play audio';

  @override
  String get gamesMasteryResultsAddToReview => 'Add to review';

  @override
  String get gamesMasteryResultsAddedToReview => 'Added to review';

  @override
  String get practiceReviewMistake => 'Review mistake';

  @override
  String get practiceAlmostWatchToneMarks => 'Almost! Watch the tone marks.';

  @override
  String practiceLookForPhoto(String concept) {
    return 'Look for the photo of \"$concept\".';
  }

  @override
  String get practiceReviewNext => 'Review';

  @override
  String get onboardingWelcome =>
      'Welcome. You will hear a greeting, then say it.';

  @override
  String get onboardingAskTarget => 'What do you want to learn?';

  @override
  String get onboardingAskBirthYear => 'What year were you born?';

  @override
  String get onboardingAskWhy => 'Why are you learning this language?';

  @override
  String get onboardingAskSpeak => 'Can you say this greeting out loud?';

  @override
  String get onboardingAskTime => 'How much time a day feels right?';

  @override
  String get onboardingAskSave => 'Save your progress?';

  @override
  String get onboardingSaveDone => 'You finished the first lesson.';

  @override
  String get onboardingSaveWhy => 'An account keeps it if you change phones.';

  @override
  String get onboardingSaveLater => 'Your answers stay on this phone.';

  @override
  String get onboardingAskNudge =>
      'Want a nudge at the time you practiced today?';

  @override
  String get onboardingFamilySpeaks => 'My family speaks this.';

  @override
  String get onboardingGoalFamily => 'For my family';

  @override
  String get onboardingGoalHeritage => 'For my heritage';

  @override
  String get onboardingGoalTravel => 'For travel';

  @override
  String get onboardingGoalWork => 'For work';

  @override
  String get onboardingGoalSchool => 'For school';

  @override
  String get onboardingGoalPartner => 'For a partner';

  @override
  String get onboardingGoalCurious => 'I am curious';

  @override
  String get onboardingHintFamily => 'Greet elders and keep up at gatherings';

  @override
  String get onboardingHintHeritage => 'Proverbs, names, music and stories';

  @override
  String get onboardingHintTravel => 'Markets, directions and small talk';

  @override
  String get onboardingHintWork => 'Talk with people at work.';

  @override
  String get onboardingTime5 => '5 minutes a day';

  @override
  String get onboardingTime10 => '10 minutes a day';

  @override
  String get onboardingTime15 => '15 minutes a day';

  @override
  String get onboardingTime20 => '20 minutes a day';

  @override
  String get buttonStart => 'Start';

  @override
  String get buttonTryAgain => 'Try again';

  @override
  String get buttonClose => 'Close';

  @override
  String get buttonSave => 'Save';

  @override
  String get buttonHoldToTalk => 'Hold to talk';

  @override
  String get buttonStop => 'Stop';

  @override
  String get buttonSkipForNow => 'Skip for now';

  @override
  String get buttonISaidIt => 'I said it';

  @override
  String get buttonHearIt => 'Hear it';

  @override
  String get buttonOpenAllFeatures => 'Open all features';

  @override
  String get buttonPlayAudio => 'Play the audio';

  @override
  String get buttonCheck => 'Check';

  @override
  String get buttonSaveLook => 'Save look';

  @override
  String get stateYouAreOffline => 'You are offline';

  @override
  String get errorNoNetwork => 'The phone has no network.';

  @override
  String get errorConnectTryAgain => 'Connect, then try again.';

  @override
  String get errorFirstWhat => 'The greeting did not load.';

  @override
  String get errorFirstWhy => 'The word did not come back.';

  @override
  String get profileAvatarLater => 'You can make an avatar after lesson two.';

  @override
  String get toneUnsure => 'The check is unsure.';

  @override
  String get toneTryQuiet => 'Say the word again in a quiet place.';

  @override
  String get firstWordTitle => 'You speak now.';

  @override
  String get firstWordHeard => 'We heard this syllable.';

  @override
  String get firstWordGreet => 'LingAI greets you in the language.';

  @override
  String get lineLessonComplete => 'The lesson is complete.';

  @override
  String get lineYouSaidGreeting => 'You said the greeting.';

  @override
  String get journeyGoOn => 'Continue';

  @override
  String get journeyBack => 'Go back';

  @override
  String get journeySkip => 'Skip';

  @override
  String journeyProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get journeyLoading => 'Loading your words';

  @override
  String get journeyLoadWhat => 'Your words did not load.';

  @override
  String get journeyLoadWhy => 'The app could not read them. Try again.';

  @override
  String get journeyOfflineBody =>
      'You can keep going. Your answers stay on this phone.';

  @override
  String get journeyRecovered =>
      'We could not read your saved answers, so we start fresh.';

  @override
  String get journeyNotSaved =>
      'That answer was not saved. The phone may be full. Free some space, then try again.';

  @override
  String get journeyWelcomeTop => 'Your language.';

  @override
  String get journeyWelcomeAccent => 'Your roots. Your world.';

  @override
  String get journeyWelcomeBody =>
      'Learn to speak with the people who matter to you. Start with one word today.';

  @override
  String get journeyStartJourney => 'Start your journey';

  @override
  String get journeyHaveAccount => 'Sign in to my account';

  @override
  String get journeyAppLanguage => 'App language';

  @override
  String get journeyPromiseKicker => 'How it works';

  @override
  String get journeyPromiseTitle => 'Words you will use from day one.';

  @override
  String get journeyPromise1 => 'Speak from the start';

  @override
  String get journeyPromise1Body =>
      'Short phrases for real talks at home and out.';

  @override
  String get journeyPromise2 => 'Know the why';

  @override
  String get journeyPromise2Body =>
      'Short notes tell you when to use each phrase.';

  @override
  String get journeyPromise3 => 'A few minutes a day';

  @override
  String get journeyPromise3Body => 'Pick a pace that fits your week.';

  @override
  String get journeyPromiseGo => 'Start learning';

  @override
  String get journeySearchLabel => 'Find a language';

  @override
  String get journeySearchHint => 'Type a name';

  @override
  String get journeyRegionAll => 'All';

  @override
  String get journeyRegionWest => 'West';

  @override
  String get journeyRegionEast => 'East';

  @override
  String get journeyRegionCentral => 'Central';

  @override
  String get journeyRegionSouth => 'South';

  @override
  String get journeyRegionNorth => 'North';

  @override
  String get journeyAudioComing => 'Audio coming';

  @override
  String get journeyComingSoon => 'Coming soon';

  @override
  String get journeyNoMatch => 'No language by that name.';

  @override
  String get journeyNoMatchBody => 'Check the spelling or see the full list.';

  @override
  String get journeySeeAll => 'See all';

  @override
  String journeyHearIn(String language) {
    return 'Hear a greeting in $language';
  }

  @override
  String get journeyFamilyHint => 'We will start with words for home.';

  @override
  String journeyChooseLanguage(String language) {
    return 'Continue with $language';
  }

  @override
  String get journeyAgeBody => 'This helps us set up the app for you.';

  @override
  String get journeyAgeLabel => 'Year of birth';

  @override
  String get journeyAgeHint => 'YYYY';

  @override
  String get journeyAgeEmpty => 'Type the year you were born.';

  @override
  String get journeyAgeBad => 'Type the year with four digits.';

  @override
  String get journeyAgeFuture => 'That year has not come yet. Check the year.';

  @override
  String get journeyAgeEarly => 'That year is too far back. Check the year.';

  @override
  String get journeyAgeLocked =>
      'We kept your first answer. It cannot be changed now.';

  @override
  String get journeyAgePrivate => 'We use it only to set up the app.';

  @override
  String get journeyGuardTitle => 'Ask a parent to help.';

  @override
  String get journeyGuardBody =>
      'A parent or guardian needs to say yes before you start.';

  @override
  String get journeyGuardLabel => 'Your parent\'s email';

  @override
  String get journeyGuardSend => 'Send to my parent';

  @override
  String get journeyGuardBad => 'Check the email and type it again.';

  @override
  String get journeyGuardWait => 'We sent a note to your parent.';

  @override
  String get journeyGuardWaitBody => 'You can start once they say yes.';

  @override
  String get journeyGuardCheck => 'Check again';

  @override
  String get journeyGuardOff => 'This is not open yet.';

  @override
  String get journeyGuardOffBody =>
      'We cannot ask a parent from here right now. Nothing about you was sent. Come back later with a parent.';

  @override
  String get journeyGuardFail =>
      'The note was not sent. The link to our side broke. Try again.';

  @override
  String get journeyBeta => 'Beta';

  @override
  String get journeyBetaNote =>
      'These words are new here. Speakers are still checking them.';

  @override
  String get journeyReport => 'Report a mistake';

  @override
  String get journeyReported => 'Thanks. We noted it.';

  @override
  String get journeySayAs => 'Say it like';

  @override
  String get journeyToneTitle => 'Tone shape';

  @override
  String get journeyToneHigh => 'high';

  @override
  String get journeyToneMid => 'mid';

  @override
  String get journeyToneLow => 'low';

  @override
  String get journeyToneRising => 'rising';

  @override
  String get journeyToneFalling => 'falling';

  @override
  String get journeyToneNone =>
      'This language uses tone. The tones for this word are not mapped yet.';

  @override
  String get journeySlow => 'Play slowly';

  @override
  String get journeyAgain => 'Play again';

  @override
  String get journeyAudioFail =>
      'The audio did not play. The clip may be missing. Try again.';

  @override
  String get journeyMicHint => 'Hold to talk, or tap once to start.';

  @override
  String get journeyMicLive => 'We are listening. Let go or tap to stop.';

  @override
  String get journeyMicCheck => 'Checking your voice';

  @override
  String get journeyMicPrivacy => 'Your voice is checked, then deleted.';

  @override
  String get journeyMicOff => 'The mic is off.';

  @override
  String get journeyMicOffBody =>
      'You can still say it out loud. We will not record you.';

  @override
  String get journeyMicNone => 'Say it out loud.';

  @override
  String get journeyMicNoneBody =>
      'Take your time. Tap the button when you have said it.';

  @override
  String get journeyOpenSettings => 'Open phone settings';

  @override
  String get journeySayWithout => 'Skip the mic';

  @override
  String get journeyFbClear => 'Nice and clear.';

  @override
  String journeyFbClearBody(String part) {
    return 'The sound \"$part\" came through well.';
  }

  @override
  String get journeyFbPractice => 'Good start.';

  @override
  String journeyFbPracticeBody(String part) {
    return 'Try the sound \"$part\" once more. Take it slowly.';
  }

  @override
  String get journeyFbOff => 'We cannot check your voice now.';

  @override
  String get journeyFbOffBody =>
      'The voice check did not answer. You can keep going.';

  @override
  String journeyFbSelfBody(String language) {
    return 'That is your first step in $language.';
  }

  @override
  String journeyExpTitle(String language) {
    return 'How much $language do you know?';
  }

  @override
  String get journeyExpNew => 'I am new to it';

  @override
  String get journeyExpNewBody => 'I am starting fresh.';

  @override
  String get journeyExpSome => 'I know some words';

  @override
  String get journeyExpSomeBody => 'I know a few greetings.';

  @override
  String get journeyExpTalk => 'I can chat a bit';

  @override
  String get journeyExpTalkBody => 'I can get by in a short talk.';

  @override
  String get journeyExpMore => 'I know a lot';

  @override
  String get journeyExpMoreBody => 'I follow most talks.';

  @override
  String get journeyPlaceTitle => 'Let\'s find your starting point.';

  @override
  String get journeyPlaceBody =>
      'A few quick questions. It takes about three minutes.';

  @override
  String get journeyPlaceWarm => 'This is a warm-up. There is no score.';

  @override
  String get journeyPlaceStart => 'Start at the first lesson';

  @override
  String get journeyDontKnow => 'Skip, I don\'t know';

  @override
  String get journeyWhatMeans => 'What does this mean?';

  @override
  String get journeyWhichMeans => 'How do you say this?';

  @override
  String get journeyWhatHeard => 'What did you hear?';

  @override
  String get journeySayThis => 'Say this out loud.';

  @override
  String get journeyPlaceDone => 'Your start is set.';

  @override
  String journeyPlaceDoneBody(String unit) {
    return 'You will begin with $unit. You can change this later.';
  }

  @override
  String get journeyPlaceDoneWarm => 'Your first lessons are ready for you.';

  @override
  String get journeyGoalBody => 'Pick all that fit.';

  @override
  String get journeyHintSchool => 'Keep up in class';

  @override
  String get journeyHintPartner => 'Talk with someone close';

  @override
  String get journeyHintCurious => 'See where it takes you';

  @override
  String get journeyMinShort => 'min';

  @override
  String get journeySuggested => 'Good start';

  @override
  String get journeyRhythmTitle => 'Small steps, each week.';

  @override
  String get journeyRhythmBody => 'How many days a week can you learn?';

  @override
  String journeyDays(int count) {
    return '$count days';
  }

  @override
  String journeyDaysWeek(int count) {
    return '$count days a week';
  }

  @override
  String journeyWeekTotal(int count) {
    return '$count minutes a week';
  }

  @override
  String get journeyWhenTitle => 'When suits you?';

  @override
  String get journeyMorning => 'Morning';

  @override
  String get journeyMidday => 'Midday';

  @override
  String get journeyEvening => 'Evening';

  @override
  String get journeyNight => 'Night';

  @override
  String journeyPrepTitle(String language) {
    return 'Making your $language plan';
  }

  @override
  String get journeyPrep1 => 'Finding your start';

  @override
  String get journeyPrep2 => 'Putting your goals first';

  @override
  String get journeyPrep3 => 'Saving lessons on this phone';

  @override
  String get journeyPlanKicker => 'Your plan';

  @override
  String journeyPlanTitle(String language) {
    return 'Your $language journey';
  }

  @override
  String get journeyPlanStart => 'You start at';

  @override
  String get journeyPlanDaily => 'Each day';

  @override
  String get journeyPlanWeekly => 'Each week';

  @override
  String journeyPlanMinutes(int count) {
    return '$count min';
  }

  @override
  String get journeyPlanSuggested =>
      'We picked 10 minutes for you. Change it any time.';

  @override
  String get journeyPlanPath => 'Your first lessons';

  @override
  String get journeyPlanFamily => 'Words for family come first.';

  @override
  String journeyPlanGoal(int count) {
    return 'First goal: $count new words';
  }

  @override
  String get journeyPlanGo => 'Start lesson one';

  @override
  String get journeyEdit => 'Edit plan';

  @override
  String journeyUnitN(int count) {
    return 'Lesson $count';
  }

  @override
  String journeyWords(int count) {
    return '$count words';
  }

  @override
  String get journeyThemeGreeting => 'Hello and thanks';

  @override
  String get journeyThemeFamily => 'Family and home';

  @override
  String get journeyThemeMarket => 'At the market';

  @override
  String get journeyThemeTravel => 'On the road';

  @override
  String get journeyNewWord => 'New word';

  @override
  String get journeyRight => 'That\'s right';

  @override
  String get journeyWrong => 'Not quite';

  @override
  String journeyAnswerIs(String answer) {
    return 'The answer is $answer.';
  }

  @override
  String get journeyLeave => 'Leave lesson';

  @override
  String journeyDoneBody(int count, String language) {
    return 'You met $count words in $language.';
  }

  @override
  String get journeyDoneWords => 'Words from this lesson';

  @override
  String get journeyWithPasskey => 'Sign in with a passkey';

  @override
  String get journeyWithGoogle => 'Sign in with Google';

  @override
  String get journeyWithApple => 'Sign in with Apple';

  @override
  String get journeyWithEmail => 'Sign in with email';

  @override
  String get journeyNotHere => 'Not on this device';

  @override
  String get journeyEmailLabel => 'Email';

  @override
  String get journeyEmailBad => 'Check the email and type it again.';

  @override
  String get journeySendLink => 'Send me a link';

  @override
  String get journeyLinkSent => 'Check your email.';

  @override
  String journeyLinkSentBody(String email) {
    return 'We sent a code to $email. Type it here.';
  }

  @override
  String get journeyCodeLabel => 'Code from the email';

  @override
  String get journeyConfirm => 'Confirm code';

  @override
  String get journeyPasskeyNew =>
      'First, confirm your email. Then you can add a passkey.';

  @override
  String get journeyPasskeyHave => 'Sign in with my passkey';

  @override
  String get journeyPasskeyAdd => 'Add a passkey?';

  @override
  String get journeyPasskeyAddBody =>
      'Next time, sign in with your face, finger or PIN.';

  @override
  String get journeyAddPasskey => 'Add passkey';

  @override
  String get journeyLinkFail =>
      'Sign-in did not work. The service did not let us in. Try again or pick another way.';

  @override
  String get journeyLinkCancel =>
      'Sign-in was stopped. Try again when you are ready.';

  @override
  String get journeyMerging => 'Saving your progress';

  @override
  String get journeyMergeFail =>
      'Your progress was not saved to your account. The link broke. It is safe on this phone, so try again.';

  @override
  String get journeyNudgeBody =>
      'One reminder a day, at the time you pick. You can turn it off later.';

  @override
  String get journeyNudgeOn => 'Turn on reminder';

  @override
  String get journeyNudgeOff => 'Alerts are off on this phone.';

  @override
  String get journeyNudgeOffBody =>
      'We will remind you inside the app. You can change this in settings.';

  @override
  String get journeyNudgeWeb => 'We will remind you inside the app.';

  @override
  String get journeyAvatarTitle => 'Make your look.';

  @override
  String get journeyAvatarBody => 'This is up to you. You can change it later.';

  @override
  String get journeyAvatarSkin => 'Skin tone';

  @override
  String get journeyAvatarHair => 'Hair';

  @override
  String get journeyAvatarOutfit => 'Outfit';

  @override
  String get journeyAvatarExtra => 'Extra';

  @override
  String journeyAvatarTone(int count) {
    return 'Tone $count';
  }

  @override
  String get journeyAvatarPreview => 'A look at your avatar';

  @override
  String get journeyAvatarFail =>
      'Your look was not saved. The phone did not store it. Try again.';

  @override
  String get journeyHair0 => 'Afro';

  @override
  String get journeyHair1 => 'Braids';

  @override
  String get journeyHair2 => 'Locs';

  @override
  String get journeyHair3 => 'Cornrows';

  @override
  String get journeyHair4 => 'Twists';

  @override
  String get journeyHair5 => 'Fade';

  @override
  String get journeyHair6 => 'Knots';

  @override
  String get journeyHair7 => 'Natural';

  @override
  String get journeyExtra0 => 'None';

  @override
  String get journeyExtra1 => 'Beads';

  @override
  String get journeyExtra4 => 'Earrings';

  @override
  String get journeyExtra5 => 'Glasses';

  @override
  String get journeyHomeKicker => 'Today';

  @override
  String get journeyHomeNext => 'Up next';

  @override
  String get journeyHomeDone => 'You finished the starter lessons.';

  @override
  String get journeyHomeDoneBody =>
      'Go over any lesson again to keep the words fresh.';

  @override
  String journeyHomeDue(String language) {
    return 'It is time for a little $language.';
  }

  @override
  String get journeyReview => 'Start again';

  @override
  String get journeyDone => 'Done';

  @override
  String get journeySaveCard => 'Keep your progress safe';

  @override
  String get journeySettingsTitle => 'My plan';

  @override
  String get journeySettingsStart => 'Where I start';

  @override
  String journeySettingsLevel(String level) {
    return 'Level $level';
  }

  @override
  String get journeyRetake => 'Take the level check';

  @override
  String get journeyAvatarLocked => 'Unlocks after lesson 2';

  @override
  String get journeyAvatarOpen => 'Edit my look';

  @override
  String get journeyMe => 'Me';

  @override
  String get journeyFeaturesHint => 'Find any tool in the app';

  @override
  String get journeyWelcomeQuiet =>
      'Welcome. You will meet a greeting, then say it.';

  @override
  String journeySaveProgress(int count) {
    return '$count words on this phone';
  }

  @override
  String get journeyFeaturesTitle => 'All features';

  @override
  String get journeyNudgeTitle => 'Daily reminder';

  @override
  String get journeyRetakeHint => 'A short check finds where you start.';

  @override
  String get journeyPathHere => 'You are here';

  @override
  String get journeySwitchLanguage => 'Change language';

  @override
  String get journeySwitchBody => 'The lessons you did stay saved.';

  @override
  String get f138OfferTitle => 'Pick a handle';

  @override
  String get f138OfferBody =>
      'A handle is the @name people use to find you in the app.';

  @override
  String get f138OfferBodyPrivate => 'A handle is your @name in the app.';

  @override
  String get f138MinorTip => 'Use a nickname. Keep your full name out of it.';

  @override
  String get f138Choose => 'Choose a handle';

  @override
  String get f138Skip => 'Skip for now';

  @override
  String get f138Later => 'You can add one later in your profile.';

  @override
  String get f138Done => 'Finish setup';

  @override
  String get f138Close => 'Close handle setup';

  @override
  String get f138Change => 'Change handle';

  @override
  String get learnF014Hint => 'Tap a word to hear it. Hold it to see more.';

  @override
  String learnF014HearWord(String word, String meaning) {
    return 'Hear $word, meaning $meaning';
  }

  @override
  String learnF014OpenWord(String word) {
    return 'See more about $word';
  }

  @override
  String learnF014ToneLabel(String pattern) {
    return 'Tone: $pattern';
  }

  @override
  String get learnF014ToneUnchecked =>
      'We have no checked tone for this word yet.';

  @override
  String get learnF014ToneHigh => 'high';

  @override
  String get learnF014ToneMid => 'mid';

  @override
  String get learnF014ToneLow => 'low';

  @override
  String get learnF014ToneRising => 'rising';

  @override
  String get learnF014ToneFalling => 'falling';

  @override
  String get learnF014ToneDownstep => 'downstep';

  @override
  String get learnF014AddAll => 'Add all to review';

  @override
  String get learnF014ConfirmTitle => 'Add these words to review?';

  @override
  String learnF014ConfirmBody(int count) {
    return 'Words in this list: $count. Words you already saved keep their progress.';
  }

  @override
  String get learnF014Confirm => 'Add words';

  @override
  String learnF014Added(int count) {
    return 'Words added to review: $count';
  }

  @override
  String get learnF014AlreadyAdded => 'These words are already in your review.';

  @override
  String get learnF014AddFailed =>
      'We could not add these words. Try again in a moment.';

  @override
  String get learnF014OpenReview => 'Open Words and Review';

  @override
  String get f011Open => 'Open my plan';

  @override
  String f011OpenDone(int done, int total) {
    return 'Lessons done: $done of $total';
  }

  @override
  String get f011Title => 'My plan';

  @override
  String get f011Loading => 'Loading your plan';

  @override
  String get f011ErrorTitle => 'Your plan did not load';

  @override
  String get f011ErrorBody => 'Check your connection, then try again.';

  @override
  String get f011Retry => 'Try again';

  @override
  String get f011NoLessonsTitle => 'No lessons here yet';

  @override
  String get f011NoLessonsBody => 'Your plan will fill in when lessons arrive.';

  @override
  String get f011Offline =>
      'These lessons come from your phone. Progress may be out of date.';

  @override
  String get f011EmptyTitle => 'Set up your plan';

  @override
  String get f011EmptyBody =>
      'Pick a goal and a pace. We will show when you can reach each step.';

  @override
  String get f011Start => 'Set my goal';

  @override
  String get f011GoalTitle => 'Your goal';

  @override
  String get f011Edit => 'Edit plan';

  @override
  String get f011WeekTitle => 'Each week';

  @override
  String f011WeekLessons(int count) {
    return 'Lessons a week: $count';
  }

  @override
  String get f011WeekPart => 'Part of a lesson each week';

  @override
  String get f011EtaTitle => 'What you are aiming for';

  @override
  String get f011OneWeek => 'About 1 week';

  @override
  String f011Weeks(int count) {
    return 'About $count weeks';
  }

  @override
  String f011ByDate(String time, String date) {
    return '$time, near $date';
  }

  @override
  String get f011EtaNote =>
      'This guess uses your pace and the length of each lesson.';

  @override
  String get f011AllDone => 'You finished every lesson on this path.';

  @override
  String get f011Current => 'Go to my next lesson';

  @override
  String get f011Timeline => 'Your steps';

  @override
  String f011Unit(int count) {
    return 'Unit $count';
  }

  @override
  String get f011WholePath => 'Finish this path';

  @override
  String get f011Done => 'Done';

  @override
  String get f011Here => 'You are here';

  @override
  String get f011Fits => 'Fits your goal';

  @override
  String get f011More => 'Show all steps';

  @override
  String get f011Settings => 'Open more plan settings';

  @override
  String get f011SettingsHint => 'Start point, reminder time and level check';

  @override
  String get f011EditTitle => 'Edit your plan';

  @override
  String get f011TargetTitle => 'Which step are you aiming for?';

  @override
  String get f011Save => 'Save plan';

  @override
  String get f011NeedAll => 'Pick a goal, a time each day and days each week.';

  @override
  String get f011SaveFailed => 'Your plan was not saved. Try again.';

  @override
  String get p3052GateTitle => 'This place is locked';

  @override
  String get p3052GateMinorBody =>
      'Places where you meet or share with other people are off for learners under 18. You can keep learning and play games on your own.';

  @override
  String get p3052GateUnknownBody =>
      'We could not confirm that this account can use this place. You can keep learning and play games on your own.';

  @override
  String get p3052GateBack => 'Go back';

  @override
  String get p3052GateFamily => 'Open Family hub';

  @override
  String get p3052GateChecking => 'Checking your account';

  @override
  String get f045TipTitle => 'Your goal this week';

  @override
  String get f045TipNext => 'You get a new goal every Monday.';

  @override
  String get f045TipFix => 'Use this sentence in your next chat.';

  @override
  String get f045TipFixWhy => 'Your coach corrected it in a recent chat.';

  @override
  String get f045TipLonger =>
      'Make your replies longer. Add a reason or one more detail.';

  @override
  String f045TipLongerWhy(int count) {
    return 'Average words per message in recent chats: $count.';
  }

  @override
  String f045TipStay(int count) {
    return 'Stay in each chat for at least $count messages.';
  }

  @override
  String get f045TipStayWhy => 'Your recent chats ended quickly.';

  @override
  String f045TipTopic(String topic) {
    return 'Try a new topic: $topic.';
  }

  @override
  String get f045TipTopicWhy =>
      'This topic did not come up in your recent chats.';

  @override
  String get f045TipAsk => 'End each reply with a question for your coach.';

  @override
  String get f045TipAskWhy =>
      'Your recent chats went well. Questions keep a talk going.';

  @override
  String get f045NoTipTitle => 'No goal for this week yet';

  @override
  String get f045NoTipBody =>
      'We need more recent messages to suggest one. Have a chat with your coach.';

  @override
  String f045Average(String count) {
    return 'Words per message: $count';
  }

  @override
  String f045Fixes(int count) {
    return 'Corrections: $count';
  }

  @override
  String get f045Section => 'Coach chats';

  @override
  String get f045Empty =>
      'No chats saved yet. Talk with your coach to see your progress here.';

  @override
  String get f045Error => 'We could not load your chats.';

  @override
  String get f045Retry => 'Try again';

  @override
  String get f045Open => 'See all chat insights';

  @override
  String get f045Start => 'Start a chat';

  @override
  String get f045MeTitle => 'See my progress';

  @override
  String get f045MeHint => 'Your week and your coach chats';

  @override
  String get f060SayItHint =>
      'Say each word after you answer to earn bonus points.';

  @override
  String f060SayItTotal(int points) {
    return 'Bonus points so far: $points';
  }

  @override
  String f060SayItEarned(int points) {
    return 'Bonus points earned: $points';
  }

  @override
  String get f060SayItNone => 'No bonus points this time. Keep practicing.';

  @override
  String get f060SayItUnsure =>
      'Practice mode. We could not hear that clearly, so there is no score. Try again.';

  @override
  String get f060SayItChecking => 'Checking how you said it';

  @override
  String f060SayItFinal(int points) {
    return 'Say-it bonus points in this game: $points';
  }

  @override
  String get learnF026AiDraft => 'AI draft, not checked yet';

  @override
  String get learnF026AiDraftBody =>
      'AI helped write this. A person has not checked it, so some facts may be wrong.';

  @override
  String get learnF026AiInReview => 'AI draft, being checked';

  @override
  String get learnF026AiInReviewBody =>
      'AI helped write this. A reviewer is checking it now.';

  @override
  String get learnF026AiReviewed => 'Written with AI, checked by a reviewer';

  @override
  String get learnF026WordsTitle => 'Words from this article';

  @override
  String get learnF026NoWords => 'This article has no word list yet.';

  @override
  String get learnF026SaveWord => 'Save word';

  @override
  String get learnF026Saved => 'Saved to My Words';

  @override
  String get learnF026SaveFailed =>
      'We could not save this word. Try again in a moment.';

  @override
  String get learnF026NoLanguage =>
      'Choose a language to learn before you save words.';

  @override
  String get learnF026OpenMyWords => 'Open My Words';

  @override
  String get learnF028About => 'About this item';

  @override
  String get learnF028Licence => 'License';

  @override
  String get learnF028NoLicence => 'No license recorded';

  @override
  String get learnF028Contributor => 'Shared by';

  @override
  String get learnF028NoContributor => 'No contributor recorded';

  @override
  String get learnF028Anonymous => 'Shared without a name';

  @override
  String get learnF028Consent => 'Permission';

  @override
  String get learnF028ConsentGiven => 'Permission given';

  @override
  String get learnF028ConsentPending => 'Waiting for permission';

  @override
  String get learnF028ConsentWithdrawn => 'Permission withdrawn';

  @override
  String get learnF028ConsentRefused => 'Permission refused';

  @override
  String get learnF028NoConsent => 'No permission recorded';

  @override
  String get learnF028Hidden =>
      'We hid this item because we do not have permission to share it.';

  @override
  String get f033Name => 'Passport';

  @override
  String get f033MeHint => 'A speaking test that can earn you a credential';

  @override
  String f033LockedTitle(String level) {
    return 'Passport opens at $level';
  }

  @override
  String get f033LockedBody =>
      'Passport is a speaking test. If you pass, you get a credential that others can check.';

  @override
  String get f033NeedTitle => 'What you need';

  @override
  String f033NeedLevel(String level) {
    return 'Reach level $level or higher in this language.';
  }

  @override
  String get f033NeedCheck =>
      'Your level must come from a level check that our server confirms.';

  @override
  String f033YourLevel(String level) {
    return 'Your level now: $level';
  }

  @override
  String get f033BelowBody =>
      'Keep practicing. When you feel ready, take the level check again.';

  @override
  String get f033Unknown => 'We do not know your level yet';

  @override
  String get f033UnknownBody =>
      'Take the level check to find out where you are.';

  @override
  String get f033Check => 'Take the level check';

  @override
  String get f033Recheck => 'Retake the level check';

  @override
  String get f033Back => 'Go back';

  @override
  String get f033Loading => 'Checking your level';

  @override
  String get f033ErrorTitle => 'We could not read your level';

  @override
  String get f033ErrorBody => 'Passport stays closed until we can check it.';

  @override
  String get f033Retry => 'Try again';

  @override
  String get f033CheckFailed => 'The level check did not open. Try again.';

  @override
  String get f033NoLanguageTitle => 'Choose a language first';

  @override
  String get f033NoLanguageBody =>
      'We need to know which language you are learning before you can use Passport.';

  @override
  String get f033ReadyTitle => 'Before you start';

  @override
  String f033ReadyBody(String level) {
    return 'Your level is $level, so you can take the Passport speaking test.';
  }

  @override
  String get f033RuleVoice =>
      'We record your voice and send it to our server to score it.';

  @override
  String get f033RuleStay =>
      'Stay in the app during the test. If you leave, a reviewer checks your test.';

  @override
  String get f033RuleQuiet => 'Find a quiet room and speak on your own.';

  @override
  String get f033RuleResult =>
      'You get a credential only when our server can score your test.';

  @override
  String get f033Agree => 'Agree and start';

  @override
  String get f033Decline => 'Leave for now';

  @override
  String get f035OpenDetails => 'Study this phrase';

  @override
  String get f035MeaningTitle => 'Meaning';

  @override
  String get f035NoMeaning => 'LingAI did not send a meaning for this phrase.';

  @override
  String get f035WordsTitle => 'Pick a word';

  @override
  String get f035LookingUp => 'Looking up this word';

  @override
  String get f035LookupFailed =>
      'We could not reach the dictionary. Check your connection and pick the word again.';

  @override
  String get f035NoWordMeaning =>
      'We have no checked meaning for this word yet.';

  @override
  String get f035FromDictionary => 'From the checked dictionary';

  @override
  String get f035FromLingAi => 'From LingAI, not checked';

  @override
  String get f035ToneTitle => 'Tone Lens';

  @override
  String get f035WrittenTones => 'Read from the marks on this word';

  @override
  String get f035NoTones => 'We do not know the tones for this word yet.';

  @override
  String get f035ToneHigh => 'High';

  @override
  String get f035ToneMid => 'Mid';

  @override
  String get f035ToneLow => 'Low';

  @override
  String get f035ToneRising => 'Rising';

  @override
  String get f035ToneFalling => 'Falling';

  @override
  String get f035ToneDownstep => 'Downstep';

  @override
  String get f035ToneUnknown => 'Not sure';

  @override
  String get f035Save => 'Save phrase';

  @override
  String get f035Saving => 'Saving';

  @override
  String get f035Saved => 'Saved to Review in your Living Dictionary.';

  @override
  String get f035Queued =>
      'Saved on this phone. It will reach Review once it syncs.';

  @override
  String get f035SaveFailed => 'We could not save this phrase. Try again.';

  @override
  String get f035Rejected => 'Review could not accept this phrase.';

  @override
  String get f035Close => 'Close';

  @override
  String get learnF018Check => 'Check my writing';

  @override
  String get learnF018CheckAgain => 'Check again';

  @override
  String get learnF018Checking => 'Checking your writing';

  @override
  String get learnF018AskTutor => 'Ask the AI tutor';

  @override
  String get learnF018SendNotice =>
      'When you ask for feedback, your text goes to our AI tutor. Leave out private details.';

  @override
  String get learnF018AiLabel =>
      'AI feedback. It can be wrong. Your text stays as you wrote it.';

  @override
  String get learnF018Suggested => 'Suggested version';

  @override
  String get learnF018YouWrote => 'You wrote';

  @override
  String get learnF018NoChanges => 'The AI tutor has no changes to suggest.';

  @override
  String get learnF018ToneUnclear =>
      'The tone is unclear here, so we will not guess.';

  @override
  String get learnF018Unsure =>
      'The AI tutor is not sure here, so we will not guess.';

  @override
  String get learnF018AskSpeaker => 'Ask a fluent speaker to check it.';

  @override
  String get learnF018Listen => 'Listen to a native speaker';

  @override
  String get learnF018ListenFailed => 'The recording did not play.';

  @override
  String get learnF018Unavailable =>
      'AI feedback is not available right now. Your text is safe.';

  @override
  String get learnF018Offline =>
      'You are offline. Connect to get AI feedback. Your text is safe.';

  @override
  String get learnF018Limit =>
      'You have reached today\'s limit for AI feedback. Come back later.';

  @override
  String learnF018TooLong(int count) {
    return 'Your text is too long to check. Keep it under $count characters.';
  }

  @override
  String get learnF018MarksDiffer =>
      'The letters match. Check the marks on them.';

  @override
  String get learnF018ReviewedAnswer => 'Reviewed answer';

  @override
  String get learnF018CatTone => 'Tone';

  @override
  String get learnF018CatDiacritic => 'Letter marks';

  @override
  String get learnF018CatGrammar => 'Grammar';

  @override
  String get learnF018CatRegister => 'Formal or casual style';

  @override
  String get learnF018Keys => 'Special letters';

  @override
  String get learnF018NotReleased =>
      'AI feedback for writing is not available yet. You can still practice writing here.';

  @override
  String get f033OffTitle => 'Passport is not available yet';

  @override
  String get f033OffBody =>
      'We are still getting the test and its scoring ready. Until then, no one can take the test or get a credential.';

  @override
  String get f033OffUnknownBody =>
      'We could not check if Passport is ready, so the test stays closed. Check your connection and try again.';

  @override
  String get f033MeOff => 'Not available yet';

  @override
  String get f033MeUnknown => 'Not available right now';

  @override
  String get f033Checking => 'Checking if Passport is ready';

  @override
  String get f033NoScoreTitle => 'Scoring is not available';

  @override
  String get f033NoScoreBody =>
      'Our server could not score this test, so you did not get a credential. Try again later.';

  @override
  String get f033UnsureTitle => 'We need a clearer recording';

  @override
  String get f033UnsureBody =>
      'We recorded your voice, but we were not sure enough to give you a level. Try again in a quiet place.';
}
