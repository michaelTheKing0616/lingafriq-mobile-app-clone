// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'LingAfriq';

  @override
  String get welcomeMessage => 'Bienvenue sur LingAfriq';

  @override
  String get continueButton => 'Continuer';

  @override
  String get startLearning => 'Commencer a Apprendre';

  @override
  String get loading => 'Chargement...';

  @override
  String get errorOccurred => 'Une erreur est produite';

  @override
  String get tryAgain => 'Reessayer';

  @override
  String get home => 'Accueil';

  @override
  String get learn => 'Apprendre';

  @override
  String get games => 'Jeux';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Parametres';

  @override
  String get language => 'Langue';

  @override
  String get selectLanguage => 'Selectionner la Langue';

  @override
  String get lessons => 'Lecons';

  @override
  String get quizzes => 'Quiz';

  @override
  String get takeQuiz => 'Faire un Quiz';

  @override
  String get takeLesson => 'Suivre une Lecon';

  @override
  String get dailyStreak => 'Serie Quotidienne';

  @override
  String daysStreak(int count) {
    return '$count jours';
  }

  @override
  String xpEarned(int count) {
    return '$count XP';
  }

  @override
  String get level => 'Niveau';

  @override
  String get beginner => 'Debutant';

  @override
  String get intermediate => 'Intermediaire';

  @override
  String get advanced => 'Avance';

  @override
  String get correct => 'Correct!';

  @override
  String get incorrect => 'Incorrect';

  @override
  String get next => 'Suivant';

  @override
  String get back => 'Retour';

  @override
  String get skip => 'Passer';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get done => 'Termine';

  @override
  String get submit => 'Soumettre';

  @override
  String get logout => 'Déconnexion';

  @override
  String get login => 'Connexion';

  @override
  String get signup => 'Inscrire';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublie?';

  @override
  String get noAccount => 'Vous navez pas de compte?';

  @override
  String get haveAccount => 'Vous avez deja un compte?';

  @override
  String get congratulations => 'Felicitations!';

  @override
  String get lessonComplete => 'Leçon terminée !';

  @override
  String get quizComplete => 'Quiz Termine!';

  @override
  String get accuracy => 'Precision';

  @override
  String get score => 'Score';

  @override
  String get aiTutor => 'Tuteur IA';

  @override
  String get cultureMagazine => 'Magazine Culturel';

  @override
  String get tribes => 'Tribus';

  @override
  String get leaderboard => 'Classement';

  @override
  String get flbHeritageTitle => 'FLB Heritage';

  @override
  String get flbHeritageSearchHint => 'Search title, country, or tags';

  @override
  String get flbHeritageEmptyMessage =>
      'No entries match your search. Try another keyword or pull to refresh.';

  @override
  String get flbHeritageLoadError =>
      'Could not load heritage archive. Pull to retry.';

  @override
  String get flbHeritageRefresh => 'Refresh';

  @override
  String get flbHeritageDetailTitle => 'Heritage';

  @override
  String get flbHeritageMissingContent => 'Missing heritage content';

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
      'Généré par IA : les réponses et la voix proviennent d\'un tuteur IA et peuvent être erronées.';

  @override
  String get aiDisclosureShort => 'Contenu généré par IA';

  @override
  String get aiDisclosureMoreHint => 'Découvrir comment l\'IA est utilisée ici';

  @override
  String get aiDisclosureSheetTitle => 'À propos de l\'IA dans LingAfriq';

  @override
  String get aiDisclosureSheetBody =>
      'Polie, les tuteurs et les personnages IA ne sont pas des personnes. Leurs textes et leurs voix sont générés par IA. Ils peuvent se tromper : vérifiez les informations importantes. Évitez de partager des informations privées.';

  @override
  String get aiDisclosureGotIt => 'Compris';

  @override
  String get voiceRetentionTitle => 'Enregistrements sur cet appareil';

  @override
  String get voiceRetentionBody =>
      'Votre voix n\'est enregistrée que pendant l\'entraînement, pour noter la prononciation et transcrire la parole. Les enregistrements sur ce téléphone sont supprimés automatiquement.';

  @override
  String get voiceRetentionSelectLabel => 'Supprimer automatiquement';

  @override
  String get voiceRetentionImmediate => 'Juste après l\'évaluation';

  @override
  String get voiceRetention24h => 'Après 24 heures';

  @override
  String get voiceRetention7d => 'Après 7 jours';

  @override
  String get voiceRetention30d => 'Après 30 jours';

  @override
  String get voiceRetentionDeleteNow => 'Supprimer mes enregistrements';

  @override
  String get voiceRetentionConfirmTitle =>
      'Supprimer les enregistrements de cet appareil ?';

  @override
  String get voiceRetentionConfirmBody =>
      'Les enregistrements d\'entraînement de ce téléphone seront supprimés. Action irréversible. Les enregistrements sauvegardés dans votre compte ne sont pas concernés.';

  @override
  String get voiceRetentionConfirmDelete => 'Supprimer';

  @override
  String voiceRetentionDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements supprimés de cet appareil.',
      one: '1 enregistrement supprimé de cet appareil.',
      zero: 'Aucun enregistrement à supprimer.',
    );
    return '$_temp0';
  }

  @override
  String get paywallTermsTitle => 'Conditions de l\'abonnement';

  @override
  String get paywallRowPrice => 'Prix';

  @override
  String get paywallRowRenews => 'Renouvellement';

  @override
  String get paywallRowTrial => 'Essai gratuit';

  @override
  String get paywallRowCancel => 'Résiliation';

  @override
  String paywallPriceValue(String premium, String family, String lifetime) {
    return 'Plus mensuel $premium/mois\nPlus Famille $family/mois\nPlus à vie $lifetime, paiement unique';
  }

  @override
  String paywallChargedTo(String store) {
    return 'Débité sur votre compte $store.';
  }

  @override
  String get paywallRenewsAuto =>
      'Plus mensuel et Plus Famille se renouvellent automatiquement au même prix jusqu\'à résiliation. Plus à vie ne se renouvelle pas.';

  @override
  String paywallRenewsOn(String date) {
    return 'Votre forfait se renouvelle le $date.';
  }

  @override
  String paywallTrialOffered(int days, String price) {
    return 'Essai gratuit de Plus mensuel pendant $days jours, puis $price/mois sauf résiliation au moins 24 h avant la fin.';
  }

  @override
  String get paywallTrialGeneric =>
      'Si un essai est proposé, le prix du forfait est facturé à la fin, sauf résiliation au moins 24 h avant.';

  @override
  String get paywallCancelApple =>
      'À tout moment dans Réglages › votre nom › Abonnements. L\'accès reste actif jusqu\'à la fin de la période payée.';

  @override
  String get paywallCancelGoogle =>
      'À tout moment dans Google Play › Paiements et abonnements › Abonnements. L\'accès reste actif jusqu\'à la fin de la période payée.';

  @override
  String get paywallFreeStays =>
      'Les fonctions gratuites restent disponibles sans abonnement ou après résiliation.';

  @override
  String get paywallManage => 'Gérer l\'abonnement';

  @override
  String get paywallTerms => 'Conditions d\'utilisation';

  @override
  String get paywallPrivacy => 'Politique de confidentialité';

  @override
  String get reportReasonHarassment => 'Harcèlement ou intimidation';

  @override
  String get reportReasonSpam => 'Spam ou arnaque';

  @override
  String get reportReasonHate => 'Discours haineux';

  @override
  String get reportReasonCopyright => 'Atteinte au droit d\'auteur';

  @override
  String get reportReasonCopyrightHint =>
      'Quelqu\'un a publié votre œuvre sans autorisation';

  @override
  String get reportReasonOther => 'Autre chose';

  @override
  String get settingsCopyright => 'Droit d\'auteur et retrait';

  @override
  String get cpTitle => 'Droit d\'auteur et retrait';

  @override
  String get cpIntro =>
      'Si un contenu sur LingAfriq utilise votre œuvre sans autorisation, signalez-le. Chaque notification est examinée par une personne.';

  @override
  String get cpHowTitle => 'Comment ça marche';

  @override
  String get cpStep1 =>
      'Vous envoyez une notification avec les informations ci-dessous.';

  @override
  String get cpStep2 =>
      'Nous retirons ou masquons rapidement le contenu et prévenons la personne qui l\'a publié.';

  @override
  String get cpStep3 =>
      'La personne peut envoyer une contre-notification en cas d\'erreur. Sauf action en justice, le contenu peut revenir après 10 à 14 jours ouvrés.';

  @override
  String get cpRepeatTitle => 'Récidivistes';

  @override
  String get cpRepeatBody =>
      'Les comptes ayant 3 notifications confirmées sont fermés. Les notifications ou contre-notifications mensongères peuvent engager votre responsabilité.';

  @override
  String get cpAgentTitle => 'Agent désigné pour le droit d\'auteur';

  @override
  String get cpAgentPending =>
      'Enregistrement de l\'agent en cours. En attendant, utilisez ce formulaire.';

  @override
  String get cpKindNotice => 'Signaler';

  @override
  String get cpKindCounter => 'Contre-notification';

  @override
  String get cpFormTitle => 'Votre notification';

  @override
  String get cpFieldTarget => 'Identifiant ou lien du contenu sur LingAfriq';

  @override
  String get cpFieldWork => 'Décrivez votre œuvre originale';

  @override
  String get cpFieldWorkCounter => 'Décrivez le contenu retiré';

  @override
  String get cpFieldWorkHelp =>
      'Par exemple : titre, lieu de première publication et lien.';

  @override
  String get cpFieldName => 'Nom légal complet';

  @override
  String get cpFieldEmail => 'E-mail pour notre réponse';

  @override
  String get cpFieldSignature => 'Signature : saisissez votre nom complet';

  @override
  String get cpStatementsTitle => 'Déclarations';

  @override
  String get cpStmtGoodFaith =>
      'Je crois de bonne foi que cette utilisation n\'est autorisée ni par le titulaire, ni par son agent, ni par la loi.';

  @override
  String get cpStmtAccurate =>
      'Cette notification est exacte et, sous peine de parjure, je suis le titulaire ou autorisé à agir en son nom.';

  @override
  String get cpStmtMistake =>
      'Sous peine de parjure, je crois que le contenu a été retiré par erreur ou mauvaise identification.';

  @override
  String get cpStmtJurisdiction =>
      'J\'accepte la compétence du tribunal compétent et la signification par le plaignant.';

  @override
  String get cpRequired => 'Obligatoire';

  @override
  String get cpEmailInvalid => 'Saisissez un e-mail valide';

  @override
  String get cpWorkTooShort => 'Ajoutez un peu plus de détails';

  @override
  String get cpStatementsMissing =>
      'Cochez les deux déclarations pour continuer';

  @override
  String get cpSend => 'Envoyer la notification';

  @override
  String get cpSending => 'Envoi…';

  @override
  String get cpErrorTitle => 'Impossible d\'envoyer votre notification';

  @override
  String get cpErrorBody =>
      'Vérifiez votre connexion et réessayez. Votre saisie est conservée.';

  @override
  String get cpRetry => 'Réessayer';

  @override
  String get cpSuccessTitle => 'Notification reçue';

  @override
  String cpSuccessBody(String reference) {
    return 'Une personne l\'examinera et vous écrira. Conservez cette référence : $reference';
  }

  @override
  String get cpDone => 'Terminé';

  @override
  String get reportReasonTitle => 'Pourquoi signalez-vous ce contenu ?';

  @override
  String get settingsSecAppearance => 'Apparence';

  @override
  String get settingsSecNotifications => 'Notifications';

  @override
  String get settingsSecAudio => 'Audio';

  @override
  String get settingsSecSecurity => 'Sécurité';

  @override
  String get settingsSecAccount => 'Compte';

  @override
  String get settingsSecLearning => 'Apprentissage';

  @override
  String get settingsSecOffline => 'Hors ligne et synchronisation';

  @override
  String get settingsSecAbout => 'À propos';

  @override
  String get settingsDarkMode => 'Mode sombre';

  @override
  String get settingsDarkModeSub => 'Basculer entre thème clair et sombre';

  @override
  String get settingsPush => 'Notifications push';

  @override
  String get settingsPushSub => 'Recevoir des notifications push';

  @override
  String get settingsDailyReminders => 'Rappels quotidiens';

  @override
  String get settingsDailyRemindersSub =>
      'Un rappel pour pratiquer chaque jour';

  @override
  String get settingsSoundEffects => 'Effets sonores';

  @override
  String get settingsSoundEffectsSub =>
      'Jouer des effets sonores pendant les leçons';

  @override
  String get settingsVoiceStyles => 'Styles de voix du tuteur';

  @override
  String get settingsVoiceStylesSub =>
      'Voix synthétiques non identifiantes (facultatif)';

  @override
  String get settingsAppLanguage => 'Langue de l\'application';

  @override
  String get settingsBiometric => 'Connexion biométrique';

  @override
  String get settingsBiometricSub =>
      'Utilisez la biométrie pour vous connecter rapidement';

  @override
  String get settingsEncryptCache => 'Chiffrer les données en cache';

  @override
  String get settingsEncryptCacheSub =>
      'Chiffrer les données sensibles stockées sur cet appareil';

  @override
  String get settingsEditProfile => 'Modifier le profil';

  @override
  String get settingsEditProfileSub =>
      'Mettre à jour vos informations personnelles';

  @override
  String get settingsChangePassword => 'Changer le mot de passe';

  @override
  String get settingsChangePasswordSub =>
      'Mettre à jour le mot de passe du compte';

  @override
  String get settingsPrivacy => 'Paramètres de confidentialité';

  @override
  String get settingsPrivacySub => 'Gérer vos préférences de confidentialité';

  @override
  String get settingsMentorReports => 'Signalements des micro-mentors';

  @override
  String get settingsMentorReportsSub => 'Examiner les signalements (équipe)';

  @override
  String get settingsGoals => 'Objectifs d\'apprentissage';

  @override
  String get settingsGoalsSub => 'Définir vos objectifs quotidiens';

  @override
  String get settingsStudyReminders => 'Rappels d\'étude';

  @override
  String get settingsStudyRemindersSub => 'Choisir quand recevoir un rappel';

  @override
  String get settingsSync => 'Paramètres de synchronisation';

  @override
  String get settingsSyncSub => 'Choisir ce qui est synchronisé';

  @override
  String get settingsCache => 'Gestion du cache';

  @override
  String get settingsCacheSub => 'Voir et gérer les données en cache';

  @override
  String get settingsDownloads => 'Téléchargements';

  @override
  String get settingsDownloadsSub => 'Taille des unités, Wi-Fi et suppression';

  @override
  String get settingsAppVersion => 'Version de l\'application';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get settingsPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get settingsHelp => 'Aide et assistance';

  @override
  String get settingsLogoutConfirm => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get settingsFeaturesGuide => 'Guide des fonctionnalités';

  @override
  String get settingsGamesTour => 'Fonctionnement des jeux';

  @override
  String get lowBandwidthTitle => 'Faible bande passante';

  @override
  String get lowBandwidthAutoOn =>
      'Activé car l\'économiseur de données est activé';

  @override
  String get lowBandwidthManualOn =>
      'Activé jusqu\'à ce que vous le désactiviez';

  @override
  String get lowBandwidthOff => 'Désactivé';

  @override
  String get lessonExit => 'Quitter la leçon';

  @override
  String get lessonQuitTitle => 'Quitter cette leçon ?';

  @override
  String get lessonQuitBody =>
      'Tu t\'en sors bien. Encore quelques minutes et cette leçon est finie.';

  @override
  String get lessonKeepLearning => 'Continuer à apprendre';

  @override
  String get lessonEndSession => 'Arrêter la leçon';

  @override
  String get lessonPreparing => 'Préparation de ta leçon';

  @override
  String get lessonLoadFailedTitle => 'On réessaie';

  @override
  String get lessonRetry => 'Réessayer';

  @override
  String lessonProgressLabel(int current, int total, int percent) {
    return 'Progression de la leçon. Section $current sur $total. $percent pour cent terminé.';
  }

  @override
  String lessonSectionLabel(int current, int total) {
    return 'Section $current sur $total';
  }

  @override
  String get lessonContinueNext => 'Passer à la section suivante';

  @override
  String pointsCount(int count) {
    return '$count points';
  }

  @override
  String lessonQuitRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count sections',
      one: 'Plus qu\'une section',
    );
    return '$_temp0';
  }

  @override
  String get homeSearchLanguagesLabel => 'Rechercher des langues';

  @override
  String get homeSearchLanguagesAction => 'Rechercher des langues';

  @override
  String get homeOpenMenu => 'Ouvrir le menu';

  @override
  String get homeMenu => 'Menu';

  @override
  String get homeFeaturedLanguages => 'Langues à la une';

  @override
  String get homeNoLanguagesTitle => 'Pas encore de langues';

  @override
  String get homeNoLanguagesBody =>
      'Nous ajoutons encore des langues pour ta région. Fais une recherche pour voir ce qui est disponible, ou reviens bientôt.';

  @override
  String homeComingSoonSnack(String name) {
    return '$name arrive bientôt. On peaufine les derniers détails.';
  }

  @override
  String get homeOfflineTitle => 'Tu es hors ligne';

  @override
  String get homeOfflineBody =>
      'Vérifie ta connexion. Nous rechargerons tes langues dès ton retour en ligne.';

  @override
  String get homeTryAgain => 'Réessayer';

  @override
  String get homeLoadingLanguages => 'Chargement de tes langues...';

  @override
  String get homeComingSoon => 'Bientôt disponible';

  @override
  String homePercentComplete(int percent) {
    return '$percent % terminé';
  }

  @override
  String get homeStartLearning => 'Commencer';

  @override
  String homeCardLocked(String name) {
    return 'Carte de langue $name, bientôt disponible, pas encore accessible';
  }

  @override
  String homeCardProgress(String name, int percent) {
    return 'Carte de langue $name, $percent % terminé';
  }

  @override
  String homeCardStart(String name) {
    return 'Carte de langue $name, commencer';
  }

  @override
  String homeFlag(String name) {
    return 'Image $name';
  }

  @override
  String get homeGuardianTitle => 'En attente d\'un tuteur';

  @override
  String get homeGuardianBody =>
      'Les leçons sont ouvertes. Le chat, le Village et les achats restent en pause jusqu\'à l\'accord d\'un tuteur.';

  @override
  String get homeGuardianLabel =>
      'En attente d\'un tuteur. Les leçons sont ouvertes, mais le chat, le Village et les achats restent en pause jusqu\'à son accord.';

  @override
  String homeWelcomeBack(String name) {
    return 'Bon retour, $name';
  }

  @override
  String get homeLearner => 'Apprenant';

  @override
  String get homeStreakNone =>
      'Choisis une langue et lance ta série aujourd\'hui.';

  @override
  String get homeStreakOne =>
      'Premier jour : garde ta série en vie aujourd\'hui.';

  @override
  String homeStreakMany(int count) {
    return 'Tu es sur une série de $count jours, continue !';
  }

  @override
  String homeStreakBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String homeStreakSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Série de $count jours',
      one: 'Série de 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyGoals => 'Objectifs du jour';

  @override
  String homeGoalRing(int percent) {
    return 'Objectif du jour : $percent %';
  }

  @override
  String get homeGoalCaption => 'aujourd\'hui';

  @override
  String homeWordOfDay(String word, String language) {
    return 'Mot du jour : $word, « bienvenue » en $language';
  }

  @override
  String get homeLangHausa => 'haoussa';

  @override
  String get homeLangPidgin => 'pidgin';

  @override
  String get homeLangSwahili => 'swahili';

  @override
  String get homeLangYoruba => 'yoruba';

  @override
  String get homeLangZulu => 'zoulou';

  @override
  String get homeLangIgbo => 'igbo';

  @override
  String homeContinueTitle(String name) {
    return 'Continuer : $name';
  }

  @override
  String homeContinueLabel(String name, int percent) {
    return 'Continuer : $name, $percent % terminé';
  }

  @override
  String get homeErrorTitle => 'Impossible de charger tes langues';

  @override
  String get homeErrorBody =>
      'Le problème vient de nous. Ta progression est sauvegardée : réessaie dans un instant.';

  @override
  String get homeKidsTitle => 'Mode enfant activé';

  @override
  String get homeKidsBody =>
      'Toutes les leçons sont ouvertes. Le chat, le Village et les achats sont désactivés.';

  @override
  String get homeKidsLabel =>
      'Mode enfant activé. Toutes les leçons sont ouvertes. Le chat, le Village et les achats sont désactivés.';

  @override
  String get lessonNewPhrase => 'Nouvelle expression';

  @override
  String get lessonExampleLabel => 'Exemple';

  @override
  String get lessonListen => 'Écouter';

  @override
  String get lessonListenSlowly => 'Écouter lentement';

  @override
  String get lessonTutorialAudio => 'Audio de la leçon';

  @override
  String get lessonTutorialVideo => 'Vidéo de la leçon';

  @override
  String lessonQuestionOf(int current, int total) {
    return 'Question $current sur $total';
  }

  @override
  String lessonQuestionProgress(int current, int total, int percent) {
    return 'Question $current sur $total. $percent pour cent terminé.';
  }

  @override
  String get lessonPrevious => 'Précédent';

  @override
  String get lessonPreviousQuestion => 'Question précédente';

  @override
  String get lessonCheck => 'Vérifier';

  @override
  String get lessonCheckAnswer => 'Vérifier la réponse';

  @override
  String get lessonNext => 'Suivant';

  @override
  String get lessonNextQuestion => 'Question suivante';

  @override
  String get lessonFinish => 'Terminer';

  @override
  String get lessonFinishQuiz => 'Terminer le quiz';

  @override
  String get lessonPickFirst =>
      'Choisis d\'abord une réponse, puis on vérifie ensemble.';

  @override
  String get lessonCorrectTitle => 'Bravo !';

  @override
  String get lessonCorrectBody => 'C\'est juste. Continue comme ça.';

  @override
  String get lessonIncorrectTitle => 'Pas tout à fait';

  @override
  String lessonCorrectAnswer(String answer) {
    return 'Bonne réponse : $answer';
  }

  @override
  String lessonOptionLabel(String letter, String text) {
    return 'Réponse $letter : $text.';
  }

  @override
  String get lessonOptionSelected => 'Sélectionnée';

  @override
  String lessonQuestionLabel(String question) {
    return 'Question. $question';
  }

  @override
  String lessonHintLabel(String hint) {
    return 'Indice : $hint';
  }

  @override
  String get lessonFunFact => 'Le saviez-vous ?';

  @override
  String get lessonNotReadyTitle => 'Cette partie n\'est pas encore prête';

  @override
  String get lessonNotReadyBody =>
      'Nous préparons encore ces questions. Reviens dans un instant.';

  @override
  String get lessonLoadFailedBody =>
      'Vérifie ta connexion et réessaie. Ta progression est sauvegardée.';

  @override
  String lessonAvatarLabel(String points) {
    return 'Ton profil, $points';
  }

  @override
  String get lcMsgGreat => 'Ta confiance à l\'oral grandit vraiment.';

  @override
  String get lcMsgGood => 'Cette leçon t\'a fait avancer. Bravo.';

  @override
  String get lcMsgSteady => 'Chaque séance renforce ta mémoire. Continue.';

  @override
  String get lcMsgReview =>
      'Une petite révision la prochaine fois va tout ancrer.';

  @override
  String get lcMsgNoQuiz =>
      'Tu as découvert de nouvelles phrases. Elles reviendront dans ton prochain quiz.';

  @override
  String get lcStatXp => 'XP gagnés';

  @override
  String get lcStatAccuracy => 'Précision';

  @override
  String get lcStatTime => 'Temps';

  @override
  String get lcNoQuizValue => 'Sans quiz';

  @override
  String lcPercent(int value) {
    return '$value %';
  }

  @override
  String lcTimeMinSec(int m, int s) {
    return '$m min $s s';
  }

  @override
  String lcTimeSec(int s) {
    return '$s s';
  }

  @override
  String lcBestRun(int count) {
    return 'Meilleure série : $count d\'affilée';
  }

  @override
  String lcComboBonus(int xp) {
    return 'Bonus combo +$xp XP';
  }

  @override
  String get lcContinue => 'Continuer';

  @override
  String get lcShare => 'Partager';

  @override
  String get lcContinueA11y => 'Passer à la leçon suivante';

  @override
  String get lcShareA11y => 'Partager ton résultat';

  @override
  String get lcOffline =>
      'Tu es hors ligne. Ta progression est enregistrée sur ce téléphone ; le partage reviendra à la reconnexion.';

  @override
  String lcSummaryA11y(int xp, String accuracy, String time) {
    return 'Leçon terminée. $xp XP gagnés. Précision $accuracy. Temps $time.';
  }

  @override
  String get lcHeroA11y => 'Amara et Kofi applaudissent';

  @override
  String get profOverview => 'Aperçu';

  @override
  String get profAccount => 'Compte';

  @override
  String get profWallet => 'Portefeuille';

  @override
  String profStreakDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get profStreakLabel => 'Série de jours';

  @override
  String get profStreakZero => 'Commence aujourd\'hui';

  @override
  String profXpValue(int count) {
    return '$count XP';
  }

  @override
  String get profXpLabel => 'XP au total';

  @override
  String profRankValue(int rank) {
    return 'n° $rank';
  }

  @override
  String get profRankLabel => 'Classement mondial';

  @override
  String get profRankNone => 'Pas encore classé';

  @override
  String get profLevelLabel => 'Niveau';

  @override
  String get profLevelNone => 'Débutant';

  @override
  String get profPrivateValue => 'Privé';

  @override
  String get profPrivateHint =>
      'Ton profil est privé : ton classement reste caché aux autres.';

  @override
  String profLearning(String language) {
    return 'Apprend le $language';
  }

  @override
  String get profEdit => 'Modifier le profil';

  @override
  String get profChangePassword => 'Changer le mot de passe';

  @override
  String get profFeedback => 'Donne-nous ton avis';

  @override
  String get profAbout => 'Qui sommes-nous';

  @override
  String get profPolicy => 'Confidentialité et conditions';

  @override
  String get profDelete => 'Supprimer ton compte';

  @override
  String get profDeleted => 'Compte supprimé';

  @override
  String get profLoading => 'Chargement de ton profil…';

  @override
  String get profErrorTitle => 'Impossible de charger ton profil';

  @override
  String get profErrorBody =>
      'Vérifie ta connexion et réessaie. Rien de ce que tu as appris n\'est perdu.';

  @override
  String get profRetry => 'Réessayer';

  @override
  String get profOffline => 'Tu es hors ligne. Voici ton profil enregistré.';

  @override
  String get profNgwenya => 'Ngwenya';

  @override
  String get profCowries => 'Cauris';

  @override
  String get profBeads => 'Perles';

  @override
  String get profOpenLeaderboard => 'Ouvrir le classement';

  @override
  String get pgTitle => 'Ta progression';

  @override
  String get pgThisWeek => 'Cette semaine';

  @override
  String pgMinutes(int count) {
    return '$count min';
  }

  @override
  String pgVsUp(int count) {
    return '$count min de plus que la semaine dernière';
  }

  @override
  String pgVsDown(int count) {
    return '$count min de moins que la semaine dernière';
  }

  @override
  String get pgVsSame => 'Comme la semaine dernière';

  @override
  String get pgWordsLearned => 'Mots appris';

  @override
  String get pgKnownWords => 'Mots connus';

  @override
  String get pgListening => 'Écoute';

  @override
  String get pgSpeaking => 'Expression orale';

  @override
  String pgHours(String value) {
    return '$value h';
  }

  @override
  String get pgDaily => 'Minutes par jour';

  @override
  String get pgCalendar => '4 dernières semaines';

  @override
  String pgActiveDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours actifs',
      one: '1 jour actif',
      zero: 'Aucun jour actif pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get pgActivities => 'Temps par activité';

  @override
  String get pgActLessons => 'Leçons';

  @override
  String get pgActQuizzes => 'Quiz';

  @override
  String get pgActGames => 'Jeux';

  @override
  String get pgActChat => 'Conversation';

  @override
  String get pgActStories => 'Histoires';

  @override
  String get pgActReading => 'Lecture';

  @override
  String get pgActWriting => 'Écriture';

  @override
  String get pgActOther => 'Autres exercices';

  @override
  String get pgOfflineCount => 'Les jours hors ligne comptent aussi.';

  @override
  String get pgOffline =>
      'Tu es hors ligne. Voici la progression enregistrée sur cet appareil.';

  @override
  String get pgEmptyTitle => 'Ta progression commence ici';

  @override
  String get pgEmptyBody =>
      'Termine une leçon : tes minutes, tes mots et tes jours actifs s\'afficheront ici.';

  @override
  String get pgLoading => 'Chargement de ta progression…';

  @override
  String get pgErrorTitle => 'Impossible de charger ta progression';

  @override
  String get pgErrorBody =>
      'Ta progression est en sécurité sur cet appareil. Réessaie dans un instant.';

  @override
  String get pgRetry => 'Réessayer';

  @override
  String get pgPrivate => 'Ta progression est privée. Toi seul peux la voir.';

  @override
  String pgDayA11y(String day, int count) {
    return '$day : $count minutes';
  }

  @override
  String pgCalA11y(String summary) {
    return 'Calendrier d\'activité : $summary';
  }

  @override
  String get pgOverviewTitle => 'Totaux';

  @override
  String get profTitle => 'Profil';

  @override
  String get profClose => 'Fermer';

  @override
  String get profThisWeek => 'Cette semaine';

  @override
  String get profSeeProgress => 'Voir toute la progression';

  @override
  String profDayA11y(String day, String status) {
    return '$day : $status';
  }

  @override
  String get profDayDone => 'pratiqué';

  @override
  String get profDayMissed => 'pas de pratique';

  @override
  String get profLanguages => 'Langues';

  @override
  String profLangProgress(String level, int percent) {
    return 'Niveau $level · $percent %';
  }

  @override
  String get profLangEmpty =>
      'Choisis une langue sur l\'accueil pour commencer.';

  @override
  String get profBadges => 'Succès';

  @override
  String profBadgesCount(int done, int total) {
    return '$done sur $total débloqués';
  }

  @override
  String get profViewAll => 'Tout voir';

  @override
  String profBadgeLocked(String name) {
    return '$name, verrouillé';
  }

  @override
  String get profShareTitle => 'Partage ta progression';

  @override
  String get profShareBody => 'Envoie une carte avec ta série et tes XP.';

  @override
  String get profShare => 'Partager';

  @override
  String profShareText(String language, int streak, int xp) {
    return 'J\'apprends le $language sur LingAfriq : $streak jours de série et $xp XP !';
  }

  @override
  String get profHelpLegal => 'Aide et mentions légales';

  @override
  String get profAboutApp => 'À propos de LingAfriq';

  @override
  String get profSecurity => 'Compte et sécurité';

  @override
  String get profTeenBadge => 'Profil privé';

  @override
  String get profTeenTitle => 'Ton profil reste privé';

  @override
  String get profTeenHidden =>
      'Ton classement et ton nom sont masqués des classements.';

  @override
  String get profTeenNoDm =>
      'Les adultes ne peuvent pas t\'envoyer de messages privés.';

  @override
  String get profTeenParent =>
      'Ton compte est lié à un parent ou tuteur qui a donné son accord.';

  @override
  String get pgClose => 'Fermer';

  @override
  String get pgStreakTitle => 'Série actuelle';

  @override
  String pgStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de série',
      one: '1 jour de série',
      zero: '0 jour de série',
    );
    return '$_temp0';
  }

  @override
  String pgNextGoal(int left, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Plus que $left jours avant ton objectif de $goal jours',
      one: 'Plus qu\'1 jour avant ton objectif de $goal jours',
    );
    return '$_temp0';
  }

  @override
  String pgMilestoneHit(int goal) {
    return 'Palier atteint ! $goal jours d\'affilée';
  }

  @override
  String get pgStreakStart =>
      'Entraîne-toi aujourd\'hui pour allumer ta série.';

  @override
  String get pgErrorSaved =>
      'Ta série et tes jours d\'entraînement ne sont pas affectés.';

  @override
  String get subTitle => 'LingAfriq Plus';

  @override
  String get subClose => 'Fermer';

  @override
  String get subPlusBadge => 'PLUS';

  @override
  String get subHeadline => 'Apprends plus vite avec des bonus en option';

  @override
  String get subFreeForever =>
      'Chaque leçon, jeu et histoire reste gratuit pour toujours. Plus ajoute seulement des bonus.';

  @override
  String get subOffline =>
      'Tu es hors ligne. L\'achat nécessite une connexion, mais toutes tes leçons fonctionnent.';

  @override
  String get subWhatYouGet => 'Ce que Plus ajoute';

  @override
  String get subBenefitOffline =>
      'Télécharge chaque unité pour apprendre hors ligne';

  @override
  String get subBenefitChat =>
      'Conversations d\'entraînement illimitées avec ton tuteur';

  @override
  String get subBenefitSpeaking =>
      'Scores détaillés de prononciation et de tons';

  @override
  String get subBenefitNoAds => 'Aucune publicité';

  @override
  String subYouHavePlus(String plan) {
    return 'Tu as $plan. Merci de soutenir les langues africaines !';
  }

  @override
  String get subChoosePlan => 'Choisis une formule';

  @override
  String get subPriceError =>
      'We couldn\'t load store prices. Retry to try again.';

  @override
  String get subPlanMonthly => 'Plus mensuel';

  @override
  String get subPlanMonthlyDetail =>
      'Facturé chaque mois. Résiliable à tout moment.';

  @override
  String get subPlanFamily => 'Plus Famille';

  @override
  String get subPlanFamilyDetail =>
      'Jusqu\'à 4 apprenants. Facturé chaque mois.';

  @override
  String get subPlanLifetime => 'Plus à vie';

  @override
  String get subPlanLifetimeDetail => 'Un seul paiement. Sans renouvellement.';

  @override
  String get subMostPopular => 'La plus choisie';

  @override
  String subPerMonth(String price) {
    return '$price / mois';
  }

  @override
  String subOnce(String price) {
    return '$price une fois';
  }

  @override
  String get subHowTrialWorks => 'Comment fonctionne ton essai gratuit';

  @override
  String get subStepToday => 'Aujourd\'hui';

  @override
  String get subStepTodayBody => 'Tous les bonus Plus débloqués.';

  @override
  String subStepDay(int day) {
    return 'Jour $day';
  }

  @override
  String get subStepRemindBody => 'On te prévient avant la fin de l\'essai.';

  @override
  String subStepChargeBody(String price) {
    return 'Tu es débité de $price sauf si tu résilies avant.';
  }

  @override
  String subStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Commencer l\'essai gratuit de $days jours',
      one: 'Commencer l\'essai gratuit de 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get subGetPlus => 'Prendre Plus mensuel';

  @override
  String get subGetFamily => 'Prendre Plus Famille';

  @override
  String get subGetLifetime => 'Prendre Plus à vie';

  @override
  String subFineTrial(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Gratuit $days jours, puis $price/mois. Résiliable à tout moment dans les réglages du store.',
      one:
          'Gratuit 1 jour, puis $price/mois. Résiliable à tout moment dans les réglages du store.',
    );
    return '$_temp0';
  }

  @override
  String subFineMonthly(String price) {
    return '$price/mois, renouvellement automatique. Résiliable à tout moment dans les réglages du store.';
  }

  @override
  String subFineOnce(String price) {
    return 'Un paiement unique de $price. Aucun renouvellement.';
  }

  @override
  String get subKeepFree => 'Continuer gratuitement';

  @override
  String get subRestore => 'Restaurer les achats';

  @override
  String get subRestored => 'Achats restaurés';

  @override
  String get subRestoreNone => 'Aucun achat à restaurer';

  @override
  String get subLoading => 'Chargement des formules';

  @override
  String get subParentTitle => 'Plus nécessite un adulte';

  @override
  String get subParentBody =>
      'Tout ce que tu apprends reste gratuit. Demande à un parent ou tuteur si tu veux les bonus Plus.';

  @override
  String get subAskParent => 'Un adulte est là';

  @override
  String get subGateTitle => 'Pour les adultes';

  @override
  String subGateQuestion(int a, int b) {
    return 'Combien font $a × $b ?';
  }

  @override
  String get subGateWrong => 'Ce n\'est pas ça. Réessaie.';

  @override
  String get subGateContinue => 'Continuer';

  @override
  String get subCancel => 'Annuler';

  @override
  String get lsTitle => 'Trouver une langue';

  @override
  String get lsAsk => 'Quelle langue veux-tu explorer aujourd\'hui ?';

  @override
  String get lsAskChild => 'Avec quelle langue on joue aujourd\'hui ?';

  @override
  String get lsHint => 'Chercher yoruba, swahili, zoulou…';

  @override
  String get lsContinue => 'Continuer';

  @override
  String get lsAll => 'Toutes les langues';

  @override
  String get lsSoon => 'Bientôt';

  @override
  String get lsNew => 'Commencer de zéro';

  @override
  String lsPercent(int p) {
    return '$p % fait';
  }

  @override
  String lsNoMatch(String q) {
    return 'Aucune langue ne correspond à « $q »';
  }

  @override
  String get lsNoMatchBody =>
      'Vérifie l\'orthographe ou essaie le nom de la langue dans cette langue.';

  @override
  String get lsClear => 'Effacer la recherche';

  @override
  String get lsEmptyTitle => 'Pas encore de langues';

  @override
  String get lsEmptyBody => 'De nouveaux cours arrivent. Reviens bientôt.';

  @override
  String get lsOfflineTitle => 'Tu es hors ligne';

  @override
  String get lsOfflineBody =>
      'Connecte-toi à Internet pour voir toutes les langues.';

  @override
  String get lsErrorTitle => 'Impossible de charger les langues';

  @override
  String get lsErrorBody =>
      'Ta progression est en sécurité. Réessaie dans un instant.';

  @override
  String get lsRetry => 'Réessayer';

  @override
  String get lsBack => 'Retour';

  @override
  String get lsLoading => 'Chargement des langues';

  @override
  String get lbTitle => 'Classement';

  @override
  String get lbBack => 'Retour';

  @override
  String get lbGlobal => 'Mondial';

  @override
  String get lbTribe => 'Ma tribu';

  @override
  String get lbCountry => 'Mon pays';

  @override
  String get lbWeek => 'Cette semaine';

  @override
  String get lbLeader => 'En tête cette semaine';

  @override
  String get lbColRank => 'RANG';

  @override
  String get lbColLearner => 'APPRENANT';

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
      other: 'Série de $days jours',
      one: 'Série de 1 jour',
      zero: 'Série de 0 jour',
    );
    return '$_temp0';
  }

  @override
  String lbUp(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Gagne $n places',
      one: 'Gagne 1 place',
    );
    return '$_temp0';
  }

  @override
  String lbDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Perd $n places',
      one: 'Perd 1 place',
    );
    return '$_temp0';
  }

  @override
  String lbRankN(int n) {
    return 'Rang $n';
  }

  @override
  String get lbYou => 'Toi';

  @override
  String lbYourRank(int n) {
    return 'Ton rang : n° $n';
  }

  @override
  String get lbUnranked =>
      'Termine une leçon pour rejoindre le classement de la semaine';

  @override
  String get lbFriendly =>
      'Tout le monde repart à zéro chaque lundi. C\'est la pratique qui compte, pas la vitesse.';

  @override
  String lbLearner(int n) {
    return 'Apprenant $n';
  }

  @override
  String get lbMinorTeen =>
      'Ton profil est privé : les autres te voient comme « Apprenant », jamais ton nom.';

  @override
  String get lbMinorChild =>
      'Les noms sont cachés pour la sécurité de tous. Tu vois quand même tes progrès !';

  @override
  String get lbNoTribeTitle => 'Choisis d\'abord une tribu';

  @override
  String get lbNoTribeBody =>
      'Rejoins une tribu pour voir comment ton groupe s\'en sort cette semaine.';

  @override
  String get lbPickTribe => 'Choisir une tribu';

  @override
  String get lbNoCountryTitle => 'Ajoute ton pays';

  @override
  String get lbNoCountryBody =>
      'Indique ton pays dans ton profil pour voir les apprenants près de toi.';

  @override
  String get lbEmptyTitle => 'Pas encore de classement cette semaine';

  @override
  String get lbEmptyBody => 'Termine une leçon et tu pourrais être premier.';

  @override
  String get lbErrorTitle => 'Impossible de charger le classement';

  @override
  String get lbErrorBody =>
      'Tes XP sont en sécurité. Réessaie dans un instant.';

  @override
  String get lbOfflineTitle => 'Tu es hors ligne';

  @override
  String get lbOfflineBody =>
      'Le classement se met à jour une fois en ligne. Les leçons faites hors ligne comptent.';

  @override
  String get lbRetry => 'Réessayer';

  @override
  String get lbLoading => 'Chargement du classement';

  @override
  String get lbMore => 'Chargement';

  @override
  String get rmTitle => 'Rappels d\'étude';

  @override
  String get rmBack => 'Retour';

  @override
  String get rmPreviewApp => 'LingAfriq · maintenant';

  @override
  String get rmPreviewBody => 'Ẹ kú àárọ̀ ! 5 minutes de yoruba ?';

  @override
  String get rmPreviewOff =>
      'Les rappels sont coupés. Active-les pour un petit rappel par jour.';

  @override
  String get rmMaster => 'Rappel quotidien';

  @override
  String get rmMasterSub => 'Un par jour maximum, jamais la nuit.';

  @override
  String get rmWhen => 'Quand te le rappeler ?';

  @override
  String get rmMorning => 'Matin';

  @override
  String get rmLunch => 'Midi';

  @override
  String get rmEvening => 'Soir';

  @override
  String get rmCustom => 'Autre heure';

  @override
  String rmQuiet(String start, String end) {
    return 'Rien n\'est envoyé pendant les heures calmes ($start–$end).';
  }

  @override
  String rmQuietClash(String time) {
    return 'C\'est pendant les heures calmes, donc on l\'a réglé sur $time.';
  }

  @override
  String get rmTimezone => 'Fuseau horaire';

  @override
  String get rmUseDevice => 'Celui du téléphone';

  @override
  String get rmAbout => 'Ce qu\'on te rappelle';

  @override
  String get rmGoal => 'Objectif du jour';

  @override
  String get rmGoalSub =>
      'Un petit coup de pouce pour finir l\'objectif du jour.';

  @override
  String get rmRhythm => 'Étapes de pratique';

  @override
  String get rmRhythmSub => 'On fête tes étapes. Jamais de culpabilisation.';

  @override
  String get rmSync => 'Enregistré sur ton compte, même après réinstallation.';

  @override
  String get rmBlockedTitle => 'Notifications bloquées';

  @override
  String get rmBlockedBody =>
      'Ton téléphone bloque LingAfriq. Autorise les notifications dans Réglages.';

  @override
  String get rmOpenSettings => 'Ouvrir Réglages';

  @override
  String get rmOffline =>
      'Hors ligne. Les changements sont gardés sur ce téléphone et synchronisés plus tard.';

  @override
  String get rmCheckError =>
      'Impossible de vérifier l\'autorisation des notifications.';

  @override
  String get rmRetry => 'Réessayer';

  @override
  String get rmLoading => 'Vérification des notifications';

  @override
  String get rmChild =>
      'Les rappels des jeunes n\'arrivent jamais la nuit, et un adulte peut les couper à tout moment.';

  @override
  String get rmMasterA11y => 'Interrupteur principal des rappels d\'étude';

  @override
  String get gmTitle => 'Jeux';

  @override
  String get gmBack => 'Retour';

  @override
  String get gmWelcome => 'Bienvenue dans ton espace de jeu.';

  @override
  String gmWelcomeSub(String language) {
    return 'Chaque jeu fait pratiquer le $language.';
  }

  @override
  String get gmLanguage => 'Langue pratiquée';

  @override
  String get gmFeatured => 'Le choix du jour';

  @override
  String get gmPlay => 'Jouer';

  @override
  String get gmCore => 'Essentiels';

  @override
  String get gmCultural => 'Culturels';

  @override
  String gmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jeux',
      one: '1 jeu',
    );
    return '$_temp0';
  }

  @override
  String get gmCatAll => 'Tous';

  @override
  String get gmCatVocabulary => 'Vocabulaire';

  @override
  String get gmCatGrammar => 'Grammaire';

  @override
  String get gmCatPronunciation => 'Prononciation';

  @override
  String get gmCatCultural => 'Culture';

  @override
  String get gmCatTraditional => 'Traditionnels';

  @override
  String get gmEmpty => 'Pas encore de jeux ici.';

  @override
  String get gmShowAll => 'Voir tous les jeux';

  @override
  String get gmOffline =>
      'Hors ligne : voici les jeux enregistrés sur ce téléphone.';

  @override
  String get gmSyncing => 'Recherche de nouveaux jeux';

  @override
  String get gmOpening => 'Ouverture du jeu…';

  @override
  String get gmLoadError => 'Ce jeu n\'a pas pu se charger.';

  @override
  String get gmRule1 => 'Apprends en t\'amusant avec ce mode de jeu.';

  @override
  String get gmRule2 => 'Vise la précision d\'abord, puis la vitesse.';

  @override
  String gmPlayA11y(String name, String category, String description) {
    return '$name, $category. $description';
  }

  @override
  String get peTitle => 'Modifier le profil';

  @override
  String get peBack => 'Retour';

  @override
  String get peAvatarEdit => 'Modifier l\'avatar';

  @override
  String get peAvatarHint => 'Fais un avatar qui te ressemble, ou pas du tout.';

  @override
  String get peAbout => 'À propos de toi';

  @override
  String get peFirst => 'Prénom';

  @override
  String get peLast => 'Nom';

  @override
  String peRequired(String field) {
    return 'Merci d\'indiquer ton $field.';
  }

  @override
  String get peHandle => 'Pseudo';

  @override
  String get peHandleNone => 'Choisis un pseudo pour que tes amis te trouvent';

  @override
  String get peHandleEdit => 'Changer de pseudo';

  @override
  String get peCountry => 'Pays';

  @override
  String get peCountryLocked =>
      'Défini à l\'inscription. Contacte le support pour le changer.';

  @override
  String get peEmail => 'E-mail';

  @override
  String get peSave => 'Enregistrer';

  @override
  String get peSaving => 'Enregistrement…';

  @override
  String get peSaved => 'Profil enregistré';

  @override
  String get peSaveError =>
      'Échec de l\'enregistrement. Tes changements sont conservés : réessaie.';

  @override
  String get peMinorTip =>
      'Astuce : choisis un surnom comme pseudo, pas ton nom complet.';

  @override
  String get peDanger => 'Compte';

  @override
  String get peDelete => 'Supprimer le compte';

  @override
  String get peDeleteSub =>
      'Supprime définitivement ta progression. Irréversible.';

  @override
  String get peDeleteError => 'Impossible de supprimer ton compte. Réessaie.';

  @override
  String get peLoading => 'Chargement du profil';

  @override
  String get dgTitle => 'Objectifs du jour';

  @override
  String dgStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Série de $n jours',
      one: 'Série de 1 jour',
      zero: 'Série de 0 jour',
    );
    return '$_temp0';
  }

  @override
  String get dgStreakOn =>
      'Continuez — pratiquez aujourd\'hui pour ajouter un jour.';

  @override
  String get dgStreakZero =>
      'Terminez un objectif aujourd\'hui pour lancer une série.';

  @override
  String dgRing(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done objectifs atteints sur $total',
      one: '$done objectif atteint sur $total',
    );
    return '$_temp0';
  }

  @override
  String get dgToday => 'Aujourd\'hui';

  @override
  String get dgLessons => 'Terminer des leçons';

  @override
  String get dgQuizzes => 'Faire des quiz';

  @override
  String get dgGames => 'Jouer à des jeux';

  @override
  String get dgChat => 'Discuter avec Polie';

  @override
  String get dgWords => 'Apprendre des mots';

  @override
  String get dgGoal => 'Objectif';

  @override
  String dgCount(int current, int target) {
    return '$current sur $target';
  }

  @override
  String dgMinutes(int current, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$current sur $target min',
    );
    return '$_temp0';
  }

  @override
  String get dgDone => 'Fait';

  @override
  String get dgStart => 'Commencer';

  @override
  String get dgAllDone =>
      'Tous les objectifs du jour sont atteints. À demain !';

  @override
  String get dgEmptyTitle => 'Pas encore d\'objectifs aujourd\'hui';

  @override
  String get dgEmptyBody =>
      'Tirez vers le bas ou touchez Actualiser pour définir les objectifs.';

  @override
  String get dgRefresh => 'Actualiser';

  @override
  String get dgSyncing => 'Synchronisation de votre progression…';

  @override
  String get dgError =>
      'Synchronisation impossible. Progression enregistrée sur cet appareil affichée.';

  @override
  String get dgRetry => 'Réessayer';

  @override
  String get dgPickLessons => 'Choisissez une langue pour les leçons';

  @override
  String get dgPickQuiz => 'Choisissez une langue pour le quiz';

  @override
  String get dgLangError => 'Impossible de charger les langues.';

  @override
  String dgGoalA11y(String title, String progress, String status) {
    return '$title, $progress, $status';
  }

  @override
  String get gmNameWordMatchAudio => 'Mots à l\'écoute';

  @override
  String get gmDescWordMatchAudio => 'Associe les mots à l\'audio';

  @override
  String get gmNamePronunciationDuel => 'Duel de prononciation';

  @override
  String get gmDescPronunciationDuel => 'Maîtrise la prononciation';

  @override
  String get gmNameSpeedRoundRemix => 'Course éclair';

  @override
  String get gmDescSpeedRoundRemix => 'Vocabulaire à toute vitesse';

  @override
  String get gmNameStoryBuilder => 'Atelier d\'histoires';

  @override
  String get gmDescStoryBuilder => 'Construis des histoires';

  @override
  String get gmNameRoleplayAdventure => 'Aventure jeu de rôle';

  @override
  String get gmDescRoleplayAdventure => 'Conversations interactives';

  @override
  String get gmNameGrammarDetective => 'Détective de grammaire';

  @override
  String get gmDescGrammarDetective => 'Résous des énigmes de grammaire';

  @override
  String get gmNameListenAndSketch => 'Écoute et dessine';

  @override
  String get gmDescListenAndSketch => 'Dessine ce que tu entends';

  @override
  String get gmNamePictureWordAssociation => 'Mots en images';

  @override
  String get gmDescPictureWordAssociation => 'Associe les mots aux images';

  @override
  String get gmNameMemoryMap => 'Carte mémoire';

  @override
  String get gmDescMemoryMap => 'Défi de mémoire';

  @override
  String get gmNameConversationRelay => 'Relais de conversation';

  @override
  String get gmDescConversationRelay => 'Enchaîne les conversations';

  @override
  String get gmNameGrammarJam => 'Jam de grammaire';

  @override
  String get gmDescGrammarJam => 'Jeu de rythme grammatical';

  @override
  String get gmNamePronunciationKaraoke => 'Karaoké de prononciation';

  @override
  String get gmDescPronunciationKaraoke => 'Chante et prononce';

  @override
  String get gmNameQuizChef => 'Chef du quiz';

  @override
  String get gmDescQuizChef => 'Cuisine tes réponses';

  @override
  String get gmNameToneTrainer => 'Entraîneur de tons';

  @override
  String get gmDescToneTrainer => 'Maîtrise les tons';

  @override
  String get gmNameScrabbleSprintArena => 'Sprint de mots';

  @override
  String get gmDescScrabbleSprintArena => 'Forme des mots sous pression';

  @override
  String get gmNameProverbUnlocker => 'Proverbes à débloquer';

  @override
  String get gmDescProverbUnlocker => 'Débloque la sagesse';

  @override
  String get gmNameDrumRhythmShadowing => 'Rythme du tambour';

  @override
  String get gmDescDrumRhythmShadowing => 'Suis le rythme';

  @override
  String get gmNameClanLineageStoryBuilder => 'Histoires de clan';

  @override
  String get gmDescClanLineageStoryBuilder => 'Raconte l\'histoire du clan';

  @override
  String get gmNameMarketBargainingSimulator => 'Marchandage au marché';

  @override
  String get gmDescMarketBargainingSimulator => 'Entraîne-toi à marchander';

  @override
  String get gmNameTaxiBusStopSurvival => 'Survie en taxi';

  @override
  String get gmDescTaxiBusStopSurvival => 'Déplace-toi en ville';

  @override
  String get gmNameFoodQuest => 'Quête culinaire';

  @override
  String get gmDescFoodQuest => 'Explore la cuisine';

  @override
  String get gmNameCallAndResponse => 'Appel et réponse';

  @override
  String get gmDescCallAndResponse => 'Formes traditionnelles';

  @override
  String get gmNameGreetingDiplomacyChallenge => 'Diplomatie des salutations';

  @override
  String get gmDescGreetingDiplomacyChallenge => 'Maîtrise les salutations';

  @override
  String get gmNameFolktaleReconstruction => 'Contes à reconstruire';

  @override
  String get gmDescFolktaleReconstruction => 'Reconstitue les histoires';

  @override
  String get gmNamePhraseSniper => 'Tireur de phrases';

  @override
  String get gmDescPhraseSniper => 'Vise les bonnes phrases';

  @override
  String get gmNameLiarLiar => 'Menteur, menteur';

  @override
  String get gmDescLiarLiar => 'Démêle le vrai du faux';

  @override
  String get gmNameVillageQuest => 'Quête du village';

  @override
  String get gmDescVillageQuest => 'Aventure au village';

  @override
  String get gmNameAccentDecodingPuzzle => 'Énigme des accents';

  @override
  String get gmDescAccentDecodingPuzzle => 'Décode les accents';

  @override
  String get gmNameFlashcardSafari => 'Safari de cartes';

  @override
  String get gmDescFlashcardSafari => 'Vocabulaire en safari';

  @override
  String get gmNameRapidTongueTwisterRace => 'Virelangues';

  @override
  String get gmDescRapidTongueTwisterRace => 'Maîtrise les virelangues';

  @override
  String get gmNameEmojiTranslator => 'Traducteur d\'emoji';

  @override
  String get gmDescEmojiTranslator => 'Traduis les emoji';

  @override
  String get gmNameRhythmTyping => 'Frappe en rythme';

  @override
  String get gmDescRhythmTyping => 'Tape en rythme';

  @override
  String get gmNameEldersBlessingsChallenge => 'Bénédictions des aînés';

  @override
  String get gmDescEldersBlessingsChallenge => 'Apprends les bénédictions';

  @override
  String get gmNameMultilingualRelayRace => 'Relais multilingue';

  @override
  String get gmDescMultilingualRelayRace => 'Relais des langues';

  @override
  String get gmNameCulturalEtiquetteScenarios => 'Savoir-vivre culturel';

  @override
  String get gmDescCulturalEtiquetteScenarios => 'Apprends les usages';

  @override
  String get gmNameDrumToWordMatching => 'Tambour et mots';

  @override
  String get gmDescDrumToWordMatching => 'Associe les rythmes du tambour';

  @override
  String get gmNameMarketMonopolyChallenge => 'Monopoly du marché';

  @override
  String get gmDescMarketMonopolyChallenge =>
      'Négociations stratégiques au marché';

  @override
  String get gmNameAyoMancala => 'Ayo (mancala)';

  @override
  String get gmDescAyoMancala =>
      'Jeu de plateau traditionnel avec du vocabulaire';

  @override
  String get gmNameSuweHopscotch => 'Suwe (marelle)';

  @override
  String get gmDescSuweHopscotch =>
      'Lance la pierre et suis les tons sur la grille';

  @override
  String get gmNameLudoLanguage => 'Ludo des langues';

  @override
  String get gmDescLudoLanguage => 'Ludo africain, chaque coup après un QCM';

  @override
  String get gmNameSnakesAndLaddersCultural => 'Serpents et échelles (culture)';

  @override
  String get gmDescSnakesAndLaddersCultural =>
      'Échelles de proverbes, serpents de corrections';

  @override
  String get gmNameWhotCardGame => 'Whot (cartes nigérianes)';

  @override
  String get gmDescWhotCardGame => 'Règles complètes du Whot, un mot par carte';

  @override
  String get gcTitle => 'Chat mondial';

  @override
  String get gcChannelGeneral => 'Général';

  @override
  String get gcChannels => 'Salons';

  @override
  String get gcSwitchChannel => 'Changer de salon';

  @override
  String get gcRefresh => 'Actualiser';

  @override
  String get gcFindUser => 'Trouver quelqu’un';

  @override
  String get gcMore => 'Plus';

  @override
  String get gcGuidelines => 'Règles de la communauté';

  @override
  String get gcMutedBlocked => 'Masqués et bloqués';

  @override
  String get gcPolieTitle => 'Pratiquer en privé avec Polie (IA)';

  @override
  String get gcPolieSub => 'Vos messages ne sont pas publiés dans les salons';

  @override
  String get gcEmptyTitle => 'Aucun message pour l’instant';

  @override
  String get gcEmptyBody => 'Dites bonjour pour lancer la conversation.';

  @override
  String get gcSayHello => 'Dire bonjour';

  @override
  String get gcHelloText => 'Bonjour à tous ! Ravi d’apprendre ensemble.';

  @override
  String get gcErrorTitle => 'Impossible de charger les messages';

  @override
  String get gcErrorBody => 'Vérifiez votre connexion et réessayez.';

  @override
  String get gcRetry => 'Réessayer';

  @override
  String get gcOffline => 'Hors ligne · messages enregistrés';

  @override
  String gcHidden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n messages masqués (personnes masquées ou bloquées)',
      one: '$n message masqué (personnes masquées ou bloquées)',
    );
    return '$_temp0';
  }

  @override
  String get gcManage => 'Gérer';

  @override
  String get gcHint => 'Écrire un message… (@Polie pour de l’aide)';

  @override
  String get gcSend => 'Envoyer';

  @override
  String get gcSending => 'Envoi…';

  @override
  String get gcYou => 'Vous';

  @override
  String get gcNow => 'à l’instant';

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
  String get gcFlagged => 'Masqué par la modération';

  @override
  String get gcShow => 'Afficher';

  @override
  String get gcSendFailed => 'Message non envoyé. Vérifiez votre connexion.';

  @override
  String get gcPolieBusy =>
      'Trop de demandes à @Polie. Réessayez dans une minute environ.';

  @override
  String get gcSignIn => 'Connectez-vous pour envoyer des messages.';

  @override
  String gcActionsFor(String name) {
    return 'Message de $name';
  }

  @override
  String get gcMute => 'Masquer';

  @override
  String get gcMuteSub =>
      'Ne plus voir ses messages sur cet appareil. La personne n’est pas prévenue.';

  @override
  String get gcUnmute => 'Réafficher';

  @override
  String get gcReport => 'Signaler';

  @override
  String get gcReportSub => 'Nos modérateurs examinent chaque signalement.';

  @override
  String get gcBlock => 'Bloquer';

  @override
  String get gcBlockSub => 'Ne plus voir ses messages et snaps nulle part.';

  @override
  String gcBlockConfirm(String name) {
    return 'Bloquer $name ?';
  }

  @override
  String get gcBlockConfirmBody =>
      'Vous ne verrez plus ses nouveaux messages ni ses snaps. Vous pourrez débloquer plus tard.';

  @override
  String get gcCancel => 'Annuler';

  @override
  String get gcReasonTitle => 'Pourquoi signalez-vous ce message ?';

  @override
  String get gcReasonHarassment => 'Harcèlement';

  @override
  String get gcReasonSpam => 'Spam';

  @override
  String get gcReasonHate => 'Discours haineux';

  @override
  String get gcReasonOther => 'Autre chose';

  @override
  String gcReportSent(String ref) {
    return 'Signalement envoyé. Référence $ref';
  }

  @override
  String get gcReportFailed =>
      'Impossible d’envoyer le signalement. Réessayez.';

  @override
  String gcBlockedNote(String name) {
    return '$name est bloqué·e';
  }

  @override
  String get gcBlockFailed => 'Blocage impossible. Réessayez.';

  @override
  String gcMutedNote(String name) {
    return '$name est masqué·e';
  }

  @override
  String get gcMutedTitle => 'Masqués';

  @override
  String get gcBlockedTitle => 'Bloqués';

  @override
  String get gcNobody => 'Personne';

  @override
  String get gcUnblock => 'Débloquer';

  @override
  String get gcProfileUnavailable => 'Profil indisponible pour ce message.';

  @override
  String get gcLockedTeenTitle => 'Le chat mondial ouvre à 18 ans';

  @override
  String get gcLockedTeenBody =>
      'Pour votre sécurité, le chat ouvert avec des inconnus est réservé aux adultes. Vous pouvez toujours pratiquer avec Polie et votre classe.';

  @override
  String get gcLockedChildTitle => 'Le chat mondial n’est pas disponible';

  @override
  String get gcLockedChildBody =>
      'Les comptes enfants n’ont pas accès au chat ouvert. Continuez avec les leçons, les jeux et Polie.';

  @override
  String get gcLockedUnknownTitle => 'Nous devons d’abord connaître votre âge';

  @override
  String get gcLockedUnknownBody =>
      'Le chat mondial est réservé aux adultes. Il apparaîtra ici dès que l’âge de votre compte sera confirmé.';

  @override
  String get gcPracticePolie => 'Pratiquer avec Polie';

  @override
  String get gcChecking => 'Vérification de l’accès…';

  @override
  String gcMessagesLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n messages',
      one: '$n message',
      zero: 'Aucun message',
    );
    return '$_temp0';
  }

  @override
  String gcOpenProfile(String name) {
    return 'Ouvrir le profil de $name';
  }

  @override
  String get rbReasons => 'Motifs du signalement';

  @override
  String get rbSendReport => 'Envoyer le signalement';

  @override
  String get rbSending => 'Envoi du signalement';

  @override
  String rbReceived(String ref) {
    return 'Signalement reçu. Référence $ref';
  }

  @override
  String get rbSendFailed => 'Échec de l’envoi. Réessayez.';

  @override
  String get rbBlockConfirm =>
      'Bloquer cette personne ? Vous ne verrez plus ses nouveaux messages ni ses snaps.';

  @override
  String get rbConfirmBlock => 'Confirmer le blocage';

  @override
  String get rbBlockUser => 'Bloquer l’utilisateur';

  @override
  String get rbBlockedNote =>
      'Bloqué. Vous ne verrez plus ses nouveaux messages.';

  @override
  String get rbBlockFailed =>
      'Impossible de bloquer cette personne. Réessayez.';

  @override
  String get rbBlockedPeople => 'Personnes bloquées';

  @override
  String get rbNoBlocked => 'Aucune personne bloquée';

  @override
  String get rbHate => 'Haine';

  @override
  String get rbOther => 'Autre';

  @override
  String gcHeroTitle(String channel) {
    return 'Bienvenue sur #$channel';
  }

  @override
  String gcHeroBody(String channel) {
    return 'Voici le début de #$channel. Soyez bienveillant : les modérateurs examinent chaque signalement.';
  }

  @override
  String gcGreetingIn(String greeting) {
    return 'Dites-le comme sur place : $greeting';
  }

  @override
  String get gcHintShort => 'Message';

  @override
  String get gcErrorServerTitle => 'Le chat mondial ne s\'est pas chargé';

  @override
  String get gcErrorServerBody =>
      'Un problème est survenu de notre côté. Rien de ce que vous avez écrit n\'est perdu. Réessayez dans un instant.';

  @override
  String get gfamToolsTitle => 'Outils famille';

  @override
  String get gfamToolsApprovals => 'Approbations de groupes';

  @override
  String get gfamToolsApprovalsSub => 'Cercles et classes en attente';

  @override
  String get gfamToolsGuide => 'Comment fonctionnent les messages';

  @override
  String get gfamToolsGuideSub => 'Ce qui est vérifié et qui peut écrire';

  @override
  String get gfamToolsCircles => 'Cercles';

  @override
  String get gfamToolsCirclesSub => 'Vos cercles d’étude';

  @override
  String gfamWhoMessages(int id) {
    return 'Qui écrit à l’apprenant n°$id';
  }

  @override
  String get gdmTitle => 'Qui écrit à votre apprenant';

  @override
  String get gdmIntro =>
      'Vous voyez qui, quand et les signalements. Jamais le texte des messages.';

  @override
  String get gdmEmptyTitle => 'Aucun message privé pour l’instant';

  @override
  String get gdmEmptyBody =>
      'Seuls les enseignants et les membres des groupes approuvés peuvent écrire à votre apprenant.';

  @override
  String get gdmError => 'Impossible de charger les messages. Réessayez.';

  @override
  String get gdmRetry => 'Réessayer';

  @override
  String get gdmRoleTeacher => 'Enseignant';

  @override
  String get gdmRoleClassmate => 'Camarade';

  @override
  String get gdmRoleContact => 'Contact';

  @override
  String gdmLastActive(String when) {
    return 'Dernier message $when';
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
      other: '$count signalements',
      one: '1 signalement',
      zero: 'Aucun signalement',
    );
    return '$_temp0';
  }

  @override
  String gdmBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages bloqués par les contrôles',
      one: '1 message bloqué par les contrôles',
    );
    return '$_temp0';
  }

  @override
  String gdmHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos ou messages vocaux en attente de modération',
      one: '1 photo ou message vocal en attente de modération',
    );
    return '$_temp0';
  }

  @override
  String get gdmStop => 'Bloquer les messages';

  @override
  String get gdmAllow => 'Autoriser à nouveau';

  @override
  String get gdmStopped => 'Messages bloqués';

  @override
  String gdmStopConfirmTitle(String name) {
    return 'Bloquer les messages de $name ?';
  }

  @override
  String get gdmStopConfirmBody =>
      'Cette personne ne pourra plus écrire à votre apprenant, et inversement. Vous pourrez réautoriser plus tard.';

  @override
  String get gdmCancel => 'Annuler';

  @override
  String get gdmActionFailed => 'Échec. Réessayez.';

  @override
  String get gdmUnknownName => 'Utilisateur inconnu';

  @override
  String get gccJoinButton => 'Saisir un code de classe';

  @override
  String get gccTitle => 'Rejoindre une classe';

  @override
  String get gccHint => 'Demandez le code à votre enseignant.';

  @override
  String get gccLabel => 'Code de classe';

  @override
  String get gccSubmit => 'Rejoindre';

  @override
  String get gccJoined => 'Vous avez rejoint la classe.';

  @override
  String get gccWaitingTitle => 'En attente de votre tuteur';

  @override
  String get gccWaitingBody =>
      'Nous avons demandé à votre tuteur d’approuver cette classe. Vous pourrez la rejoindre après son accord.';

  @override
  String get gccNeedLink =>
      'Demandez d’abord à un parent ou tuteur de se lier à votre compte dans l’espace Famille.';

  @override
  String get gccNeedAge =>
      'Confirmez votre âge dans les paramètres avant de rejoindre une classe.';

  @override
  String get gccNotFound =>
      'Aucune classe avec ce code. Vérifiez avec votre enseignant.';

  @override
  String get gccAlready => 'Vous êtes déjà dans cette classe.';

  @override
  String get gccError => 'Impossible de rejoindre pour le moment. Réessayez.';

  @override
  String get gccEmpty => 'Saisissez d’abord le code.';

  @override
  String get gccDone => 'Terminé';

  @override
  String get gtpTitle => 'Demandes des élèves';

  @override
  String get gtpOpen => 'Demandes des élèves';

  @override
  String get gtpWaitingSection => 'En attente d’un tuteur';

  @override
  String get gtpWaitingHelp =>
      'Ces élèves ont utilisé votre code. Leur tuteur décide ; vous n’avez rien à faire.';

  @override
  String get gtpWaitingEmpty => 'Personne n’attend.';

  @override
  String get gtpSchoolSection => 'Comptes scolaires';

  @override
  String get gtpSchoolHelp =>
      'Les messages de l’enseignant sont désactivés jusqu’à activation pour chaque élève. Vous seul pouvez leur écrire, et chaque message est vérifié.';

  @override
  String get gtpSchoolEmpty => 'Aucun compte scolaire dans cette classe.';

  @override
  String get gtpTeacherDm => 'Messages de l’enseignant';

  @override
  String get gtpPendingConsent => 'Consentement de l’école en attente';

  @override
  String gtpStudent(int id) {
    return 'Élève n°$id';
  }

  @override
  String gtpSince(String when) {
    return 'Demandé $when';
  }

  @override
  String get gtpError => 'Impossible de charger les demandes. Réessayez.';

  @override
  String get gtpNotTeacher =>
      'Seul l’enseignant de cette classe peut voir les demandes.';

  @override
  String get gccClose => 'Fermer';

  @override
  String get gccOpenFamilyHub => 'Ouvrir l’espace Famille';

  @override
  String get gtpEmptyTitle => 'Aucune demande d’élève pour l’instant';

  @override
  String get gtpEmptyBody =>
      'Partagez le code de la classe. Les élèves qui rejoignent apparaîtront ici.';

  @override
  String get gtpLocked =>
      'Bloqué jusqu’à la confirmation du consentement par l’école';

  @override
  String get gmeTitle =>
      'Comment fonctionnent les messages des jeunes apprenants';

  @override
  String get gmeBody =>
      'Les messages des apprenants de moins de 18 ans ne sont pas chiffrés de bout en bout, afin que les contrôles automatiques et les modérateurs puissent intervenir avant qu’un contenu nuisible soit livré.';

  @override
  String get gmeModHeading => 'Ce que les modérateurs peuvent examiner';

  @override
  String get gmeMod1 =>
      'Le texte des messages dans les discussions que vous avez approuvées';

  @override
  String get gmeMod2 => 'Les signaux de sécurité du filtrage automatique';

  @override
  String get gmeMod3 => 'Les signalements des apprenants ou des tuteurs';

  @override
  String get gmeTradeoff =>
      'Les discussions chiffrées entre adultes échappent à la modération ; les comptes enfants restent sur une messagerie modérée.';

  @override
  String get gmeLoadError =>
      'Impossible de charger ce guide pour le moment. Tirez pour actualiser ou réessayez une fois en ligne.';

  @override
  String get gmeOffline =>
      'Vous êtes hors ligne. Voici la dernière explication enregistrée.';

  @override
  String get gmeLoading => 'Chargement du guide de messagerie';

  @override
  String get gmeRetry => 'Réessayer';

  @override
  String get gmeTileTitle => 'Comment les messages des apprenants restent sûrs';

  @override
  String get gmeTileSubtitle =>
      'Pourquoi les discussions sont modérées et non chiffrées';

  @override
  String get gcirTitle => 'Vos cercles';

  @override
  String get gcirLoadError =>
      'Impossible de charger vos cercles pour le moment.';

  @override
  String get gcirOffline =>
      'Vous êtes hors ligne. Vos cercles apparaîtront à la reconnexion.';

  @override
  String get gcirRetry => 'Réessayer';

  @override
  String get gcirEmpty =>
      'Créez un cercle d’étude ou rejoignez un village linguistique pour apprendre ensemble.';

  @override
  String get gcirEmptyTitle => 'Aucun cercle pour l’instant';

  @override
  String gcirOpen(int count, int max) {
    return '$count membres sur $max · Ouvert';
  }

  @override
  String gcirFull(int count) {
    return 'Complet · $count membres';
  }

  @override
  String gcirOpensAt(int count, int min) {
    return '$count membres · Ouverture à $min';
  }

  @override
  String get gcirFallbackName => 'Cercle';

  @override
  String get gapTitle => 'Approbations de groupe';

  @override
  String get gapLearnerFallback => 'Votre apprenant';

  @override
  String get gapDenyConfirmTitle => 'Refuser cette demande ?';

  @override
  String gapDenyConfirmBody(String child, String group) {
    return '$child ne rejoindra pas $group. Une nouvelle demande reste possible plus tard.';
  }

  @override
  String get gapCancel => 'Annuler';

  @override
  String get gapDeny => 'Refuser';

  @override
  String get gapApprove => 'Approuver';

  @override
  String get gapRevoke => 'Révoquer';

  @override
  String gapApprovedToast(String group) {
    return 'Approuvé : $group';
  }

  @override
  String gapDeniedToast(String group) {
    return 'Refusé : $group';
  }

  @override
  String gapRevokedToast(String group) {
    return 'Approbation révoquée : $group';
  }

  @override
  String get gapActionFailed => 'Cela n\'a pas abouti. Veuillez réessayer.';

  @override
  String get gapReview => 'À examiner';

  @override
  String get gapDecided => 'Décidé';

  @override
  String get gapLoadError =>
      'Impossible de charger les approbations. Vérifiez votre connexion et réessayez.';

  @override
  String get gapEmptyTitle => 'Aucune demande pour l\'instant';

  @override
  String get gapEmptyBody =>
      'Quand votre apprenant demande à rejoindre un cercle ou une classe, la demande apparaît ici.';

  @override
  String get gapRefresh => 'Actualiser';

  @override
  String get gapOffline =>
      'Vous êtes hors ligne. Dernière liste chargée affichée.';

  @override
  String get gapLoading => 'Chargement des approbations';

  @override
  String get gapRetry => 'Réessayer';

  @override
  String get gapStatusApproved => 'Approuvé';

  @override
  String get gapStatusExpired => 'Expiré';

  @override
  String get gapStatusRevoked => 'Révoqué';

  @override
  String get gapStatusDenied => 'Refusé';

  @override
  String get gapStatusReapprove => 'À réapprouver';

  @override
  String get gapStatusWaiting => 'En attente de vous';

  @override
  String get gapModerated => 'Messages vérifiés par des modérateurs';

  @override
  String get gapApprovalRequired => 'Votre accord est requis pour rejoindre';

  @override
  String get gapOpenCommunity => 'Communauté ouverte';

  @override
  String get gapKindCircle => 'Cercle';

  @override
  String get gapKindClassroom => 'Classe';

  @override
  String gapWhyCircle(String child, String group) {
    return '$child veut rejoindre le cercle $group';
  }

  @override
  String gapWhyClass(String child, String group) {
    return '$child veut rejoindre la classe $group';
  }

  @override
  String gapMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres',
      one: '1 membre',
    );
    return '$_temp0';
  }

  @override
  String gapAdults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adultes',
      one: '1 adulte',
    );
    return '$_temp0';
  }

  @override
  String gapExpires(String date) {
    return 'L\'approbation prend fin le $date';
  }

  @override
  String get gccFormatHint =>
      '6 à 8 lettres ou chiffres, donnés par votre enseignant';

  @override
  String get gccChecking => 'Vérification du code…';

  @override
  String get gcirLoading => 'Chargement des cercles';

  @override
  String get gcirUseInviteLink => 'Utiliser un lien d’invitation';

  @override
  String get gcirJoinWithCode => 'Rejoindre avec un code de classe';

  @override
  String get gcirExplore => 'Explorer les villages';

  @override
  String get gcirPillOpen => 'Ouvert';

  @override
  String get gcirPillFull => 'Complet';

  @override
  String get gcirPillSoon => 'Bientôt';

  @override
  String get gcirJoined => 'Joined';

  @override
  String get gcirSuggested => 'Suggested';

  @override
  String gcirMemberCount(int count) {
    return '$count members';
  }

  @override
  String get gdmLoading => 'Chargement des contacts';

  @override
  String gdmTitleFor(String name) {
    return 'Qui écrit à $name';
  }

  @override
  String get gfamHubTitle => 'Espace famille';

  @override
  String get gfamModeHub => 'Espace tuteur';

  @override
  String get gfamModeInvite => 'Invitation de l\'apprenant';

  @override
  String get gfamStatusActive => 'Approuvé';

  @override
  String get gfamStatusVerifying => 'Votre consentement est requis';

  @override
  String get gfamStatusWithdrawn => 'Consentement retiré';

  @override
  String gfamWhoMessagesName(String name) {
    return 'Qui écrit à $name';
  }

  @override
  String get gfamWhoMessagesYours => 'Qui écrit à votre apprenant';

  @override
  String get gmeSecCheckedTitle => 'Les messages sont vérifiés en premier';

  @override
  String get gmeSecHeldTitle =>
      'Photos, notes vocales et liens attendent une vérification';

  @override
  String get gmeSecHeldBody =>
      'Quand un adulte envoie une photo, une note vocale ou un lien à un jeune apprenant, l\'envoi est retenu jusqu\'à sa vérification par un modérateur.';

  @override
  String get gmeSecStopTitle => 'Vous pouvez bloquer un contact';

  @override
  String get gmeSecStopBody =>
      'Dans l\'espace famille, ouvrez Messages et choisissez Arrêter. Cette personne ne pourra plus écrire à votre apprenant.';

  @override
  String get gmeSecTeacherTitle => 'Les enseignants ont besoin de votre accord';

  @override
  String get gmeSecTeacherBody =>
      'Un enseignant ne peut écrire à votre apprenant que dans une classe que vous avez approuvée, ou si l\'école a le consentement et que l\'enseignant active les messages. Cette autorisation prend fin à sa date d\'expiration.';

  @override
  String gtpDmOnTitle(String name) {
    return 'Activer les messages avec $name ?';
  }

  @override
  String gtpDmOffTitle(String name) {
    return 'Désactiver les messages avec $name ?';
  }

  @override
  String get gtpDmOnBody =>
      'Le consentement de l\'école couvre cela. Les messages restent modérés, pendant un an sauf si vous désactivez.';

  @override
  String get gtpDmOffBody =>
      'Vous ne pourrez plus écrire directement à cet élève.';

  @override
  String get gtpDmOnAction => 'Activer';

  @override
  String get gtpDmOffAction => 'Désactiver';

  @override
  String gtpDmUntil(String date) {
    return 'Messages actifs jusqu\'au $date';
  }

  @override
  String get gtpLoading => 'Chargement des élèves';

  @override
  String get gfamModeHubLabel => 'Espace tuteur, afficher les apprenants liés';

  @override
  String get gfamModeInviteLabel =>
      'Invitation de l\'apprenant, créer un code à partager';

  @override
  String get gfamInviteSectionTitle => 'Un apprenant vous attend ?';

  @override
  String get gfamAcceptInviteHint =>
      'Collez le code d\'invitation de son appli LingAfriq.';

  @override
  String get gfamInviteCodeLabel => 'Code d\'invitation';

  @override
  String get gfamYourNameHint => 'Votre nom (visible par l\'apprenant)';

  @override
  String get gfamLinkedLearners => 'Apprenants liés';

  @override
  String get gfamLinkLearner => 'Lier l\'apprenant';

  @override
  String get gdmEmptyAction => 'Comment fonctionnent les messages';

  @override
  String gccJoinedNamed(String className) {
    return 'Vous avez rejoint $className';
  }

  @override
  String get gccJoinedNext =>
      'Votre enseignant peut maintenant partager des leçons et des messages avec vous ici.';

  @override
  String gcirLastActivity(String date) {
    return 'Dernière activité $date';
  }

  @override
  String get gfamRegimeNdpa =>
      'Loi nigériane sur la protection des données (NDPA 2023)';

  @override
  String get gfamRegimeOther => 'Règles de confidentialité pour enfants';

  @override
  String get gfamMembersTitle => 'Votre famille';

  @override
  String get gfamYou => 'Vous';

  @override
  String get gfamYouInitial => 'V';

  @override
  String get gfamRoleGuardian => 'Responsable';

  @override
  String get gfamRoleLearner => 'Apprenant';

  @override
  String gfamNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes vous attendent',
      one: '1 demande vous attend',
    );
    return '$_temp0';
  }

  @override
  String get gfamNeedsYouAction => 'Examiner';

  @override
  String get gapNotNow => 'Plus tard';

  @override
  String get gapNotNowToast =>
      'Gardé pour plus tard. La demande reste dans votre liste.';

  @override
  String get gapShowAgain => 'Afficher';

  @override
  String gapApprovingAs(String name) {
    return 'Vous approuvez en tant que $name (parent)';
  }

  @override
  String get gapApprovingAsYou =>
      'Vous approuvez en tant que parent de ce compte';

  @override
  String gapAudit(String status, String time) {
    return '$status par vous · $time';
  }

  @override
  String gapAuditThisPhone(String status, String time) {
    return '$status par vous · $time · ce téléphone';
  }

  @override
  String get gapPendingSync => 'En attente de synchronisation';

  @override
  String get gapSavedOffline =>
      'Enregistré hors ligne. Envoi dès votre retour en ligne.';

  @override
  String gdmSummary(int count, int fresh) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts',
      one: '1 contact',
    );
    return '$_temp0 · $fresh nouveaux cette semaine';
  }

  @override
  String get gdmFilterAll => 'Tous';

  @override
  String get gdmFilterNew => 'Nouveau';

  @override
  String get gdmFilterStopped => 'Arrêtés';

  @override
  String get gdmFilterMedia => 'Médias en attente';

  @override
  String get gdmFilterEmpty => 'Aucun contact ne correspond à ce filtre.';

  @override
  String gdmStoppedToast(String name) {
    return '$name ne peut plus écrire à votre apprenant';
  }

  @override
  String get gdmUndo => 'Annuler';

  @override
  String get gccCheck => 'Vérifier le code';

  @override
  String get gccPreviewTitle => 'Est-ce votre classe ?';

  @override
  String gccPreviewTeacher(String name) {
    return 'Enseignant : $name';
  }

  @override
  String gccPreviewMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apprenants',
      one: '1 apprenant',
      zero: 'Aucun apprenant pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String get gccPreviewChange => 'Utiliser un autre code';

  @override
  String get gtpVerified => 'Vérifié par l’école';

  @override
  String gtpAllowUntil(String date) {
    return 'Autorisé jusqu’au $date';
  }

  @override
  String gtpExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expire dans $count jours',
      one: 'Expire dans 1 jour',
      zero: 'Expire aujourd’hui',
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
  String get practiceReviewMistake => 'Revoir l’erreur';

  @override
  String get practiceAlmostWatchToneMarks =>
      'Presque ! Faites attention aux tons.';

  @override
  String practiceLookForPhoto(String concept) {
    return 'Cherchez la photo correspondant à « $concept ».';
  }

  @override
  String get practiceReviewNext => 'Réviser';

  @override
  String get onboardingWelcome =>
      'Bienvenue. Écoutez cette salutation, puis répétez-la.';

  @override
  String get onboardingAskTarget => 'Quelle langue voulez-vous apprendre ?';

  @override
  String get onboardingAskBirthYear => 'Quelle est votre année de naissance ?';

  @override
  String get onboardingAskWhy => 'Pourquoi apprendre cette langue ?';

  @override
  String get onboardingAskSpeak =>
      'Pouvez-vous dire cette salutation à voix haute ?';

  @override
  String get onboardingAskTime => 'Combien de temps par jour vous convient ?';

  @override
  String get onboardingAskSave => 'Sauvegarder vos progrès ?';

  @override
  String get onboardingSaveDone => 'Vous avez terminé la première leçon.';

  @override
  String get onboardingSaveWhy =>
      'Un compte les conserve, même si vous changez de téléphone.';

  @override
  String get onboardingSaveLater => 'Vos réponses restent sur ce téléphone.';

  @override
  String get onboardingAskNudge =>
      'Envie d’un rappel à l’heure où vous avez pratiqué aujourd’hui ?';

  @override
  String get onboardingFamilySpeaks => 'Ma famille parle cette langue.';

  @override
  String get onboardingGoalFamily => 'Pour ma famille';

  @override
  String get onboardingGoalHeritage => 'Pour mes racines';

  @override
  String get onboardingGoalTravel => 'Pour voyager';

  @override
  String get onboardingGoalWork => 'Pour le travail';

  @override
  String get onboardingGoalSchool => 'Pour mes études';

  @override
  String get onboardingGoalPartner => 'Pour mon ou ma partenaire';

  @override
  String get onboardingGoalCurious => 'Par curiosité';

  @override
  String get onboardingHintFamily =>
      'Saluer les aînés et suivre les conversations en famille';

  @override
  String get onboardingHintHeritage => 'Proverbes, prénoms, musique et contes';

  @override
  String get onboardingHintTravel =>
      'Marchés, itinéraires et petites conversations';

  @override
  String get onboardingHintWork => 'Échanger avec vos collègues.';

  @override
  String get onboardingTime5 => '5 minutes par jour';

  @override
  String get onboardingTime10 => '10 minutes par jour';

  @override
  String get onboardingTime15 => '15 minutes par jour';

  @override
  String get onboardingTime20 => '20 minutes par jour';

  @override
  String get buttonStart => 'Commencer';

  @override
  String get buttonTryAgain => 'Réessayer';

  @override
  String get buttonClose => 'Fermer';

  @override
  String get buttonSave => 'Enregistrer';

  @override
  String get buttonHoldToTalk => 'Maintenir pour parler';

  @override
  String get buttonStop => 'Arrêter';

  @override
  String get buttonSkipForNow => 'Plus tard';

  @override
  String get buttonISaidIt => 'Je l’ai dit';

  @override
  String get buttonHearIt => 'Écouter';

  @override
  String get buttonOpenAllFeatures => 'Toutes les fonctions';

  @override
  String get buttonPlayAudio => 'Écouter l’audio';

  @override
  String get buttonCheck => 'Vérifier';

  @override
  String get buttonSaveLook => 'Garder ce look';

  @override
  String get stateYouAreOffline => 'Vous êtes hors ligne';

  @override
  String get errorNoNetwork => 'Votre téléphone n’a pas de réseau.';

  @override
  String get errorConnectTryAgain =>
      'Connectez-vous à Internet, puis réessayez.';

  @override
  String get errorFirstWhat => 'La salutation ne s’est pas chargée.';

  @override
  String get errorFirstWhy => 'Nous n’avons pas pu récupérer ce mot.';

  @override
  String get profileAvatarLater =>
      'Vous pourrez créer un avatar après la deuxième leçon.';

  @override
  String get toneUnsure => 'Nous n’avons pas bien saisi.';

  @override
  String get toneTryQuiet => 'Répétez le mot dans un endroit calme.';

  @override
  String get firstWordTitle => 'Ça y est, vous parlez.';

  @override
  String get firstWordHeard => 'Voici la syllabe entendue.';

  @override
  String get firstWordGreet => 'LingAI vous salue dans cette langue.';

  @override
  String get lineLessonComplete => 'Leçon terminée.';

  @override
  String get lineYouSaidGreeting => 'Vous avez dit la salutation.';

  @override
  String get journeyGoOn => 'Continuer';

  @override
  String get journeyBack => 'Retour';

  @override
  String get journeySkip => 'Passer';

  @override
  String journeyProgress(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get journeyLoading => 'Chargement de vos mots';

  @override
  String get journeyLoadWhat => 'Vos mots ne se sont pas chargés.';

  @override
  String get journeyLoadWhy => 'L’appli n’a pas pu les lire. Réessayez.';

  @override
  String get journeyOfflineBody =>
      'Vous pouvez continuer. Vos réponses restent sur ce téléphone.';

  @override
  String get journeyRecovered =>
      'Impossible de lire vos réponses enregistrées. On repart de zéro.';

  @override
  String get journeyNotSaved =>
      'Réponse non enregistrée. Votre téléphone manque peut-être d’espace. Libérez-en un peu, puis réessayez.';

  @override
  String get journeyWelcomeTop => 'Votre langue.';

  @override
  String get journeyWelcomeAccent => 'Vos racines. Votre monde.';

  @override
  String get journeyWelcomeBody =>
      'Apprenez à parler avec ceux qui comptent pour vous. Commencez par un mot aujourd’hui.';

  @override
  String get journeyStartJourney => 'C’est parti';

  @override
  String get journeyHaveAccount => 'Me connecter';

  @override
  String get journeyAppLanguage => 'Langue de l’appli';

  @override
  String get journeyPromiseKicker => 'Comment ça marche';

  @override
  String get journeyPromiseTitle => 'Des mots utiles dès le premier jour.';

  @override
  String get journeyPromise1 => 'Parlez tout de suite';

  @override
  String get journeyPromise1Body =>
      'Des phrases courtes pour de vrais échanges, à la maison comme dehors.';

  @override
  String get journeyPromise2 => 'Comprenez le contexte';

  @override
  String get journeyPromise2Body =>
      'De courtes notes vous disent quand employer ces phrases.';

  @override
  String get journeyPromise3 => 'Quelques minutes par jour';

  @override
  String get journeyPromise3Body =>
      'Choisissez un rythme adapté à votre semaine.';

  @override
  String get journeyPromiseGo => 'Commencer à apprendre';

  @override
  String get journeySearchLabel => 'Trouver une langue';

  @override
  String get journeySearchHint => 'Saisissez un nom';

  @override
  String get journeyRegionAll => 'Toutes';

  @override
  String get journeyRegionWest => 'Ouest';

  @override
  String get journeyRegionEast => 'Est';

  @override
  String get journeyRegionCentral => 'Centre';

  @override
  String get journeyRegionSouth => 'Sud';

  @override
  String get journeyRegionNorth => 'Nord';

  @override
  String get journeyAudioComing => 'Audio bientôt disponible';

  @override
  String get journeyComingSoon => 'Bientôt';

  @override
  String get journeyNoMatch => 'Aucune langue ne porte ce nom.';

  @override
  String get journeyNoMatchBody =>
      'Vérifiez l’orthographe ou consultez la liste complète.';

  @override
  String get journeySeeAll => 'Tout voir';

  @override
  String journeyHearIn(String language) {
    return 'Écouter une salutation en $language';
  }

  @override
  String get journeyFamilyHint =>
      'Nous commencerons par les mots de la maison.';

  @override
  String journeyChooseLanguage(String language) {
    return 'Continuer : $language';
  }

  @override
  String get journeyAgeBody => 'Cela nous aide à adapter l’appli pour vous.';

  @override
  String get journeyAgeLabel => 'Année de naissance';

  @override
  String get journeyAgeHint => 'AAAA';

  @override
  String get journeyAgeEmpty => 'Indiquez votre année de naissance.';

  @override
  String get journeyAgeBad => 'Saisissez l’année en quatre chiffres.';

  @override
  String get journeyAgeFuture =>
      'Cette année n’est pas encore arrivée. Vérifiez-la.';

  @override
  String get journeyAgeEarly => 'Cette année est trop ancienne. Vérifiez-la.';

  @override
  String get journeyAgeLocked =>
      'Nous avons gardé votre première réponse. Elle ne peut plus être modifiée.';

  @override
  String get journeyAgePrivate => 'Elle sert uniquement à configurer l’appli.';

  @override
  String get journeyGuardTitle => 'Demandez l’aide d’un parent.';

  @override
  String get journeyGuardBody =>
      'Un parent ou un tuteur doit donner son accord avant que vous commenciez.';

  @override
  String get journeyGuardLabel => 'E-mail de votre parent';

  @override
  String get journeyGuardSend => 'Envoyer à mon parent';

  @override
  String get journeyGuardBad =>
      'Vérifiez l’adresse e-mail et saisissez-la à nouveau.';

  @override
  String get journeyGuardWait => 'Nous avons écrit à votre parent.';

  @override
  String get journeyGuardWaitBody => 'Vous pourrez commencer dès son accord.';

  @override
  String get journeyGuardCheck => 'Revérifier';

  @override
  String get journeyGuardOff => 'Ce n’est pas encore disponible.';

  @override
  String get journeyGuardOffBody =>
      'Impossible de contacter un parent depuis l’appli pour le moment. Aucune information vous concernant n’a été envoyée. Revenez plus tard avec un parent.';

  @override
  String get journeyGuardFail =>
      'Le message n’est pas parti : la connexion a été coupée. Réessayez.';

  @override
  String get journeyBeta => 'Bêta';

  @override
  String get journeyBetaNote =>
      'Ces mots sont nouveaux ici. Des locuteurs les vérifient encore.';

  @override
  String get journeyReport => 'Signaler une erreur';

  @override
  String get journeyReported => 'Merci, c’est noté.';

  @override
  String get journeySayAs => 'Se prononce';

  @override
  String get journeyToneTitle => 'Courbe des tons';

  @override
  String get journeyToneHigh => 'haut';

  @override
  String get journeyToneMid => 'moyen';

  @override
  String get journeyToneLow => 'bas';

  @override
  String get journeyToneRising => 'montant';

  @override
  String get journeyToneFalling => 'descendant';

  @override
  String get journeyToneNone =>
      'C’est une langue à tons. Ceux de ce mot ne sont pas encore indiqués.';

  @override
  String get journeySlow => 'Au ralenti';

  @override
  String get journeyAgain => 'Réécouter';

  @override
  String get journeyAudioFail =>
      'L’audio ne s’est pas lancé. L’extrait manque peut-être. Réessayez.';

  @override
  String get journeyMicHint =>
      'Maintenez pour parler, ou touchez une fois pour commencer.';

  @override
  String get journeyMicLive =>
      'On vous écoute. Relâchez ou touchez pour arrêter.';

  @override
  String get journeyMicCheck => 'Analyse de votre voix';

  @override
  String get journeyMicPrivacy => 'Votre voix est analysée, puis supprimée.';

  @override
  String get journeyMicOff => 'Le micro est désactivé.';

  @override
  String get journeyMicOffBody =>
      'Vous pouvez quand même le dire à voix haute. Nous ne vous enregistrerons pas.';

  @override
  String get journeyMicNone => 'Dites-le à voix haute.';

  @override
  String get journeyMicNoneBody =>
      'Prenez votre temps. Touchez le bouton quand vous l’avez dit.';

  @override
  String get journeyOpenSettings => 'Ouvrir les réglages';

  @override
  String get journeySayWithout => 'Sans micro';

  @override
  String get journeyFbClear => 'C’est bien clair.';

  @override
  String journeyFbClearBody(String part) {
    return 'Le son « $part » est très bien passé.';
  }

  @override
  String get journeyFbPractice => 'Bon début.';

  @override
  String journeyFbPracticeBody(String part) {
    return 'Réessayez le son « $part », tout doucement.';
  }

  @override
  String get journeyFbOff => 'Impossible d’analyser votre voix pour le moment.';

  @override
  String get journeyFbOffBody =>
      'L’analyse vocale n’a pas répondu. Vous pouvez continuer.';

  @override
  String journeyFbSelfBody(String language) {
    return 'Voilà vos premiers pas en $language.';
  }

  @override
  String journeyExpTitle(String language) {
    return '$language : où en êtes-vous ?';
  }

  @override
  String get journeyExpNew => 'Je débute';

  @override
  String get journeyExpNewBody => 'Je pars de zéro.';

  @override
  String get journeyExpSome => 'Je connais quelques mots';

  @override
  String get journeyExpSomeBody => 'Je sais dire quelques salutations.';

  @override
  String get journeyExpTalk => 'Je me débrouille un peu';

  @override
  String get journeyExpTalkBody => 'Je tiens une courte conversation.';

  @override
  String get journeyExpMore => 'J’ai un bon niveau';

  @override
  String get journeyExpMoreBody => 'Je suis la plupart des conversations.';

  @override
  String get journeyPlaceTitle => 'Trouvons votre point de départ.';

  @override
  String get journeyPlaceBody =>
      'Quelques questions rapides, environ trois minutes.';

  @override
  String get journeyPlaceWarm => 'C’est un échauffement, sans note.';

  @override
  String get journeyPlaceStart => 'Partir du début';

  @override
  String get journeyDontKnow => 'Je ne sais pas';

  @override
  String get journeyWhatMeans => 'Qu’est-ce que ça veut dire ?';

  @override
  String get journeyWhichMeans => 'Comment dit-on cela ?';

  @override
  String get journeyWhatHeard => 'Qu’avez-vous entendu ?';

  @override
  String get journeySayThis => 'Dites ceci à voix haute.';

  @override
  String get journeyPlaceDone => 'Votre point de départ est trouvé.';

  @override
  String journeyPlaceDoneBody(String unit) {
    return 'Vous commencerez par la leçon « $unit ». Vous pourrez changer plus tard.';
  }

  @override
  String get journeyPlaceDoneWarm => 'Vos premières leçons vous attendent.';

  @override
  String get journeyGoalBody => 'Choisissez tout ce qui vous correspond.';

  @override
  String get journeyHintSchool => 'Suivre en classe';

  @override
  String get journeyHintPartner => 'Parler avec une personne chère';

  @override
  String get journeyHintCurious => 'Voir où cela vous mène';

  @override
  String get journeyMinShort => 'min';

  @override
  String get journeySuggested => 'Pour bien démarrer';

  @override
  String get journeyRhythmTitle => 'À petits pas, chaque semaine.';

  @override
  String get journeyRhythmBody =>
      'Combien de jours par semaine pouvez-vous apprendre ?';

  @override
  String journeyDays(int count) {
    return '$count jours';
  }

  @override
  String journeyDaysWeek(int count) {
    return '$count jours par semaine';
  }

  @override
  String journeyWeekTotal(int count) {
    return '$count minutes par semaine';
  }

  @override
  String get journeyWhenTitle => 'Quel moment vous convient ?';

  @override
  String get journeyMorning => 'Matin';

  @override
  String get journeyMidday => 'Midi';

  @override
  String get journeyEvening => 'Soir';

  @override
  String get journeyNight => 'Nuit';

  @override
  String journeyPrepTitle(String language) {
    return '$language : préparation de votre programme';
  }

  @override
  String get journeyPrep1 => 'Recherche de votre point de départ';

  @override
  String get journeyPrep2 => 'Priorité à vos objectifs';

  @override
  String get journeyPrep3 => 'Enregistrement des leçons sur ce téléphone';

  @override
  String get journeyPlanKicker => 'Votre programme';

  @override
  String journeyPlanTitle(String language) {
    return 'Votre parcours : $language';
  }

  @override
  String get journeyPlanStart => 'Point de départ';

  @override
  String get journeyPlanDaily => 'Chaque jour';

  @override
  String get journeyPlanWeekly => 'Chaque semaine';

  @override
  String journeyPlanMinutes(int count) {
    return '$count min';
  }

  @override
  String get journeyPlanSuggested =>
      'Nous avons choisi 10 minutes pour vous. Modifiable à tout moment.';

  @override
  String get journeyPlanPath => 'Vos premières leçons';

  @override
  String get journeyPlanFamily => 'Les mots de la famille passent en premier.';

  @override
  String journeyPlanGoal(int count) {
    return 'Premier objectif : $count nouveaux mots';
  }

  @override
  String get journeyPlanGo => 'Lancer la leçon 1';

  @override
  String get journeyEdit => 'Modifier';

  @override
  String journeyUnitN(int count) {
    return 'Leçon $count';
  }

  @override
  String journeyWords(int count) {
    return '$count mots';
  }

  @override
  String get journeyThemeGreeting => 'Bonjour et merci';

  @override
  String get journeyThemeFamily => 'Famille et maison';

  @override
  String get journeyThemeMarket => 'Au marché';

  @override
  String get journeyThemeTravel => 'En voyage';

  @override
  String get journeyNewWord => 'Nouveau mot';

  @override
  String get journeyRight => 'Exact';

  @override
  String get journeyWrong => 'Pas tout à fait';

  @override
  String journeyAnswerIs(String answer) {
    return 'La réponse est « $answer ».';
  }

  @override
  String get journeyLeave => 'Quitter la leçon';

  @override
  String journeyDoneBody(int count, String language) {
    return 'Vous avez découvert $count mots en $language.';
  }

  @override
  String get journeyDoneWords => 'Les mots de cette leçon';

  @override
  String get journeyWithPasskey => 'Continuer avec une clé d’accès';

  @override
  String get journeyWithGoogle => 'Continuer avec Google';

  @override
  String get journeyWithApple => 'Continuer avec Apple';

  @override
  String get journeyWithEmail => 'Continuer par e-mail';

  @override
  String get journeyNotHere => 'Indisponible sur cet appareil';

  @override
  String get journeyEmailLabel => 'E-mail';

  @override
  String get journeyEmailBad =>
      'Vérifiez l’adresse e-mail et saisissez-la à nouveau.';

  @override
  String get journeySendLink => 'Recevoir un lien';

  @override
  String get journeyLinkSent => 'Consultez vos e-mails.';

  @override
  String journeyLinkSentBody(String email) {
    return 'Nous avons envoyé un code à $email. Saisissez-le ici.';
  }

  @override
  String get journeyCodeLabel => 'Code reçu par e-mail';

  @override
  String get journeyConfirm => 'Valider le code';

  @override
  String get journeyPasskeyNew =>
      'Confirmez d’abord votre e-mail. Vous pourrez ensuite ajouter une clé d’accès.';

  @override
  String get journeyPasskeyHave => 'Utiliser ma clé d’accès';

  @override
  String get journeyPasskeyAdd => 'Ajouter une clé d’accès ?';

  @override
  String get journeyPasskeyAddBody =>
      'La prochaine fois, connectez-vous avec votre visage, votre empreinte ou votre code PIN.';

  @override
  String get journeyAddPasskey => 'Ajouter la clé';

  @override
  String get journeyLinkFail =>
      'La connexion a échoué : le service nous a refusé l’accès. Réessayez ou choisissez une autre méthode.';

  @override
  String get journeyLinkCancel =>
      'Connexion interrompue. Réessayez quand vous voulez.';

  @override
  String get journeyMerging => 'Sauvegarde de vos progrès';

  @override
  String get journeyMergeFail =>
      'La connexion a été coupée et vos progrès n’ont pas été sauvegardés sur votre compte. Ils sont en sécurité sur ce téléphone, vous pouvez réessayer.';

  @override
  String get journeyNudgeBody =>
      'Un rappel par jour, à l’heure de votre choix. Vous pourrez le désactiver plus tard.';

  @override
  String get journeyNudgeOn => 'Activer le rappel';

  @override
  String get journeyNudgeOff =>
      'Les notifications sont désactivées sur ce téléphone.';

  @override
  String get journeyNudgeOffBody =>
      'Vos rappels s’afficheront dans l’appli. Vous pouvez changer cela dans les réglages.';

  @override
  String get journeyNudgeWeb => 'Vos rappels s’afficheront dans l’appli.';

  @override
  String get journeyAvatarTitle => 'Créez votre look.';

  @override
  String get journeyAvatarBody =>
      'C’est vous qui choisissez. Vous pourrez le modifier plus tard.';

  @override
  String get journeyAvatarSkin => 'Teint';

  @override
  String get journeyAvatarHair => 'Cheveux';

  @override
  String get journeyAvatarOutfit => 'Tenue';

  @override
  String get journeyAvatarExtra => 'Accessoires';

  @override
  String journeyAvatarTone(int count) {
    return 'Teinte $count';
  }

  @override
  String get journeyAvatarPreview => 'Aperçu de votre avatar';

  @override
  String get journeyAvatarFail =>
      'Votre look n’a pas été enregistré sur le téléphone. Réessayez.';

  @override
  String get journeyHair0 => 'Afro';

  @override
  String get journeyHair1 => 'Tresses';

  @override
  String get journeyHair2 => 'Locks';

  @override
  String get journeyHair3 => 'Nattes collées';

  @override
  String get journeyHair4 => 'Torsades';

  @override
  String get journeyHair5 => 'Dégradé';

  @override
  String get journeyHair6 => 'Nœuds bantou';

  @override
  String get journeyHair7 => 'Naturel';

  @override
  String get journeyExtra0 => 'Aucun';

  @override
  String get journeyExtra1 => 'Perles';

  @override
  String get journeyExtra4 => 'Boucles d’oreilles';

  @override
  String get journeyExtra5 => 'Lunettes';

  @override
  String get journeyHomeKicker => 'Aujourd’hui';

  @override
  String get journeyHomeNext => 'À suivre';

  @override
  String get journeyHomeDone => 'Vous avez terminé les leçons d’initiation.';

  @override
  String get journeyHomeDoneBody =>
      'Revoyez la leçon de votre choix pour garder les mots en tête.';

  @override
  String journeyHomeDue(String language) {
    return '$language : c’est l’heure de pratiquer un peu.';
  }

  @override
  String get journeyReview => 'Reprendre';

  @override
  String get journeyDone => 'Terminé';

  @override
  String get journeySaveCard => 'Gardez vos progrès en sécurité';

  @override
  String get journeySettingsTitle => 'Mon programme';

  @override
  String get journeySettingsStart => 'Mon point de départ';

  @override
  String journeySettingsLevel(String level) {
    return 'Niveau $level';
  }

  @override
  String get journeyRetake => 'Évaluer mon niveau';

  @override
  String get journeyAvatarLocked => 'Disponible après la leçon 2';

  @override
  String get journeyAvatarOpen => 'Modifier mon look';

  @override
  String get journeyMe => 'Moi';

  @override
  String get journeyFeaturesHint => 'Trouver un outil dans l’appli';

  @override
  String get journeyWelcomeQuiet =>
      'Bienvenue. Découvrez une salutation, puis dites-la.';

  @override
  String journeySaveProgress(int count) {
    return '$count mots sur ce téléphone';
  }

  @override
  String get journeyFeaturesTitle => 'Toutes les fonctions';

  @override
  String get journeyNudgeTitle => 'Rappel du jour';

  @override
  String get journeyRetakeHint => 'Un court test trouve où commencer.';

  @override
  String get journeyPathHere => 'Vous êtes ici';

  @override
  String get journeySwitchLanguage => 'Changer de langue';

  @override
  String get journeySwitchBody => 'Vos leçons terminées restent enregistrées.';

  @override
  String get f138OfferTitle => 'Choisissez un pseudo';

  @override
  String get f138OfferBody =>
      'Le pseudo est le nom avec @ que les autres utilisent pour vous trouver dans l’appli.';

  @override
  String get f138OfferBodyPrivate =>
      'Le pseudo est votre nom avec @ dans l’appli.';

  @override
  String get f138MinorTip =>
      'Prenez un surnom. N’y mettez pas votre nom complet.';

  @override
  String get f138Choose => 'Choisir un pseudo';

  @override
  String get f138Skip => 'Passer pour l’instant';

  @override
  String get f138Later =>
      'Vous pourrez en ajouter un plus tard dans votre profil.';

  @override
  String get f138Done => 'Terminer';

  @override
  String get f138Close => 'Fermer le choix du pseudo';

  @override
  String get f138Change => 'Changer de pseudo';

  @override
  String get learnF014Hint =>
      'Touchez un mot pour l’écouter. Maintenez-le pour en voir plus.';

  @override
  String learnF014HearWord(String word, String meaning) {
    return 'Écouter $word, qui veut dire $meaning';
  }

  @override
  String learnF014OpenWord(String word) {
    return 'En voir plus sur $word';
  }

  @override
  String learnF014ToneLabel(String pattern) {
    return 'Ton : $pattern';
  }

  @override
  String get learnF014ToneUnchecked =>
      'Nous n’avons pas encore de ton vérifié pour ce mot.';

  @override
  String get learnF014ToneHigh => 'haut';

  @override
  String get learnF014ToneMid => 'moyen';

  @override
  String get learnF014ToneLow => 'bas';

  @override
  String get learnF014ToneRising => 'montant';

  @override
  String get learnF014ToneFalling => 'descendant';

  @override
  String get learnF014ToneDownstep => 'abaissé';

  @override
  String get learnF014AddAll => 'Tout ajouter à la révision';

  @override
  String get learnF014ConfirmTitle => 'Ajouter ces mots à la révision ?';

  @override
  String learnF014ConfirmBody(int count) {
    return 'Mots dans cette liste : $count. Les mots déjà enregistrés gardent leur progression.';
  }

  @override
  String get learnF014Confirm => 'Ajouter les mots';

  @override
  String learnF014Added(int count) {
    return 'Mots ajoutés à la révision : $count';
  }

  @override
  String get learnF014AlreadyAdded => 'Ces mots sont déjà dans votre révision.';

  @override
  String get learnF014AddFailed =>
      'Nous n’avons pas pu ajouter ces mots. Réessayez dans un instant.';

  @override
  String get learnF014OpenReview => 'Ouvrir Mots et révision';

  @override
  String get f011Open => 'Ouvrir mon programme';

  @override
  String f011OpenDone(int done, int total) {
    return 'Leçons terminées : $done sur $total';
  }

  @override
  String get f011Title => 'Mon programme';

  @override
  String get f011Loading => 'Chargement de votre programme';

  @override
  String get f011ErrorTitle => 'Votre programme ne s’est pas chargé';

  @override
  String get f011ErrorBody => 'Vérifiez votre connexion, puis réessayez.';

  @override
  String get f011Retry => 'Réessayer';

  @override
  String get f011NoLessonsTitle => 'Pas encore de leçons ici';

  @override
  String get f011NoLessonsBody =>
      'Votre programme se remplira quand les leçons arriveront.';

  @override
  String get f011Offline =>
      'Ces leçons viennent de votre téléphone. Vos progrès ne sont peut-être pas à jour.';

  @override
  String get f011EmptyTitle => 'Créez votre programme';

  @override
  String get f011EmptyBody =>
      'Choisissez un objectif et un rythme. Nous vous montrerons quand vous pourrez atteindre chaque étape.';

  @override
  String get f011Start => 'Choisir mon objectif';

  @override
  String get f011GoalTitle => 'Votre objectif';

  @override
  String get f011Edit => 'Modifier le programme';

  @override
  String get f011WeekTitle => 'Chaque semaine';

  @override
  String f011WeekLessons(int count) {
    return 'Leçons par semaine : $count';
  }

  @override
  String get f011WeekPart => 'Une partie d’une leçon par semaine';

  @override
  String get f011EtaTitle => 'Ce que vous visez';

  @override
  String get f011OneWeek => 'Environ 1 semaine';

  @override
  String f011Weeks(int count) {
    return 'Environ $count semaines';
  }

  @override
  String f011ByDate(String time, String date) {
    return '$time, vers le $date';
  }

  @override
  String get f011EtaNote =>
      'Cette estimation se base sur votre rythme et la durée de chaque leçon.';

  @override
  String get f011AllDone =>
      'Vous avez terminé toutes les leçons de ce parcours.';

  @override
  String get f011Current => 'Aller à ma prochaine leçon';

  @override
  String get f011Timeline => 'Vos étapes';

  @override
  String f011Unit(int count) {
    return 'Unité $count';
  }

  @override
  String get f011WholePath => 'Terminer ce parcours';

  @override
  String get f011Done => 'Terminé';

  @override
  String get f011Here => 'Vous êtes ici';

  @override
  String get f011Fits => 'Lié à votre objectif';

  @override
  String get f011More => 'Voir toutes les étapes';

  @override
  String get f011Settings => 'Ouvrir plus de réglages';

  @override
  String get f011SettingsHint =>
      'Point de départ, heure du rappel et test de niveau';

  @override
  String get f011EditTitle => 'Modifiez votre programme';

  @override
  String get f011TargetTitle => 'Quelle étape visez-vous ?';

  @override
  String get f011Save => 'Enregistrer le programme';

  @override
  String get f011NeedAll =>
      'Choisissez un objectif, une durée par jour et des jours par semaine.';

  @override
  String get f011SaveFailed =>
      'Votre programme n’a pas été enregistré. Réessayez.';

  @override
  String get p3052GateTitle => 'Cet espace est verrouillé';

  @override
  String get p3052GateMinorBody =>
      'Les espaces où l’on rencontre d’autres personnes ou partage avec elles sont désactivés avant 18 ans. Tu peux continuer à apprendre et jouer en solo.';

  @override
  String get p3052GateUnknownBody =>
      'Nous n’avons pas pu confirmer que ce compte peut accéder à cet espace. Tu peux continuer à apprendre et jouer en solo.';

  @override
  String get p3052GateBack => 'Revenir en arrière';

  @override
  String get p3052GateFamily => 'Ouvrir l’espace Famille';

  @override
  String get p3052GateChecking => 'Vérification de ton compte';

  @override
  String get f045TipTitle => 'Votre objectif de la semaine';

  @override
  String get f045TipNext => 'Vous recevez un nouvel objectif chaque lundi.';

  @override
  String get f045TipFix =>
      'Utilisez cette phrase dans votre prochaine conversation.';

  @override
  String get f045TipFixWhy =>
      'Votre coach l’a corrigée dans une conversation récente.';

  @override
  String get f045TipLonger =>
      'Faites des réponses plus longues. Ajoutez une raison ou un détail.';

  @override
  String f045TipLongerWhy(int count) {
    return 'Moyenne de mots par message dans vos conversations récentes : $count.';
  }

  @override
  String f045TipStay(int count) {
    return 'Restez dans chaque conversation pendant au moins $count messages.';
  }

  @override
  String get f045TipStayWhy =>
      'Vos conversations récentes se sont vite terminées.';

  @override
  String f045TipTopic(String topic) {
    return 'Essayez un nouveau sujet : $topic.';
  }

  @override
  String get f045TipTopicWhy =>
      'Ce sujet n’est pas apparu dans vos conversations récentes.';

  @override
  String get f045TipAsk =>
      'Terminez chaque réponse par une question pour votre coach.';

  @override
  String get f045TipAskWhy =>
      'Vos conversations récentes se sont bien passées. Les questions font durer l’échange.';

  @override
  String get f045NoTipTitle => 'Pas encore d’objectif cette semaine';

  @override
  String get f045NoTipBody =>
      'Il nous faut plus de messages récents pour en proposer un. Discutez avec votre coach.';

  @override
  String f045Average(String count) {
    return 'Mots par message : $count';
  }

  @override
  String f045Fixes(int count) {
    return 'Corrections : $count';
  }

  @override
  String get f045Section => 'Conversations avec le coach';

  @override
  String get f045Empty =>
      'Aucune conversation enregistrée. Parlez avec votre coach pour voir vos progrès ici.';

  @override
  String get f045Error => 'Impossible de charger vos conversations.';

  @override
  String get f045Retry => 'Réessayer';

  @override
  String get f045Open => 'Voir tous les conseils';

  @override
  String get f045Start => 'Commencer une conversation';

  @override
  String get f045MeTitle => 'Voir mes progrès';

  @override
  String get f045MeHint => 'Votre semaine et vos conversations avec le coach';

  @override
  String get f060SayItHint =>
      'Dis chaque mot après ta réponse pour gagner des points bonus.';

  @override
  String f060SayItTotal(int points) {
    return 'Points bonus gagnés : $points';
  }

  @override
  String f060SayItEarned(int points) {
    return 'Points bonus obtenus : $points';
  }

  @override
  String get f060SayItNone =>
      'Pas de points bonus cette fois. Continue à t\'entraîner.';

  @override
  String get f060SayItUnsure =>
      'Mode entraînement. On ne t\'a pas bien entendu, donc pas de score. Réessaie.';

  @override
  String get f060SayItChecking => 'Vérification de ta prononciation';

  @override
  String f060SayItFinal(int points) {
    return 'Points bonus de prononciation dans cette partie : $points';
  }

  @override
  String get learnF026AiDraft =>
      'Brouillon écrit par une IA, pas encore vérifié';

  @override
  String get learnF026AiDraftBody =>
      'Une IA a aidé à écrire ce texte. Personne ne l’a vérifié, donc certains faits peuvent être faux.';

  @override
  String get learnF026AiInReview =>
      'Brouillon écrit par une IA, en cours de vérification';

  @override
  String get learnF026AiInReviewBody =>
      'Une IA a aidé à écrire ce texte. Un relecteur le vérifie en ce moment.';

  @override
  String get learnF026AiReviewed =>
      'Écrit avec une IA, vérifié par un relecteur';

  @override
  String get learnF026WordsTitle => 'Mots de cet article';

  @override
  String get learnF026NoWords => 'Cet article n’a pas encore de liste de mots.';

  @override
  String get learnF026SaveWord => 'Enregistrer le mot';

  @override
  String get learnF026Saved => 'Enregistré dans Mes mots';

  @override
  String get learnF026SaveFailed =>
      'Nous n’avons pas pu enregistrer ce mot. Réessayez dans un instant.';

  @override
  String get learnF026NoLanguage =>
      'Choisissez une langue à apprendre avant d’enregistrer des mots.';

  @override
  String get learnF026OpenMyWords => 'Ouvrir Mes mots';

  @override
  String get learnF028About => 'À propos de cet élément';

  @override
  String get learnF028Licence => 'Licence';

  @override
  String get learnF028NoLicence => 'Aucune licence enregistrée';

  @override
  String get learnF028Contributor => 'Partagé par';

  @override
  String get learnF028NoContributor => 'Aucun contributeur enregistré';

  @override
  String get learnF028Anonymous => 'Partagé sans nom';

  @override
  String get learnF028Consent => 'Autorisation';

  @override
  String get learnF028ConsentGiven => 'Autorisation donnée';

  @override
  String get learnF028ConsentPending => 'En attente d’autorisation';

  @override
  String get learnF028ConsentWithdrawn => 'Autorisation retirée';

  @override
  String get learnF028ConsentRefused => 'Autorisation refusée';

  @override
  String get learnF028NoConsent => 'Aucune autorisation enregistrée';

  @override
  String get learnF028Hidden =>
      'Nous avons masqué cet élément, car nous n’avons pas l’autorisation de le partager.';

  @override
  String get f033Name => 'Passeport';

  @override
  String get f033MeHint => 'Un test oral qui peut vous donner une attestation';

  @override
  String f033LockedTitle(String level) {
    return 'Le Passeport s’ouvre au niveau $level';
  }

  @override
  String get f033LockedBody =>
      'Le Passeport est un test oral. Si vous réussissez, vous recevez une attestation que d’autres peuvent vérifier.';

  @override
  String get f033NeedTitle => 'Ce qu’il vous faut';

  @override
  String f033NeedLevel(String level) {
    return 'Atteignez le niveau $level ou plus dans cette langue.';
  }

  @override
  String get f033NeedCheck =>
      'Votre niveau doit venir d’un test de niveau confirmé par notre serveur.';

  @override
  String f033YourLevel(String level) {
    return 'Votre niveau actuel : $level';
  }

  @override
  String get f033BelowBody =>
      'Continuez à vous entraîner. Quand vous vous sentez prêt, refaites le test de niveau.';

  @override
  String get f033Unknown => 'Nous ne connaissons pas encore votre niveau';

  @override
  String get f033UnknownBody =>
      'Faites le test de niveau pour savoir où vous en êtes.';

  @override
  String get f033Check => 'Faire le test de niveau';

  @override
  String get f033Recheck => 'Refaire le test de niveau';

  @override
  String get f033Back => 'Revenir';

  @override
  String get f033Loading => 'Vérification de votre niveau';

  @override
  String get f033ErrorTitle => 'Impossible de lire votre niveau';

  @override
  String get f033ErrorBody =>
      'Le Passeport reste fermé tant que nous ne pouvons pas le vérifier.';

  @override
  String get f033Retry => 'Réessayer';

  @override
  String get f033CheckFailed =>
      'Le test de niveau ne s’est pas ouvert. Réessayez.';

  @override
  String get f033NoLanguageTitle => 'Choisissez d’abord une langue';

  @override
  String get f033NoLanguageBody =>
      'Nous devons savoir quelle langue vous apprenez avant que vous puissiez utiliser le Passeport.';

  @override
  String get f033ReadyTitle => 'Avant de commencer';

  @override
  String f033ReadyBody(String level) {
    return 'Votre niveau est $level, vous pouvez donc passer le test oral du Passeport.';
  }

  @override
  String get f033RuleVoice =>
      'Nous enregistrons votre voix et l’envoyons à notre serveur pour l’évaluer.';

  @override
  String get f033RuleStay =>
      'Restez dans l’application pendant le test. Si vous partez, un examinateur vérifie votre test.';

  @override
  String get f033RuleQuiet => 'Trouvez une pièce calme et parlez seul.';

  @override
  String get f033RuleResult =>
      'Vous recevez une attestation seulement si notre serveur peut évaluer votre test.';

  @override
  String get f033Agree => 'Accepter et commencer';

  @override
  String get f033Decline => 'Quitter pour l’instant';

  @override
  String get f035OpenDetails => 'Étudier cette phrase';

  @override
  String get f035MeaningTitle => 'Sens';

  @override
  String get f035NoMeaning => 'LingAI n’a pas envoyé le sens de cette phrase.';

  @override
  String get f035WordsTitle => 'Choisis un mot';

  @override
  String get f035LookingUp => 'Recherche de ce mot';

  @override
  String get f035LookupFailed =>
      'Impossible de joindre le dictionnaire. Vérifie ta connexion et choisis le mot à nouveau.';

  @override
  String get f035NoWordMeaning =>
      'Nous n’avons pas encore de sens vérifié pour ce mot.';

  @override
  String get f035FromDictionary => 'Du dictionnaire vérifié';

  @override
  String get f035FromLingAi => 'De LingAI, non vérifié';

  @override
  String get f035ToneTitle => 'Loupe des tons';

  @override
  String get f035WrittenTones => 'Lu sur les marques de ce mot';

  @override
  String get f035NoTones =>
      'Nous ne connaissons pas encore les tons de ce mot.';

  @override
  String get f035ToneHigh => 'Haut';

  @override
  String get f035ToneMid => 'Moyen';

  @override
  String get f035ToneLow => 'Bas';

  @override
  String get f035ToneRising => 'Montant';

  @override
  String get f035ToneFalling => 'Descendant';

  @override
  String get f035ToneDownstep => 'Abaissement';

  @override
  String get f035ToneUnknown => 'Incertain';

  @override
  String get f035Save => 'Enregistrer la phrase';

  @override
  String get f035Saving => 'Enregistrement';

  @override
  String get f035Saved =>
      'Enregistrée pour la révision dans ton dictionnaire vivant.';

  @override
  String get f035Queued =>
      'Enregistrée sur ce téléphone. Elle arrivera dans la révision après la synchronisation.';

  @override
  String get f035SaveFailed =>
      'Impossible d’enregistrer cette phrase. Réessaie.';

  @override
  String get f035Rejected => 'La révision n’a pas pu accepter cette phrase.';

  @override
  String get f035Close => 'Fermer';

  @override
  String get learnF018Check => 'Vérifier mon texte';

  @override
  String get learnF018CheckAgain => 'Vérifier à nouveau';

  @override
  String get learnF018Checking => 'Vérification de ton texte';

  @override
  String get learnF018AskTutor => 'Demander au tuteur IA';

  @override
  String get learnF018SendNotice =>
      'Quand tu demandes un avis, ton texte est envoyé à notre tuteur IA. N\'écris pas d\'informations privées.';

  @override
  String get learnF018AiLabel =>
      'Avis de l\'IA. Il peut contenir des erreurs. Ton texte reste tel que tu l\'as écrit.';

  @override
  String get learnF018Suggested => 'Version proposée';

  @override
  String get learnF018YouWrote => 'Tu as écrit';

  @override
  String get learnF018NoChanges => 'Le tuteur IA ne propose aucun changement.';

  @override
  String get learnF018ToneUnclear =>
      'Le ton n\'est pas clair ici, alors nous ne devinons pas.';

  @override
  String get learnF018Unsure =>
      'Le tuteur IA n\'est pas sûr ici, alors nous ne devinons pas.';

  @override
  String get learnF018AskSpeaker =>
      'Demande à une personne qui parle couramment de vérifier.';

  @override
  String get learnF018Listen => 'Écouter un locuteur natif';

  @override
  String get learnF018ListenFailed => 'L\'enregistrement n\'a pas pu être lu.';

  @override
  String get learnF018Unavailable =>
      'L\'avis de l\'IA n\'est pas disponible pour le moment. Ton texte est conservé.';

  @override
  String get learnF018Offline =>
      'Tu es hors ligne. Connecte-toi pour avoir l\'avis de l\'IA. Ton texte est conservé.';

  @override
  String get learnF018Limit =>
      'Tu as atteint la limite du jour pour l\'avis de l\'IA. Reviens plus tard.';

  @override
  String learnF018TooLong(int count) {
    return 'Ton texte est trop long pour être vérifié. Reste sous $count caractères.';
  }

  @override
  String get learnF018MarksDiffer =>
      'Les lettres sont bonnes. Vérifie les signes.';

  @override
  String get learnF018ReviewedAnswer => 'Réponse vérifiée';

  @override
  String get learnF018CatTone => 'Ton';

  @override
  String get learnF018CatDiacritic => 'Signes sur les lettres';

  @override
  String get learnF018CatGrammar => 'Grammaire';

  @override
  String get learnF018CatRegister => 'Style formel ou familier';

  @override
  String get learnF018Keys => 'Lettres spéciales';

  @override
  String get learnF018NotReleased =>
      'L\'avis de l\'IA sur l\'écriture n\'est pas encore disponible. Tu peux quand même t\'entraîner à écrire ici.';

  @override
  String get f033OffTitle => 'Le Passeport n’est pas encore disponible';

  @override
  String get f033OffBody =>
      'Nous préparons encore le test et sa notation. D’ici là, personne ne peut passer le test ni recevoir d’attestation.';

  @override
  String get f033OffUnknownBody =>
      'Nous n’avons pas pu vérifier si le Passeport est prêt, le test reste donc fermé. Vérifiez votre connexion et réessayez.';

  @override
  String get f033MeOff => 'Pas encore disponible';

  @override
  String get f033MeUnknown => 'Indisponible pour le moment';

  @override
  String get f033Checking => 'Vérification de la disponibilité du Passeport';

  @override
  String get f033NoScoreTitle => 'La notation n’est pas disponible';

  @override
  String get f033NoScoreBody =>
      'Notre serveur n’a pas pu noter ce test, vous n’avez donc pas reçu d’attestation. Réessayez plus tard.';

  @override
  String get f033UnsureTitle => 'Il nous faut un enregistrement plus clair';

  @override
  String get f033UnsureBody =>
      'Nous avons enregistré votre voix, mais nous n’étions pas assez sûrs pour vous donner un niveau. Réessayez dans un endroit calme.';
}
