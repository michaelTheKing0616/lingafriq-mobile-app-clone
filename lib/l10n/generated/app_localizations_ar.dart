// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'LingAfriq';

  @override
  String get welcomeMessage => 'مرحباً بك في LingAfriq';

  @override
  String get continueButton => 'متابعة';

  @override
  String get startLearning => 'ابدأ التعلم';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get errorOccurred => 'حدث خطأ';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get home => 'الرئيسية';

  @override
  String get learn => 'تعلم';

  @override
  String get games => 'ألعاب';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get selectLanguage => 'اختر اللغة';

  @override
  String get lessons => 'الدروس';

  @override
  String get quizzes => 'الاختبارات';

  @override
  String get takeQuiz => 'أخذ اختبار';

  @override
  String get takeLesson => 'أخذ درس';

  @override
  String get dailyStreak => 'السلسلة اليومية';

  @override
  String daysStreak(int count) {
    return '$count يوم';
  }

  @override
  String xpEarned(int count) {
    return '$count نقطة خبرة';
  }

  @override
  String get level => 'المستوى';

  @override
  String get beginner => 'مبتدئ';

  @override
  String get intermediate => 'متوسط';

  @override
  String get advanced => 'متقدم';

  @override
  String get correct => 'صحيح!';

  @override
  String get incorrect => 'غير صحيح';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get skip => 'تخطي';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get done => 'تم';

  @override
  String get submit => 'إرسال';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get signup => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get haveAccount => 'لديك حساب بالفعل؟';

  @override
  String get congratulations => 'تهانينا!';

  @override
  String get lessonComplete => 'اكتمل الدرس!';

  @override
  String get quizComplete => 'اكتمل الاختبار!';

  @override
  String get accuracy => 'الدقة';

  @override
  String get score => 'النتيجة';

  @override
  String get aiTutor => 'معلم الذكاء الاصطناعي';

  @override
  String get cultureMagazine => 'مجلة الثقافة';

  @override
  String get tribes => 'القبائل';

  @override
  String get leaderboard => 'لوحة المتصدرين';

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
      'محتوى مُولَّد بالذكاء الاصطناعي: الردود والصوت من معلّم ذكاء اصطناعي وقد تكون خاطئة.';

  @override
  String get aiDisclosureShort => 'محتوى مُولَّد بالذكاء الاصطناعي';

  @override
  String get aiDisclosureMoreHint =>
      'تعرّف على كيفية استخدام الذكاء الاصطناعي هنا';

  @override
  String get aiDisclosureSheetTitle => 'عن الذكاء الاصطناعي في LingAfriq';

  @override
  String get aiDisclosureSheetBody =>
      'بولي والمعلّمون والشخصيات الافتراضية ليسوا بشرًا. نصوصهم وأصواتهم مُولَّدة بالذكاء الاصطناعي وقد تكون خاطئة، لذا تحقّق من المعلومات المهمة. تجنّب مشاركة معلومات خاصة في المحادثات.';

  @override
  String get aiDisclosureGotIt => 'فهمت';

  @override
  String get voiceRetentionTitle => 'التسجيلات على هذا الجهاز';

  @override
  String get voiceRetentionBody =>
      'يُسجَّل صوتك أثناء التدريب فقط لتقييم النطق وتحويل الكلام إلى نص. تُحذف التسجيلات المحفوظة على هذا الهاتف تلقائيًا.';

  @override
  String get voiceRetentionSelectLabel => 'حذف التسجيلات تلقائيًا';

  @override
  String get voiceRetentionImmediate => 'مباشرة بعد التقييم';

  @override
  String get voiceRetention24h => 'بعد 24 ساعة';

  @override
  String get voiceRetention7d => 'بعد 7 أيام';

  @override
  String get voiceRetention30d => 'بعد 30 يومًا';

  @override
  String get voiceRetentionDeleteNow => 'احذف تسجيلاتي الآن';

  @override
  String get voiceRetentionConfirmTitle => 'حذف التسجيلات على هذا الجهاز؟';

  @override
  String get voiceRetentionConfirmBody =>
      'ستُزال تسجيلات التدريب المحفوظة على هذا الهاتف. لا يمكن التراجع عن ذلك. لا يتأثر ما اخترت حفظه في حسابك.';

  @override
  String get voiceRetentionConfirmDelete => 'حذف';

  @override
  String voiceRetentionDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حُذف $count من التسجيلات من هذا الجهاز.',
      one: 'حُذف تسجيل واحد من هذا الجهاز.',
      zero: 'لا توجد تسجيلات لحذفها.',
    );
    return '$_temp0';
  }

  @override
  String get paywallTermsTitle => 'شروط الاشتراك';

  @override
  String get paywallRowPrice => 'السعر';

  @override
  String get paywallRowRenews => 'التجديد';

  @override
  String get paywallRowTrial => 'الفترة التجريبية';

  @override
  String get paywallRowCancel => 'الإلغاء';

  @override
  String paywallPriceValue(String premium, String family, String lifetime) {
    return 'بلس الشهري $premium شهريًا\nبلس العائلي $family شهريًا\nبلس مدى الحياة $lifetime تُدفع مرة واحدة';
  }

  @override
  String paywallChargedTo(String store) {
    return 'يُخصم المبلغ من حسابك في $store.';
  }

  @override
  String get paywallRenewsAuto =>
      'يتجدد بلس الشهري وبلس العائلي تلقائيًا بالسعر نفسه حتى تلغيهما. بلس مدى الحياة لا يتجدد.';

  @override
  String paywallRenewsOn(String date) {
    return 'تتجدد خطتك في $date.';
  }

  @override
  String paywallTrialOffered(int days, String price) {
    return 'تجربة مجانية لـ بلس الشهري لمدة $days يومًا، ثم $price شهريًا ما لم تلغِ قبل انتهائها بـ 24 ساعة على الأقل.';
  }

  @override
  String get paywallTrialGeneric =>
      'إذا عُرضت فترة تجريبية، تدفع سعر الخطة عند انتهائها ما لم تلغِ قبلها بـ 24 ساعة على الأقل.';

  @override
  String get paywallCancelApple =>
      'في أي وقت من الإعدادات ‹ اسمك ‹ الاشتراكات. يبقى وصولك حتى نهاية الفترة المدفوعة.';

  @override
  String get paywallCancelGoogle =>
      'في أي وقت من Google Play ‹ الدفعات والاشتراكات ‹ الاشتراكات. يبقى وصولك حتى نهاية الفترة المدفوعة.';

  @override
  String get paywallFreeStays =>
      'تبقى الميزات المجانية متاحة إن لم تشترك أو ألغيت.';

  @override
  String get paywallManage => 'إدارة الاشتراك';

  @override
  String get paywallTerms => 'شروط الخدمة';

  @override
  String get paywallPrivacy => 'سياسة الخصوصية';

  @override
  String get reportReasonHarassment => 'تحرّش أو تنمّر';

  @override
  String get reportReasonSpam => 'رسائل مزعجة أو احتيال';

  @override
  String get reportReasonHate => 'خطاب كراهية';

  @override
  String get reportReasonCopyright => 'انتهاك حقوق النشر';

  @override
  String get reportReasonCopyrightHint => 'نشر أحدهم عملك دون إذن';

  @override
  String get reportReasonOther => 'شيء آخر';

  @override
  String get settingsCopyright => 'حقوق النشر والإزالة';

  @override
  String get cpTitle => 'حقوق النشر والإزالة';

  @override
  String get cpIntro =>
      'إذا استخدم محتوى على LingAfriq عملك دون إذن، فأخبرنا. يراجع شخصٌ كل إشعار.';

  @override
  String get cpHowTitle => 'كيف تتم العملية';

  @override
  String get cpStep1 => 'ترسل إشعارًا بالتفاصيل أدناه.';

  @override
  String get cpStep2 => 'نزيل المحتوى أو نخفيه بسرعة ونُبلغ من رفعه.';

  @override
  String get cpStep3 =>
      'يمكن لمن رفع المحتوى إرسال إشعار مضاد إن كان خطأً. ما لم ترفع دعوى قضائية، قد يعود المحتوى بعد 10 إلى 14 يوم عمل.';

  @override
  String get cpRepeatTitle => 'المخالفون المتكرّرون';

  @override
  String get cpRepeatBody =>
      'تُغلق الحسابات التي تتلقى 3 إشعارات حقوق نشر مؤكَّدة. قد تترتب عواقب قانونية على الإشعارات الكاذبة.';

  @override
  String get cpAgentTitle => 'وكيل حقوق النشر المعيَّن';

  @override
  String get cpAgentPending =>
      'تسجيل الوكيل قيد الإجراء. حتى ذلك الحين، استخدم هذا النموذج.';

  @override
  String get cpKindNotice => 'الإبلاغ عن انتهاك';

  @override
  String get cpKindCounter => 'إشعار مضاد';

  @override
  String get cpFormTitle => 'إشعارك';

  @override
  String get cpFieldTarget => 'معرّف المحتوى أو رابطه على LingAfriq';

  @override
  String get cpFieldWork => 'صِف عملك الأصلي';

  @override
  String get cpFieldWorkCounter => 'صِف المحتوى المُزال';

  @override
  String get cpFieldWorkHelp => 'مثلًا: العنوان ومكان النشر الأول ورابط.';

  @override
  String get cpFieldName => 'الاسم القانوني الكامل';

  @override
  String get cpFieldEmail => 'البريد الإلكتروني للرد';

  @override
  String get cpFieldSignature => 'التوقيع: اكتب اسمك الكامل';

  @override
  String get cpStatementsTitle => 'الإقرارات';

  @override
  String get cpStmtGoodFaith =>
      'أعتقد بحسن نية أن هذا الاستخدام غير مُصرَّح به من المالك أو وكيله أو القانون.';

  @override
  String get cpStmtAccurate =>
      'هذا الإشعار دقيق، وأُقرّ تحت طائلة عقوبة الحنث باليمين بأنني المالك أو مفوَّض عنه.';

  @override
  String get cpStmtMistake =>
      'أُقرّ تحت طائلة عقوبة الحنث باليمين بأن المحتوى أُزيل خطأً أو بسبب سوء تعريف.';

  @override
  String get cpStmtJurisdiction =>
      'أوافق على اختصاص المحكمة المختصة وأقبل التبليغ من المُدّعي.';

  @override
  String get cpRequired => 'مطلوب';

  @override
  String get cpEmailInvalid => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get cpWorkTooShort => 'أضف مزيدًا من التفاصيل';

  @override
  String get cpStatementsMissing => 'حدّد الإقرارين للمتابعة';

  @override
  String get cpSend => 'إرسال الإشعار';

  @override
  String get cpSending => 'جارٍ الإرسال…';

  @override
  String get cpErrorTitle => 'تعذّر إرسال إشعارك';

  @override
  String get cpErrorBody =>
      'تحقّق من اتصالك وحاول مجددًا. لم يُفقد شيء مما كتبته.';

  @override
  String get cpRetry => 'حاول مجددًا';

  @override
  String get cpSuccessTitle => 'تم استلام الإشعار';

  @override
  String cpSuccessBody(String reference) {
    return 'سيراجعه شخص ويراسلك عبر البريد. احتفظ بهذا المرجع: $reference';
  }

  @override
  String get cpDone => 'تم';

  @override
  String get reportReasonTitle => 'لماذا تُبلغ عن هذا؟';

  @override
  String get settingsSecAppearance => 'المظهر';

  @override
  String get settingsSecNotifications => 'الإشعارات';

  @override
  String get settingsSecAudio => 'الصوت';

  @override
  String get settingsSecSecurity => 'الأمان';

  @override
  String get settingsSecAccount => 'الحساب';

  @override
  String get settingsSecLearning => 'التعلّم';

  @override
  String get settingsSecOffline => 'بدون اتصال والمزامنة';

  @override
  String get settingsSecAbout => 'حول التطبيق';

  @override
  String get settingsDarkMode => 'الوضع الداكن';

  @override
  String get settingsDarkModeSub => 'التبديل بين المظهر الفاتح والداكن';

  @override
  String get settingsPush => 'الإشعارات الفورية';

  @override
  String get settingsPushSub => 'تلقَّ الإشعارات الفورية';

  @override
  String get settingsDailyReminders => 'تذكيرات يومية';

  @override
  String get settingsDailyRemindersSub => 'تلقَّ تذكيرًا بالتدرّب يوميًا';

  @override
  String get settingsSoundEffects => 'المؤثرات الصوتية';

  @override
  String get settingsSoundEffectsSub => 'تشغيل المؤثرات الصوتية أثناء الدروس';

  @override
  String get settingsVoiceStyles => 'أنماط صوت المعلّم';

  @override
  String get settingsVoiceStylesSub =>
      'أصوات اصطناعية لا تكشف الهوية (اختيارية)';

  @override
  String get settingsAppLanguage => 'لغة التطبيق';

  @override
  String get settingsBiometric => 'تسجيل الدخول بالقياسات الحيوية';

  @override
  String get settingsBiometricSub =>
      'استخدم القياسات الحيوية لتسجيل الدخول بسرعة';

  @override
  String get settingsEncryptCache => 'تشفير البيانات المخزّنة مؤقتًا';

  @override
  String get settingsEncryptCacheSub =>
      'تشفير البيانات الحساسة المخزّنة على هذا الجهاز';

  @override
  String get settingsEditProfile => 'تعديل الملف الشخصي';

  @override
  String get settingsEditProfileSub => 'حدّث معلوماتك الشخصية';

  @override
  String get settingsChangePassword => 'تغيير كلمة المرور';

  @override
  String get settingsChangePasswordSub => 'حدّث كلمة مرور حسابك';

  @override
  String get settingsPrivacy => 'إعدادات الخصوصية';

  @override
  String get settingsPrivacySub => 'إدارة تفضيلات الخصوصية';

  @override
  String get settingsMentorReports => 'بلاغات المرشدين';

  @override
  String get settingsMentorReportsSub => 'مراجعة بلاغات السلامة (للفريق)';

  @override
  String get settingsGoals => 'أهداف التعلّم';

  @override
  String get settingsGoalsSub => 'حدّد أهداف تعلّمك اليومية';

  @override
  String get settingsStudyReminders => 'تذكيرات الدراسة';

  @override
  String get settingsStudyRemindersSub => 'اختر وقت التذكير';

  @override
  String get settingsSync => 'إعدادات المزامنة';

  @override
  String get settingsSyncSub => 'اختر ما تريد مزامنته';

  @override
  String get settingsCache => 'إدارة الذاكرة المؤقتة';

  @override
  String get settingsCacheSub => 'عرض البيانات المخزّنة مؤقتًا وإدارتها';

  @override
  String get settingsDownloads => 'التنزيلات';

  @override
  String get settingsDownloadsSub => 'حجم الوحدات وشبكة Wi-Fi والحذف';

  @override
  String get settingsAppVersion => 'إصدار التطبيق';

  @override
  String get settingsTerms => 'شروط الخدمة';

  @override
  String get settingsPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get settingsHelp => 'المساعدة والدعم';

  @override
  String get settingsLogoutConfirm => 'هل تريد تسجيل الخروج؟';

  @override
  String get settingsFeaturesGuide => 'دليل الميزات';

  @override
  String get settingsGamesTour => 'كيف تعمل الألعاب';

  @override
  String get lowBandwidthTitle => 'وضع البيانات المنخفضة';

  @override
  String get lowBandwidthAutoOn => 'مُفعّل لأن توفير البيانات مُفعّل';

  @override
  String get lowBandwidthManualOn => 'مُفعّل حتى توقفه';

  @override
  String get lowBandwidthOff => 'متوقف';

  @override
  String get lessonExit => 'الخروج من الدرس';

  @override
  String get lessonQuitTitle => 'هل تريد مغادرة هذا الدرس؟';

  @override
  String get lessonQuitBody =>
      'أنت تُبلي حسنًا. بضع دقائق أخرى وتُنهي هذا الدرس.';

  @override
  String get lessonKeepLearning => 'تابع التعلّم';

  @override
  String get lessonEndSession => 'إنهاء الدرس';

  @override
  String get lessonPreparing => 'جارٍ تحضير درسك';

  @override
  String get lessonLoadFailedTitle => 'لنحاول مرة أخرى';

  @override
  String get lessonRetry => 'إعادة المحاولة';

  @override
  String lessonProgressLabel(int current, int total, int percent) {
    return 'تقدّم الدرس. القسم $current من $total. اكتمل $percent بالمئة.';
  }

  @override
  String lessonSectionLabel(int current, int total) {
    return 'القسم $current من $total';
  }

  @override
  String get lessonContinueNext => 'المتابعة إلى القسم التالي';

  @override
  String pointsCount(int count) {
    return '$count نقطة';
  }

  @override
  String lessonQuitRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تبقّى $count قسم',
      many: 'تبقّى $count قسمًا',
      few: 'تبقّت $count أقسام',
      two: 'تبقّى قسمان',
      one: 'تبقّى قسم واحد',
      zero: 'لم يتبقَّ أي قسم',
    );
    return '$_temp0';
  }

  @override
  String get homeSearchLanguagesLabel => 'ابحث عن اللغات';

  @override
  String get homeSearchLanguagesAction => 'ابحث عن اللغات';

  @override
  String get homeOpenMenu => 'فتح القائمة';

  @override
  String get homeMenu => 'القائمة';

  @override
  String get homeFeaturedLanguages => 'لغات مميّزة';

  @override
  String get homeNoLanguagesTitle => 'لا توجد لغات بعد';

  @override
  String get homeNoLanguagesBody =>
      'ما زلنا نضيف لغات لمنطقتك. ابحث لترى المتاح، أو عد قريبًا.';

  @override
  String homeComingSoonSnack(String name) {
    return '$name قادمة قريبًا. نضع عليها اللمسات الأخيرة.';
  }

  @override
  String get homeOfflineTitle => 'أنت غير متصل';

  @override
  String get homeOfflineBody =>
      'تحقّق من اتصالك. سنعيد تحميل لغاتك فور عودتك إلى الإنترنت.';

  @override
  String get homeTryAgain => 'حاول مجددًا';

  @override
  String get homeLoadingLanguages => 'جارٍ تحميل لغاتك...';

  @override
  String get homeComingSoon => 'قريبًا';

  @override
  String homePercentComplete(int percent) {
    return 'اكتمل $percent%';
  }

  @override
  String get homeStartLearning => 'ابدأ التعلّم';

  @override
  String homeCardLocked(String name) {
    return 'بطاقة لغة $name، قريبًا، غير متاحة بعد';
  }

  @override
  String homeCardProgress(String name, int percent) {
    return 'بطاقة لغة $name، اكتمل $percent%';
  }

  @override
  String homeCardStart(String name) {
    return 'بطاقة لغة $name، ابدأ التعلّم';
  }

  @override
  String homeFlag(String name) {
    return 'صورة $name';
  }

  @override
  String get homeGuardianTitle => 'بانتظار وليّ الأمر';

  @override
  String get homeGuardianBody =>
      'الدروس متاحة. تبقى الدردشة والقرية والمشتريات متوقفة حتى يوافق وليّ الأمر.';

  @override
  String get homeGuardianLabel =>
      'بانتظار وليّ الأمر. الدروس متاحة، لكن الدردشة والقرية والمشتريات تبقى متوقفة حتى يوافق وليّ الأمر.';

  @override
  String homeWelcomeBack(String name) {
    return 'مرحبًا بعودتك، $name';
  }

  @override
  String get homeLearner => 'متعلّم';

  @override
  String get homeStreakNone => 'اختر لغة وابدأ سلسلتك اليوم.';

  @override
  String get homeStreakOne => 'هذا يومك الأول، حافظ على سلسلتك اليوم.';

  @override
  String homeStreakMany(int count) {
    return 'سلسلتك $count يومًا، واصل!';
  }

  @override
  String homeStreakBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String homeStreakSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سلسلة $count يومًا',
      few: 'سلسلة $count أيام',
      two: 'سلسلة يومين',
      one: 'سلسلة يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyGoals => 'الأهداف اليومية';

  @override
  String homeGoalRing(int percent) {
    return 'تقدّم هدف اليوم: $percent%';
  }

  @override
  String get homeGoalCaption => 'اليوم';

  @override
  String homeWordOfDay(String word, String language) {
    return 'كلمة اليوم: $word، وتعني «مرحبًا» في $language';
  }

  @override
  String get homeLangHausa => 'الهوسا';

  @override
  String get homeLangPidgin => 'البيدجن';

  @override
  String get homeLangSwahili => 'السواحيلية';

  @override
  String get homeLangYoruba => 'اليوروبا';

  @override
  String get homeLangZulu => 'الزولو';

  @override
  String get homeLangIgbo => 'الإيغبو';

  @override
  String homeContinueTitle(String name) {
    return 'تابع $name';
  }

  @override
  String homeContinueLabel(String name, int percent) {
    return 'تابع $name، اكتمل $percent%';
  }

  @override
  String get homeErrorTitle => 'تعذّر تحميل لغاتك';

  @override
  String get homeErrorBody =>
      'المشكلة من جهتنا. تقدّمك محفوظ، فحاول مجددًا بعد قليل.';

  @override
  String get homeKidsTitle => 'وضع الأطفال مفعّل';

  @override
  String get homeKidsBody =>
      'كل الدروس متاحة. الدردشة والقرية والمشتريات متوقفة.';

  @override
  String get homeKidsLabel =>
      'وضع الأطفال مفعّل. كل الدروس متاحة. الدردشة والقرية والمشتريات متوقفة.';

  @override
  String get lessonNewPhrase => 'عبارة جديدة';

  @override
  String get lessonExampleLabel => 'مثال';

  @override
  String get lessonListen => 'استمع';

  @override
  String get lessonListenSlowly => 'استمع ببطء';

  @override
  String get lessonTutorialAudio => 'صوت الدرس';

  @override
  String get lessonTutorialVideo => 'فيديو الدرس';

  @override
  String lessonQuestionOf(int current, int total) {
    return 'السؤال $current من $total';
  }

  @override
  String lessonQuestionProgress(int current, int total, int percent) {
    return 'السؤال $current من $total. اكتمل $percent بالمئة.';
  }

  @override
  String get lessonPrevious => 'السابق';

  @override
  String get lessonPreviousQuestion => 'السؤال السابق';

  @override
  String get lessonCheck => 'تحقّق';

  @override
  String get lessonCheckAnswer => 'تحقّق من الإجابة';

  @override
  String get lessonNext => 'التالي';

  @override
  String get lessonNextQuestion => 'السؤال التالي';

  @override
  String get lessonFinish => 'إنهاء';

  @override
  String get lessonFinishQuiz => 'إنهاء الاختبار';

  @override
  String get lessonPickFirst => 'اختر إجابة أولًا، ثم نتحقق منها معًا.';

  @override
  String get lessonCorrectTitle => 'أحسنت!';

  @override
  String get lessonCorrectBody => 'إجابة صحيحة. واصل التقدّم.';

  @override
  String get lessonIncorrectTitle => 'ليس تمامًا';

  @override
  String lessonCorrectAnswer(String answer) {
    return 'الإجابة الصحيحة: $answer';
  }

  @override
  String lessonOptionLabel(String letter, String text) {
    return 'خيار الإجابة $letter: $text.';
  }

  @override
  String get lessonOptionSelected => 'محدّد';

  @override
  String lessonQuestionLabel(String question) {
    return 'السؤال. $question';
  }

  @override
  String lessonHintLabel(String hint) {
    return 'تلميح: $hint';
  }

  @override
  String get lessonFunFact => 'معلومة طريفة';

  @override
  String get lessonNotReadyTitle => 'هذا الجزء غير جاهز بعد';

  @override
  String get lessonNotReadyBody => 'ما زلنا نُعدّ هذه الأسئلة. عُد بعد قليل.';

  @override
  String get lessonLoadFailedBody =>
      'تحقّق من اتصالك وحاول مجددًا. تقدّمك محفوظ.';

  @override
  String lessonAvatarLabel(String points) {
    return 'ملفك الشخصي، $points';
  }

  @override
  String get lcMsgGreat => 'ثقتك في المحادثة تكبر فعلًا.';

  @override
  String get lcMsgGood => 'هذا الدرس دفعك إلى الأمام. أحسنت.';

  @override
  String get lcMsgSteady => 'كل جلسة تقوّي ذاكرتك. واصل.';

  @override
  String get lcMsgReview => 'مراجعة قصيرة في المرة القادمة ستثبّت ما تعلمته.';

  @override
  String get lcMsgNoQuiz =>
      'تعرّفت اليوم على عبارات جديدة، وستعود في اختبارك القادم.';

  @override
  String get lcStatXp => 'نقاط الخبرة';

  @override
  String get lcStatAccuracy => 'الدقة';

  @override
  String get lcStatTime => 'الوقت';

  @override
  String get lcNoQuizValue => 'بلا اختبار';

  @override
  String lcPercent(int value) {
    return '$value٪';
  }

  @override
  String lcTimeMinSec(int m, int s) {
    return '$m د $s ث';
  }

  @override
  String lcTimeSec(int s) {
    return '$s ث';
  }

  @override
  String lcBestRun(int count) {
    return 'أفضل سلسلة: $count متتالية';
  }

  @override
  String lcComboBonus(int xp) {
    return 'مكافأة السلسلة +$xp XP';
  }

  @override
  String get lcContinue => 'متابعة';

  @override
  String get lcShare => 'مشاركة';

  @override
  String get lcContinueA11y => 'المتابعة إلى الدرس التالي';

  @override
  String get lcShareA11y => 'شارك نتيجتك';

  @override
  String get lcOffline =>
      'أنت غير متصل. تقدّمك محفوظ على هذا الهاتف، وستعود المشاركة عند عودة الاتصال.';

  @override
  String lcSummaryA11y(int xp, String accuracy, String time) {
    return 'اكتمل الدرس. $xp نقطة خبرة. الدقة $accuracy. الوقت $time.';
  }

  @override
  String get lcHeroA11y => 'أمارا وكوفي يهتفان فرحًا';

  @override
  String get profOverview => 'نظرة عامة';

  @override
  String get profAccount => 'الحساب';

  @override
  String get profWallet => 'المحفظة';

  @override
  String profStreakDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get profStreakLabel => 'سلسلة الأيام';

  @override
  String get profStreakZero => 'ابدأ اليوم';

  @override
  String profXpValue(int count) {
    return '$count XP';
  }

  @override
  String get profXpLabel => 'مجموع نقاط الخبرة';

  @override
  String profRankValue(int rank) {
    return '#$rank';
  }

  @override
  String get profRankLabel => 'الترتيب العالمي';

  @override
  String get profRankNone => 'بلا ترتيب بعد';

  @override
  String get profLevelLabel => 'المستوى';

  @override
  String get profLevelNone => 'في البداية';

  @override
  String get profPrivateValue => 'خاص';

  @override
  String get profPrivateHint => 'ملفك خاص، لذلك يبقى ترتيبك مخفيًا عن الآخرين.';

  @override
  String profLearning(String language) {
    return 'تتعلّم $language';
  }

  @override
  String get profEdit => 'تعديل الملف الشخصي';

  @override
  String get profChangePassword => 'تغيير كلمة المرور';

  @override
  String get profFeedback => 'شاركنا رأيك';

  @override
  String get profAbout => 'من نحن';

  @override
  String get profPolicy => 'الخصوصية وسياسة الاستخدام';

  @override
  String get profDelete => 'حذف حسابك';

  @override
  String get profDeleted => 'تم حذف الحساب';

  @override
  String get profLoading => 'جارٍ تحميل ملفك…';

  @override
  String get profErrorTitle => 'تعذّر تحميل ملفك';

  @override
  String get profErrorBody =>
      'تحقّق من اتصالك وحاول مجددًا. لن يضيع شيء مما تعلّمته.';

  @override
  String get profRetry => 'حاول مجددًا';

  @override
  String get profOffline => 'أنت غير متصل. نعرض ملفك المحفوظ.';

  @override
  String get profNgwenya => 'نغوينيا';

  @override
  String get profCowries => 'الودع';

  @override
  String get profBeads => 'الخرز';

  @override
  String get profOpenLeaderboard => 'افتح لوحة المتصدّرين';

  @override
  String get pgTitle => 'تقدّمك';

  @override
  String get pgThisWeek => 'هذا الأسبوع';

  @override
  String pgMinutes(int count) {
    return '$count د';
  }

  @override
  String pgVsUp(int count) {
    return '$count د أكثر من الأسبوع الماضي';
  }

  @override
  String pgVsDown(int count) {
    return '$count د أقل من الأسبوع الماضي';
  }

  @override
  String get pgVsSame => 'مثل الأسبوع الماضي';

  @override
  String get pgWordsLearned => 'كلمات تعلّمتها';

  @override
  String get pgKnownWords => 'كلمات تعرفها';

  @override
  String get pgListening => 'الاستماع';

  @override
  String get pgSpeaking => 'التحدّث';

  @override
  String pgHours(String value) {
    return '$value س';
  }

  @override
  String get pgDaily => 'الدقائق في اليوم';

  @override
  String get pgCalendar => 'آخر 4 أسابيع';

  @override
  String pgActiveDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا نشطًا',
      few: '$count أيام نشطة',
      two: 'يومان نشطان',
      one: 'يوم نشط واحد',
      zero: 'لا أيام نشطة بعد',
    );
    return '$_temp0';
  }

  @override
  String get pgActivities => 'الوقت حسب النشاط';

  @override
  String get pgActLessons => 'الدروس';

  @override
  String get pgActQuizzes => 'الاختبارات';

  @override
  String get pgActGames => 'الألعاب';

  @override
  String get pgActChat => 'تمرين المحادثة';

  @override
  String get pgActStories => 'القصص';

  @override
  String get pgActReading => 'القراءة';

  @override
  String get pgActWriting => 'الكتابة';

  @override
  String get pgActOther => 'تمارين أخرى';

  @override
  String get pgOfflineCount => 'الأيام دون اتصال تُحتسب أيضًا.';

  @override
  String get pgOffline => 'أنت غير متصل. نعرض التقدّم المحفوظ على هذا الجهاز.';

  @override
  String get pgEmptyTitle => 'تقدّمك يبدأ من هنا';

  @override
  String get pgEmptyBody =>
      'أنهِ درسًا وستظهر هنا دقائقك وكلماتك وأيامك النشطة.';

  @override
  String get pgLoading => 'جارٍ تحميل تقدّمك…';

  @override
  String get pgErrorTitle => 'تعذّر تحميل تقدّمك';

  @override
  String get pgErrorBody =>
      'تقدّمك محفوظ على هذا الجهاز. حاول مجددًا بعد قليل.';

  @override
  String get pgRetry => 'حاول مجددًا';

  @override
  String get pgPrivate => 'تقدّمك خاص. أنت وحدك من يراه.';

  @override
  String pgDayA11y(String day, int count) {
    return '$day: $count دقيقة';
  }

  @override
  String pgCalA11y(String summary) {
    return 'تقويم النشاط: $summary';
  }

  @override
  String get pgOverviewTitle => 'المجاميع';

  @override
  String get profTitle => 'الملف الشخصي';

  @override
  String get profClose => 'إغلاق';

  @override
  String get profThisWeek => 'هذا الأسبوع';

  @override
  String get profSeeProgress => 'عرض كل التقدّم';

  @override
  String profDayA11y(String day, String status) {
    return '$day: $status';
  }

  @override
  String get profDayDone => 'تدرّبت';

  @override
  String get profDayMissed => 'بلا تدريب';

  @override
  String get profLanguages => 'اللغات';

  @override
  String profLangProgress(String level, int percent) {
    return 'المستوى $level · $percent٪';
  }

  @override
  String get profLangEmpty => 'اختر لغة من الصفحة الرئيسية لتبدأ رحلتك.';

  @override
  String get profBadges => 'الإنجازات';

  @override
  String profBadgesCount(int done, int total) {
    return '$done من $total مفتوحة';
  }

  @override
  String get profViewAll => 'عرض الكل';

  @override
  String profBadgeLocked(String name) {
    return '$name، مقفل';
  }

  @override
  String get profShareTitle => 'شارك تقدّمك';

  @override
  String get profShareBody => 'أرسل بطاقة بسلسلتك ونقاطك.';

  @override
  String get profShare => 'مشاركة';

  @override
  String profShareText(String language, int streak, int xp) {
    return 'أتعلّم $language على LingAfriq: سلسلة $streak يومًا و$xp نقطة خبرة!';
  }

  @override
  String get profHelpLegal => 'المساعدة والشؤون القانونية';

  @override
  String get profAboutApp => 'عن LingAfriq';

  @override
  String get profSecurity => 'الحساب والأمان';

  @override
  String get profTeenBadge => 'ملف شخصي خاص';

  @override
  String get profTeenTitle => 'يبقى ملفك الشخصي خاصًا';

  @override
  String get profTeenHidden => 'ترتيبك واسمك مخفيان من لوحات الصدارة.';

  @override
  String get profTeenNoDm => 'لا يمكن للبالغين إرسال رسائل مباشرة إليك.';

  @override
  String get profTeenParent => 'حسابك مرتبط بوليّ أمر وافق عليه.';

  @override
  String get pgClose => 'إغلاق';

  @override
  String get pgStreakTitle => 'السلسلة الحالية';

  @override
  String pgStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سلسلة $count يومًا',
      few: 'سلسلة $count أيام',
      two: 'سلسلة يومين',
      one: 'سلسلة يوم واحد',
      zero: 'لا توجد سلسلة بعد',
    );
    return '$_temp0';
  }

  @override
  String pgNextGoal(int left, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left يومًا متبقيًا لهدف $goal يومًا',
      few: '$left أيام متبقية لهدف $goal يومًا',
      two: 'يومان متبقيان لهدف $goal يومًا',
      one: 'يوم واحد متبقٍ لهدف $goal يومًا',
    );
    return '$_temp0';
  }

  @override
  String pgMilestoneHit(int goal) {
    return 'إنجاز! $goal يومًا متتاليًا';
  }

  @override
  String get pgStreakStart => 'تدرّب اليوم لتشعل سلسلتك.';

  @override
  String get pgErrorSaved => 'لن تتأثر سلسلتك وأيام تدريبك.';

  @override
  String get subTitle => 'LingAfriq Plus';

  @override
  String get subClose => 'إغلاق';

  @override
  String get subPlusBadge => 'بلس';

  @override
  String get subHeadline => 'تعلّم أسرع مع إضافات اختيارية';

  @override
  String get subFreeForever =>
      'كل درس ولعبة وقصة تبقى مجانية للأبد. بلس يضيف مزايا إضافية فقط.';

  @override
  String get subOffline =>
      'أنت غير متصل. الشراء يحتاج اتصالًا، لكن كل دروسك ما زالت تعمل.';

  @override
  String get subWhatYouGet => 'ما يضيفه بلس';

  @override
  String get subBenefitOffline => 'نزّل كل وحدة لتتعلم دون اتصال';

  @override
  String get subBenefitChat => 'محادثات تدريب غير محدودة مع معلّمك';

  @override
  String get subBenefitSpeaking => 'تقييم مفصّل للنطق والنغمات';

  @override
  String get subBenefitNoAds => 'بلا إعلانات أبدًا';

  @override
  String subYouHavePlus(String plan) {
    return 'لديك $plan. شكرًا لدعمك اللغات الأفريقية!';
  }

  @override
  String get subChoosePlan => 'اختر خطة';

  @override
  String get subPriceError =>
      'We couldn\'t load store prices. Retry to try again.';

  @override
  String get subPlanMonthly => 'بلس الشهري';

  @override
  String get subPlanMonthlyDetail => 'يُحتسب كل شهر. ألغِ في أي وقت.';

  @override
  String get subPlanFamily => 'بلس العائلي';

  @override
  String get subPlanFamilyDetail => 'حتى 4 متعلمين. يُحتسب كل شهر.';

  @override
  String get subPlanLifetime => 'بلس مدى الحياة';

  @override
  String get subPlanLifetimeDetail => 'ادفع مرة واحدة. بلا تجديد.';

  @override
  String get subMostPopular => 'الأكثر شيوعًا';

  @override
  String subPerMonth(String price) {
    return '$price / شهريًا';
  }

  @override
  String subOnce(String price) {
    return '$price مرة واحدة';
  }

  @override
  String get subHowTrialWorks => 'كيف تعمل تجربتك المجانية';

  @override
  String get subStepToday => 'اليوم';

  @override
  String get subStepTodayBody => 'كل مزايا بلس مفتوحة.';

  @override
  String subStepDay(int day) {
    return 'اليوم $day';
  }

  @override
  String get subStepRemindBody => 'نذكّرك قبل انتهاء التجربة.';

  @override
  String subStepChargeBody(String price) {
    return 'يُخصم $price ما لم تلغِ قبل ذلك.';
  }

  @override
  String subStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ابدأ تجربة مجانية لمدة $days يوم',
      many: 'ابدأ تجربة مجانية لمدة $days يومًا',
      few: 'ابدأ تجربة مجانية لمدة $days أيام',
      two: 'ابدأ تجربة مجانية لمدة يومين',
      one: 'ابدأ تجربة مجانية لمدة يوم واحد',
      zero: 'ابدأ تجربة مجانية لمدة 0 أيام',
    );
    return '$_temp0';
  }

  @override
  String get subGetPlus => 'احصل على بلس الشهري';

  @override
  String get subGetFamily => 'احصل على بلس العائلي';

  @override
  String get subGetLifetime => 'احصل على بلس مدى الحياة';

  @override
  String subFineTrial(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'مجانًا لمدة $days يوم، ثم $price شهريًا. ألغِ في أي وقت من إعدادات المتجر.',
      many:
          'مجانًا لمدة $days يومًا، ثم $price شهريًا. ألغِ في أي وقت من إعدادات المتجر.',
      few:
          'مجانًا لمدة $days أيام، ثم $price شهريًا. ألغِ في أي وقت من إعدادات المتجر.',
      two:
          'مجانًا لمدة يومين، ثم $price شهريًا. ألغِ في أي وقت من إعدادات المتجر.',
      one:
          'مجانًا لمدة يوم واحد، ثم $price شهريًا. ألغِ في أي وقت من إعدادات المتجر.',
      zero:
          'مجانًا لمدة 0 أيام، ثم $price شهريًا. ألغِ في أي وقت من إعدادات المتجر.',
    );
    return '$_temp0';
  }

  @override
  String subFineMonthly(String price) {
    return '$price شهريًا، يتجدد تلقائيًا. ألغِ في أي وقت من إعدادات المتجر.';
  }

  @override
  String subFineOnce(String price) {
    return 'دفعة واحدة بقيمة $price. لا يوجد تجديد.';
  }

  @override
  String get subKeepFree => 'تابع التعلّم مجانًا';

  @override
  String get subRestore => 'استعادة المشتريات';

  @override
  String get subRestored => 'تمت استعادة المشتريات';

  @override
  String get subRestoreNone => 'لم يتم العثور على مشتريات لاستعادتها';

  @override
  String get subLoading => 'جارٍ تحميل الخطط';

  @override
  String get subParentTitle => 'بلس يحتاج إلى شخص بالغ';

  @override
  String get subParentBody =>
      'كل ما تتعلمه يبقى مجانيًا. اطلب من وليّ أمرك إن أردت مزايا بلس.';

  @override
  String get subAskParent => 'وليّ الأمر هنا';

  @override
  String get subGateTitle => 'للبالغين';

  @override
  String subGateQuestion(int a, int b) {
    return 'كم يساوي $a × $b؟';
  }

  @override
  String get subGateWrong => 'هذا غير صحيح. حاول مرة أخرى.';

  @override
  String get subGateContinue => 'متابعة';

  @override
  String get subCancel => 'إلغاء';

  @override
  String get lsTitle => 'ابحث عن لغة';

  @override
  String get lsAsk => 'أي لغة تريد أن تستكشف اليوم؟';

  @override
  String get lsAskChild => 'بأي لغة سنلعب اليوم؟';

  @override
  String get lsHint => 'ابحث: اليوروبا، السواحيلية، الزولو…';

  @override
  String get lsContinue => 'تابع التعلّم';

  @override
  String get lsAll => 'كل اللغات';

  @override
  String get lsSoon => 'قريبًا';

  @override
  String get lsNew => 'ابدأ من الصفر';

  @override
  String lsPercent(int p) {
    return 'أُنجز $p٪';
  }

  @override
  String lsNoMatch(String q) {
    return 'لا توجد لغة تطابق «$q»';
  }

  @override
  String get lsNoMatchBody => 'تحقّق من الإملاء أو جرّب اسم اللغة بلغتها.';

  @override
  String get lsClear => 'امسح البحث';

  @override
  String get lsEmptyTitle => 'لا توجد لغات بعد';

  @override
  String get lsEmptyBody => 'دورات جديدة في الطريق. عُد قريبًا.';

  @override
  String get lsOfflineTitle => 'أنت غير متصل';

  @override
  String get lsOfflineBody => 'اتصل بالإنترنت لترى كل اللغات.';

  @override
  String get lsErrorTitle => 'تعذّر تحميل اللغات';

  @override
  String get lsErrorBody => 'تقدّمك محفوظ. حاول مجددًا بعد قليل.';

  @override
  String get lsRetry => 'حاول مجددًا';

  @override
  String get lsBack => 'رجوع';

  @override
  String get lsLoading => 'جارٍ تحميل اللغات';

  @override
  String get lbTitle => 'لوحة الصدارة';

  @override
  String get lbBack => 'رجوع';

  @override
  String get lbGlobal => 'عالمي';

  @override
  String get lbTribe => 'قبيلتي';

  @override
  String get lbCountry => 'بلدي';

  @override
  String get lbWeek => 'هذا الأسبوع';

  @override
  String get lbLeader => 'صاحب الصدارة هذا الأسبوع';

  @override
  String get lbColRank => 'المركز';

  @override
  String get lbColLearner => 'المتعلّم';

  @override
  String get lbColXp => 'نقاط';

  @override
  String lbXp(int xp) {
    return '$xp نقطة';
  }

  @override
  String lbStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'سلسلة $days يوم',
      many: 'سلسلة $days يومًا',
      few: 'سلسلة $days أيام',
      two: 'سلسلة يومين',
      one: 'سلسلة يوم واحد',
      zero: 'سلسلة 0 أيام',
    );
    return '$_temp0';
  }

  @override
  String lbUp(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'صعد $n مركز',
      many: 'صعد $n مركزًا',
      few: 'صعد $n مراكز',
      two: 'صعد مركزين',
      one: 'صعد مركزًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String lbDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'نزل $n مركز',
      many: 'نزل $n مركزًا',
      few: 'نزل $n مراكز',
      two: 'نزل مركزين',
      one: 'نزل مركزًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String lbRankN(int n) {
    return 'المركز $n';
  }

  @override
  String get lbYou => 'أنت';

  @override
  String lbYourRank(int n) {
    return 'مركزك: #$n';
  }

  @override
  String get lbUnranked => 'أكمل درسًا لتنضم إلى لوحة هذا الأسبوع';

  @override
  String get lbFriendly =>
      'الجميع يبدأ من جديد كل اثنين. المهم هو التدرّب، لا السرعة.';

  @override
  String lbLearner(int n) {
    return 'متعلّم $n';
  }

  @override
  String get lbMinorTeen =>
      'ملفك خاص: يراك الآخرون باسم «متعلّم»، ولا يرون اسمك أبدًا.';

  @override
  String get lbMinorChild =>
      'الأسماء مخفية ليبقى الجميع بأمان. ويمكنك أن ترى تقدّمك!';

  @override
  String get lbNoTribeTitle => 'اختر قبيلة أولًا';

  @override
  String get lbNoTribeBody => 'انضم إلى قبيلة لترى أداء مجموعتك هذا الأسبوع.';

  @override
  String get lbPickTribe => 'اختر قبيلة';

  @override
  String get lbNoCountryTitle => 'أضف بلدك';

  @override
  String get lbNoCountryBody =>
      'حدّد بلدك في ملفك لترى المتعلّمين القريبين منك.';

  @override
  String get lbEmptyTitle => 'لا ترتيب بعد هذا الأسبوع';

  @override
  String get lbEmptyBody => 'أكمل درسًا وقد تكون الأول في اللوحة.';

  @override
  String get lbErrorTitle => 'تعذّر تحميل اللوحة';

  @override
  String get lbErrorBody => 'نقاطك محفوظة. حاول مجددًا بعد قليل.';

  @override
  String get lbOfflineTitle => 'أنت غير متصل';

  @override
  String get lbOfflineBody =>
      'يتحدّث الترتيب عند عودتك للاتصال. الدروس التي تكملها دون اتصال تُحتسب.';

  @override
  String get lbRetry => 'حاول مجددًا';

  @override
  String get lbLoading => 'جارٍ تحميل لوحة الصدارة';

  @override
  String get lbMore => 'جارٍ تحميل المزيد';

  @override
  String get rmTitle => 'تذكيرات الدراسة';

  @override
  String get rmBack => 'رجوع';

  @override
  String get rmPreviewApp => '⁦LingAfriq⁩ · الآن';

  @override
  String get rmPreviewBody => '⁦Ẹ kú àárọ̀!⁩ خمس دقائق من اليوروبا؟';

  @override
  String get rmPreviewOff =>
      'التذكيرات متوقفة. شغّلها لتصلك دفعة لطيفة واحدة يوميًا.';

  @override
  String get rmMaster => 'تذكير التدرّب اليومي';

  @override
  String get rmMasterSub => 'مرة واحدة يوميًا على الأكثر، ولا يصل ليلًا أبدًا.';

  @override
  String get rmWhen => 'متى نذكّرك؟';

  @override
  String get rmMorning => 'صباحًا';

  @override
  String get rmLunch => 'الظهر';

  @override
  String get rmEvening => 'مساءً';

  @override
  String get rmCustom => 'وقت آخر';

  @override
  String rmQuiet(String start, String end) {
    return 'ساعات الهدوء ⁦$start–$end⁩: لا نرسل شيئًا خلالها.';
  }

  @override
  String rmQuietClash(String time) {
    return 'هذا الوقت ضمن ساعات الهدوء، لذا ضبطناه على ⁦$time⁩.';
  }

  @override
  String get rmTimezone => 'المنطقة الزمنية';

  @override
  String get rmUseDevice => 'استخدم منطقة الهاتف';

  @override
  String get rmAbout => 'ما نذكّرك به';

  @override
  String get rmGoal => 'الهدف اليومي';

  @override
  String get rmGoalSub => 'دفعة لطيفة لإكمال هدف اليوم.';

  @override
  String get rmRhythm => 'محطات التدرّب';

  @override
  String get rmRhythmSub => 'نحتفل بإنجازاتك ولا نُشعرك بالذنب أبدًا.';

  @override
  String get rmSync => 'محفوظة في حسابك، فتعود بعد إعادة التثبيت.';

  @override
  String get rmBlockedTitle => 'الإشعارات محظورة';

  @override
  String get rmBlockedBody =>
      'هاتفك يحظر ⁦LingAfriq⁩. اسمح بالإشعارات من الإعدادات لتصلك التذكيرات.';

  @override
  String get rmOpenSettings => 'افتح الإعدادات';

  @override
  String get rmOffline =>
      'أنت غير متصل. التغييرات محفوظة على هذا الهاتف وتُزامن لاحقًا.';

  @override
  String get rmCheckError => 'تعذّر التحقق من إذن الإشعارات.';

  @override
  String get rmRetry => 'حاول مجددًا';

  @override
  String get rmLoading => 'جارٍ التحقق من إعدادات الإشعارات';

  @override
  String get rmChild =>
      'لا تصل تذكيرات المتعلّمين الصغار ليلًا أبدًا، ويمكن لأحد الكبار إيقافها في أي وقت.';

  @override
  String get rmMasterA11y => 'المفتاح الرئيسي لتذكيرات الدراسة';

  @override
  String get gmTitle => 'الألعاب';

  @override
  String get gmBack => 'رجوع';

  @override
  String get gmWelcome => 'مرحبًا بك في مساحتك للعب.';

  @override
  String gmWelcomeSub(String language) {
    return 'كل لعبة تدرّبك على $language.';
  }

  @override
  String get gmLanguage => 'لغة التدرّب';

  @override
  String get gmFeatured => 'اختيار اليوم';

  @override
  String get gmPlay => 'العب';

  @override
  String get gmCore => 'الأساسية';

  @override
  String get gmCultural => 'الثقافية';

  @override
  String gmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لعبة',
      many: '$count لعبة',
      few: '$count ألعاب',
      two: 'لعبتان',
      one: 'لعبة واحدة',
      zero: 'لا ألعاب',
    );
    return '$_temp0';
  }

  @override
  String get gmCatAll => 'الكل';

  @override
  String get gmCatVocabulary => 'المفردات';

  @override
  String get gmCatGrammar => 'القواعد';

  @override
  String get gmCatPronunciation => 'النطق';

  @override
  String get gmCatCultural => 'الثقافة';

  @override
  String get gmCatTraditional => 'تقليدية';

  @override
  String get gmEmpty => 'لا توجد ألعاب هنا بعد.';

  @override
  String get gmShowAll => 'اعرض كل الألعاب';

  @override
  String get gmOffline => 'أنت غير متصل، لذا هذه الألعاب المحفوظة على هاتفك.';

  @override
  String get gmSyncing => 'جارٍ البحث عن ألعاب جديدة';

  @override
  String get gmOpening => 'جارٍ فتح اللعبة…';

  @override
  String get gmLoadError => 'تعذّر تحميل هذه اللعبة.';

  @override
  String get gmRule1 => 'تعلّم واستمتع بهذا النمط من اللعب.';

  @override
  String get gmRule2 => 'ركّز على الدقة أولًا ثم السرعة.';

  @override
  String gmPlayA11y(String name, String category, String description) {
    return '$name، $category. $description';
  }

  @override
  String get peTitle => 'تعديل الملف الشخصي';

  @override
  String get peBack => 'رجوع';

  @override
  String get peAvatarEdit => 'تعديل الصورة الرمزية';

  @override
  String get peAvatarHint => 'اجعل صورتك الرمزية تشبهك، أو لا تشبهك أبدًا.';

  @override
  String get peAbout => 'عنك';

  @override
  String get peFirst => 'الاسم الأول';

  @override
  String get peLast => 'اسم العائلة';

  @override
  String peRequired(String field) {
    return 'يرجى إضافة $field.';
  }

  @override
  String get peHandle => 'المعرّف';

  @override
  String get peHandleNone => 'اختر معرّفًا ليجدك أصدقاؤك';

  @override
  String get peHandleEdit => 'تغيير المعرّف';

  @override
  String get peCountry => 'البلد';

  @override
  String get peCountryLocked => 'حُدّد عند التسجيل. تواصل مع الدعم لتغييره.';

  @override
  String get peEmail => 'البريد الإلكتروني';

  @override
  String get peSave => 'احفظ التغييرات';

  @override
  String get peSaving => 'جارٍ الحفظ…';

  @override
  String get peSaved => 'تم حفظ الملف الشخصي';

  @override
  String get peSaveError => 'تعذّر الحفظ. تغييراتك ما زالت هنا، فحاول مجددًا.';

  @override
  String get peMinorTip => 'نصيحة: استخدم لقبًا كمعرّف، لا اسمك الكامل.';

  @override
  String get peDanger => 'الحساب';

  @override
  String get peDelete => 'حذف الحساب';

  @override
  String get peDeleteSub => 'يحذف تقدّمك نهائيًا. لا يمكن التراجع عن ذلك.';

  @override
  String get peDeleteError => 'تعذّر حذف حسابك. يرجى المحاولة مجددًا.';

  @override
  String get peLoading => 'جارٍ تحميل ملفك الشخصي';

  @override
  String get dgTitle => 'الأهداف اليومية';

  @override
  String dgStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'سلسلة $n يوم',
      many: 'سلسلة $n يومًا',
      few: 'سلسلة $n أيام',
      two: 'سلسلة يومين',
      one: 'سلسلة يوم واحد',
      zero: 'سلسلة 0 أيام',
    );
    return '$_temp0';
  }

  @override
  String get dgStreakOn => 'واصل — تدرّب اليوم لتضيف يومًا.';

  @override
  String get dgStreakZero => 'أكمل هدفًا واحدًا اليوم لتبدأ سلسلة.';

  @override
  String dgRing(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'تم $done من $total هدف',
      many: 'تم $done من $total هدفًا',
      few: 'تم $done من $total أهداف',
      two: 'تم $done من هدفين',
      one: 'تم $done من هدف واحد',
    );
    return '$_temp0';
  }

  @override
  String get dgToday => 'اليوم';

  @override
  String get dgLessons => 'أكمل الدروس';

  @override
  String get dgQuizzes => 'أجب عن الاختبارات';

  @override
  String get dgGames => 'العب الألعاب';

  @override
  String get dgChat => 'تحدّث مع Polie';

  @override
  String get dgWords => 'تعلّم كلمات';

  @override
  String get dgGoal => 'هدف';

  @override
  String dgCount(int current, int target) {
    return '$current من $target';
  }

  @override
  String dgMinutes(int current, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$current من $target دقيقة',
      many: '$current من $target دقيقة',
      few: '$current من $target دقائق',
      two: '$current من دقيقتين',
      one: '$current من دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get dgDone => 'تم';

  @override
  String get dgStart => 'ابدأ';

  @override
  String get dgAllDone => 'أنجزت كل أهداف اليوم. نراك غدًا!';

  @override
  String get dgEmptyTitle => 'لا أهداف اليوم بعد';

  @override
  String get dgEmptyBody => 'اسحب للأسفل أو اضغط تحديث لتعيين أهداف اليوم.';

  @override
  String get dgRefresh => 'تحديث';

  @override
  String get dgSyncing => 'جارٍ مزامنة تقدّمك…';

  @override
  String get dgError =>
      'تعذّرت مزامنة الأهداف. نعرض التقدّم المحفوظ على هذا الجهاز.';

  @override
  String get dgRetry => 'إعادة المحاولة';

  @override
  String get dgPickLessons => 'اختر لغة للدروس';

  @override
  String get dgPickQuiz => 'اختر لغة للاختبار';

  @override
  String get dgLangError => 'تعذّر تحميل اللغات.';

  @override
  String dgGoalA11y(String title, String progress, String status) {
    return '$title، $progress، $status';
  }

  @override
  String get gmNameWordMatchAudio => 'مطابقة الكلمات بالصوت';

  @override
  String get gmDescWordMatchAudio => 'طابق الكلمات مع الصوت';

  @override
  String get gmNamePronunciationDuel => 'مبارزة النطق';

  @override
  String get gmDescPronunciationDuel => 'أتقن النطق';

  @override
  String get gmNameSpeedRoundRemix => 'الجولة السريعة';

  @override
  String get gmDescSpeedRoundRemix => 'مفردات بإيقاع سريع';

  @override
  String get gmNameStoryBuilder => 'صانع القصص';

  @override
  String get gmDescStoryBuilder => 'ابنِ قصصًا';

  @override
  String get gmNameRoleplayAdventure => 'مغامرة تقمّص الأدوار';

  @override
  String get gmDescRoleplayAdventure => 'محادثات تفاعلية';

  @override
  String get gmNameGrammarDetective => 'محقّق القواعد';

  @override
  String get gmDescGrammarDetective => 'حلّ ألغاز القواعد';

  @override
  String get gmNameListenAndSketch => 'استمع وارسم';

  @override
  String get gmDescListenAndSketch => 'ارسم ما تسمعه';

  @override
  String get gmNamePictureWordAssociation => 'مطابقة الصور والكلمات';

  @override
  String get gmDescPictureWordAssociation => 'طابق الكلمات مع الصور';

  @override
  String get gmNameMemoryMap => 'خريطة الذاكرة';

  @override
  String get gmDescMemoryMap => 'تحدّي الذاكرة';

  @override
  String get gmNameConversationRelay => 'تتابع المحادثة';

  @override
  String get gmDescConversationRelay => 'سلسِل المحادثات';

  @override
  String get gmNameGrammarJam => 'إيقاع القواعد';

  @override
  String get gmDescGrammarJam => 'لعبة قواعد على الإيقاع';

  @override
  String get gmNamePronunciationKaraoke => 'كاريوكي النطق';

  @override
  String get gmDescPronunciationKaraoke => 'غنِّ وانطق';

  @override
  String get gmNameQuizChef => 'طاهي الاختبار';

  @override
  String get gmDescQuizChef => 'حضّر إجاباتك';

  @override
  String get gmNameToneTrainer => 'مدرّب النغمات';

  @override
  String get gmDescToneTrainer => 'أتقن النطق النغمي';

  @override
  String get gmNameScrabbleSprintArena => 'سباق الكلمات';

  @override
  String get gmDescScrabbleSprintArena => 'كوّن كلمات تحت الضغط';

  @override
  String get gmNameProverbUnlocker => 'مفتاح الأمثال';

  @override
  String get gmDescProverbUnlocker => 'اكتشف الحكمة';

  @override
  String get gmNameDrumRhythmShadowing => 'إيقاع الطبل';

  @override
  String get gmDescDrumRhythmShadowing => 'تابع الإيقاع';

  @override
  String get gmNameClanLineageStoryBuilder => 'قصص العشيرة';

  @override
  String get gmDescClanLineageStoryBuilder => 'ابنِ قصص العشيرة';

  @override
  String get gmNameMarketBargainingSimulator => 'المساومة في السوق';

  @override
  String get gmDescMarketBargainingSimulator => 'تدرّب على المساومة';

  @override
  String get gmNameTaxiBusStopSurvival => 'النجاة في التاكسي';

  @override
  String get gmDescTaxiBusStopSurvival => 'تنقّل في المواصلات';

  @override
  String get gmNameFoodQuest => 'رحلة الطعام';

  @override
  String get gmDescFoodQuest => 'استكشف المطبخ';

  @override
  String get gmNameCallAndResponse => 'النداء والجواب';

  @override
  String get gmDescCallAndResponse => 'أنماط تقليدية';

  @override
  String get gmNameGreetingDiplomacyChallenge => 'دبلوماسية التحية';

  @override
  String get gmDescGreetingDiplomacyChallenge => 'أتقن التحيات';

  @override
  String get gmNameFolktaleReconstruction => 'إعادة بناء الحكايات';

  @override
  String get gmDescFolktaleReconstruction => 'أعد بناء القصص';

  @override
  String get gmNamePhraseSniper => 'قنّاص العبارات';

  @override
  String get gmDescPhraseSniper => 'استهدف العبارات';

  @override
  String get gmNameLiarLiar => 'كاذب كاذب';

  @override
  String get gmDescLiarLiar => 'اكتشف الحقيقة';

  @override
  String get gmNameVillageQuest => 'مغامرة القرية';

  @override
  String get gmDescVillageQuest => 'مغامرة استكشافية';

  @override
  String get gmNameAccentDecodingPuzzle => 'لغز اللهجات';

  @override
  String get gmDescAccentDecodingPuzzle => 'فكّ رموز اللهجات';

  @override
  String get gmNameFlashcardSafari => 'سفاري البطاقات';

  @override
  String get gmDescFlashcardSafari => 'مفردات السفاري';

  @override
  String get gmNameRapidTongueTwisterRace => 'سباق الألسن';

  @override
  String get gmDescRapidTongueTwisterRace => 'أتقن الجمل الصعبة النطق';

  @override
  String get gmNameEmojiTranslator => 'مترجم الرموز التعبيرية';

  @override
  String get gmDescEmojiTranslator => 'ترجم الرموز التعبيرية';

  @override
  String get gmNameRhythmTyping => 'الكتابة على الإيقاع';

  @override
  String get gmDescRhythmTyping => 'اكتب على الإيقاع';

  @override
  String get gmNameEldersBlessingsChallenge => 'بركات الكبار';

  @override
  String get gmDescEldersBlessingsChallenge => 'تعلّم عبارات البركة';

  @override
  String get gmNameMultilingualRelayRace => 'تتابع متعدد اللغات';

  @override
  String get gmDescMultilingualRelayRace => 'سباق تتابع بين اللغات';

  @override
  String get gmNameCulturalEtiquetteScenarios => 'آداب ثقافية';

  @override
  String get gmDescCulturalEtiquetteScenarios => 'تعلّم آداب التعامل';

  @override
  String get gmNameDrumToWordMatching => 'مطابقة الطبل والكلمات';

  @override
  String get gmDescDrumToWordMatching => 'طابق أنماط الطبل';

  @override
  String get gmNameMarketMonopolyChallenge => 'احتكار السوق';

  @override
  String get gmDescMarketMonopolyChallenge => 'مفاوضات استراتيجية في السوق';

  @override
  String get gmNameAyoMancala => '⁦Ayo⁩ (منقلة)';

  @override
  String get gmDescAyoMancala => 'لعبة لوحية تقليدية مع مفردات';

  @override
  String get gmNameSuweHopscotch => '⁦Suwe⁩ (الحجلة)';

  @override
  String get gmDescSuweHopscotch => 'ارمِ الحجر وتابع النغمات على الشبكة';

  @override
  String get gmNameLudoLanguage => 'لودو اللغات';

  @override
  String get gmDescLudoLanguage => 'لودو أفريقي بحركات تفتحها أسئلة اختيار';

  @override
  String get gmNameSnakesAndLaddersCultural => 'السلالم والثعابين (ثقافية)';

  @override
  String get gmDescSnakesAndLaddersCultural =>
      'سلالم الأمثال وثعابين تصحيح الأخطاء';

  @override
  String get gmNameWhotCardGame => '⁦Whot⁩ (ورق نيجيري)';

  @override
  String get gmDescWhotCardGame => 'قواعد ⁦Whot⁩ كاملة مع كلمة لكل ورقة';

  @override
  String get gcTitle => 'الدردشة العامة';

  @override
  String get gcChannelGeneral => 'عام';

  @override
  String get gcChannels => 'القنوات';

  @override
  String get gcSwitchChannel => 'تبديل القناة';

  @override
  String get gcRefresh => 'تحديث';

  @override
  String get gcFindUser => 'ابحث عن شخص';

  @override
  String get gcMore => 'المزيد';

  @override
  String get gcGuidelines => 'إرشادات المجتمع';

  @override
  String get gcMutedBlocked => 'المكتومون والمحظورون';

  @override
  String get gcPolieTitle => 'تدرّب على انفراد مع ⁦Polie⁩ (ذكاء اصطناعي)';

  @override
  String get gcPolieSub => 'لا تُنشر رسائلك في القنوات';

  @override
  String get gcEmptyTitle => 'لا توجد رسائل بعد';

  @override
  String get gcEmptyBody => 'ألقِ التحية وابدأ المحادثة.';

  @override
  String get gcSayHello => 'ألقِ التحية';

  @override
  String get gcHelloText => 'مرحبًا بالجميع! سعيد بالتعلّم معكم.';

  @override
  String get gcErrorTitle => 'تعذّر تحميل الرسائل';

  @override
  String get gcErrorBody => 'تحقّق من اتصالك وحاول مجددًا.';

  @override
  String get gcRetry => 'إعادة المحاولة';

  @override
  String get gcOffline => 'غير متصل · عرض الرسائل المحفوظة';

  @override
  String gcHidden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n رسالة مخفية من أشخاص مكتومين أو محظورين',
      many: '$n رسالة مخفية من أشخاص مكتومين أو محظورين',
      few: '$n رسائل مخفية من أشخاص مكتومين أو محظورين',
      two: 'رسالتان مخفيتان من أشخاص مكتومين أو محظورين',
      one: 'رسالة واحدة مخفية من أشخاص مكتومين أو محظورين',
    );
    return '$_temp0';
  }

  @override
  String get gcManage => 'إدارة';

  @override
  String get gcHint => 'اكتب رسالة… (⁦@Polie⁩ للمساعدة)';

  @override
  String get gcSend => 'إرسال';

  @override
  String get gcSending => 'جارٍ الإرسال…';

  @override
  String get gcYou => 'أنت';

  @override
  String get gcNow => 'الآن';

  @override
  String gcMinAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دقيقة',
      many: '$n دقيقة',
      few: '$n دقائق',
      two: 'دقيقتان',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String gcHourAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ساعة',
      many: '$n ساعة',
      few: '$n ساعات',
      two: 'ساعتان',
      one: 'ساعة',
    );
    return '$_temp0';
  }

  @override
  String get gcFlagged => 'أخفاه فريق الإشراف';

  @override
  String get gcShow => 'إظهار';

  @override
  String get gcSendFailed => 'لم تُرسل الرسالة. تحقّق من اتصالك.';

  @override
  String get gcPolieBusy => 'طلبات كثيرة إلى ⁦@Polie⁩. حاول بعد دقيقة تقريبًا.';

  @override
  String get gcSignIn => 'سجّل الدخول لإرسال الرسائل.';

  @override
  String gcActionsFor(String name) {
    return 'رسالة من $name';
  }

  @override
  String get gcMute => 'كتم';

  @override
  String get gcMuteSub => 'إخفاء رسائله على هذا الجهاز دون إبلاغه.';

  @override
  String get gcUnmute => 'إلغاء الكتم';

  @override
  String get gcReport => 'إبلاغ';

  @override
  String get gcReportSub => 'يراجع المشرفون كل بلاغ.';

  @override
  String get gcBlock => 'حظر';

  @override
  String get gcBlockSub => 'لن ترى رسائله ولقطاته في أي مكان.';

  @override
  String gcBlockConfirm(String name) {
    return 'حظر $name؟';
  }

  @override
  String get gcBlockConfirmBody =>
      'لن ترى رسائله أو لقطاته الجديدة. يمكنك إلغاء الحظر لاحقًا.';

  @override
  String get gcCancel => 'إلغاء';

  @override
  String get gcReasonTitle => 'لماذا تبلغ عن هذه الرسالة؟';

  @override
  String get gcReasonHarassment => 'تحرّش';

  @override
  String get gcReasonSpam => 'رسائل مزعجة';

  @override
  String get gcReasonHate => 'خطاب كراهية';

  @override
  String get gcReasonOther => 'شيء آخر';

  @override
  String gcReportSent(String ref) {
    return 'أُرسل البلاغ. المرجع $ref';
  }

  @override
  String get gcReportFailed => 'تعذّر إرسال البلاغ. حاول مجددًا.';

  @override
  String gcBlockedNote(String name) {
    return 'تم حظر $name';
  }

  @override
  String get gcBlockFailed => 'تعذّر الحظر. حاول مجددًا.';

  @override
  String gcMutedNote(String name) {
    return 'تم كتم $name';
  }

  @override
  String get gcMutedTitle => 'المكتومون';

  @override
  String get gcBlockedTitle => 'المحظورون';

  @override
  String get gcNobody => 'لا أحد';

  @override
  String get gcUnblock => 'إلغاء الحظر';

  @override
  String get gcProfileUnavailable => 'الملف الشخصي غير متاح لهذه الرسالة.';

  @override
  String get gcLockedTeenTitle => 'الدردشة العامة متاحة من سن 18';

  @override
  String get gcLockedTeenBody =>
      'حفاظًا على سلامتك، الدردشة المفتوحة مع الغرباء مخصّصة للبالغين. ما زال بإمكانك التدرّب مع ⁦Polie⁩ ومع صفّك.';

  @override
  String get gcLockedChildTitle => 'الدردشة العامة غير متاحة';

  @override
  String get gcLockedChildBody =>
      'لا يمكن لحسابات الأطفال استخدام الدردشة المفتوحة. واصل التعلّم بالدروس والألعاب و⁦Polie⁩.';

  @override
  String get gcLockedUnknownTitle => 'نحتاج إلى معرفة عمرك أولًا';

  @override
  String get gcLockedUnknownBody =>
      'الدردشة العامة للبالغين. ستظهر هنا بعد تأكيد عمر حسابك.';

  @override
  String get gcPracticePolie => 'تدرّب مع ⁦Polie⁩';

  @override
  String get gcChecking => 'جارٍ التحقق من الوصول…';

  @override
  String gcMessagesLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n رسالة',
      many: '$n رسالة',
      few: '$n رسائل',
      two: 'رسالتان',
      one: 'رسالة واحدة',
      zero: 'لا رسائل',
    );
    return '$_temp0';
  }

  @override
  String gcOpenProfile(String name) {
    return 'فتح ملف $name';
  }

  @override
  String get rbReasons => 'أسباب الإبلاغ';

  @override
  String get rbSendReport => 'إرسال البلاغ';

  @override
  String get rbSending => 'جارٍ إرسال البلاغ';

  @override
  String rbReceived(String ref) {
    return 'تم استلام البلاغ. المرجع $ref';
  }

  @override
  String get rbSendFailed => 'تعذّر الإرسال. حاول مرة أخرى.';

  @override
  String get rbBlockConfirm =>
      'هل تريد حظر هذا الشخص؟ لن ترى رسائله أو لقطاته الجديدة.';

  @override
  String get rbConfirmBlock => 'تأكيد الحظر';

  @override
  String get rbBlockUser => 'حظر المستخدم';

  @override
  String get rbBlockedNote => 'تم الحظر. لن ترى رسائله الجديدة.';

  @override
  String get rbBlockFailed => 'تعذّر حظر هذا الشخص. حاول مرة أخرى.';

  @override
  String get rbBlockedPeople => 'الأشخاص المحظورون';

  @override
  String get rbNoBlocked => 'لا يوجد أشخاص محظورون';

  @override
  String get rbHate => 'كراهية';

  @override
  String get rbOther => 'أخرى';

  @override
  String gcHeroTitle(String channel) {
    return 'مرحبًا بك في #$channel';
  }

  @override
  String gcHeroBody(String channel) {
    return 'هذه بداية #$channel. كن لطيفًا: يراجع المشرفون كل بلاغ.';
  }

  @override
  String gcGreetingIn(String greeting) {
    return 'قلها كأهلها: $greeting';
  }

  @override
  String get gcHintShort => 'رسالة';

  @override
  String get gcErrorServerTitle => 'لم تُحمَّل الدردشة العامة';

  @override
  String get gcErrorServerBody =>
      'حدث خطأ من جهتنا. لم يضِع شيء مما كتبته. حاول مرة أخرى بعد قليل.';

  @override
  String get gfamToolsTitle => 'أدوات العائلة';

  @override
  String get gfamToolsApprovals => 'موافقات المجموعات';

  @override
  String get gfamToolsApprovalsSub => 'حلقات وفصول بانتظارك';

  @override
  String get gfamToolsGuide => 'كيف تعمل الرسائل';

  @override
  String get gfamToolsGuideSub => 'ما الذي يُفحص ومن يمكنه المراسلة';

  @override
  String get gfamToolsCircles => 'الحلقات';

  @override
  String get gfamToolsCirclesSub => 'حلقات الدراسة التي تنتمي إليها';

  @override
  String gfamWhoMessages(int id) {
    return 'من يراسل المتعلم رقم $id';
  }

  @override
  String get gdmTitle => 'من يراسل متعلمك';

  @override
  String get gdmIntro => 'ترى من ومتى وأي بلاغات. لا ترى نص الرسائل أبدًا.';

  @override
  String get gdmEmptyTitle => 'لا توجد رسائل خاصة بعد';

  @override
  String get gdmEmptyBody =>
      'يمكن فقط للمعلمين وأعضاء المجموعات التي وافقت عليها مراسلة متعلمك.';

  @override
  String get gdmError => 'تعذّر تحميل الرسائل. حاول مرة أخرى.';

  @override
  String get gdmRetry => 'حاول مرة أخرى';

  @override
  String get gdmRoleTeacher => 'معلم';

  @override
  String get gdmRoleClassmate => 'زميل';

  @override
  String get gdmRoleContact => 'جهة اتصال';

  @override
  String gdmLastActive(String when) {
    return 'آخر رسالة $when';
  }

  @override
  String gdmMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رسالة',
      many: '$count رسالة',
      few: '$count رسائل',
      two: 'رسالتان',
      one: 'رسالة واحدة',
      zero: 'لا رسائل',
    );
    return '$_temp0';
  }

  @override
  String gdmReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بلاغ',
      many: '$count بلاغًا',
      few: '$count بلاغات',
      two: 'بلاغان',
      one: 'بلاغ واحد',
      zero: 'لا بلاغات',
    );
    return '$_temp0';
  }

  @override
  String gdmBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُوقفت $count رسائل بفحوص الأمان',
      one: 'أُوقفت رسالة واحدة بفحوص الأمان',
    );
    return '$_temp0';
  }

  @override
  String gdmHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صور أو رسائل صوتية بانتظار المشرف',
      one: 'صورة أو رسالة صوتية واحدة بانتظار المشرف',
    );
    return '$_temp0';
  }

  @override
  String get gdmStop => 'إيقاف الرسائل';

  @override
  String get gdmAllow => 'السماح مرة أخرى';

  @override
  String get gdmStopped => 'الرسائل موقوفة';

  @override
  String gdmStopConfirmTitle(String name) {
    return 'إيقاف الرسائل من $name؟';
  }

  @override
  String get gdmStopConfirmBody =>
      'لن يتمكن من مراسلة متعلمك، ولن يتمكن متعلمك من مراسلته. يمكنك السماح مجددًا لاحقًا.';

  @override
  String get gdmCancel => 'إلغاء';

  @override
  String get gdmActionFailed => 'لم ينجح ذلك. حاول مرة أخرى.';

  @override
  String get gdmUnknownName => 'مستخدم غير معروف';

  @override
  String get gccJoinButton => 'أدخل رمز الفصل';

  @override
  String get gccTitle => 'الانضمام إلى فصل';

  @override
  String get gccHint => 'اطلب رمز الفصل من معلمك.';

  @override
  String get gccLabel => 'رمز الفصل';

  @override
  String get gccSubmit => 'انضمام';

  @override
  String get gccJoined => 'انضممت إلى الفصل.';

  @override
  String get gccWaitingTitle => 'بانتظار وليّ أمرك';

  @override
  String get gccWaitingBody =>
      'طلبنا من وليّ أمرك الموافقة على هذا الفصل. يمكنك الانضمام بعد موافقته.';

  @override
  String get gccNeedLink =>
      'اطلب أولًا من أحد الوالدين أو وليّ الأمر ربط حسابك في مركز العائلة.';

  @override
  String get gccNeedAge => 'أكّد عمرك في الإعدادات قبل الانضمام إلى فصل.';

  @override
  String get gccNotFound => 'لا يوجد فصل بهذا الرمز. تحقق منه مع معلمك.';

  @override
  String get gccAlready => 'أنت بالفعل في هذا الفصل.';

  @override
  String get gccError => 'تعذّر الانضمام الآن. حاول مرة أخرى.';

  @override
  String get gccEmpty => 'أدخل الرمز أولًا.';

  @override
  String get gccDone => 'تم';

  @override
  String get gtpTitle => 'طلبات الطلاب';

  @override
  String get gtpOpen => 'طلبات الطلاب';

  @override
  String get gtpWaitingSection => 'بانتظار وليّ الأمر';

  @override
  String get gtpWaitingHelp =>
      'استخدم هؤلاء الطلاب رمز فصلك. يقرر وليّ الأمر؛ لا تحتاج لفعل شيء.';

  @override
  String get gtpWaitingEmpty => 'لا أحد ينتظر.';

  @override
  String get gtpSchoolSection => 'حسابات المدرسة';

  @override
  String get gtpSchoolHelp =>
      'رسائل المعلم مغلقة حتى تفعّلها لكل طالب. أنت فقط يمكنك مراسلتهم، وتُفحص كل رسالة.';

  @override
  String get gtpSchoolEmpty => 'لا توجد حسابات مدرسية في هذا الفصل.';

  @override
  String get gtpTeacherDm => 'رسائل المعلم';

  @override
  String get gtpPendingConsent => 'موافقة المدرسة معلّقة';

  @override
  String gtpStudent(int id) {
    return 'الطالب رقم $id';
  }

  @override
  String gtpSince(String when) {
    return 'طُلب $when';
  }

  @override
  String get gtpError => 'تعذّر تحميل الطلبات. حاول مرة أخرى.';

  @override
  String get gtpNotTeacher => 'فقط معلم هذا الفصل يمكنه رؤية الطلبات.';

  @override
  String get gccClose => 'إغلاق';

  @override
  String get gccOpenFamilyHub => 'افتح مركز العائلة';

  @override
  String get gtpEmptyTitle => 'لا توجد طلبات من الطلاب بعد';

  @override
  String get gtpEmptyBody => 'شارك رمز الفصل. سيظهر هنا الطلاب الذين ينضمون.';

  @override
  String get gtpLocked => 'مقفل حتى تؤكد المدرسة الموافقة';

  @override
  String get gmeTitle => 'كيف تعمل الرسائل للمتعلمين الصغار';

  @override
  String get gmeBody =>
      'رسائل المتعلمين دون 18 عامًا ليست مشفرة من طرف إلى طرف، حتى تتمكن الفحوصات الآلية والمشرفون من التدخل قبل وصول أي محتوى ضار.';

  @override
  String get gmeModHeading => 'ما قد يراجعه المشرفون';

  @override
  String get gmeMod1 => 'نص الرسائل في المحادثات التي وافقت عليها';

  @override
  String get gmeMod2 => 'إشارات الأمان من الفحص الآلي';

  @override
  String get gmeMod3 => 'البلاغات من المتعلمين أو أولياء الأمور';

  @override
  String get gmeTradeoff =>
      'المحادثات المشفرة بين البالغين تخفي المحتوى عن الإشراف؛ أما حسابات الأطفال فتبقى على مراسلة خاضعة للإشراف.';

  @override
  String get gmeLoadError =>
      'تعذّر تحميل هذا الدليل الآن. اسحب للتحديث أو حاول مرة أخرى عند الاتصال.';

  @override
  String get gmeOffline => 'أنت غير متصل. نعرض آخر شرح محفوظ.';

  @override
  String get gmeLoading => 'جارٍ تحميل دليل الرسائل';

  @override
  String get gmeRetry => 'حاول مرة أخرى';

  @override
  String get gmeTileTitle => 'كيف تبقى رسائل المتعلمين آمنة';

  @override
  String get gmeTileSubtitle => 'لماذا تخضع المحادثات للإشراف ولا تُشفَّر';

  @override
  String get gcirTitle => 'حلقاتك';

  @override
  String get gcirLoadError => 'تعذّر تحميل حلقاتك الآن.';

  @override
  String get gcirOffline => 'أنت غير متصل. ستظهر حلقاتك عند إعادة الاتصال.';

  @override
  String get gcirRetry => 'حاول مرة أخرى';

  @override
  String get gcirEmpty =>
      'ابدأ حلقة دراسة أو انضم إلى قرية لغوية لتتعلموا معًا.';

  @override
  String get gcirEmptyTitle => 'لا توجد حلقات بعد';

  @override
  String gcirOpen(int count, int max) {
    return '$count من $max أعضاء · مفتوحة';
  }

  @override
  String gcirFull(int count) {
    return 'مكتملة · $count أعضاء';
  }

  @override
  String gcirOpensAt(int count, int min) {
    return '$count أعضاء · تُفتح عند $min';
  }

  @override
  String get gcirFallbackName => 'حلقة';

  @override
  String get gapTitle => 'موافقات المجموعات';

  @override
  String get gapLearnerFallback => 'متعلّمك';

  @override
  String get gapDenyConfirmTitle => 'هل ترفض هذا الطلب؟';

  @override
  String gapDenyConfirmBody(String child, String group) {
    return 'لن ينضم $child إلى $group. يمكنه الطلب مرة أخرى لاحقًا.';
  }

  @override
  String get gapCancel => 'إلغاء';

  @override
  String get gapDeny => 'رفض';

  @override
  String get gapApprove => 'موافقة';

  @override
  String get gapRevoke => 'إلغاء الموافقة';

  @override
  String gapApprovedToast(String group) {
    return 'تمت الموافقة: $group';
  }

  @override
  String gapDeniedToast(String group) {
    return 'تم الرفض: $group';
  }

  @override
  String gapRevokedToast(String group) {
    return 'أُلغيت الموافقة: $group';
  }

  @override
  String get gapActionFailed => 'لم يكتمل الإجراء. يُرجى المحاولة مرة أخرى.';

  @override
  String get gapReview => 'بانتظار مراجعتك';

  @override
  String get gapDecided => 'تم البتّ فيها';

  @override
  String get gapLoadError =>
      'تعذّر تحميل الموافقات. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get gapEmptyTitle => 'لا توجد طلبات حاليًا';

  @override
  String get gapEmptyBody =>
      'عندما يطلب متعلّمك الانضمام إلى حلقة أو صف، سيظهر الطلب هنا لتوافق عليه أو ترفضه.';

  @override
  String get gapRefresh => 'تحديث';

  @override
  String get gapOffline => 'أنت غير متصل. نعرض آخر قائمة تم تحميلها.';

  @override
  String get gapLoading => 'جارٍ تحميل الموافقات';

  @override
  String get gapRetry => 'إعادة المحاولة';

  @override
  String get gapStatusApproved => 'مقبول';

  @override
  String get gapStatusExpired => 'منتهي';

  @override
  String get gapStatusRevoked => 'ملغى';

  @override
  String get gapStatusDenied => 'مرفوض';

  @override
  String get gapStatusReapprove => 'تحتاج موافقة جديدة';

  @override
  String get gapStatusWaiting => 'بانتظارك';

  @override
  String get gapModerated => 'تُراجع الرسائل من قبل المشرفين';

  @override
  String get gapApprovalRequired => 'الانضمام يتطلب موافقتك';

  @override
  String get gapOpenCommunity => 'مجتمع مفتوح';

  @override
  String get gapKindCircle => 'حلقة';

  @override
  String get gapKindClassroom => 'صف';

  @override
  String gapWhyCircle(String child, String group) {
    return 'يريد $child الانضمام إلى حلقة $group';
  }

  @override
  String gapWhyClass(String child, String group) {
    return 'يريد $child الانضمام إلى صف $group';
  }

  @override
  String gapMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضوًا',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
    );
    return '$_temp0';
  }

  @override
  String gapAdults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بالغًا',
      few: '$count بالغين',
      two: 'بالغان',
      one: 'بالغ واحد',
      zero: 'لا بالغين',
    );
    return '$_temp0';
  }

  @override
  String gapExpires(String date) {
    return 'تنتهي الموافقة في $date';
  }

  @override
  String get gccFormatHint => 'من 6 إلى 8 أحرف أو أرقام، من معلّمك';

  @override
  String get gccChecking => 'جارٍ التحقق من الرمز…';

  @override
  String get gcirLoading => 'جارٍ تحميل الحلقات';

  @override
  String get gcirUseInviteLink => 'رابط الدعوة';

  @override
  String get gcirJoinWithCode => 'انضم برمز الصف';

  @override
  String get gcirExplore => 'استكشف القرى';

  @override
  String get gcirPillOpen => 'مفتوحة';

  @override
  String get gcirPillFull => 'ممتلئة';

  @override
  String get gcirPillSoon => 'تبدأ قريبًا';

  @override
  String get gcirJoined => 'Joined';

  @override
  String get gcirSuggested => 'Suggested';

  @override
  String gcirMemberCount(int count) {
    return '$count members';
  }

  @override
  String get gdmLoading => 'جارٍ تحميل جهات الاتصال';

  @override
  String gdmTitleFor(String name) {
    return 'من يراسل $name';
  }

  @override
  String get gfamHubTitle => 'مركز العائلة';

  @override
  String get gfamModeHub => 'مركز وليّ الأمر';

  @override
  String get gfamModeInvite => 'دعوة المتعلّم';

  @override
  String get gfamStatusActive => 'مقبول';

  @override
  String get gfamStatusVerifying => 'يحتاج إلى موافقتك';

  @override
  String get gfamStatusWithdrawn => 'سُحبت الموافقة';

  @override
  String gfamWhoMessagesName(String name) {
    return 'من يراسل $name';
  }

  @override
  String get gfamWhoMessagesYours => 'من يراسل متعلّمك';

  @override
  String get gmeSecCheckedTitle => 'تُفحص الرسائل أولًا';

  @override
  String get gmeSecHeldTitle =>
      'الصور والرسائل الصوتية والروابط تنتظر المراجعة';

  @override
  String get gmeSecHeldBody =>
      'عندما يرسل شخص بالغ صورة أو رسالة صوتية أو رابطًا إلى متعلّم صغير، يُحجز حتى يراجعه مشرف. لا يراه متعلّمك إلا بعد الموافقة عليه.';

  @override
  String get gmeSecStopTitle => 'يمكنك إيقاف جهة اتصال';

  @override
  String get gmeSecStopBody =>
      'في مركز العائلة، افتح الرسائل واختر إيقاف. لن يتمكن ذلك الشخص من مراسلة متعلّمك بعد ذلك.';

  @override
  String get gmeSecTeacherTitle => 'يحتاج المعلّمون إلى موافقتك';

  @override
  String get gmeSecTeacherBody =>
      'لا يمكن للمعلّم مراسلة متعلّمك إلا في صف وافقت عليه، أو عندما تملك المدرسة الموافقة ويفعّل المعلّم الرسائل. ينتهي هذا الإذن في تاريخ انتهائه.';

  @override
  String gtpDmOnTitle(String name) {
    return 'هل تفعّل الرسائل مع $name؟';
  }

  @override
  String gtpDmOffTitle(String name) {
    return 'هل توقف الرسائل مع $name؟';
  }

  @override
  String get gtpDmOnBody =>
      'تغطي موافقة المدرسة ذلك. تبقى الرسائل خاضعة للمراجعة، ويستمر ذلك عامًا واحدًا ما لم توقفه.';

  @override
  String get gtpDmOffBody => 'لن تتمكن بعد ذلك من مراسلة هذا الطالب مباشرة.';

  @override
  String get gtpDmOnAction => 'تفعيل';

  @override
  String get gtpDmOffAction => 'إيقاف';

  @override
  String gtpDmUntil(String date) {
    return 'الرسائل مفعّلة حتى $date';
  }

  @override
  String get gtpLoading => 'جارٍ تحميل الطلاب';

  @override
  String get gfamModeHubLabel => 'مركز وليّ الأمر، عرض المتعلّمين المرتبطين';

  @override
  String get gfamModeInviteLabel => 'دعوة المتعلّم، إنشاء رمز للمشاركة';

  @override
  String get gfamInviteSectionTitle => 'هل ينتظرك متعلّم؟';

  @override
  String get gfamAcceptInviteHint =>
      'الصق رمز الدعوة من تطبيق LingAfriq الخاص به.';

  @override
  String get gfamInviteCodeLabel => 'رمز الدعوة';

  @override
  String get gfamYourNameHint => 'اسمك (يظهر للمتعلّم)';

  @override
  String get gfamLinkedLearners => 'المتعلّمون المرتبطون';

  @override
  String get gfamLinkLearner => 'اربط المتعلّم';

  @override
  String get gdmEmptyAction => 'كيف تعمل الرسائل';

  @override
  String gccJoinedNamed(String className) {
    return 'انضممت إلى $className';
  }

  @override
  String get gccJoinedNext =>
      'يمكن لمعلّمك الآن مشاركة الدروس والرسائل معك هنا.';

  @override
  String gcirLastActivity(String date) {
    return 'آخر نشاط $date';
  }

  @override
  String get gfamRegimeNdpa => 'قانون حماية البيانات في نيجيريا (2023)';

  @override
  String get gfamRegimeOther => 'قواعد خصوصية الأطفال';

  @override
  String get gfamMembersTitle => 'عائلتك';

  @override
  String get gfamYou => 'أنت';

  @override
  String get gfamYouInitial => 'أ';

  @override
  String get gfamRoleGuardian => 'ولي الأمر';

  @override
  String get gfamRoleLearner => 'متعلم';

  @override
  String gfamNeedsYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبات بانتظارك',
      one: 'طلب واحد بانتظارك',
    );
    return '$_temp0';
  }

  @override
  String get gfamNeedsYouAction => 'مراجعة';

  @override
  String get gapNotNow => 'ليس الآن';

  @override
  String get gapNotNowToast => 'حُفظ لوقت لاحق. يبقى في قائمتك.';

  @override
  String get gapShowAgain => 'إظهار';

  @override
  String gapApprovingAs(String name) {
    return 'أنت توافق بصفتك $name (ولي الأمر)';
  }

  @override
  String get gapApprovingAsYou => 'أنت توافق بصفتك ولي الأمر في هذا الحساب';

  @override
  String gapAudit(String status, String time) {
    return '$status بواسطتك · $time';
  }

  @override
  String gapAuditThisPhone(String status, String time) {
    return '$status بواسطتك · $time · هذا الهاتف';
  }

  @override
  String get gapPendingSync => 'بانتظار المزامنة';

  @override
  String get gapSavedOffline =>
      'حُفظ دون اتصال. سنرسله عند عودتك إلى الإنترنت.';

  @override
  String gdmSummary(int count, int fresh) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جهات اتصال',
      one: 'جهة اتصال واحدة',
    );
    return '$_temp0 · $fresh جديدة هذا الأسبوع';
  }

  @override
  String get gdmFilterAll => 'الكل';

  @override
  String get gdmFilterNew => 'جديد';

  @override
  String get gdmFilterStopped => 'متوقف';

  @override
  String get gdmFilterMedia => 'وسائط بانتظار المراجعة';

  @override
  String get gdmFilterEmpty => 'لا توجد جهات اتصال مطابقة لهذا الفلتر.';

  @override
  String gdmStoppedToast(String name) {
    return 'لم يعد بإمكان $name مراسلة المتعلم';
  }

  @override
  String get gdmUndo => 'تراجع';

  @override
  String get gccCheck => 'تحقّق من الرمز';

  @override
  String get gccPreviewTitle => 'هل هذا فصلك؟';

  @override
  String gccPreviewTeacher(String name) {
    return 'المعلّم: $name';
  }

  @override
  String gccPreviewMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متعلمين',
      one: 'متعلم واحد',
      zero: 'لا متعلمين بعد',
    );
    return '$_temp0';
  }

  @override
  String get gccPreviewChange => 'استخدم رمزًا آخر';

  @override
  String get gtpVerified => 'موثّق من المدرسة';

  @override
  String gtpAllowUntil(String date) {
    return 'مسموح حتى $date';
  }

  @override
  String gtpExpiresIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ينتهي خلال $count أيام',
      one: 'ينتهي خلال يوم واحد',
      zero: 'ينتهي اليوم',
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
  String get practiceReviewMistake => 'مراجعة الخطأ';

  @override
  String get practiceAlmostWatchToneMarks => 'اقتربت! انتبه إلى علامات النبرة.';

  @override
  String practiceLookForPhoto(String concept) {
    return 'ابحث عن صورة «$concept».';
  }

  @override
  String get practiceReviewNext => 'مراجعة';

  @override
  String get onboardingWelcome => 'أهلًا بك. ستسمع تحية أولًا، ثم تردّدها.';

  @override
  String get onboardingAskTarget => 'ما اللغة التي تودّ تعلّمها؟';

  @override
  String get onboardingAskBirthYear => 'ما سنة ميلادك؟';

  @override
  String get onboardingAskWhy => 'ما سبب تعلّمك هذه اللغة؟';

  @override
  String get onboardingAskSpeak => 'هل يمكنك قول هذه التحية بصوت عالٍ؟';

  @override
  String get onboardingAskTime => 'كم من الوقت يناسبك يوميًا؟';

  @override
  String get onboardingAskSave => 'هل نحتفظ بتقدّمك؟';

  @override
  String get onboardingSaveDone => 'انتهى درسك الأول.';

  @override
  String get onboardingSaveWhy => 'يحفظ الحساب تقدّمك حتى لو تغيّر هاتفك.';

  @override
  String get onboardingSaveLater => 'تبقى إجاباتك على هذا الهاتف.';

  @override
  String get onboardingAskNudge => 'هل نذكّرك يوميًا في موعد تدريبك اليوم؟';

  @override
  String get onboardingFamilySpeaks => 'عائلتي تتحدث هذه اللغة.';

  @override
  String get onboardingGoalFamily => 'من أجل عائلتي';

  @override
  String get onboardingGoalHeritage => 'من أجل جذوري';

  @override
  String get onboardingGoalTravel => 'من أجل السفر';

  @override
  String get onboardingGoalWork => 'من أجل العمل';

  @override
  String get onboardingGoalSchool => 'من أجل الدراسة';

  @override
  String get onboardingGoalPartner => 'من أجل شريك الحياة';

  @override
  String get onboardingGoalCurious => 'بدافع الفضول';

  @override
  String get onboardingHintFamily =>
      'تحية الكبار ومجاراة الحديث في اللقاءات العائلية';

  @override
  String get onboardingHintHeritage => 'أمثال وأسماء وموسيقى وحكايات';

  @override
  String get onboardingHintTravel =>
      'الأسواق والسؤال عن الطريق والأحاديث الخفيفة';

  @override
  String get onboardingHintWork => 'التحدث مع زملاء العمل.';

  @override
  String get onboardingTime5 => '5 دقائق يوميًا';

  @override
  String get onboardingTime10 => '10 دقائق يوميًا';

  @override
  String get onboardingTime15 => '15 دقيقة يوميًا';

  @override
  String get onboardingTime20 => '20 دقيقة يوميًا';

  @override
  String get buttonStart => 'لنبدأ';

  @override
  String get buttonTryAgain => 'إعادة المحاولة';

  @override
  String get buttonClose => 'إغلاق';

  @override
  String get buttonSave => 'حفظ';

  @override
  String get buttonHoldToTalk => 'ضغط مطوّل للتحدث';

  @override
  String get buttonStop => 'إيقاف';

  @override
  String get buttonSkipForNow => 'لاحقًا';

  @override
  String get buttonISaidIt => 'قلتها';

  @override
  String get buttonHearIt => 'استماع';

  @override
  String get buttonOpenAllFeatures => 'كل الميزات';

  @override
  String get buttonPlayAudio => 'تشغيل الصوت';

  @override
  String get buttonCheck => 'تحقّق';

  @override
  String get buttonSaveLook => 'حفظ الإطلالة';

  @override
  String get stateYouAreOffline => 'لا يوجد اتصال بالإنترنت';

  @override
  String get errorNoNetwork => 'الهاتف غير متصل بالشبكة.';

  @override
  String get errorConnectTryAgain =>
      'بعد الاتصال بالإنترنت، يمكنك المحاولة مجددًا.';

  @override
  String get errorFirstWhat => 'تعذّر تحميل التحية.';

  @override
  String get errorFirstWhy => 'لم نتمكن من جلب الكلمة.';

  @override
  String get profileAvatarLater =>
      'يمكنك إنشاء صورتك الرمزية بعد الدرس الثاني.';

  @override
  String get toneUnsure => 'لم نلتقط النطق بوضوح.';

  @override
  String get toneTryQuiet => 'لنجرّب الكلمة مجددًا في مكان هادئ.';

  @override
  String get firstWordTitle => 'ها قد نطقت أولى كلماتك.';

  @override
  String get firstWordHeard => 'سمعنا هذا المقطع.';

  @override
  String get firstWordGreet => 'LingAI يحيّيك بهذه اللغة.';

  @override
  String get lineLessonComplete => 'اكتمل الدرس.';

  @override
  String get lineYouSaidGreeting => 'لقد نطقت التحية.';

  @override
  String get journeyGoOn => 'متابعة';

  @override
  String get journeyBack => 'رجوع';

  @override
  String get journeySkip => 'تخطٍّ';

  @override
  String journeyProgress(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get journeyLoading => 'جارٍ تحميل كلماتك';

  @override
  String get journeyLoadWhat => 'تعذّر تحميل كلماتك.';

  @override
  String get journeyLoadWhy => 'لم يتمكن التطبيق من قراءتها. لنحاول مجددًا.';

  @override
  String get journeyOfflineBody =>
      'يمكنك المتابعة. تبقى إجاباتك على هذا الهاتف.';

  @override
  String get journeyRecovered =>
      'تعذّرت قراءة إجاباتك المحفوظة، لذا سنبدأ من جديد.';

  @override
  String get journeyNotSaved =>
      'لم تُحفظ هذه الإجابة. ربما امتلأت ذاكرة الهاتف. يُرجى إفراغ بعض المساحة ثم المحاولة مجددًا.';

  @override
  String get journeyWelcomeTop => 'لغتك.';

  @override
  String get journeyWelcomeAccent => 'جذورك. عالمك.';

  @override
  String get journeyWelcomeBody =>
      'رحلتك إلى الحديث مع من يهمّونك تبدأ اليوم بكلمة واحدة.';

  @override
  String get journeyStartJourney => 'بدء الرحلة';

  @override
  String get journeyHaveAccount => 'الدخول إلى حسابي';

  @override
  String get journeyAppLanguage => 'لغة التطبيق';

  @override
  String get journeyPromiseKicker => 'كيف يعمل التطبيق';

  @override
  String get journeyPromiseTitle => 'كلمات تستخدمها من اليوم الأول.';

  @override
  String get journeyPromise1 => 'التحدث من البداية';

  @override
  String get journeyPromise1Body =>
      'عبارات قصيرة لأحاديث حقيقية في البيت وخارجه.';

  @override
  String get journeyPromise2 => 'فهم السياق';

  @override
  String get journeyPromise2Body =>
      'ملاحظات قصيرة توضّح متى تستخدم هذه العبارات.';

  @override
  String get journeyPromise3 => 'دقائق قليلة يوميًا';

  @override
  String get journeyPromise3Body => 'إيقاع على اختيارك يناسب أسبوعك.';

  @override
  String get journeyPromiseGo => 'بدء التعلّم';

  @override
  String get journeySearchLabel => 'البحث عن لغة';

  @override
  String get journeySearchHint => 'اسم اللغة';

  @override
  String get journeyRegionAll => 'الكل';

  @override
  String get journeyRegionWest => 'الغرب';

  @override
  String get journeyRegionEast => 'الشرق';

  @override
  String get journeyRegionCentral => 'الوسط';

  @override
  String get journeyRegionSouth => 'الجنوب';

  @override
  String get journeyRegionNorth => 'الشمال';

  @override
  String get journeyAudioComing => 'الصوت قريبًا';

  @override
  String get journeyComingSoon => 'قريبًا';

  @override
  String get journeyNoMatch => 'لا توجد لغة بهذا الاسم.';

  @override
  String get journeyNoMatchBody =>
      'يُرجى التأكد من الإملاء أو تصفّح القائمة كاملة.';

  @override
  String get journeySeeAll => 'عرض الكل';

  @override
  String journeyHearIn(String language) {
    return 'سماع تحية بلغة $language';
  }

  @override
  String get journeyFamilyHint => 'سنبدأ بكلمات البيت.';

  @override
  String journeyChooseLanguage(String language) {
    return 'المتابعة مع $language';
  }

  @override
  String get journeyAgeBody => 'يساعدنا هذا على تهيئة التطبيق لك.';

  @override
  String get journeyAgeLabel => 'سنة الميلاد';

  @override
  String get journeyAgeHint => 'سنة';

  @override
  String get journeyAgeEmpty => 'يُرجى إدخال سنة ميلادك.';

  @override
  String get journeyAgeBad => 'يُرجى كتابة السنة بأربعة أرقام.';

  @override
  String get journeyAgeFuture => 'هذه السنة لم تأتِ بعد. يُرجى التحقق منها.';

  @override
  String get journeyAgeEarly =>
      'هذه السنة بعيدة جدًا في الماضي. يُرجى التحقق منها.';

  @override
  String get journeyAgeLocked =>
      'احتفظنا بإجابتك الأولى، ولا يمكن تغييرها الآن.';

  @override
  String get journeyAgePrivate => 'نستخدمها فقط لتهيئة التطبيق.';

  @override
  String get journeyGuardTitle => 'لنستعن بأحد والديك.';

  @override
  String get journeyGuardBody =>
      'نحتاج إلى موافقة أحد والديك أو وليّ أمرك قبل أن تبدأ.';

  @override
  String get journeyGuardLabel => 'البريد الإلكتروني لأحد والديك';

  @override
  String get journeyGuardSend => 'إرسال لأحد والديّ';

  @override
  String get journeyGuardBad =>
      'يُرجى التحقق من البريد الإلكتروني وكتابته مجددًا.';

  @override
  String get journeyGuardWait => 'أرسلنا رسالة إلى أحد والديك.';

  @override
  String get journeyGuardWaitBody => 'يمكنك البدء فور وصول الموافقة.';

  @override
  String get journeyGuardCheck => 'التحقق مجددًا';

  @override
  String get journeyGuardOff => 'هذه الميزة غير متاحة بعد.';

  @override
  String get journeyGuardOffBody =>
      'لا يمكننا التواصل مع أحد والديك من هنا حاليًا. لم نرسل أي معلومات عنك. ننتظر عودتك لاحقًا مع أحد والديك.';

  @override
  String get journeyGuardFail =>
      'لم تُرسل الرسالة بسبب انقطاع الاتصال. لنحاول مجددًا.';

  @override
  String get journeyBeta => 'تجريبي';

  @override
  String get journeyBetaNote =>
      'هذه الكلمات جديدة هنا، وما زال متحدثو اللغة يراجعونها.';

  @override
  String get journeyReport => 'الإبلاغ عن خطأ';

  @override
  String get journeyReported => 'شكرًا، سجّلنا ملاحظتك.';

  @override
  String get journeySayAs => 'تُنطق هكذا';

  @override
  String get journeyToneTitle => 'منحنى النغمة';

  @override
  String get journeyToneHigh => 'عالية';

  @override
  String get journeyToneMid => 'متوسطة';

  @override
  String get journeyToneLow => 'منخفضة';

  @override
  String get journeyToneRising => 'صاعدة';

  @override
  String get journeyToneFalling => 'هابطة';

  @override
  String get journeyToneNone =>
      'هذه لغة نغمية، ولم تُحدَّد نغمات هذه الكلمة بعد.';

  @override
  String get journeySlow => 'تشغيل بطيء';

  @override
  String get journeyAgain => 'إعادة التشغيل';

  @override
  String get journeyAudioFail =>
      'تعذّر تشغيل الصوت، وربما المقطع مفقود. لنحاول مجددًا.';

  @override
  String get journeyMicHint => 'اضغط مطوّلًا للتحدث، أو انقر مرة واحدة للبدء.';

  @override
  String get journeyMicLive => 'نصغي إليك. ارفع إصبعك أو انقر للإيقاف.';

  @override
  String get journeyMicCheck => 'جارٍ تحليل صوتك';

  @override
  String get journeyMicPrivacy => 'نحلّل صوتك ثم نحذفه.';

  @override
  String get journeyMicOff => 'الميكروفون متوقف.';

  @override
  String get journeyMicOffBody =>
      'لا يزال بإمكانك قولها بصوت عالٍ، ولن نسجّل صوتك.';

  @override
  String get journeyMicNone => 'قلها بصوت عالٍ.';

  @override
  String get journeyMicNoneBody => 'على مهلك. انقر الزر بعد أن تقولها.';

  @override
  String get journeyOpenSettings => 'فتح الإعدادات';

  @override
  String get journeySayWithout => 'بدون ميكروفون';

  @override
  String get journeyFbClear => 'نطق واضح وجميل.';

  @override
  String journeyFbClearBody(String part) {
    return 'وصلنا صوت «$part» بوضوح.';
  }

  @override
  String get journeyFbPractice => 'بداية جيدة.';

  @override
  String journeyFbPracticeBody(String part) {
    return 'لنجرّب صوت «$part» مرة أخرى، على مهلك.';
  }

  @override
  String get journeyFbOff => 'لا يمكننا تحليل صوتك الآن.';

  @override
  String get journeyFbOffBody => 'لم يستجب التحليل الصوتي. يمكنك المتابعة.';

  @override
  String journeyFbSelfBody(String language) {
    return 'هذه خطوتك الأولى في $language.';
  }

  @override
  String journeyExpTitle(String language) {
    return 'ما مدى معرفتك بلغة $language؟';
  }

  @override
  String get journeyExpNew => 'هذه بدايتي';

  @override
  String get journeyExpNewBody => 'أبدأ من الصفر.';

  @override
  String get journeyExpSome => 'أعرف بعض الكلمات';

  @override
  String get journeyExpSomeBody => 'أعرف بضع تحيات.';

  @override
  String get journeyExpTalk => 'أتحدث قليلًا';

  @override
  String get journeyExpTalkBody => 'أستطيع خوض محادثة قصيرة.';

  @override
  String get journeyExpMore => 'أعرف الكثير';

  @override
  String get journeyExpMoreBody => 'أتابع معظم المحادثات.';

  @override
  String get journeyPlaceTitle => 'لنجد نقطة انطلاقك.';

  @override
  String get journeyPlaceBody => 'بضعة أسئلة سريعة تستغرق نحو ثلاث دقائق.';

  @override
  String get journeyPlaceWarm => 'هذا مجرد إحماء، بلا درجات.';

  @override
  String get journeyPlaceStart => 'البدء من الدرس الأول';

  @override
  String get journeyDontKnow => 'لا أعرف';

  @override
  String get journeyWhatMeans => 'ما معنى هذا؟';

  @override
  String get journeyWhichMeans => 'كيف يُقال هذا؟';

  @override
  String get journeyWhatHeard => 'ماذا سمعت؟';

  @override
  String get journeySayThis => 'قل هذا بصوت عالٍ.';

  @override
  String get journeyPlaceDone => 'تحدّدت نقطة انطلاقك.';

  @override
  String journeyPlaceDoneBody(String unit) {
    return 'بدايتك مع درس «$unit»، ويمكنك تغيير ذلك لاحقًا.';
  }

  @override
  String get journeyPlaceDoneWarm => 'دروسك الأولى جاهزة لك.';

  @override
  String get journeyGoalBody => 'يمكنك اختيار كل ما يناسبك.';

  @override
  String get journeyHintSchool => 'متابعة الدروس في الصف';

  @override
  String get journeyHintPartner => 'التحدث مع شخص عزيز';

  @override
  String get journeyHintCurious => 'اكتشاف إلى أين تأخذك الرحلة';

  @override
  String get journeyMinShort => 'د';

  @override
  String get journeySuggested => 'بداية مناسبة';

  @override
  String get journeyRhythmTitle => 'خطوات صغيرة كل أسبوع.';

  @override
  String get journeyRhythmBody => 'كم يومًا في الأسبوع يناسبك للتعلّم؟';

  @override
  String journeyDays(int count) {
    return '$count أيام';
  }

  @override
  String journeyDaysWeek(int count) {
    return '$count أيام في الأسبوع';
  }

  @override
  String journeyWeekTotal(int count) {
    return '$count دقيقة في الأسبوع';
  }

  @override
  String get journeyWhenTitle => 'أي وقت يناسبك؟';

  @override
  String get journeyMorning => 'صباحًا';

  @override
  String get journeyMidday => 'ظهرًا';

  @override
  String get journeyEvening => 'مساءً';

  @override
  String get journeyNight => 'ليلًا';

  @override
  String journeyPrepTitle(String language) {
    return 'نُعدّ خطتك لتعلّم $language';
  }

  @override
  String get journeyPrep1 => 'نحدّد نقطة انطلاقك';

  @override
  String get journeyPrep2 => 'نضع أهدافك أولًا';

  @override
  String get journeyPrep3 => 'نحفظ الدروس على هذا الهاتف';

  @override
  String get journeyPlanKicker => 'خطتك';

  @override
  String journeyPlanTitle(String language) {
    return 'رحلتك مع $language';
  }

  @override
  String get journeyPlanStart => 'نقطة البداية';

  @override
  String get journeyPlanDaily => 'كل يوم';

  @override
  String get journeyPlanWeekly => 'كل أسبوع';

  @override
  String journeyPlanMinutes(int count) {
    return '$count د';
  }

  @override
  String get journeyPlanSuggested =>
      'اخترنا لك 10 دقائق، ويمكنك تغييرها في أي وقت.';

  @override
  String get journeyPlanPath => 'دروسك الأولى';

  @override
  String get journeyPlanFamily => 'كلمات العائلة تأتي أولًا.';

  @override
  String journeyPlanGoal(int count) {
    return 'الهدف الأول: $count من الكلمات الجديدة';
  }

  @override
  String get journeyPlanGo => 'بدء الدرس الأول';

  @override
  String get journeyEdit => 'تعديل الخطة';

  @override
  String journeyUnitN(int count) {
    return 'الدرس $count';
  }

  @override
  String journeyWords(int count) {
    return 'الكلمات: $count';
  }

  @override
  String get journeyThemeGreeting => 'التحية والشكر';

  @override
  String get journeyThemeFamily => 'العائلة والبيت';

  @override
  String get journeyThemeMarket => 'في السوق';

  @override
  String get journeyThemeTravel => 'على الطريق';

  @override
  String get journeyNewWord => 'كلمة جديدة';

  @override
  String get journeyRight => 'إجابة صحيحة';

  @override
  String get journeyWrong => 'ليس تمامًا';

  @override
  String journeyAnswerIs(String answer) {
    return 'الإجابة هي «$answer».';
  }

  @override
  String get journeyLeave => 'مغادرة الدرس';

  @override
  String journeyDoneBody(int count, String language) {
    return 'تعرّفت على $count من كلمات $language.';
  }

  @override
  String get journeyDoneWords => 'كلمات هذا الدرس';

  @override
  String get journeyWithPasskey => 'الدخول بمفتاح المرور';

  @override
  String get journeyWithGoogle => 'الدخول عبر Google';

  @override
  String get journeyWithApple => 'الدخول عبر Apple';

  @override
  String get journeyWithEmail => 'الدخول بالبريد الإلكتروني';

  @override
  String get journeyNotHere => 'غير متاح على هذا الجهاز';

  @override
  String get journeyEmailLabel => 'البريد الإلكتروني';

  @override
  String get journeyEmailBad =>
      'يُرجى التحقق من البريد الإلكتروني وكتابته مجددًا.';

  @override
  String get journeySendLink => 'إرسال رابط';

  @override
  String get journeyLinkSent => 'تفقّد بريدك الإلكتروني.';

  @override
  String journeyLinkSentBody(String email) {
    return 'أرسلنا رمزًا إلى $email. يُرجى إدخاله هنا.';
  }

  @override
  String get journeyCodeLabel => 'الرمز الوارد في البريد';

  @override
  String get journeyConfirm => 'تأكيد الرمز';

  @override
  String get journeyPasskeyNew =>
      'بعد تأكيد بريدك الإلكتروني، يمكنك إضافة مفتاح مرور.';

  @override
  String get journeyPasskeyHave => 'الدخول بمفتاح مروري';

  @override
  String get journeyPasskeyAdd => 'هل نضيف مفتاح مرور؟';

  @override
  String get journeyPasskeyAddBody =>
      'في المرة القادمة، يمكنك الدخول بوجهك أو ببصمتك أو برمز PIN.';

  @override
  String get journeyAddPasskey => 'إضافة مفتاح مرور';

  @override
  String get journeyLinkFail =>
      'تعذّر تسجيل الدخول لأن الخدمة لم تسمح لنا بالوصول. يمكنك المحاولة مجددًا أو اختيار طريقة أخرى.';

  @override
  String get journeyLinkCancel =>
      'توقف تسجيل الدخول. يمكنك المحاولة مجددًا متى شئت.';

  @override
  String get journeyMerging => 'جارٍ حفظ تقدّمك';

  @override
  String get journeyMergeFail =>
      'انقطع الاتصال ولم يُحفظ تقدّمك في حسابك. إنه محفوظ بأمان على هذا الهاتف، فيمكنك المحاولة مجددًا.';

  @override
  String get journeyNudgeBody =>
      'تذكير واحد يوميًا في الوقت الذي يناسبك، ويمكنك إيقافه لاحقًا.';

  @override
  String get journeyNudgeOn => 'تفعيل التذكير';

  @override
  String get journeyNudgeOff => 'الإشعارات متوقفة على هذا الهاتف.';

  @override
  String get journeyNudgeOffBody =>
      'سنذكّرك داخل التطبيق. يمكنك تغيير ذلك من الإعدادات.';

  @override
  String get journeyNudgeWeb => 'سنذكّرك داخل التطبيق.';

  @override
  String get journeyAvatarTitle => 'صمّم إطلالتك.';

  @override
  String get journeyAvatarBody => 'الخيار لك، ويمكنك تغييرها لاحقًا.';

  @override
  String get journeyAvatarSkin => 'لون البشرة';

  @override
  String get journeyAvatarHair => 'الشعر';

  @override
  String get journeyAvatarOutfit => 'الزي';

  @override
  String get journeyAvatarExtra => 'الإكسسوارات';

  @override
  String journeyAvatarTone(int count) {
    return 'الدرجة $count';
  }

  @override
  String get journeyAvatarPreview => 'معاينة صورتك الرمزية';

  @override
  String get journeyAvatarFail => 'لم يحفظ الهاتف إطلالتك. لنحاول مجددًا.';

  @override
  String get journeyHair0 => 'أفرو';

  @override
  String get journeyHair1 => 'ضفائر';

  @override
  String get journeyHair2 => 'لوكس';

  @override
  String get journeyHair3 => 'ضفائر ملتصقة';

  @override
  String get journeyHair4 => 'خصلات مجدولة';

  @override
  String get journeyHair5 => 'قصة متدرجة';

  @override
  String get journeyHair6 => 'عُقد البانتو';

  @override
  String get journeyHair7 => 'طبيعي';

  @override
  String get journeyExtra0 => 'بلا';

  @override
  String get journeyExtra1 => 'خرز';

  @override
  String get journeyExtra4 => 'أقراط';

  @override
  String get journeyExtra5 => 'نظارة';

  @override
  String get journeyHomeKicker => 'اليوم';

  @override
  String get journeyHomeNext => 'التالي';

  @override
  String get journeyHomeDone => 'انتهت دروسك التمهيدية.';

  @override
  String get journeyHomeDoneBody =>
      'يمكنك مراجعة أي درس لتبقى الكلمات حاضرة في ذهنك.';

  @override
  String journeyHomeDue(String language) {
    return 'حان وقت قليل من التدريب على $language.';
  }

  @override
  String get journeyReview => 'مراجعة';

  @override
  String get journeyDone => 'تم';

  @override
  String get journeySaveCard => 'احفظ تقدّمك في أمان';

  @override
  String get journeySettingsTitle => 'خطتي';

  @override
  String get journeySettingsStart => 'نقطة انطلاقي';

  @override
  String journeySettingsLevel(String level) {
    return 'المستوى $level';
  }

  @override
  String get journeyRetake => 'اختبار المستوى';

  @override
  String get journeyAvatarLocked => 'تُتاح بعد الدرس 2';

  @override
  String get journeyAvatarOpen => 'تعديل إطلالتي';

  @override
  String get journeyMe => 'أنا';

  @override
  String get journeyFeaturesHint => 'البحث عن أي أداة في التطبيق';

  @override
  String get journeyWelcomeQuiet =>
      'أهلًا بك. ستتعرّف على تحية أولًا، ثم تردّدها.';

  @override
  String journeySaveProgress(int count) {
    return 'الكلمات على هذا الهاتف: $count';
  }

  @override
  String get journeyFeaturesTitle => 'كل الميزات';

  @override
  String get journeyNudgeTitle => 'تذكير يومي';

  @override
  String get journeyRetakeHint => 'اختبار قصير يحدد من أين تبدأ.';

  @override
  String get journeyPathHere => 'أنت هنا';

  @override
  String get journeySwitchLanguage => 'تغيير اللغة';

  @override
  String get journeySwitchBody => 'ستبقى الدروس التي أنهيتها محفوظة.';

  @override
  String get f138OfferTitle => 'اختر معرّفًا';

  @override
  String get f138OfferBody =>
      'المعرّف هو الاسم الذي يبدأ بـ @ ويستخدمه الآخرون للعثور عليك في التطبيق.';

  @override
  String get f138OfferBodyPrivate => 'المعرّف هو اسمك في التطبيق ويبدأ بـ @.';

  @override
  String get f138MinorTip => 'استخدم لقبًا ولا تضع فيه اسمك الكامل.';

  @override
  String get f138Choose => 'اختر معرّفًا';

  @override
  String get f138Skip => 'تخطَّ الآن';

  @override
  String get f138Later => 'يمكنك إضافته لاحقًا من ملفك الشخصي.';

  @override
  String get f138Done => 'أنهِ الإعداد';

  @override
  String get f138Close => 'أغلق إعداد المعرّف';

  @override
  String get f138Change => 'غيّر المعرّف';

  @override
  String get learnF014Hint => 'اضغط على كلمة لتسمعها. اضغط مطولًا لترى المزيد.';

  @override
  String learnF014HearWord(String word, String meaning) {
    return 'استمع إلى $word، ومعناها $meaning';
  }

  @override
  String learnF014OpenWord(String word) {
    return 'اعرض المزيد عن $word';
  }

  @override
  String learnF014ToneLabel(String pattern) {
    return 'النغمة: $pattern';
  }

  @override
  String get learnF014ToneUnchecked => 'ليس لدينا نغمة مؤكدة لهذه الكلمة بعد.';

  @override
  String get learnF014ToneHigh => 'عالية';

  @override
  String get learnF014ToneMid => 'متوسطة';

  @override
  String get learnF014ToneLow => 'منخفضة';

  @override
  String get learnF014ToneRising => 'صاعدة';

  @override
  String get learnF014ToneFalling => 'هابطة';

  @override
  String get learnF014ToneDownstep => 'منخفضة قليلًا';

  @override
  String get learnF014AddAll => 'أضف الكل إلى المراجعة';

  @override
  String get learnF014ConfirmTitle => 'هل تريد إضافة هذه الكلمات إلى المراجعة؟';

  @override
  String learnF014ConfirmBody(int count) {
    return 'عدد الكلمات في هذه القائمة: $count. الكلمات المحفوظة من قبل تحتفظ بتقدمها.';
  }

  @override
  String get learnF014Confirm => 'أضف الكلمات';

  @override
  String learnF014Added(int count) {
    return 'عدد الكلمات المضافة إلى المراجعة: $count';
  }

  @override
  String get learnF014AlreadyAdded => 'هذه الكلمات موجودة بالفعل في مراجعتك.';

  @override
  String get learnF014AddFailed =>
      'تعذّرت إضافة هذه الكلمات. حاول مرة أخرى بعد قليل.';

  @override
  String get learnF014OpenReview => 'افتح الكلمات والمراجعة';

  @override
  String get f011Open => 'افتح خطتي';

  @override
  String f011OpenDone(int done, int total) {
    return 'الدروس المنجزة: $done من $total';
  }

  @override
  String get f011Title => 'خطتي';

  @override
  String get f011Loading => 'جارٍ تحميل خطتك';

  @override
  String get f011ErrorTitle => 'تعذّر تحميل خطتك';

  @override
  String get f011ErrorBody => 'تحقق من اتصالك ثم حاول مرة أخرى.';

  @override
  String get f011Retry => 'حاول مرة أخرى';

  @override
  String get f011NoLessonsTitle => 'لا توجد دروس هنا بعد';

  @override
  String get f011NoLessonsBody => 'ستمتلئ خطتك عندما تصل الدروس.';

  @override
  String get f011Offline =>
      'هذه الدروس محفوظة على هاتفك. قد لا يكون تقدمك محدّثًا.';

  @override
  String get f011EmptyTitle => 'أعدّ خطتك';

  @override
  String get f011EmptyBody =>
      'اختر هدفًا ووتيرة، وسنعرض لك متى يمكنك بلوغ كل مرحلة.';

  @override
  String get f011Start => 'حدّد هدفي';

  @override
  String get f011GoalTitle => 'هدفك';

  @override
  String get f011Edit => 'عدّل الخطة';

  @override
  String get f011WeekTitle => 'كل أسبوع';

  @override
  String f011WeekLessons(int count) {
    return 'الدروس في الأسبوع: $count';
  }

  @override
  String get f011WeekPart => 'جزء من درس كل أسبوع';

  @override
  String get f011EtaTitle => 'ما تسعى إليه';

  @override
  String get f011OneWeek => 'نحو أسبوع واحد';

  @override
  String f011Weeks(int count) {
    return 'عدد الأسابيع تقريبًا: $count';
  }

  @override
  String f011ByDate(String time, String date) {
    return '$time، قرابة $date';
  }

  @override
  String get f011EtaNote => 'يعتمد هذا التقدير على وتيرتك وطول كل درس.';

  @override
  String get f011AllDone => 'أنهيت كل دروس هذا المسار.';

  @override
  String get f011Current => 'انتقل إلى درسي التالي';

  @override
  String get f011Timeline => 'مراحلك';

  @override
  String f011Unit(int count) {
    return 'الوحدة $count';
  }

  @override
  String get f011WholePath => 'إنهاء هذا المسار';

  @override
  String get f011Done => 'منجزة';

  @override
  String get f011Here => 'أنت هنا';

  @override
  String get f011Fits => 'تناسب هدفك';

  @override
  String get f011More => 'اعرض كل المراحل';

  @override
  String get f011Settings => 'افتح المزيد من إعدادات الخطة';

  @override
  String get f011SettingsHint => 'نقطة البداية ووقت التذكير واختبار المستوى';

  @override
  String get f011EditTitle => 'عدّل خطتك';

  @override
  String get f011TargetTitle => 'أي مرحلة تسعى إليها؟';

  @override
  String get f011Save => 'احفظ الخطة';

  @override
  String get f011NeedAll => 'اختر هدفًا ووقتًا يوميًا وأيامًا في الأسبوع.';

  @override
  String get f011SaveFailed => 'لم تُحفظ خطتك. حاول مرة أخرى.';

  @override
  String get p3052GateTitle => 'هذا المكان مقفل';

  @override
  String get p3052GateMinorBody =>
      'الأماكن التي تلتقي فيها بأشخاص آخرين أو تشارك معهم متوقفة للمتعلمين دون 18 عامًا. يمكنك مواصلة التعلّم واللعب بمفردك.';

  @override
  String get p3052GateUnknownBody =>
      'لم نتمكن من التأكد من أن هذا الحساب يمكنه استخدام هذا المكان. يمكنك مواصلة التعلّم واللعب بمفردك.';

  @override
  String get p3052GateBack => 'ارجع للخلف';

  @override
  String get p3052GateFamily => 'افتح مركز العائلة';

  @override
  String get p3052GateChecking => 'جارٍ التحقق من حسابك';

  @override
  String get f045TipTitle => 'هدفك هذا الأسبوع';

  @override
  String get f045TipNext => 'تحصل على هدف جديد كل يوم اثنين.';

  @override
  String get f045TipFix => 'استخدم هذه الجملة في محادثتك القادمة.';

  @override
  String get f045TipFixWhy => 'صحّحها مدرّبك في محادثة حديثة.';

  @override
  String get f045TipLonger => 'اجعل ردودك أطول. أضف سببًا أو تفصيلًا آخر.';

  @override
  String f045TipLongerWhy(int count) {
    return 'متوسط الكلمات في كل رسالة في محادثاتك الأخيرة: $count.';
  }

  @override
  String f045TipStay(int count) {
    return 'ابقَ في كل محادثة $count رسائل على الأقل.';
  }

  @override
  String get f045TipStayWhy => 'انتهت محادثاتك الأخيرة بسرعة.';

  @override
  String f045TipTopic(String topic) {
    return 'جرّب موضوعًا جديدًا: $topic.';
  }

  @override
  String get f045TipTopicWhy => 'لم يظهر هذا الموضوع في محادثاتك الأخيرة.';

  @override
  String get f045TipAsk => 'اختم كل رد بسؤال لمدرّبك.';

  @override
  String get f045TipAskWhy =>
      'سارت محادثاتك الأخيرة جيدًا. الأسئلة تُبقي الحديث مستمرًا.';

  @override
  String get f045NoTipTitle => 'لا يوجد هدف لهذا الأسبوع بعد';

  @override
  String get f045NoTipBody =>
      'نحتاج إلى مزيد من الرسائل الحديثة لنقترح هدفًا. تحدّث مع مدرّبك.';

  @override
  String f045Average(String count) {
    return 'الكلمات في كل رسالة: $count';
  }

  @override
  String f045Fixes(int count) {
    return 'التصحيحات: $count';
  }

  @override
  String get f045Section => 'محادثات المدرّب';

  @override
  String get f045Empty =>
      'لا توجد محادثات محفوظة بعد. تحدّث مع مدرّبك لترى تقدّمك هنا.';

  @override
  String get f045Error => 'تعذّر تحميل محادثاتك.';

  @override
  String get f045Retry => 'حاول مرة أخرى';

  @override
  String get f045Open => 'اعرض كل ملاحظات المحادثة';

  @override
  String get f045Start => 'ابدأ محادثة';

  @override
  String get f045MeTitle => 'اعرض تقدّمي';

  @override
  String get f045MeHint => 'أسبوعك ومحادثاتك مع المدرّب';

  @override
  String get f060SayItHint => 'انطق كل كلمة بعد إجابتك لتربح نقاطًا إضافية.';

  @override
  String f060SayItTotal(int points) {
    return 'النقاط الإضافية حتى الآن: $points';
  }

  @override
  String f060SayItEarned(int points) {
    return 'النقاط الإضافية المكتسبة: $points';
  }

  @override
  String get f060SayItNone => 'لا نقاط إضافية هذه المرة. واصل التدريب.';

  @override
  String get f060SayItUnsure =>
      'وضع التدريب. لم نسمعك بوضوح، لذلك لا توجد نتيجة. حاول مرة أخرى.';

  @override
  String get f060SayItChecking => 'جارٍ التحقق من نطقك';

  @override
  String f060SayItFinal(int points) {
    return 'النقاط الإضافية للنطق في هذه اللعبة: $points';
  }

  @override
  String get learnF026AiDraft => 'مسودة كتبها الذكاء الاصطناعي ولم تُراجَع بعد';

  @override
  String get learnF026AiDraftBody =>
      'ساعد الذكاء الاصطناعي في كتابة هذا النص. لم يراجعه أحد، لذا قد تكون بعض المعلومات خاطئة.';

  @override
  String get learnF026AiInReview =>
      'مسودة كتبها الذكاء الاصطناعي وهي قيد المراجعة';

  @override
  String get learnF026AiInReviewBody =>
      'ساعد الذكاء الاصطناعي في كتابة هذا النص. يراجعه أحد المراجعين الآن.';

  @override
  String get learnF026AiReviewed =>
      'كُتب بمساعدة الذكاء الاصطناعي وراجعه أحد المراجعين';

  @override
  String get learnF026WordsTitle => 'كلمات من هذا المقال';

  @override
  String get learnF026NoWords => 'لا توجد قائمة كلمات لهذا المقال بعد.';

  @override
  String get learnF026SaveWord => 'احفظ الكلمة';

  @override
  String get learnF026Saved => 'تم الحفظ في كلماتي';

  @override
  String get learnF026SaveFailed =>
      'تعذّر حفظ هذه الكلمة. حاول مرة أخرى بعد قليل.';

  @override
  String get learnF026NoLanguage => 'اختر لغة تتعلمها قبل أن تحفظ الكلمات.';

  @override
  String get learnF026OpenMyWords => 'افتح كلماتي';

  @override
  String get learnF028About => 'عن هذا العنصر';

  @override
  String get learnF028Licence => 'الترخيص';

  @override
  String get learnF028NoLicence => 'لا يوجد ترخيص مسجل';

  @override
  String get learnF028Contributor => 'شاركه';

  @override
  String get learnF028NoContributor => 'لا يوجد مساهم مسجل';

  @override
  String get learnF028Anonymous => 'تمت المشاركة دون اسم';

  @override
  String get learnF028Consent => 'الإذن';

  @override
  String get learnF028ConsentGiven => 'تم منح الإذن';

  @override
  String get learnF028ConsentPending => 'في انتظار الإذن';

  @override
  String get learnF028ConsentWithdrawn => 'تم سحب الإذن';

  @override
  String get learnF028ConsentRefused => 'تم رفض الإذن';

  @override
  String get learnF028NoConsent => 'لا يوجد إذن مسجل';

  @override
  String get learnF028Hidden =>
      'أخفينا هذا العنصر لأنه ليس لدينا إذن بمشاركته.';

  @override
  String get f033Name => 'جواز السفر';

  @override
  String get f033MeHint => 'اختبار تحدث يمكنك أن تنال به شهادة';

  @override
  String f033LockedTitle(String level) {
    return 'يُفتح جواز السفر عند المستوى $level';
  }

  @override
  String get f033LockedBody =>
      'جواز السفر اختبار تحدث. إذا نجحت، تحصل على شهادة يمكن للآخرين التحقق منها.';

  @override
  String get f033NeedTitle => 'ما تحتاجه';

  @override
  String f033NeedLevel(String level) {
    return 'بلوغ المستوى $level أو أعلى في هذه اللغة.';
  }

  @override
  String get f033NeedCheck =>
      'يجب أن يأتي مستواك من اختبار تحديد مستوى يؤكده خادمنا.';

  @override
  String f033YourLevel(String level) {
    return 'مستواك الآن: $level';
  }

  @override
  String get f033BelowBody =>
      'واصل التدرّب. عندما تشعر أنك مستعد، أعد اختبار تحديد المستوى.';

  @override
  String get f033Unknown => 'لا نعرف مستواك بعد';

  @override
  String get f033UnknownBody => 'أجرِ اختبار تحديد المستوى لتعرف أين وصلت.';

  @override
  String get f033Check => 'أجرِ اختبار تحديد المستوى';

  @override
  String get f033Recheck => 'أعد اختبار تحديد المستوى';

  @override
  String get f033Back => 'ارجع';

  @override
  String get f033Loading => 'جارٍ التحقق من مستواك';

  @override
  String get f033ErrorTitle => 'تعذّرت قراءة مستواك';

  @override
  String get f033ErrorBody => 'يبقى جواز السفر مغلقًا حتى نتمكن من التحقق منه.';

  @override
  String get f033Retry => 'حاول مرة أخرى';

  @override
  String get f033CheckFailed => 'لم يُفتح اختبار تحديد المستوى. حاول مرة أخرى.';

  @override
  String get f033NoLanguageTitle => 'اختر لغة أولًا';

  @override
  String get f033NoLanguageBody =>
      'نحتاج إلى معرفة اللغة التي تتعلمها قبل أن تستخدم جواز السفر.';

  @override
  String get f033ReadyTitle => 'قبل أن تبدأ';

  @override
  String f033ReadyBody(String level) {
    return 'مستواك $level، لذا يمكنك إجراء اختبار التحدث لجواز السفر.';
  }

  @override
  String get f033RuleVoice => 'نسجّل صوتك ونرسله إلى خادمنا لتقييمه.';

  @override
  String get f033RuleStay =>
      'ابقَ في التطبيق أثناء الاختبار. إذا غادرت، يراجع أحد المراجعين اختبارك.';

  @override
  String get f033RuleQuiet => 'ابحث عن غرفة هادئة وتحدّث بمفردك.';

  @override
  String get f033RuleResult =>
      'تحصل على شهادة فقط عندما يتمكن خادمنا من تقييم اختبارك.';

  @override
  String get f033Agree => 'وافق وابدأ';

  @override
  String get f033Decline => 'غادر الآن';

  @override
  String get f035OpenDetails => 'ادرس هذه العبارة';

  @override
  String get f035MeaningTitle => 'المعنى';

  @override
  String get f035NoMeaning => 'لم يرسل LingAI معنى هذه العبارة.';

  @override
  String get f035WordsTitle => 'اختر كلمة';

  @override
  String get f035LookingUp => 'جارٍ البحث عن هذه الكلمة';

  @override
  String get f035LookupFailed =>
      'تعذّر الوصول إلى القاموس. تحقق من اتصالك واختر الكلمة مرة أخرى.';

  @override
  String get f035NoWordMeaning => 'ليس لدينا معنى مُراجَع لهذه الكلمة بعد.';

  @override
  String get f035FromDictionary => 'من القاموس المُراجَع';

  @override
  String get f035FromLingAi => 'من LingAI، غير مُراجَع';

  @override
  String get f035ToneTitle => 'عدسة النغمات';

  @override
  String get f035WrittenTones => 'مقروءة من العلامات على هذه الكلمة';

  @override
  String get f035NoTones => 'لا نعرف نغمات هذه الكلمة بعد.';

  @override
  String get f035ToneHigh => 'عالية';

  @override
  String get f035ToneMid => 'متوسطة';

  @override
  String get f035ToneLow => 'منخفضة';

  @override
  String get f035ToneRising => 'صاعدة';

  @override
  String get f035ToneFalling => 'هابطة';

  @override
  String get f035ToneDownstep => 'انخفاض تدريجي';

  @override
  String get f035ToneUnknown => 'غير مؤكدة';

  @override
  String get f035Save => 'احفظ العبارة';

  @override
  String get f035Saving => 'جارٍ الحفظ';

  @override
  String get f035Saved => 'حُفظت للمراجعة في قاموسك الحي.';

  @override
  String get f035Queued =>
      'حُفظت على هذا الهاتف. ستصل إلى المراجعة بعد المزامنة.';

  @override
  String get f035SaveFailed => 'تعذّر حفظ هذه العبارة. حاول مرة أخرى.';

  @override
  String get f035Rejected => 'لم تتمكن المراجعة من قبول هذه العبارة.';

  @override
  String get f035Close => 'أغلق';

  @override
  String get learnF018Check => 'تحقّق من كتابتي';

  @override
  String get learnF018CheckAgain => 'تحقّق مرة أخرى';

  @override
  String get learnF018Checking => 'جارٍ التحقق من كتابتك';

  @override
  String get learnF018AskTutor => 'اسأل المعلّم الذكي';

  @override
  String get learnF018SendNotice =>
      'عندما تطلب ملاحظات، يُرسَل نصك إلى معلّمنا الذكي. لا تكتب معلومات خاصة.';

  @override
  String get learnF018AiLabel =>
      'ملاحظات من الذكاء الاصطناعي، وقد تكون خاطئة. يبقى نصك كما كتبته.';

  @override
  String get learnF018Suggested => 'الصيغة المقترحة';

  @override
  String get learnF018YouWrote => 'كتبتَ';

  @override
  String get learnF018NoChanges => 'لا يقترح المعلّم الذكي أي تغييرات.';

  @override
  String get learnF018ToneUnclear => 'النغمة هنا غير واضحة، لذلك لن نخمّن.';

  @override
  String get learnF018Unsure => 'المعلّم الذكي غير متأكد هنا، لذلك لن نخمّن.';

  @override
  String get learnF018AskSpeaker => 'اطلب من شخص يتحدث اللغة بطلاقة أن يتحقق.';

  @override
  String get learnF018Listen => 'استمع إلى متحدث أصلي';

  @override
  String get learnF018ListenFailed => 'تعذّر تشغيل التسجيل.';

  @override
  String get learnF018Unavailable =>
      'ملاحظات الذكاء الاصطناعي غير متاحة الآن. نصك محفوظ.';

  @override
  String get learnF018Offline =>
      'أنت غير متصل. اتصل بالإنترنت لتحصل على ملاحظات الذكاء الاصطناعي. نصك محفوظ.';

  @override
  String get learnF018Limit =>
      'وصلت إلى حد اليوم لملاحظات الذكاء الاصطناعي. عُد لاحقًا.';

  @override
  String learnF018TooLong(int count) {
    return 'نصك أطول من أن نتحقق منه. اجعله أقل من $count حرف.';
  }

  @override
  String get learnF018MarksDiffer => 'الحروف صحيحة. تحقّق من العلامات عليها.';

  @override
  String get learnF018ReviewedAnswer => 'الإجابة المراجَعة';

  @override
  String get learnF018CatTone => 'النغمة';

  @override
  String get learnF018CatDiacritic => 'علامات الحروف';

  @override
  String get learnF018CatGrammar => 'القواعد';

  @override
  String get learnF018CatRegister => 'أسلوب رسمي أو عادي';

  @override
  String get learnF018Keys => 'حروف خاصة';

  @override
  String get learnF018NotReleased =>
      'ملاحظات الذكاء الاصطناعي على الكتابة غير متاحة بعد. ما زال بإمكانك التدرّب على الكتابة هنا.';

  @override
  String get f033OffTitle => 'جواز السفر غير متاح بعد';

  @override
  String get f033OffBody =>
      'ما زلنا نجهّز الاختبار وطريقة تقييمه. وحتى ذلك الحين، لا يمكن لأحد إجراء الاختبار أو الحصول على شهادة.';

  @override
  String get f033OffUnknownBody =>
      'تعذّر التحقق من جاهزية جواز السفر، لذا يبقى الاختبار مغلقًا. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get f033MeOff => 'غير متاح بعد';

  @override
  String get f033MeUnknown => 'غير متاح الآن';

  @override
  String get f033Checking => 'جارٍ التحقق من جاهزية جواز السفر';

  @override
  String get f033NoScoreTitle => 'التقييم غير متاح';

  @override
  String get f033NoScoreBody =>
      'لم يتمكن خادمنا من تقييم هذا الاختبار، لذا لم تحصل على شهادة. حاول مرة أخرى لاحقًا.';

  @override
  String get f033UnsureTitle => 'نحتاج إلى تسجيل أوضح';

  @override
  String get f033UnsureBody =>
      'سجّلنا صوتك، لكننا لم نكن متأكدين بما يكفي لتحديد مستواك. حاول مرة أخرى في مكان هادئ.';
}
