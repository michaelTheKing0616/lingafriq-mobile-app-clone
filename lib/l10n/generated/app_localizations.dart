// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ha.dart';
import 'app_localizations_ig.dart';
import 'app_localizations_ln.dart';
import 'app_localizations_mg.dart';
import 'app_localizations_pcm.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_rw.dart';
import 'app_localizations_sn.dart';
import 'app_localizations_st.dart';
import 'app_localizations_sw.dart';
import 'app_localizations_ti.dart';
import 'app_localizations_tn.dart';
import 'app_localizations_tw.dart';
import 'app_localizations_yo.dart';
import 'app_localizations_zu.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ha'),
    Locale('ig'),
    Locale('ln'),
    Locale('mg'),
    Locale('pcm'),
    Locale('pt'),
    Locale('rw'),
    Locale('sn'),
    Locale('st'),
    Locale('sw'),
    Locale('ti'),
    Locale('tn'),
    Locale('tw'),
    Locale('yo'),
    Locale('zu'),
  ];

  /// The app title
  ///
  /// In en, this message translates to:
  /// **'LingAfriq'**
  String get appTitle;

  /// Welcome message shown on home screen
  ///
  /// In en, this message translates to:
  /// **'Welcome to LingAfriq'**
  String get welcomeMessage;

  /// Continue button text
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Start learning button
  ///
  /// In en, this message translates to:
  /// **'Start Learning'**
  String get startLearning;

  /// Loading indicator text
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. The app lost the last step. Try again or restart the lesson.'**
  String get errorOccurred;

  /// Retry button text
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Home tab label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Learn tab label
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learn;

  /// Games tab label
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get games;

  /// Profile tab label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Language selection label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Language selection prompt
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// Lessons section title
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessons;

  /// Quizzes section title
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get quizzes;

  /// Take quiz button
  ///
  /// In en, this message translates to:
  /// **'Take a Quiz'**
  String get takeQuiz;

  /// Take lesson button
  ///
  /// In en, this message translates to:
  /// **'Take a Lesson'**
  String get takeLesson;

  /// Streak counter label
  ///
  /// In en, this message translates to:
  /// **'Daily Streak'**
  String get dailyStreak;

  /// Streak days count
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String daysStreak(int count);

  /// XP earned display
  ///
  /// In en, this message translates to:
  /// **'{count} XP'**
  String xpEarned(int count);

  /// Level label
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// Beginner level
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get beginner;

  /// Intermediate level
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get intermediate;

  /// Advanced level
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// Correct answer feedback
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correct;

  /// Incorrect answer feedback
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrect;

  /// Next button
  ///
  /// In en, this message translates to:
  /// **'Go on'**
  String get next;

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get back;

  /// Skip button
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Done button
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get done;

  /// Submit button
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// Logout button
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// Login button
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get login;

  /// Signup button
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signup;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Forgot password link
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No account text
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// Have account text
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// Congratulations message
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get congratulations;

  /// Lesson completion message
  ///
  /// In en, this message translates to:
  /// **'Lesson Complete!'**
  String get lessonComplete;

  /// Quiz completion message
  ///
  /// In en, this message translates to:
  /// **'Quiz Complete!'**
  String get quizComplete;

  /// Accuracy label
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// Score label
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// AI Tutor feature name
  ///
  /// In en, this message translates to:
  /// **'AI Tutor'**
  String get aiTutor;

  /// Culture Magazine feature name
  ///
  /// In en, this message translates to:
  /// **'Culture Magazine'**
  String get cultureMagazine;

  /// Tribes feature name
  ///
  /// In en, this message translates to:
  /// **'Tribes'**
  String get tribes;

  /// Leaderboard feature name
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// FLB Heritage archive screen title
  ///
  /// In en, this message translates to:
  /// **'FLB Heritage'**
  String get flbHeritageTitle;

  /// Search field hint on FLB Heritage archive
  ///
  /// In en, this message translates to:
  /// **'Search title, country, or tags'**
  String get flbHeritageSearchHint;

  /// Empty state when no heritage items match
  ///
  /// In en, this message translates to:
  /// **'No entries match your search. Try another keyword or pull to refresh.'**
  String get flbHeritageEmptyMessage;

  /// Error when heritage API and bundle fail
  ///
  /// In en, this message translates to:
  /// **'Could not load the heritage archive. The network or server timed out. Pull to retry.'**
  String get flbHeritageLoadError;

  /// Refresh heritage list button
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get flbHeritageRefresh;

  /// Heritage detail screen short title
  ///
  /// In en, this message translates to:
  /// **'Heritage'**
  String get flbHeritageDetailTitle;

  /// Route error when heritage detail has no arguments
  ///
  /// In en, this message translates to:
  /// **'This heritage page is missing. The link did not include an item. Go back and pick another entry.'**
  String get flbHeritageMissingContent;

  /// Tooltip for opening heritage from magazine
  ///
  /// In en, this message translates to:
  /// **'FLB Heritage archive'**
  String get tooltipFlbHeritageArchive;

  /// Tooltip for tribe discovery from magazine
  ///
  /// In en, this message translates to:
  /// **'Tribe discovery'**
  String get tooltipTribeDiscovery;

  /// Drawer item label for heritage archive
  ///
  /// In en, this message translates to:
  /// **'FLB Heritage Archive'**
  String get drawerFlbHeritageArchive;

  /// Tooltip for tribes action on heritage detail
  ///
  /// In en, this message translates to:
  /// **'Tribes'**
  String get tooltipTribes;

  /// Section title for scraped article highlights
  ///
  /// In en, this message translates to:
  /// **'Key takeaways'**
  String get magazineKeyTakeaways;

  /// Related Wikipedia-style topics from scraper
  ///
  /// In en, this message translates to:
  /// **'Related topics'**
  String get magazineRelatedTopics;

  /// Footer for attribution and license text
  ///
  /// In en, this message translates to:
  /// **'Source & license'**
  String get magazineSourceAndLicense;

  /// Reading time chip
  ///
  /// In en, this message translates to:
  /// **'{minutes} min read'**
  String magazineReadingTime(int minutes);

  /// Dismiss game tutorial sheet
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gameTutorialGotIt;

  /// Game tutorial dialog title
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get gameTutorialHowToPlay;

  /// GameKit feedback panel title
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get gamekitFeedbackTitle;

  /// GameKit playing-state hint
  ///
  /// In en, this message translates to:
  /// **'Tap an answer when you are ready.'**
  String get gamekitFeedbackInstructions;

  /// GameKit correct verdict
  ///
  /// In en, this message translates to:
  /// **'Nice one!'**
  String get gamekitFeedbackCorrect;

  /// GameKit wrong verdict
  ///
  /// In en, this message translates to:
  /// **'Not quite — try the next one.'**
  String get gamekitFeedbackWrong;

  /// GameKit pending verdict while server scores
  ///
  /// In en, this message translates to:
  /// **'Checking your answer…'**
  String get gamekitFeedbackPending;

  /// GameKit explanation affordance (P8-904)
  ///
  /// In en, this message translates to:
  /// **'Why was I wrong?'**
  String get gamekitFeedbackWhyWrong;

  /// GameKit practice mode label
  ///
  /// In en, this message translates to:
  /// **'Practice mode'**
  String get gamekitFeedbackPracticeLabel;

  /// P8-911 practice session title
  ///
  /// In en, this message translates to:
  /// **'Practice round'**
  String get gamekitPracticeModeTitle;

  /// P8-911 practice instructions
  ///
  /// In en, this message translates to:
  /// **'Listen, repeat, and compare. Nothing here is scored.'**
  String get gamekitPracticeModeInstructions;

  /// P8-911 practice help (no wrong-answer scoring)
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get gamekitPracticeModeWhyWrong;

  /// P8-911 visible practice banner
  ///
  /// In en, this message translates to:
  /// **'Practice, not scored'**
  String get gamekitPracticeModePracticeLabel;

  /// P8-911 practice audio missing
  ///
  /// In en, this message translates to:
  /// **'Audio is not ready yet. You can still read the phrase.'**
  String get gamekitPracticeModeError;

  /// P8-928 flagship title
  ///
  /// In en, this message translates to:
  /// **'Greeting Gauntlet'**
  String get gamesGreetingGauntletTitle;

  /// P8-928 playing instructions
  ///
  /// In en, this message translates to:
  /// **'Read the scene, pick the greeting and gesture that fit — before the timer runs out.'**
  String get gamesGreetingGauntletInstructions;

  /// P8-928 wrong-answer explanation affordance
  ///
  /// In en, this message translates to:
  /// **'Listen to why that greeting or gesture did not match the moment.'**
  String get gamesGreetingGauntletWhyWrong;

  /// P8-928 practice banner
  ///
  /// In en, this message translates to:
  /// **'Practice — cultural rounds do not affect rank until scoring is verified.'**
  String get gamesGreetingGauntletPracticeLabel;

  /// P8-928 load failure
  ///
  /// In en, this message translates to:
  /// **'We could not load greeting scenarios for this language yet. Try again when you are online.'**
  String get gamesGreetingGauntletError;

  /// P8-915 mastery results screen title
  ///
  /// In en, this message translates to:
  /// **'Round complete'**
  String get gamesGameMasteryResultsTitle;

  /// P8-915 mastery results intro
  ///
  /// In en, this message translates to:
  /// **'Here is how this round touched your skills in the learner model.'**
  String get gamesGameMasteryResultsInstructions;

  /// P8-915 skills list heading
  ///
  /// In en, this message translates to:
  /// **'Skills this round'**
  String get gamesGameMasteryResultsSkillsHeading;

  /// P8-915 flat mastery delta
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get gamesGameMasteryResultsNoChange;

  /// P8-915 positive mastery delta
  ///
  /// In en, this message translates to:
  /// **'Improved'**
  String get gamesGameMasteryResultsImproved;

  /// P8-915 negative mastery delta
  ///
  /// In en, this message translates to:
  /// **'Needs practice'**
  String get gamesGameMasteryResultsDeclined;

  /// P8-915 practice banner
  ///
  /// In en, this message translates to:
  /// **'Practice, not scored'**
  String get gamesGameMasteryResultsPracticeLabel;

  /// P8-915 empty skill delta fallback
  ///
  /// In en, this message translates to:
  /// **'Skill details are still syncing. Your practice was saved.'**
  String get gamesGameMasteryResultsError;

  /// P8-915 dismiss results
  ///
  /// In en, this message translates to:
  /// **'Back to Play'**
  String get gamesGameMasteryResultsDone;

  /// P8-932 mastery map screen title
  ///
  /// In en, this message translates to:
  /// **'Mastery map'**
  String get gamesMasteryMapTitle;

  /// P8-932 mastery map intro
  ///
  /// In en, this message translates to:
  /// **'See which arcade games moved each skill in your learner model.'**
  String get gamesMasteryMapInstructions;

  /// P8-932 per-skill game chips heading
  ///
  /// In en, this message translates to:
  /// **'Games that moved this skill'**
  String get gamesMasteryMapGamesHeading;

  /// P8-932 skill with no learner events
  ///
  /// In en, this message translates to:
  /// **'Not measured'**
  String get gamesMasteryMapNotMeasured;

  /// P8-932 scorer below confidence gate
  ///
  /// In en, this message translates to:
  /// **'Unsure'**
  String get gamesMasteryMapUnsure;

  /// P8-932 practice session row
  ///
  /// In en, this message translates to:
  /// **'Practice, not scored'**
  String get gamesMasteryMapPracticeLabel;

  /// P8-932 load failure
  ///
  /// In en, this message translates to:
  /// **'We could not load your mastery map. Finish a scored arcade round and try again.'**
  String get gamesMasteryMapError;

  /// GameKit scoring error
  ///
  /// In en, this message translates to:
  /// **'We could not score that turn. Try again.'**
  String get gamekitFeedbackError;

  /// GameKit streak celebration
  ///
  /// In en, this message translates to:
  /// **'{count} in a row!'**
  String gamekitFeedbackStreak(int count);

  /// Typing indicator label
  ///
  /// In en, this message translates to:
  /// **'{name} is typing…'**
  String chatPeerTyping(String name);

  /// Label above source language in LingAI translation panel
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get polieTranslationSourceLabel;

  /// Label above target language in LingAI translation panel
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get polieTranslationTargetLabel;

  /// Toggle label in LingAI conversation mode to include English translations.
  ///
  /// In en, this message translates to:
  /// **'English translations'**
  String get polieConversationIncludeEnglishTranslations;

  /// Title for the LingAI tutor saved cards list.
  ///
  /// In en, this message translates to:
  /// **'Saved cards'**
  String get polieTutorSavedCards;

  /// Button/tooltip label to save a tutor card.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get polieTutorSaveCard;

  /// Button label to remove a saved tutor card.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get polieTutorRemoveSavedCard;

  /// Empty state message when user has no saved tutor cards.
  ///
  /// In en, this message translates to:
  /// **'No saved cards yet.'**
  String get polieTutorNoSavedCardsYet;

  /// Title for the live/real-time translation screen
  ///
  /// In en, this message translates to:
  /// **'Live translate'**
  String get liveTranslateTitle;

  /// Button label to end a live translation session
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get liveTranslateEndSession;

  /// Status line on live translation screen
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String liveTranslateStatus(Object status);

  /// Label for source captions panel
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get liveTranslateSource;

  /// Label for translated captions panel
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get liveTranslateTranslation;

  /// Text field label for source language input
  ///
  /// In en, this message translates to:
  /// **'Source language (e.g. english)'**
  String get liveTranslateSourceLanguageLabel;

  /// Text field label for target language input
  ///
  /// In en, this message translates to:
  /// **'Target language (e.g. yoruba)'**
  String get liveTranslateTargetLanguageLabel;

  /// Button label to start a live translation session
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get liveTranslateStartSession;

  /// Button label while creating live translation session
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get liveTranslateStarting;

  /// Button label to reconnect live translation session
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get liveTranslateReconnect;

  /// Button label to start listening
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get liveTranslateListen;

  /// Button label to stop listening
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get liveTranslateStopListening;

  /// Button label to interrupt playback and barge in
  ///
  /// In en, this message translates to:
  /// **'Interrupt / barge-in'**
  String get liveTranslateInterruptBargeIn;

  /// Placeholder when no caption is available (ellipsis, not em dash)
  ///
  /// In en, this message translates to:
  /// **'…'**
  String get liveTranslatePlaceholderDash;

  /// Error when speech recognition is not available
  ///
  /// In en, this message translates to:
  /// **'Speech input did not start. This phone cannot run live speech here. Type your phrase or use another device.'**
  String get liveTranslateSpeechUnavailable;

  /// Error when microphone permission is missing
  ///
  /// In en, this message translates to:
  /// **'The mic is blocked. LingAfriq needs the mic to hear you. Open Settings and allow the mic.'**
  String get liveTranslateMicPermissionRequired;

  /// Error when backend returns invalid session payload
  ///
  /// In en, this message translates to:
  /// **'Could not start live translate. The server sent an invalid session. Tap Reconnect and try again.'**
  String get liveTranslateInvalidSession;

  /// Error shown when user tries to listen before starting a session
  ///
  /// In en, this message translates to:
  /// **'Listening is not active yet. You have not started a session. Tap Start session, then speak.'**
  String get liveTranslateStartSessionFirst;

  /// Error shown when socket disconnects
  ///
  /// In en, this message translates to:
  /// **'Connection lost. Your network cut out. Tap reconnect to try again.'**
  String get liveTranslateConnectionLost;

  /// Error shown when socket connection fails
  ///
  /// In en, this message translates to:
  /// **'Could not connect for live translate. The socket failed: {error}. Check your network and tap Reconnect.'**
  String liveTranslateSocketError(Object error);

  /// Fallback error shown when session creation fails
  ///
  /// In en, this message translates to:
  /// **'Could not start a live translate session. The server rejected the request. Wait a moment and try again.'**
  String get liveTranslateSessionFailed;

  /// Error shown when TTS audio playback fails
  ///
  /// In en, this message translates to:
  /// **'Could not play the translation audio. Playback failed: {error}. Tap Hear it again or check your volume.'**
  String liveTranslateCouldNotPlayAudio(Object error);

  /// Fallback error message when a live translate session error has no message
  ///
  /// In en, this message translates to:
  /// **'Live translate hit a session error. Something went wrong on the connection. Leave the session and start again.'**
  String get liveTranslateSessionError;

  /// Default mime type for TTS audio when server does not provide one
  ///
  /// In en, this message translates to:
  /// **'audio/wav'**
  String get liveTranslateDefaultAudioMime;

  /// Title in Word Match Audio game screen.
  ///
  /// In en, this message translates to:
  /// **'Connect the Meaning'**
  String get gameWordMatchConnectMeaningTitle;

  /// Subtitle/instructions in Word Match Audio game screen.
  ///
  /// In en, this message translates to:
  /// **'Tap a word to hear its voice, then match it to its anchor.'**
  String get gameWordMatchConnectMeaningSubtitle;

  /// Right-column header label for meanings in Word Match Audio game.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get gameWordMatchEnglishLabel;

  /// Empty state when a language or level has no verified curriculum content
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get content_coming_soon;

  /// Subtitle under the coming-soon state; states only that verified content is not available
  ///
  /// In en, this message translates to:
  /// **'This content is not available yet.'**
  String get content_not_available_yet;

  /// Short badge on a language or level row that has no verified curriculum content
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get content_coming_soon_badge;

  /// Label for pronunciation practice when no numeric score is shown
  ///
  /// In en, this message translates to:
  /// **'Practice mode'**
  String get pron_practice_mode;

  /// States that this practice attempt shows no numeric score yet
  ///
  /// In en, this message translates to:
  /// **'No score is shown until scoring returns a result.'**
  String get pron_scoring_soon;

  /// Shown when pronunciation scoring returns 503/retryable; no numeric score is displayed
  ///
  /// In en, this message translates to:
  /// **'We could not score your speech. The scorer is temporarily unavailable. Try again in a moment; no score is shown.'**
  String get pron_unavailable;

  /// Button label to publish reviewed content to learners
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get contentPublishAction;

  /// Success state after content publish completes; must match Publish action wording
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get contentPublishDone;

  /// Persistent disclosure that the historical persona chat is an AI recreation based on sources
  ///
  /// In en, this message translates to:
  /// **'This is an AI recreation based on sources.'**
  String get persona_ai_disclosure;

  /// copy_keys: persona.badge.ai_recreation — persistent non-dismissible persona badge
  ///
  /// In en, this message translates to:
  /// **'AI recreation'**
  String get personaBadgeAiRecreation;

  /// copy_keys: persona.opening.how_built — spoken/read before the first in-character line
  ///
  /// In en, this message translates to:
  /// **'AI version of {personaName} from {sourceSummary}.'**
  String personaOpeningHowBuilt(String personaName, String sourceSummary);

  /// copy_keys: persona.voice.synthesised — label while persona TTS plays
  ///
  /// In en, this message translates to:
  /// **'Synthesised voice'**
  String get personaVoiceSynthesised;

  /// Error shown when a persona mission reply fails; paired with a Retry action
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the persona. The network or server timed out. Retry when you\'re ready.'**
  String get persona_error_retry;

  /// copy_keys: persona.chip.source — opens cited culture card
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get personaChipSource;

  /// copy_keys: persona.chip.inferred — claim not directly documented
  ///
  /// In en, this message translates to:
  /// **'Inferred'**
  String get personaChipInferred;

  /// copy_keys: persona.chip.legend — oral or traditional tradition claim
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get personaChipLegend;

  /// Loading state while claim support is resolved
  ///
  /// In en, this message translates to:
  /// **'Checking sources'**
  String get personaChipLoading;

  /// Documented claim missing dossier source ids
  ///
  /// In en, this message translates to:
  /// **'Source unavailable'**
  String get personaChipNoSource;

  /// Screen reader label for Source chip on persona claims
  ///
  /// In en, this message translates to:
  /// **'Documented claim. Source card ready. Double tap to open it.'**
  String get personaChipSourceSemantics;

  /// Screen reader label for Inferred support on persona claims
  ///
  /// In en, this message translates to:
  /// **'Inferred claim. Drawn from context, not a direct citation.'**
  String get personaChipInferredSemantics;

  /// Screen reader label for Legend support on persona claims
  ///
  /// In en, this message translates to:
  /// **'Legend claim. Oral tradition, not one document.'**
  String get personaChipLegendSemantics;

  /// Screen reader label when documented claim has no source id
  ///
  /// In en, this message translates to:
  /// **'Documented claim. Source card is not ready yet.'**
  String get personaChipNoSourceSemantics;

  /// Sample in-character persona greeting; village voice allowed here only
  ///
  /// In en, this message translates to:
  /// **'Eh, welcome back, friend. The path waits for you today.'**
  String get persona_dialogue_welcome;

  /// copy_keys: label.beta.copy — Beta quality label on learner items
  ///
  /// In en, this message translates to:
  /// **'AI-assisted, machine-checked. Spotted a problem? Tell us.'**
  String get labelBetaCopy;

  /// copy_keys: label.native — short native-verified chip
  ///
  /// In en, this message translates to:
  /// **'Native-verified'**
  String get labelNative;

  /// copy_keys: label.expert — short expert-reviewed chip
  ///
  /// In en, this message translates to:
  /// **'Expert-reviewed'**
  String get labelExpert;

  /// copy_keys: audio.synthetic — tag on TTS audio
  ///
  /// In en, this message translates to:
  /// **'Synthetic voice'**
  String get audioSynthetic;

  /// copy_keys: avatar.semantics.expression — screen reader when idle
  ///
  /// In en, this message translates to:
  /// **'{name} looks {expression}'**
  String avatarSemanticsExpression(String name, String expression);

  /// copy_keys: avatar.semantics.expression — screen reader with activity
  ///
  /// In en, this message translates to:
  /// **'{name} looks {expression} and is {activity}'**
  String avatarSemanticsExpressionActivity(
    String name,
    String expression,
    String activity,
  );

  /// Learner avatar editor screen title (P11-053)
  ///
  /// In en, this message translates to:
  /// **'Your avatar'**
  String get avatarEditorTitle;

  /// Avatar editor rig load failure
  ///
  /// In en, this message translates to:
  /// **'We could not load avatar styles. Try again shortly.'**
  String get avatarEditorLoadError;

  /// Skin tone row label
  ///
  /// In en, this message translates to:
  /// **'Skin tone'**
  String get avatarEditorSkinTone;

  /// No description provided for @avatarEditorSlotHair.
  ///
  /// In en, this message translates to:
  /// **'Hair'**
  String get avatarEditorSlotHair;

  /// No description provided for @avatarEditorSlotHeadwear.
  ///
  /// In en, this message translates to:
  /// **'Headwear'**
  String get avatarEditorSlotHeadwear;

  /// No description provided for @avatarEditorSlotTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get avatarEditorSlotTop;

  /// No description provided for @avatarEditorSlotBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get avatarEditorSlotBottom;

  /// No description provided for @avatarEditorSlotAccessory.
  ///
  /// In en, this message translates to:
  /// **'Accessory'**
  String get avatarEditorSlotAccessory;

  /// No description provided for @avatarEditorSlotProp.
  ///
  /// In en, this message translates to:
  /// **'Prop'**
  String get avatarEditorSlotProp;

  /// copy_keys: avatar.item.locked
  ///
  /// In en, this message translates to:
  /// **'Locked — {reason}'**
  String avatarItemLocked(String reason);

  /// No description provided for @avatarItemLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This look is still locked'**
  String get avatarItemLockedTitle;

  /// copy_keys: avatar.item.note — one-line cultural note
  ///
  /// In en, this message translates to:
  /// **'{note}'**
  String avatarItemNote(String note);

  /// No description provided for @avatarItemLockedReasonGreetings.
  ///
  /// In en, this message translates to:
  /// **'Finish the Greetings & respect can-do to unlock this headwear.'**
  String get avatarItemLockedReasonGreetings;

  /// No description provided for @avatarItemLockedReasonTone.
  ///
  /// In en, this message translates to:
  /// **'Pass a tone checkpoint to unlock this prop.'**
  String get avatarItemLockedReasonTone;

  /// No description provided for @avatarItemLockedReasonCulturalReview.
  ///
  /// In en, this message translates to:
  /// **'This garment unlocks after our cultural review gate clears.'**
  String get avatarItemLockedReasonCulturalReview;

  /// No description provided for @avatarItemLockedReasonIsicholo.
  ///
  /// In en, this message translates to:
  /// **'Isicholo needs cultural context — unlock with guided quest content.'**
  String get avatarItemLockedReasonIsicholo;

  /// No description provided for @avatarItemLockedReasonMastery.
  ///
  /// In en, this message translates to:
  /// **'Earn this look through a mastery milestone, not the shop.'**
  String get avatarItemLockedReasonMastery;

  /// No description provided for @avatarItemLockedReasonStreamPack.
  ///
  /// In en, this message translates to:
  /// **'Extra styles unlock when you complete a chapter can-do.'**
  String get avatarItemLockedReasonStreamPack;

  /// copy_keys: games.arcade_headliners.title
  ///
  /// In en, this message translates to:
  /// **'Headliners'**
  String get gamesArcadeHeadlinersTitle;

  /// copy_keys: games.arcade_headliners.instructions
  ///
  /// In en, this message translates to:
  /// **'Tap a flagship to play — more are on the way.'**
  String get gamesArcadeHeadlinersInstructions;

  /// copy_keys: games.arcade_headliners.practice_label
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get gamesArcadeHeadlinersFeatured;

  /// Headliner tile when elevation card is not Done
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get gamesArcadeHeadlinersComingSoon;

  /// copy_keys: games.arcade_headliners.error
  ///
  /// In en, this message translates to:
  /// **'This game is not ready yet. Try another headliner.'**
  String get gamesArcadeHeadlinersError;

  /// copy_keys: games.arcade_headliners.why_wrong
  ///
  /// In en, this message translates to:
  /// **'We will add a short tip here after you play.'**
  String get gamesArcadeHeadlinersWhyWrong;

  /// copy_keys: duet.start
  ///
  /// In en, this message translates to:
  /// **'Start duet'**
  String get duetStart;

  /// copy_keys: duet.blocked
  ///
  /// In en, this message translates to:
  /// **'Duet unavailable'**
  String get duetBlocked;

  /// copy_keys: stitch.label
  ///
  /// In en, this message translates to:
  /// **'Native correction'**
  String get stitchLabel;

  /// Persistent AI transparency label (EU AI Act Art. 50) on AI chat, tutor, voice and persona screens
  ///
  /// In en, this message translates to:
  /// **'AI-generated: replies and voice come from an AI tutor and can be wrong.'**
  String get aiDisclosureLabel;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'AI-generated content'**
  String get aiDisclosureShort;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Learn how AI is used here'**
  String get aiDisclosureMoreHint;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'About AI in LingAfriq'**
  String get aiDisclosureSheetTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'LingAI, the tutors and AI personas are not people. Their text and voices are generated by AI. They can be wrong, so check important facts. Avoid sharing private information in chats.'**
  String get aiDisclosureSheetBody;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get aiDisclosureGotIt;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Recordings on this device'**
  String get voiceRetentionTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Your voice is recorded only while you practice, to score pronunciation and turn speech into text. Recordings saved on this phone are deleted automatically.'**
  String get voiceRetentionBody;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Delete recordings automatically'**
  String get voiceRetentionSelectLabel;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Right after scoring'**
  String get voiceRetentionImmediate;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'After 24 hours'**
  String get voiceRetention24h;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'After 7 days'**
  String get voiceRetention7d;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'After 30 days'**
  String get voiceRetention30d;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Delete my recordings now'**
  String get voiceRetentionDeleteNow;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Delete recordings on this device?'**
  String get voiceRetentionConfirmTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Practice recordings saved on this phone will be removed. This can\'t be undone. Recordings you chose to save to your account are not affected.'**
  String get voiceRetentionConfirmBody;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get voiceRetentionConfirmDelete;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recordings to delete.} =1{1 recording deleted from this device.} other{{count} recordings deleted from this device.}}'**
  String voiceRetentionDeleted(int count);

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Subscription terms'**
  String get paywallTermsTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get paywallRowPrice;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Renews'**
  String get paywallRowRenews;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get paywallRowTrial;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get paywallRowCancel;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Plus Monthly {premium}/month\nPlus Family {family}/month\nPlus Lifetime {lifetime}, paid once'**
  String paywallPriceValue(String premium, String family, String lifetime);

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Charged to your {store} account.'**
  String paywallChargedTo(String store);

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Plus Monthly and Plus Family renew automatically at the same price until you cancel. Plus Lifetime does not renew.'**
  String get paywallRenewsAuto;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Your plan renews on {date}.'**
  String paywallRenewsOn(String date);

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial of Plus Monthly, then {price}/month unless you cancel at least 24 hours before it ends.'**
  String paywallTrialOffered(int days, String price);

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'If a trial is offered, you pay the plan price when it ends unless you cancel at least 24 hours before.'**
  String get paywallTrialGeneric;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Any time in Settings › your name › Subscriptions. You keep access until the paid period ends.'**
  String get paywallCancelApple;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Any time in Google Play › Payments & subscriptions › Subscriptions. You keep access until the paid period ends.'**
  String get paywallCancelGoogle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Free features stay available if you don\'t subscribe or you cancel.'**
  String get paywallFreeStays;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get paywallManage;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get paywallTerms;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get paywallPrivacy;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Harassment or bullying'**
  String get reportReasonHarassment;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get reportReasonSpam;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get reportReasonHate;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Copyright infringement'**
  String get reportReasonCopyright;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Someone posted your work without permission'**
  String get reportReasonCopyrightHint;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportReasonOther;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Copyright & takedown'**
  String get settingsCopyright;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Copyright & takedown'**
  String get cpTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'If something on LingAfriq uses your work without permission, tell us. A person reviews every notice.'**
  String get cpIntro;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get cpHowTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'You send a notice with the details below.'**
  String get cpStep1;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'We remove or hide the content quickly and tell the uploader.'**
  String get cpStep2;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'The uploader can send a counter-notice if it was a mistake. Unless you start a court case, the content may return after 10–14 business days.'**
  String get cpStep3;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Repeat infringers'**
  String get cpRepeatTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Accounts with 3 upheld copyright notices are closed. False notices or counter-notices can have legal consequences.'**
  String get cpRepeatBody;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Designated copyright agent'**
  String get cpAgentTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Agent registration in progress. Until then, use this form.'**
  String get cpAgentPending;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Report copyright'**
  String get cpKindNotice;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Counter-notice'**
  String get cpKindCounter;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Your notice'**
  String get cpFormTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Content ID or link on LingAfriq'**
  String get cpFieldTarget;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Describe your original work'**
  String get cpFieldWork;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Describe the removed content'**
  String get cpFieldWorkCounter;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'For example: title, where it was first published, and a link.'**
  String get cpFieldWorkHelp;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Full legal name'**
  String get cpFieldName;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Email for our reply'**
  String get cpFieldEmail;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Signature: type your full name'**
  String get cpFieldSignature;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Statements'**
  String get cpStatementsTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'I believe in good faith this use is not authorised by the owner, its agent or the law.'**
  String get cpStmtGoodFaith;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'This notice is accurate and, under penalty of perjury, I am the owner or authorised to act for the owner.'**
  String get cpStmtAccurate;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Under penalty of perjury, I believe the content was removed by mistake or misidentification.'**
  String get cpStmtMistake;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'I consent to the jurisdiction of the appropriate court and accept service from the claimant.'**
  String get cpStmtJurisdiction;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get cpRequired;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get cpEmailInvalid;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Add a little more detail'**
  String get cpWorkTooShort;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Tick both statements to continue'**
  String get cpStatementsMissing;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Send notice'**
  String get cpSend;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get cpSending;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send your notice'**
  String get cpErrorTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again. Nothing you typed was lost.'**
  String get cpErrorBody;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get cpRetry;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Notice received'**
  String get cpSuccessTitle;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'A person will review it and email you. Keep this reference: {reference}'**
  String cpSuccessBody(String reference);

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get cpDone;

  /// Compliance batch 1 UI
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this?'**
  String get reportReasonTitle;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSecAppearance;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsSecNotifications;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get settingsSecAudio;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecSecurity;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSecAccount;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get settingsSecLearning;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Offline & Sync'**
  String get settingsSecOffline;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSecAbout;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsDarkMode;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Switch between light and dark theme'**
  String get settingsDarkModeSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get settingsPush;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Receive push notifications'**
  String get settingsPushSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Daily reminders'**
  String get settingsDailyReminders;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Get reminded to practice daily'**
  String get settingsDailyRemindersSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSoundEffects;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Play sound effects during lessons'**
  String get settingsSoundEffectsSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Tutor voice styles'**
  String get settingsVoiceStyles;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Synthetic, non-identifying voices (opt-in)'**
  String get settingsVoiceStylesSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsAppLanguage;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Biometric sign-in'**
  String get settingsBiometric;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Use biometrics to sign in quickly'**
  String get settingsBiometricSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Encrypt cached data'**
  String get settingsEncryptCache;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Encrypt sensitive data stored on this device'**
  String get settingsEncryptCacheSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get settingsEditProfile;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Update your personal information'**
  String get settingsEditProfileSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsChangePassword;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Update your account password'**
  String get settingsChangePasswordSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Privacy settings'**
  String get settingsPrivacy;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Manage your privacy preferences'**
  String get settingsPrivacySub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Micro-mentor reports'**
  String get settingsMentorReports;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Review safety reports (staff)'**
  String get settingsMentorReportsSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Learning goals'**
  String get settingsGoals;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Set your daily learning goals'**
  String get settingsGoalsSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Study reminders'**
  String get settingsStudyReminders;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Choose when to be reminded'**
  String get settingsStudyRemindersSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Sync settings'**
  String get settingsSync;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Choose what to sync'**
  String get settingsSyncSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Cache management'**
  String get settingsCache;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'View and manage cached data'**
  String get settingsCacheSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get settingsDownloads;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Unit size, Wi-Fi and delete'**
  String get settingsDownloadsSub;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsAppVersion;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTerms;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get settingsHelp;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get settingsLogoutConfirm;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Features guide'**
  String get settingsFeaturesGuide;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'How games work'**
  String get settingsGamesTour;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Low bandwidth'**
  String get lowBandwidthTitle;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'On because Data Saver is on'**
  String get lowBandwidthAutoOn;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'On until you turn it off'**
  String get lowBandwidthManualOn;

  /// Settings screen
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get lowBandwidthOff;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'Exit lesson'**
  String get lessonExit;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'Leave this lesson?'**
  String get lessonQuitTitle;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'You\'re doing well. A few more minutes finishes this lesson.'**
  String get lessonQuitBody;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'Keep learning'**
  String get lessonKeepLearning;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'End lesson'**
  String get lessonEndSession;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'Preparing your lesson'**
  String get lessonPreparing;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'Let\'s try that again'**
  String get lessonLoadFailedTitle;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get lessonRetry;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'Lesson progress. Section {current} of {total}. {percent} percent complete.'**
  String lessonProgressLabel(int current, int total, int percent);

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'Section {current} of {total}'**
  String lessonSectionLabel(int current, int total);

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'Continue to next section'**
  String get lessonContinueNext;

  /// Lesson flow screen
  ///
  /// In en, this message translates to:
  /// **'{count} Points'**
  String pointsCount(int count);

  /// Lesson quit sheet
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 section left} other{{count} sections left}}'**
  String lessonQuitRemaining(int count);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get homeSearchLanguagesLabel;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Search Languages'**
  String get homeSearchLanguagesAction;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get homeOpenMenu;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get homeMenu;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Featured Languages'**
  String get homeFeaturedLanguages;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'No languages yet'**
  String get homeNoLanguagesTitle;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'We\'re still adding languages for your region. Search to see what\'s available, or check back soon.'**
  String get homeNoLanguagesBody;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'{name} is coming soon. We\'re putting the finishing touches on it.'**
  String homeComingSoonSnack(String name);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get homeOfflineTitle;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Check your connection. We\'ll reload your languages as soon as you\'re back online.'**
  String get homeOfflineBody;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get homeTryAgain;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Loading your languages...'**
  String get homeLoadingLanguages;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get homeComingSoon;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'{percent}% Complete'**
  String homePercentComplete(int percent);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Start Learning'**
  String get homeStartLearning;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'{name} language card, coming soon, not available yet'**
  String homeCardLocked(String name);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'{name} language card, {percent}% complete'**
  String homeCardProgress(String name, int percent);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'{name} language card, start learning'**
  String homeCardStart(String name);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'{name} picture'**
  String homeFlag(String name);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Waiting for a guardian'**
  String get homeGuardianTitle;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Lessons are open. Chat, Village, and purchases stay paused until a guardian approves.'**
  String get homeGuardianBody;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Waiting for a guardian. Lessons are open, but chat, Village, and purchases stay paused until a guardian approves.'**
  String get homeGuardianLabel;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String homeWelcomeBack(String name);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Learner'**
  String get homeLearner;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Pick a language and start your streak today.'**
  String get homeStreakNone;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'You\'re one day in, keep your streak alive today.'**
  String get homeStreakOne;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'You\'re on a {count}-day streak, keep it going!'**
  String homeStreakMany(int count);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String homeStreakBadge(int count);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day streak} other{{count} days streak}}'**
  String homeStreakSemantics(int count);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Daily goals'**
  String get homeDailyGoals;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal progress: {percent}%'**
  String homeGoalRing(int percent);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get homeGoalCaption;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Today\'s word: {word}, “welcome” in {language}'**
  String homeWordOfDay(String word, String language);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Hausa'**
  String get homeLangHausa;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Pidgin'**
  String get homeLangPidgin;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Swahili'**
  String get homeLangSwahili;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Yorùbá'**
  String get homeLangYoruba;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Zulu'**
  String get homeLangZulu;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Igbo'**
  String get homeLangIgbo;

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Continue {name}'**
  String homeContinueTitle(String name);

  /// Home tab
  ///
  /// In en, this message translates to:
  /// **'Continue {name}, {percent}% complete'**
  String homeContinueLabel(String name, int percent);

  /// homeErrorTitle
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your languages'**
  String get homeErrorTitle;

  /// homeErrorBody
  ///
  /// In en, this message translates to:
  /// **'That one\'s on us. Your progress is safe, so try again in a moment.'**
  String get homeErrorBody;

  /// homeKidsTitle
  ///
  /// In en, this message translates to:
  /// **'Kids mode is on'**
  String get homeKidsTitle;

  /// homeKidsBody
  ///
  /// In en, this message translates to:
  /// **'Every lesson is open. Chat, Village and purchases are switched off.'**
  String get homeKidsBody;

  /// homeKidsLabel
  ///
  /// In en, this message translates to:
  /// **'Kids mode is on. Every lesson is open. Chat, Village and purchases are switched off.'**
  String get homeKidsLabel;

  /// lessonNewPhrase
  ///
  /// In en, this message translates to:
  /// **'New phrase'**
  String get lessonNewPhrase;

  /// lessonExampleLabel
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get lessonExampleLabel;

  /// lessonListen
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get lessonListen;

  /// lessonListenSlowly
  ///
  /// In en, this message translates to:
  /// **'Listen slowly'**
  String get lessonListenSlowly;

  /// lessonTutorialAudio
  ///
  /// In en, this message translates to:
  /// **'Tutorial audio'**
  String get lessonTutorialAudio;

  /// lessonTutorialVideo
  ///
  /// In en, this message translates to:
  /// **'Tutorial video'**
  String get lessonTutorialVideo;

  /// lessonQuestionOf
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String lessonQuestionOf(int current, int total);

  /// lessonQuestionProgress
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}. {percent} percent complete.'**
  String lessonQuestionProgress(int current, int total, int percent);

  /// lessonPrevious
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get lessonPrevious;

  /// lessonPreviousQuestion
  ///
  /// In en, this message translates to:
  /// **'Previous question'**
  String get lessonPreviousQuestion;

  /// lessonCheck
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get lessonCheck;

  /// lessonCheckAnswer
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get lessonCheckAnswer;

  /// lessonNext
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get lessonNext;

  /// lessonNextQuestion
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get lessonNextQuestion;

  /// lessonFinish
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get lessonFinish;

  /// lessonFinishQuiz
  ///
  /// In en, this message translates to:
  /// **'Finish quiz'**
  String get lessonFinishQuiz;

  /// lessonPickFirst
  ///
  /// In en, this message translates to:
  /// **'Pick an answer first, then we\'ll check it together.'**
  String get lessonPickFirst;

  /// lessonCorrectTitle
  ///
  /// In en, this message translates to:
  /// **'Nice work!'**
  String get lessonCorrectTitle;

  /// lessonCorrectBody
  ///
  /// In en, this message translates to:
  /// **'That\'s right. Keep the streak going.'**
  String get lessonCorrectBody;

  /// lessonIncorrectTitle
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get lessonIncorrectTitle;

  /// lessonCorrectAnswer
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String lessonCorrectAnswer(String answer);

  /// lessonOptionLabel
  ///
  /// In en, this message translates to:
  /// **'Answer option {letter}: {text}.'**
  String lessonOptionLabel(String letter, String text);

  /// lessonOptionSelected
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get lessonOptionSelected;

  /// lessonQuestionLabel
  ///
  /// In en, this message translates to:
  /// **'Question. {question}'**
  String lessonQuestionLabel(String question);

  /// lessonHintLabel
  ///
  /// In en, this message translates to:
  /// **'Hint: {hint}'**
  String lessonHintLabel(String hint);

  /// lessonFunFact
  ///
  /// In en, this message translates to:
  /// **'Fun fact'**
  String get lessonFunFact;

  /// lessonNotReadyTitle
  ///
  /// In en, this message translates to:
  /// **'This part isn\'t ready yet'**
  String get lessonNotReadyTitle;

  /// lessonNotReadyBody
  ///
  /// In en, this message translates to:
  /// **'We\'re still preparing these questions. Please check back in a moment.'**
  String get lessonNotReadyBody;

  /// lessonLoadFailedBody
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again. Your progress is saved.'**
  String get lessonLoadFailedBody;

  /// lessonAvatarLabel
  ///
  /// In en, this message translates to:
  /// **'Your profile, {points}'**
  String lessonAvatarLabel(String points);

  /// lcMsgGreat
  ///
  /// In en, this message translates to:
  /// **'You\'re building real conversational confidence.'**
  String get lcMsgGreat;

  /// lcMsgGood
  ///
  /// In en, this message translates to:
  /// **'That lesson moved you forward. Well done.'**
  String get lcMsgGood;

  /// lcMsgSteady
  ///
  /// In en, this message translates to:
  /// **'Every session strengthens memory. Keep going.'**
  String get lcMsgSteady;

  /// lcMsgReview
  ///
  /// In en, this message translates to:
  /// **'A short review next time will lock these in.'**
  String get lcMsgReview;

  /// lcMsgNoQuiz
  ///
  /// In en, this message translates to:
  /// **'You met new phrases today. They\'ll come back in your next quiz.'**
  String get lcMsgNoQuiz;

  /// lcStatXp
  ///
  /// In en, this message translates to:
  /// **'XP earned'**
  String get lcStatXp;

  /// lcStatAccuracy
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get lcStatAccuracy;

  /// lcStatTime
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get lcStatTime;

  /// lcNoQuizValue
  ///
  /// In en, this message translates to:
  /// **'Not quizzed'**
  String get lcNoQuizValue;

  /// lcPercent
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String lcPercent(int value);

  /// lcTimeMinSec
  ///
  /// In en, this message translates to:
  /// **'{m}m {s}s'**
  String lcTimeMinSec(int m, int s);

  /// lcTimeSec
  ///
  /// In en, this message translates to:
  /// **'{s}s'**
  String lcTimeSec(int s);

  /// lcBestRun
  ///
  /// In en, this message translates to:
  /// **'Best run: {count} in a row'**
  String lcBestRun(int count);

  /// lcComboBonus
  ///
  /// In en, this message translates to:
  /// **'Combo bonus +{xp} XP'**
  String lcComboBonus(int xp);

  /// lcContinue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get lcContinue;

  /// lcShare
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get lcShare;

  /// lcContinueA11y
  ///
  /// In en, this message translates to:
  /// **'Continue to next lesson'**
  String get lcContinueA11y;

  /// lcShareA11y
  ///
  /// In en, this message translates to:
  /// **'Share your result'**
  String get lcShareA11y;

  /// lcOffline
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Your progress is saved on this phone, and sharing will be back when you reconnect.'**
  String get lcOffline;

  /// lcSummaryA11y
  ///
  /// In en, this message translates to:
  /// **'Lesson complete. {xp} XP earned. Accuracy {accuracy}. Time {time}.'**
  String lcSummaryA11y(int xp, String accuracy, String time);

  /// lcHeroA11y
  ///
  /// In en, this message translates to:
  /// **'Amara and Kofi cheering'**
  String get lcHeroA11y;

  /// profOverview
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get profOverview;

  /// profAccount
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profAccount;

  /// profWallet
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get profWallet;

  /// profStreakDays
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String profStreakDays(num count);

  /// profStreakLabel
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get profStreakLabel;

  /// profStreakZero
  ///
  /// In en, this message translates to:
  /// **'Start today'**
  String get profStreakZero;

  /// profXpValue
  ///
  /// In en, this message translates to:
  /// **'{count} XP'**
  String profXpValue(int count);

  /// profXpLabel
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get profXpLabel;

  /// profRankValue
  ///
  /// In en, this message translates to:
  /// **'#{rank}'**
  String profRankValue(int rank);

  /// profRankLabel
  ///
  /// In en, this message translates to:
  /// **'Global rank'**
  String get profRankLabel;

  /// profRankNone
  ///
  /// In en, this message translates to:
  /// **'Not ranked yet'**
  String get profRankNone;

  /// profLevelLabel
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get profLevelLabel;

  /// profLevelNone
  ///
  /// In en, this message translates to:
  /// **'Just starting'**
  String get profLevelNone;

  /// profPrivateValue
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get profPrivateValue;

  /// profPrivateHint
  ///
  /// In en, this message translates to:
  /// **'Your profile is private, so your rank stays hidden from others.'**
  String get profPrivateHint;

  /// profLearning
  ///
  /// In en, this message translates to:
  /// **'Learning {language}'**
  String profLearning(String language);

  /// profEdit
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profEdit;

  /// profChangePassword
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profChangePassword;

  /// profFeedback
  ///
  /// In en, this message translates to:
  /// **'Give us feedback'**
  String get profFeedback;

  /// profAbout
  ///
  /// In en, this message translates to:
  /// **'Who we are'**
  String get profAbout;

  /// profPolicy
  ///
  /// In en, this message translates to:
  /// **'Privacy and user policy'**
  String get profPolicy;

  /// profDelete
  ///
  /// In en, this message translates to:
  /// **'Delete your account'**
  String get profDelete;

  /// profDeleted
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get profDeleted;

  /// profLoading
  ///
  /// In en, this message translates to:
  /// **'Loading your profile…'**
  String get profLoading;

  /// profErrorTitle
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your profile'**
  String get profErrorTitle;

  /// profErrorBody
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again. Nothing you\'ve learned is lost.'**
  String get profErrorBody;

  /// profRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get profRetry;

  /// profOffline
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing your saved profile.'**
  String get profOffline;

  /// profNgwenya
  ///
  /// In en, this message translates to:
  /// **'Ngwenya'**
  String get profNgwenya;

  /// profCowries
  ///
  /// In en, this message translates to:
  /// **'Cowries'**
  String get profCowries;

  /// profBeads
  ///
  /// In en, this message translates to:
  /// **'Beads'**
  String get profBeads;

  /// profOpenLeaderboard
  ///
  /// In en, this message translates to:
  /// **'Open the leaderboard'**
  String get profOpenLeaderboard;

  /// pgTitle
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get pgTitle;

  /// pgThisWeek
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get pgThisWeek;

  /// pgMinutes
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String pgMinutes(int count);

  /// pgVsUp
  ///
  /// In en, this message translates to:
  /// **'{count} min more than last week'**
  String pgVsUp(int count);

  /// pgVsDown
  ///
  /// In en, this message translates to:
  /// **'{count} min less than last week'**
  String pgVsDown(int count);

  /// pgVsSame
  ///
  /// In en, this message translates to:
  /// **'Same as last week'**
  String get pgVsSame;

  /// pgWordsLearned
  ///
  /// In en, this message translates to:
  /// **'Words learned'**
  String get pgWordsLearned;

  /// pgKnownWords
  ///
  /// In en, this message translates to:
  /// **'Words you know'**
  String get pgKnownWords;

  /// pgListening
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get pgListening;

  /// pgSpeaking
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get pgSpeaking;

  /// pgHours
  ///
  /// In en, this message translates to:
  /// **'{value} h'**
  String pgHours(String value);

  /// pgDaily
  ///
  /// In en, this message translates to:
  /// **'Minutes per day'**
  String get pgDaily;

  /// pgCalendar
  ///
  /// In en, this message translates to:
  /// **'Last 4 weeks'**
  String get pgCalendar;

  /// pgActiveDays
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No active days yet} =1{1 active day} other{{count} active days}}'**
  String pgActiveDays(num count);

  /// pgActivities
  ///
  /// In en, this message translates to:
  /// **'Time by activity'**
  String get pgActivities;

  /// pgActLessons
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get pgActLessons;

  /// pgActQuizzes
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get pgActQuizzes;

  /// pgActGames
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get pgActGames;

  /// pgActChat
  ///
  /// In en, this message translates to:
  /// **'Chat practice'**
  String get pgActChat;

  /// pgActStories
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get pgActStories;

  /// pgActReading
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get pgActReading;

  /// pgActWriting
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get pgActWriting;

  /// pgActOther
  ///
  /// In en, this message translates to:
  /// **'Other practice'**
  String get pgActOther;

  /// pgOfflineCount
  ///
  /// In en, this message translates to:
  /// **'Offline days count too.'**
  String get pgOfflineCount;

  /// pgOffline
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing progress saved on this device.'**
  String get pgOffline;

  /// pgEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Your progress starts here'**
  String get pgEmptyTitle;

  /// pgEmptyBody
  ///
  /// In en, this message translates to:
  /// **'Finish a lesson and your minutes, words and active days will appear here.'**
  String get pgEmptyBody;

  /// pgLoading
  ///
  /// In en, this message translates to:
  /// **'Loading your progress…'**
  String get pgLoading;

  /// pgErrorTitle
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your progress'**
  String get pgErrorTitle;

  /// pgErrorBody
  ///
  /// In en, this message translates to:
  /// **'Your progress is safe on this device. Try again in a moment.'**
  String get pgErrorBody;

  /// pgRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pgRetry;

  /// pgPrivate
  ///
  /// In en, this message translates to:
  /// **'Your progress is private. Only you can see it.'**
  String get pgPrivate;

  /// pgDayA11y
  ///
  /// In en, this message translates to:
  /// **'{day}: {count} minutes'**
  String pgDayA11y(String day, int count);

  /// pgCalA11y
  ///
  /// In en, this message translates to:
  /// **'Activity calendar: {summary}'**
  String pgCalA11y(String summary);

  /// pgOverviewTitle
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get pgOverviewTitle;

  /// profTitle
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profTitle;

  /// profClose
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get profClose;

  /// profThisWeek
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get profThisWeek;

  /// profSeeProgress
  ///
  /// In en, this message translates to:
  /// **'See all progress'**
  String get profSeeProgress;

  /// profDayA11y
  ///
  /// In en, this message translates to:
  /// **'{day}: {status}'**
  String profDayA11y(String day, String status);

  /// profDayDone
  ///
  /// In en, this message translates to:
  /// **'practiced'**
  String get profDayDone;

  /// profDayMissed
  ///
  /// In en, this message translates to:
  /// **'no practice'**
  String get profDayMissed;

  /// profLanguages
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get profLanguages;

  /// profLangProgress
  ///
  /// In en, this message translates to:
  /// **'Level {level} · {percent}%'**
  String profLangProgress(String level, int percent);

  /// profLangEmpty
  ///
  /// In en, this message translates to:
  /// **'Pick a language on Home to start your journey.'**
  String get profLangEmpty;

  /// profBadges
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get profBadges;

  /// profBadgesCount
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} unlocked'**
  String profBadgesCount(int done, int total);

  /// profViewAll
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get profViewAll;

  /// profBadgeLocked
  ///
  /// In en, this message translates to:
  /// **'{name}, locked'**
  String profBadgeLocked(String name);

  /// profShareTitle
  ///
  /// In en, this message translates to:
  /// **'Share your progress'**
  String get profShareTitle;

  /// profShareBody
  ///
  /// In en, this message translates to:
  /// **'Send a card with your streak and XP.'**
  String get profShareBody;

  /// profShare
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get profShare;

  /// profShareText
  ///
  /// In en, this message translates to:
  /// **'I\'m learning {language} on LingAfriq: {streak}-day streak and {xp} XP!'**
  String profShareText(String language, int streak, int xp);

  /// profHelpLegal
  ///
  /// In en, this message translates to:
  /// **'Help and legal'**
  String get profHelpLegal;

  /// profAboutApp
  ///
  /// In en, this message translates to:
  /// **'About LingAfriq'**
  String get profAboutApp;

  /// profSecurity
  ///
  /// In en, this message translates to:
  /// **'Account and security'**
  String get profSecurity;

  /// Teen private badge
  ///
  /// In en, this message translates to:
  /// **'Private profile'**
  String get profTeenBadge;

  /// Teen card title
  ///
  /// In en, this message translates to:
  /// **'Your profile stays private'**
  String get profTeenTitle;

  /// Teen hidden line
  ///
  /// In en, this message translates to:
  /// **'Your rank and name are hidden from leaderboards.'**
  String get profTeenHidden;

  /// Teen no DMs
  ///
  /// In en, this message translates to:
  /// **'Adults can\'t send you direct messages.'**
  String get profTeenNoDm;

  /// Teen parent consent
  ///
  /// In en, this message translates to:
  /// **'Your account is linked to a parent or guardian, who gave consent.'**
  String get profTeenParent;

  /// Close progress
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pgClose;

  /// Streak hero label
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get pgStreakTitle;

  /// Streak count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day streak} other{{count}-day streak}}'**
  String pgStreakDays(int count);

  /// Next milestone
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{1 more day to your {goal}-day goal} other{{left} more days to your {goal}-day goal}}'**
  String pgNextGoal(int left, int goal);

  /// Milestone celebration
  ///
  /// In en, this message translates to:
  /// **'Milestone! {goal} days in a row'**
  String pgMilestoneHit(int goal);

  /// No streak yet
  ///
  /// In en, this message translates to:
  /// **'Practice today to light your streak.'**
  String get pgStreakStart;

  /// Error reassurance
  ///
  /// In en, this message translates to:
  /// **'Your streak and practice days are not affected.'**
  String get pgErrorSaved;

  /// Paywall title
  ///
  /// In en, this message translates to:
  /// **'LingAfriq Plus'**
  String get subTitle;

  /// Close paywall
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get subClose;

  /// Badge
  ///
  /// In en, this message translates to:
  /// **'PLUS'**
  String get subPlusBadge;

  /// Hero headline
  ///
  /// In en, this message translates to:
  /// **'Learn faster with optional extras'**
  String get subHeadline;

  /// Free promise
  ///
  /// In en, this message translates to:
  /// **'Every lesson, game and story stays free forever. Plus only adds extras.'**
  String get subFreeForever;

  /// Offline note
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Buying needs a connection, but all your lessons still work.'**
  String get subOffline;

  /// Benefits header
  ///
  /// In en, this message translates to:
  /// **'What Plus adds'**
  String get subWhatYouGet;

  /// Benefit
  ///
  /// In en, this message translates to:
  /// **'Download every unit to learn offline'**
  String get subBenefitOffline;

  /// Benefit
  ///
  /// In en, this message translates to:
  /// **'Unlimited practice chats with your tutor'**
  String get subBenefitChat;

  /// Benefit
  ///
  /// In en, this message translates to:
  /// **'Detailed speaking and tone scores'**
  String get subBenefitSpeaking;

  /// Benefit
  ///
  /// In en, this message translates to:
  /// **'No ads, ever'**
  String get subBenefitNoAds;

  /// Current plan
  ///
  /// In en, this message translates to:
  /// **'You have {plan}. Thank you for supporting African languages!'**
  String subYouHavePlus(String plan);

  /// Plans header
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get subChoosePlan;

  /// Price error
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load store prices. Retry to try again.'**
  String get subPriceError;

  /// Plan
  ///
  /// In en, this message translates to:
  /// **'Plus Monthly'**
  String get subPlanMonthly;

  /// Plan detail
  ///
  /// In en, this message translates to:
  /// **'Billed every month. Cancel anytime.'**
  String get subPlanMonthlyDetail;

  /// Plan
  ///
  /// In en, this message translates to:
  /// **'Plus Family'**
  String get subPlanFamily;

  /// Plan detail
  ///
  /// In en, this message translates to:
  /// **'Up to 4 learners. Billed every month.'**
  String get subPlanFamilyDetail;

  /// Plan
  ///
  /// In en, this message translates to:
  /// **'Plus Lifetime'**
  String get subPlanLifetime;

  /// Plan detail
  ///
  /// In en, this message translates to:
  /// **'Pay once. No renewals.'**
  String get subPlanLifetimeDetail;

  /// Tag
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get subMostPopular;

  /// Monthly price
  ///
  /// In en, this message translates to:
  /// **'{price} / month'**
  String subPerMonth(String price);

  /// One-time price
  ///
  /// In en, this message translates to:
  /// **'{price} once'**
  String subOnce(String price);

  /// Timeline header
  ///
  /// In en, this message translates to:
  /// **'How your free trial works'**
  String get subHowTrialWorks;

  /// Timeline
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get subStepToday;

  /// Timeline
  ///
  /// In en, this message translates to:
  /// **'All Plus extras unlocked.'**
  String get subStepTodayBody;

  /// Timeline day
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String subStepDay(int day);

  /// Timeline
  ///
  /// In en, this message translates to:
  /// **'We remind you before the trial ends.'**
  String get subStepRemindBody;

  /// Timeline
  ///
  /// In en, this message translates to:
  /// **'You\'re charged {price} unless you cancel before.'**
  String subStepChargeBody(String price);

  /// CTA
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Start {days}-day free trial}}'**
  String subStartTrial(int days);

  /// CTA
  ///
  /// In en, this message translates to:
  /// **'Get Plus Monthly'**
  String get subGetPlus;

  /// CTA
  ///
  /// In en, this message translates to:
  /// **'Get Plus Family'**
  String get subGetFamily;

  /// CTA
  ///
  /// In en, this message translates to:
  /// **'Get Plus Lifetime'**
  String get subGetLifetime;

  /// Fine print
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Free for 1 day, then {price}/month. Cancel anytime in your store settings.} other{Free for {days} days, then {price}/month. Cancel anytime in your store settings.}}'**
  String subFineTrial(int days, String price);

  /// Fine print
  ///
  /// In en, this message translates to:
  /// **'{price}/month, renews automatically. Cancel anytime in your store settings.'**
  String subFineMonthly(String price);

  /// Fine print
  ///
  /// In en, this message translates to:
  /// **'One payment of {price}. Nothing renews.'**
  String subFineOnce(String price);

  /// Free path
  ///
  /// In en, this message translates to:
  /// **'Keep learning for free'**
  String get subKeepFree;

  /// Restore
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get subRestore;

  /// Restore ok
  ///
  /// In en, this message translates to:
  /// **'Purchases restored'**
  String get subRestored;

  /// Restore none
  ///
  /// In en, this message translates to:
  /// **'No purchases found to restore'**
  String get subRestoreNone;

  /// Loading
  ///
  /// In en, this message translates to:
  /// **'Loading plans'**
  String get subLoading;

  /// Parent gate
  ///
  /// In en, this message translates to:
  /// **'Plus needs a grown-up'**
  String get subParentTitle;

  /// Parent gate
  ///
  /// In en, this message translates to:
  /// **'Everything you\'re learning stays free. Ask a parent or guardian if you\'d like Plus extras.'**
  String get subParentBody;

  /// Parent gate button
  ///
  /// In en, this message translates to:
  /// **'A grown-up is here'**
  String get subAskParent;

  /// Gate dialog
  ///
  /// In en, this message translates to:
  /// **'For grown-ups'**
  String get subGateTitle;

  /// Gate question
  ///
  /// In en, this message translates to:
  /// **'What is {a} × {b}?'**
  String subGateQuestion(int a, int b);

  /// Gate wrong
  ///
  /// In en, this message translates to:
  /// **'That\'s not right. Try again.'**
  String get subGateWrong;

  /// Gate ok
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get subGateContinue;

  /// Gate cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get subCancel;

  /// lsTitle
  ///
  /// In en, this message translates to:
  /// **'Find a language'**
  String get lsTitle;

  /// lsAsk
  ///
  /// In en, this message translates to:
  /// **'Which language do you want to explore today?'**
  String get lsAsk;

  /// lsAskChild
  ///
  /// In en, this message translates to:
  /// **'Which language shall we play with today?'**
  String get lsAskChild;

  /// lsHint
  ///
  /// In en, this message translates to:
  /// **'Search Yoruba, Swahili, Zulu…'**
  String get lsHint;

  /// lsContinue
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get lsContinue;

  /// lsAll
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get lsAll;

  /// lsSoon
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get lsSoon;

  /// lsNew
  ///
  /// In en, this message translates to:
  /// **'Start from zero'**
  String get lsNew;

  /// lsPercent
  ///
  /// In en, this message translates to:
  /// **'{p}% done'**
  String lsPercent(int p);

  /// lsNoMatch
  ///
  /// In en, this message translates to:
  /// **'No language matches “{q}”'**
  String lsNoMatch(String q);

  /// lsNoMatchBody
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or try the language\'s own name.'**
  String get lsNoMatchBody;

  /// lsClear
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get lsClear;

  /// lsEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No languages yet'**
  String get lsEmptyTitle;

  /// lsEmptyBody
  ///
  /// In en, this message translates to:
  /// **'New courses are on the way. Check back soon.'**
  String get lsEmptyBody;

  /// lsOfflineTitle
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get lsOfflineTitle;

  /// lsOfflineBody
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to see every language.'**
  String get lsOfflineBody;

  /// lsErrorTitle
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load languages'**
  String get lsErrorTitle;

  /// lsErrorBody
  ///
  /// In en, this message translates to:
  /// **'Your progress is safe. Try again in a moment.'**
  String get lsErrorBody;

  /// lsRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get lsRetry;

  /// lsBack
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get lsBack;

  /// lsLoading
  ///
  /// In en, this message translates to:
  /// **'Loading languages'**
  String get lsLoading;

  /// lbTitle
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get lbTitle;

  /// lbBack
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get lbBack;

  /// lbGlobal
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get lbGlobal;

  /// lbTribe
  ///
  /// In en, this message translates to:
  /// **'My tribe'**
  String get lbTribe;

  /// lbCountry
  ///
  /// In en, this message translates to:
  /// **'My country'**
  String get lbCountry;

  /// lbWeek
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get lbWeek;

  /// lbLeader
  ///
  /// In en, this message translates to:
  /// **'Top of the week'**
  String get lbLeader;

  /// lbColRank
  ///
  /// In en, this message translates to:
  /// **'RANK'**
  String get lbColRank;

  /// lbColLearner
  ///
  /// In en, this message translates to:
  /// **'LEARNER'**
  String get lbColLearner;

  /// lbColXp
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get lbColXp;

  /// lbXp
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String lbXp(int xp);

  /// lbStreak
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1-day streak} other{{days}-day streak}}'**
  String lbStreak(int days);

  /// lbUp
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Up 1 place} other{Up {n} places}}'**
  String lbUp(int n);

  /// lbDown
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Down 1 place} other{Down {n} places}}'**
  String lbDown(int n);

  /// lbRankN
  ///
  /// In en, this message translates to:
  /// **'Rank {n}'**
  String lbRankN(int n);

  /// lbYou
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get lbYou;

  /// lbYourRank
  ///
  /// In en, this message translates to:
  /// **'Your rank: #{n}'**
  String lbYourRank(int n);

  /// lbUnranked
  ///
  /// In en, this message translates to:
  /// **'Finish a lesson to join this week\'s board'**
  String get lbUnranked;

  /// lbFriendly
  ///
  /// In en, this message translates to:
  /// **'Everyone starts fresh each Monday. Practice is what counts, not speed.'**
  String get lbFriendly;

  /// lbLearner
  ///
  /// In en, this message translates to:
  /// **'Learner {n}'**
  String lbLearner(int n);

  /// lbMinorTeen
  ///
  /// In en, this message translates to:
  /// **'Your profile is private: others see you as \"Learner\", never your name.'**
  String get lbMinorTeen;

  /// lbMinorChild
  ///
  /// In en, this message translates to:
  /// **'Names are hidden to keep everyone safe. You can still see how you\'re doing!'**
  String get lbMinorChild;

  /// lbNoTribeTitle
  ///
  /// In en, this message translates to:
  /// **'Pick a tribe first'**
  String get lbNoTribeTitle;

  /// lbNoTribeBody
  ///
  /// In en, this message translates to:
  /// **'Join a tribe to see how your group is doing this week.'**
  String get lbNoTribeBody;

  /// lbPickTribe
  ///
  /// In en, this message translates to:
  /// **'Choose a tribe'**
  String get lbPickTribe;

  /// lbNoCountryTitle
  ///
  /// In en, this message translates to:
  /// **'Add your country'**
  String get lbNoCountryTitle;

  /// lbNoCountryBody
  ///
  /// In en, this message translates to:
  /// **'Set your country in your profile to see learners near you.'**
  String get lbNoCountryBody;

  /// lbEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No rankings yet this week'**
  String get lbEmptyTitle;

  /// lbEmptyBody
  ///
  /// In en, this message translates to:
  /// **'Finish a lesson and you could be first on the board.'**
  String get lbEmptyBody;

  /// lbErrorTitle
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the board'**
  String get lbErrorTitle;

  /// lbErrorBody
  ///
  /// In en, this message translates to:
  /// **'Your XP is safe. Try again in a moment.'**
  String get lbErrorBody;

  /// lbOfflineTitle
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get lbOfflineTitle;

  /// lbOfflineBody
  ///
  /// In en, this message translates to:
  /// **'Rankings update when you\'re back online. Lessons you finish offline still count.'**
  String get lbOfflineBody;

  /// lbRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get lbRetry;

  /// lbLoading
  ///
  /// In en, this message translates to:
  /// **'Loading leaderboard'**
  String get lbLoading;

  /// lbMore
  ///
  /// In en, this message translates to:
  /// **'Loading more'**
  String get lbMore;

  /// rmTitle
  ///
  /// In en, this message translates to:
  /// **'Study reminders'**
  String get rmTitle;

  /// rmBack
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get rmBack;

  /// rmPreviewApp
  ///
  /// In en, this message translates to:
  /// **'LingAfriq · now'**
  String get rmPreviewApp;

  /// rmPreviewBody
  ///
  /// In en, this message translates to:
  /// **'Ẹ kú àárọ̀! 5 minutes of Yoruba?'**
  String get rmPreviewBody;

  /// rmPreviewOff
  ///
  /// In en, this message translates to:
  /// **'Reminders are off. Turn them on to get one gentle nudge a day.'**
  String get rmPreviewOff;

  /// rmMaster
  ///
  /// In en, this message translates to:
  /// **'Daily practice nudge'**
  String get rmMaster;

  /// rmMasterSub
  ///
  /// In en, this message translates to:
  /// **'At most one a day, never at night.'**
  String get rmMasterSub;

  /// rmWhen
  ///
  /// In en, this message translates to:
  /// **'When should we remind you?'**
  String get rmWhen;

  /// rmMorning
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get rmMorning;

  /// rmLunch
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get rmLunch;

  /// rmEvening
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get rmEvening;

  /// rmCustom
  ///
  /// In en, this message translates to:
  /// **'Other time'**
  String get rmCustom;

  /// rmQuiet
  ///
  /// In en, this message translates to:
  /// **'We never send anything in quiet hours ({start}–{end}).'**
  String rmQuiet(String start, String end);

  /// rmQuietClash
  ///
  /// In en, this message translates to:
  /// **'That\'s in quiet hours, so we set it to {time}.'**
  String rmQuietClash(String time);

  /// rmTimezone
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get rmTimezone;

  /// rmUseDevice
  ///
  /// In en, this message translates to:
  /// **'Use this phone\'s'**
  String get rmUseDevice;

  /// rmAbout
  ///
  /// In en, this message translates to:
  /// **'What we remind you about'**
  String get rmAbout;

  /// rmGoal
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get rmGoal;

  /// rmGoalSub
  ///
  /// In en, this message translates to:
  /// **'A warm nudge to finish today\'s goal.'**
  String get rmGoalSub;

  /// rmRhythm
  ///
  /// In en, this message translates to:
  /// **'Practice milestones'**
  String get rmRhythm;

  /// rmRhythmSub
  ///
  /// In en, this message translates to:
  /// **'We celebrate milestones. We never guilt you.'**
  String get rmRhythmSub;

  /// rmSync
  ///
  /// In en, this message translates to:
  /// **'Saved to your account, so it comes back after reinstalling.'**
  String get rmSync;

  /// rmBlockedTitle
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked'**
  String get rmBlockedTitle;

  /// rmBlockedBody
  ///
  /// In en, this message translates to:
  /// **'Your phone is blocking LingAfriq. Allow notifications in Settings to get reminders.'**
  String get rmBlockedBody;

  /// rmOpenSettings
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get rmOpenSettings;

  /// rmOffline
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Changes are saved on this phone and sync later.'**
  String get rmOffline;

  /// rmCheckError
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check notification permission.'**
  String get rmCheckError;

  /// rmRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get rmRetry;

  /// rmLoading
  ///
  /// In en, this message translates to:
  /// **'Checking notification settings'**
  String get rmLoading;

  /// rmChild
  ///
  /// In en, this message translates to:
  /// **'Reminders for young learners never arrive at night, and a grown-up can turn them off any time.'**
  String get rmChild;

  /// rmMasterA11y
  ///
  /// In en, this message translates to:
  /// **'Study reminders master switch'**
  String get rmMasterA11y;

  /// gmTitle
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get gmTitle;

  /// gmBack
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get gmBack;

  /// gmWelcome
  ///
  /// In en, this message translates to:
  /// **'Welcome to your place to play.'**
  String get gmWelcome;

  /// gmWelcomeSub
  ///
  /// In en, this message translates to:
  /// **'Every game practices {language}.'**
  String gmWelcomeSub(String language);

  /// gmLanguage
  ///
  /// In en, this message translates to:
  /// **'Practice language'**
  String get gmLanguage;

  /// gmFeatured
  ///
  /// In en, this message translates to:
  /// **'Today\'s pick'**
  String get gmFeatured;

  /// gmPlay
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get gmPlay;

  /// gmCore
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get gmCore;

  /// gmCultural
  ///
  /// In en, this message translates to:
  /// **'Cultural'**
  String get gmCultural;

  /// gmCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game} other{{count} games}}'**
  String gmCount(int count);

  /// gmCatAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get gmCatAll;

  /// gmCatVocabulary
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get gmCatVocabulary;

  /// gmCatGrammar
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get gmCatGrammar;

  /// gmCatPronunciation
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get gmCatPronunciation;

  /// gmCatCultural
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get gmCatCultural;

  /// gmCatTraditional
  ///
  /// In en, this message translates to:
  /// **'Traditional'**
  String get gmCatTraditional;

  /// gmEmpty
  ///
  /// In en, this message translates to:
  /// **'No games here yet.'**
  String get gmEmpty;

  /// gmShowAll
  ///
  /// In en, this message translates to:
  /// **'Show all games'**
  String get gmShowAll;

  /// gmOffline
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, so these are the games saved on this phone.'**
  String get gmOffline;

  /// gmSyncing
  ///
  /// In en, this message translates to:
  /// **'Checking for new games'**
  String get gmSyncing;

  /// gmOpening
  ///
  /// In en, this message translates to:
  /// **'Opening game…'**
  String get gmOpening;

  /// gmLoadError
  ///
  /// In en, this message translates to:
  /// **'This game could not load.'**
  String get gmLoadError;

  /// gmRule1
  ///
  /// In en, this message translates to:
  /// **'Learn and have fun with this game mode.'**
  String get gmRule1;

  /// gmRule2
  ///
  /// In en, this message translates to:
  /// **'Focus on accuracy first, then speed.'**
  String get gmRule2;

  /// gmPlayA11y
  ///
  /// In en, this message translates to:
  /// **'{name}, {category}. {description}'**
  String gmPlayA11y(String name, String category, String description);

  /// peTitle
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get peTitle;

  /// peBack
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get peBack;

  /// peAvatarEdit
  ///
  /// In en, this message translates to:
  /// **'Edit avatar'**
  String get peAvatarEdit;

  /// peAvatarHint
  ///
  /// In en, this message translates to:
  /// **'Make your avatar look like you, or not at all.'**
  String get peAvatarHint;

  /// peAbout
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get peAbout;

  /// peFirst
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get peFirst;

  /// peLast
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get peLast;

  /// peRequired
  ///
  /// In en, this message translates to:
  /// **'Please add your {field}.'**
  String peRequired(String field);

  /// peHandle
  ///
  /// In en, this message translates to:
  /// **'Handle'**
  String get peHandle;

  /// peHandleNone
  ///
  /// In en, this message translates to:
  /// **'Pick a handle so friends can find you'**
  String get peHandleNone;

  /// peHandleEdit
  ///
  /// In en, this message translates to:
  /// **'Change handle'**
  String get peHandleEdit;

  /// peCountry
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get peCountry;

  /// peCountryLocked
  ///
  /// In en, this message translates to:
  /// **'Set when you signed up. Contact support to change it.'**
  String get peCountryLocked;

  /// peEmail
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get peEmail;

  /// peSave
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get peSave;

  /// peSaving
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get peSaving;

  /// peSaved
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get peSaved;

  /// peSaveError
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save. Your changes are still here, so try again.'**
  String get peSaveError;

  /// peMinorTip
  ///
  /// In en, this message translates to:
  /// **'Tip: use a nickname for your handle, not your full name.'**
  String get peMinorTip;

  /// peDanger
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get peDanger;

  /// peDelete
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get peDelete;

  /// peDeleteSub
  ///
  /// In en, this message translates to:
  /// **'Permanently removes your progress. This can\'t be undone.'**
  String get peDeleteSub;

  /// peDeleteError
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t delete your account. Please try again.'**
  String get peDeleteError;

  /// peLoading
  ///
  /// In en, this message translates to:
  /// **'Loading your profile'**
  String get peLoading;

  /// dgTitle
  ///
  /// In en, this message translates to:
  /// **'Daily goals'**
  String get dgTitle;

  /// dgStreak
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1-day streak} other{{n}-day streak}}'**
  String dgStreak(int n);

  /// dgStreakOn
  ///
  /// In en, this message translates to:
  /// **'Keep it going — practice today to add a day.'**
  String get dgStreakOn;

  /// dgStreakZero
  ///
  /// In en, this message translates to:
  /// **'Finish one goal today to start a streak.'**
  String get dgStreakZero;

  /// dgRing
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{done} of 1 goal done} other{{done} of {total} goals done}}'**
  String dgRing(int done, int total);

  /// dgToday
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dgToday;

  /// dgLessons
  ///
  /// In en, this message translates to:
  /// **'Complete lessons'**
  String get dgLessons;

  /// dgQuizzes
  ///
  /// In en, this message translates to:
  /// **'Take quizzes'**
  String get dgQuizzes;

  /// dgGames
  ///
  /// In en, this message translates to:
  /// **'Play games'**
  String get dgGames;

  /// dgChat
  ///
  /// In en, this message translates to:
  /// **'Chat with LingAI'**
  String get dgChat;

  /// dgWords
  ///
  /// In en, this message translates to:
  /// **'Learn words'**
  String get dgWords;

  /// dgGoal
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get dgGoal;

  /// dgCount
  ///
  /// In en, this message translates to:
  /// **'{current} of {target}'**
  String dgCount(int current, int target);

  /// dgMinutes
  ///
  /// In en, this message translates to:
  /// **'{target, plural, =1{{current} of 1 min} other{{current} of {target} min}}'**
  String dgMinutes(int current, int target);

  /// dgDone
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dgDone;

  /// dgStart
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get dgStart;

  /// dgAllDone
  ///
  /// In en, this message translates to:
  /// **'All of today\'s goals are done. See you tomorrow!'**
  String get dgAllDone;

  /// dgEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No goals yet today'**
  String get dgEmptyTitle;

  /// dgEmptyBody
  ///
  /// In en, this message translates to:
  /// **'Pull down or tap refresh to set today\'s goals.'**
  String get dgEmptyBody;

  /// dgRefresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get dgRefresh;

  /// dgSyncing
  ///
  /// In en, this message translates to:
  /// **'Syncing your progress…'**
  String get dgSyncing;

  /// dgError
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync goals. Showing progress saved on this device.'**
  String get dgError;

  /// dgRetry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get dgRetry;

  /// dgPickLessons
  ///
  /// In en, this message translates to:
  /// **'Choose a language for lessons'**
  String get dgPickLessons;

  /// dgPickQuiz
  ///
  /// In en, this message translates to:
  /// **'Choose a language for the quiz'**
  String get dgPickQuiz;

  /// dgLangError
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load languages.'**
  String get dgLangError;

  /// dgGoalA11y
  ///
  /// In en, this message translates to:
  /// **'{title}, {progress}, {status}'**
  String dgGoalA11y(String title, String progress, String status);

  /// gmNameWordMatchAudio
  ///
  /// In en, this message translates to:
  /// **'Word Match Audio'**
  String get gmNameWordMatchAudio;

  /// gmDescWordMatchAudio
  ///
  /// In en, this message translates to:
  /// **'Match words with audio'**
  String get gmDescWordMatchAudio;

  /// gmNamePronunciationDuel
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Duel'**
  String get gmNamePronunciationDuel;

  /// gmDescPronunciationDuel
  ///
  /// In en, this message translates to:
  /// **'Master pronunciation'**
  String get gmDescPronunciationDuel;

  /// gmNameSpeedRoundRemix
  ///
  /// In en, this message translates to:
  /// **'Speed Round'**
  String get gmNameSpeedRoundRemix;

  /// gmDescSpeedRoundRemix
  ///
  /// In en, this message translates to:
  /// **'Fast-paced vocabulary'**
  String get gmDescSpeedRoundRemix;

  /// gmNameStoryBuilder
  ///
  /// In en, this message translates to:
  /// **'Story Builder'**
  String get gmNameStoryBuilder;

  /// gmDescStoryBuilder
  ///
  /// In en, this message translates to:
  /// **'Build stories'**
  String get gmDescStoryBuilder;

  /// gmNameRoleplayAdventure
  ///
  /// In en, this message translates to:
  /// **'Roleplay Adventure'**
  String get gmNameRoleplayAdventure;

  /// gmDescRoleplayAdventure
  ///
  /// In en, this message translates to:
  /// **'Interactive conversations'**
  String get gmDescRoleplayAdventure;

  /// gmNameGrammarDetective
  ///
  /// In en, this message translates to:
  /// **'Grammar Detective'**
  String get gmNameGrammarDetective;

  /// gmDescGrammarDetective
  ///
  /// In en, this message translates to:
  /// **'Solve grammar mysteries'**
  String get gmDescGrammarDetective;

  /// gmNameListenAndSketch
  ///
  /// In en, this message translates to:
  /// **'Listen & Sketch'**
  String get gmNameListenAndSketch;

  /// gmDescListenAndSketch
  ///
  /// In en, this message translates to:
  /// **'Draw what you hear'**
  String get gmDescListenAndSketch;

  /// gmNamePictureWordAssociation
  ///
  /// In en, this message translates to:
  /// **'Picture Word Match'**
  String get gmNamePictureWordAssociation;

  /// gmDescPictureWordAssociation
  ///
  /// In en, this message translates to:
  /// **'Match words with images'**
  String get gmDescPictureWordAssociation;

  /// gmNameMemoryMap
  ///
  /// In en, this message translates to:
  /// **'Memory Map'**
  String get gmNameMemoryMap;

  /// gmDescMemoryMap
  ///
  /// In en, this message translates to:
  /// **'Memory challenge'**
  String get gmDescMemoryMap;

  /// gmNameConversationRelay
  ///
  /// In en, this message translates to:
  /// **'Conversation Relay'**
  String get gmNameConversationRelay;

  /// gmDescConversationRelay
  ///
  /// In en, this message translates to:
  /// **'Chain conversations'**
  String get gmDescConversationRelay;

  /// gmNameGrammarJam
  ///
  /// In en, this message translates to:
  /// **'Grammar Jam'**
  String get gmNameGrammarJam;

  /// gmDescGrammarJam
  ///
  /// In en, this message translates to:
  /// **'Grammar rhythm game'**
  String get gmDescGrammarJam;

  /// gmNamePronunciationKaraoke
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Karaoke'**
  String get gmNamePronunciationKaraoke;

  /// gmDescPronunciationKaraoke
  ///
  /// In en, this message translates to:
  /// **'Sing and pronounce'**
  String get gmDescPronunciationKaraoke;

  /// gmNameQuizChef
  ///
  /// In en, this message translates to:
  /// **'Quiz Chef'**
  String get gmNameQuizChef;

  /// gmDescQuizChef
  ///
  /// In en, this message translates to:
  /// **'Cook up answers'**
  String get gmDescQuizChef;

  /// gmNameToneTrainer
  ///
  /// In en, this message translates to:
  /// **'Tone Trainer'**
  String get gmNameToneTrainer;

  /// gmDescToneTrainer
  ///
  /// In en, this message translates to:
  /// **'Master tonal pronunciation'**
  String get gmDescToneTrainer;

  /// gmNameScrabbleSprintArena
  ///
  /// In en, this message translates to:
  /// **'Scrabble Sprint'**
  String get gmNameScrabbleSprintArena;

  /// gmDescScrabbleSprintArena
  ///
  /// In en, this message translates to:
  /// **'Build words under pressure'**
  String get gmDescScrabbleSprintArena;

  /// gmNameProverbUnlocker
  ///
  /// In en, this message translates to:
  /// **'Proverb Unlocker'**
  String get gmNameProverbUnlocker;

  /// gmDescProverbUnlocker
  ///
  /// In en, this message translates to:
  /// **'Unlock wisdom'**
  String get gmDescProverbUnlocker;

  /// gmNameDrumRhythmShadowing
  ///
  /// In en, this message translates to:
  /// **'Drum Rhythm'**
  String get gmNameDrumRhythmShadowing;

  /// gmDescDrumRhythmShadowing
  ///
  /// In en, this message translates to:
  /// **'Follow the rhythm'**
  String get gmDescDrumRhythmShadowing;

  /// gmNameClanLineageStoryBuilder
  ///
  /// In en, this message translates to:
  /// **'Clan Story Builder'**
  String get gmNameClanLineageStoryBuilder;

  /// gmDescClanLineageStoryBuilder
  ///
  /// In en, this message translates to:
  /// **'Build clan stories'**
  String get gmDescClanLineageStoryBuilder;

  /// gmNameMarketBargainingSimulator
  ///
  /// In en, this message translates to:
  /// **'Market Bargaining'**
  String get gmNameMarketBargainingSimulator;

  /// gmDescMarketBargainingSimulator
  ///
  /// In en, this message translates to:
  /// **'Practice bargaining'**
  String get gmDescMarketBargainingSimulator;

  /// gmNameTaxiBusStopSurvival
  ///
  /// In en, this message translates to:
  /// **'Taxi Survival'**
  String get gmNameTaxiBusStopSurvival;

  /// gmDescTaxiBusStopSurvival
  ///
  /// In en, this message translates to:
  /// **'Navigate transportation'**
  String get gmDescTaxiBusStopSurvival;

  /// gmNameFoodQuest
  ///
  /// In en, this message translates to:
  /// **'Food Quest'**
  String get gmNameFoodQuest;

  /// gmDescFoodQuest
  ///
  /// In en, this message translates to:
  /// **'Explore cuisine'**
  String get gmDescFoodQuest;

  /// gmNameCallAndResponse
  ///
  /// In en, this message translates to:
  /// **'Call & Response'**
  String get gmNameCallAndResponse;

  /// gmDescCallAndResponse
  ///
  /// In en, this message translates to:
  /// **'Traditional patterns'**
  String get gmDescCallAndResponse;

  /// gmNameGreetingDiplomacyChallenge
  ///
  /// In en, this message translates to:
  /// **'Greeting Diplomacy'**
  String get gmNameGreetingDiplomacyChallenge;

  /// gmDescGreetingDiplomacyChallenge
  ///
  /// In en, this message translates to:
  /// **'Master greetings'**
  String get gmDescGreetingDiplomacyChallenge;

  /// gmNameFolktaleReconstruction
  ///
  /// In en, this message translates to:
  /// **'Folktale Builder'**
  String get gmNameFolktaleReconstruction;

  /// gmDescFolktaleReconstruction
  ///
  /// In en, this message translates to:
  /// **'Rebuild stories'**
  String get gmDescFolktaleReconstruction;

  /// gmNamePhraseSniper
  ///
  /// In en, this message translates to:
  /// **'Phrase Sniper'**
  String get gmNamePhraseSniper;

  /// gmDescPhraseSniper
  ///
  /// In en, this message translates to:
  /// **'Target phrases'**
  String get gmDescPhraseSniper;

  /// gmNameLiarLiar
  ///
  /// In en, this message translates to:
  /// **'Liar Liar'**
  String get gmNameLiarLiar;

  /// gmDescLiarLiar
  ///
  /// In en, this message translates to:
  /// **'Detect truth'**
  String get gmDescLiarLiar;

  /// gmNameVillageQuest
  ///
  /// In en, this message translates to:
  /// **'Village Quest'**
  String get gmNameVillageQuest;

  /// gmDescVillageQuest
  ///
  /// In en, this message translates to:
  /// **'Adventure quest'**
  String get gmDescVillageQuest;

  /// gmNameAccentDecodingPuzzle
  ///
  /// In en, this message translates to:
  /// **'Accent Puzzle'**
  String get gmNameAccentDecodingPuzzle;

  /// gmDescAccentDecodingPuzzle
  ///
  /// In en, this message translates to:
  /// **'Decode accents'**
  String get gmDescAccentDecodingPuzzle;

  /// gmNameFlashcardSafari
  ///
  /// In en, this message translates to:
  /// **'Flashcard Safari'**
  String get gmNameFlashcardSafari;

  /// gmDescFlashcardSafari
  ///
  /// In en, this message translates to:
  /// **'Safari vocabulary'**
  String get gmDescFlashcardSafari;

  /// gmNameRapidTongueTwisterRace
  ///
  /// In en, this message translates to:
  /// **'Tongue Twister'**
  String get gmNameRapidTongueTwisterRace;

  /// gmDescRapidTongueTwisterRace
  ///
  /// In en, this message translates to:
  /// **'Master twisters'**
  String get gmDescRapidTongueTwisterRace;

  /// gmNameEmojiTranslator
  ///
  /// In en, this message translates to:
  /// **'Emoji Translator'**
  String get gmNameEmojiTranslator;

  /// gmDescEmojiTranslator
  ///
  /// In en, this message translates to:
  /// **'Translate emojis'**
  String get gmDescEmojiTranslator;

  /// gmNameRhythmTyping
  ///
  /// In en, this message translates to:
  /// **'Rhythm Typing'**
  String get gmNameRhythmTyping;

  /// gmDescRhythmTyping
  ///
  /// In en, this message translates to:
  /// **'Type to rhythm'**
  String get gmDescRhythmTyping;

  /// gmNameEldersBlessingsChallenge
  ///
  /// In en, this message translates to:
  /// **'Elders Blessings'**
  String get gmNameEldersBlessingsChallenge;

  /// gmDescEldersBlessingsChallenge
  ///
  /// In en, this message translates to:
  /// **'Learn blessings'**
  String get gmDescEldersBlessingsChallenge;

  /// gmNameMultilingualRelayRace
  ///
  /// In en, this message translates to:
  /// **'Multilingual Relay'**
  String get gmNameMultilingualRelayRace;

  /// gmDescMultilingualRelayRace
  ///
  /// In en, this message translates to:
  /// **'Language relay'**
  String get gmDescMultilingualRelayRace;

  /// gmNameCulturalEtiquetteScenarios
  ///
  /// In en, this message translates to:
  /// **'Cultural Etiquette'**
  String get gmNameCulturalEtiquetteScenarios;

  /// gmDescCulturalEtiquetteScenarios
  ///
  /// In en, this message translates to:
  /// **'Learn etiquette'**
  String get gmDescCulturalEtiquetteScenarios;

  /// gmNameDrumToWordMatching
  ///
  /// In en, this message translates to:
  /// **'Drum Word Match'**
  String get gmNameDrumToWordMatching;

  /// gmDescDrumToWordMatching
  ///
  /// In en, this message translates to:
  /// **'Match drum patterns'**
  String get gmDescDrumToWordMatching;

  /// gmNameMarketMonopolyChallenge
  ///
  /// In en, this message translates to:
  /// **'Market Monopoly'**
  String get gmNameMarketMonopolyChallenge;

  /// gmDescMarketMonopolyChallenge
  ///
  /// In en, this message translates to:
  /// **'Strategic market negotiations'**
  String get gmDescMarketMonopolyChallenge;

  /// gmNameAyoMancala
  ///
  /// In en, this message translates to:
  /// **'Ayo (Mancala)'**
  String get gmNameAyoMancala;

  /// gmDescAyoMancala
  ///
  /// In en, this message translates to:
  /// **'Traditional board game with vocab triggers'**
  String get gmDescAyoMancala;

  /// gmNameSuweHopscotch
  ///
  /// In en, this message translates to:
  /// **'Suwe (Hopscotch)'**
  String get gmNameSuweHopscotch;

  /// gmDescSuweHopscotch
  ///
  /// In en, this message translates to:
  /// **'Stone toss and tone patterns on the grid'**
  String get gmDescSuweHopscotch;

  /// gmNameLudoLanguage
  ///
  /// In en, this message translates to:
  /// **'Language Ludo'**
  String get gmNameLudoLanguage;

  /// gmDescLudoLanguage
  ///
  /// In en, this message translates to:
  /// **'African Ludo with MCQ-gated moves'**
  String get gmDescLudoLanguage;

  /// gmNameSnakesAndLaddersCultural
  ///
  /// In en, this message translates to:
  /// **'Snakes & Ladders (Cultural)'**
  String get gmNameSnakesAndLaddersCultural;

  /// gmDescSnakesAndLaddersCultural
  ///
  /// In en, this message translates to:
  /// **'Proverb ladders and mistake-correction snakes'**
  String get gmDescSnakesAndLaddersCultural;

  /// gmNameWhotCardGame
  ///
  /// In en, this message translates to:
  /// **'Whot (Nigerian Cards)'**
  String get gmNameWhotCardGame;

  /// gmDescWhotCardGame
  ///
  /// In en, this message translates to:
  /// **'Full Whot rules with vocab per card'**
  String get gmDescWhotCardGame;

  /// gcTitle
  ///
  /// In en, this message translates to:
  /// **'Global chat'**
  String get gcTitle;

  /// gcChannelGeneral
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get gcChannelGeneral;

  /// gcChannels
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get gcChannels;

  /// gcSwitchChannel
  ///
  /// In en, this message translates to:
  /// **'Switch channel'**
  String get gcSwitchChannel;

  /// gcRefresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get gcRefresh;

  /// gcFindUser
  ///
  /// In en, this message translates to:
  /// **'Find someone'**
  String get gcFindUser;

  /// gcMore
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get gcMore;

  /// gcGuidelines
  ///
  /// In en, this message translates to:
  /// **'Community guidelines'**
  String get gcGuidelines;

  /// gcMutedBlocked
  ///
  /// In en, this message translates to:
  /// **'Muted and blocked'**
  String get gcMutedBlocked;

  /// gcLingAITitle
  ///
  /// In en, this message translates to:
  /// **'Practice privately with LingAI (AI)'**
  String get gcPolieTitle;

  /// gcLingAISub
  ///
  /// In en, this message translates to:
  /// **'Your turns are not posted to channels'**
  String get gcPolieSub;

  /// gcEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get gcEmptyTitle;

  /// gcEmptyBody
  ///
  /// In en, this message translates to:
  /// **'Say hello and start the conversation.'**
  String get gcEmptyBody;

  /// gcSayHello
  ///
  /// In en, this message translates to:
  /// **'Say hello'**
  String get gcSayHello;

  /// gcHelloText
  ///
  /// In en, this message translates to:
  /// **'Hello everyone! Excited to learn together.'**
  String get gcHelloText;

  /// gcErrorTitle
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load messages'**
  String get gcErrorTitle;

  /// gcErrorBody
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get gcErrorBody;

  /// gcRetry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get gcRetry;

  /// gcOffline
  ///
  /// In en, this message translates to:
  /// **'Offline · showing saved messages'**
  String get gcOffline;

  /// gcHidden
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 message hidden from muted or blocked people} other{{n} messages hidden from muted or blocked people}}'**
  String gcHidden(int n);

  /// gcManage
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get gcManage;

  /// gcHint
  ///
  /// In en, this message translates to:
  /// **'Write a message… (@LingAI for help)'**
  String get gcHint;

  /// gcSend
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get gcSend;

  /// gcSending
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get gcSending;

  /// gcYou
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get gcYou;

  /// gcNow
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get gcNow;

  /// gcMinAgo
  ///
  /// In en, this message translates to:
  /// **'{n, plural, other{{n} min}}'**
  String gcMinAgo(int n);

  /// gcHourAgo
  ///
  /// In en, this message translates to:
  /// **'{n, plural, other{{n} h}}'**
  String gcHourAgo(int n);

  /// gcFlagged
  ///
  /// In en, this message translates to:
  /// **'Hidden by moderation'**
  String get gcFlagged;

  /// gcShow
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get gcShow;

  /// gcSendFailed
  ///
  /// In en, this message translates to:
  /// **'Message not sent. Check your connection.'**
  String get gcSendFailed;

  /// gcLingAIBusy
  ///
  /// In en, this message translates to:
  /// **'Too many @LingAI requests. Try again in about a minute.'**
  String get gcPolieBusy;

  /// gcSignIn
  ///
  /// In en, this message translates to:
  /// **'Sign in to send messages.'**
  String get gcSignIn;

  /// gcActionsFor
  ///
  /// In en, this message translates to:
  /// **'Message from {name}'**
  String gcActionsFor(String name);

  /// gcMute
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get gcMute;

  /// gcMuteSub
  ///
  /// In en, this message translates to:
  /// **'Hide their messages on this device. They aren’t told.'**
  String get gcMuteSub;

  /// gcUnmute
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get gcUnmute;

  /// gcReport
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get gcReport;

  /// gcReportSub
  ///
  /// In en, this message translates to:
  /// **'Our moderators review every report.'**
  String get gcReportSub;

  /// gcBlock
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get gcBlock;

  /// gcBlockSub
  ///
  /// In en, this message translates to:
  /// **'Stop seeing their messages and snaps everywhere.'**
  String get gcBlockSub;

  /// gcBlockConfirm
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String gcBlockConfirm(String name);

  /// gcBlockConfirmBody
  ///
  /// In en, this message translates to:
  /// **'You won’t see their new messages or snaps. You can unblock later.'**
  String get gcBlockConfirmBody;

  /// gcCancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get gcCancel;

  /// gcReasonTitle
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this?'**
  String get gcReasonTitle;

  /// gcReasonHarassment
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get gcReasonHarassment;

  /// gcReasonSpam
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get gcReasonSpam;

  /// gcReasonHate
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get gcReasonHate;

  /// gcReasonOther
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get gcReasonOther;

  /// gcReportSent
  ///
  /// In en, this message translates to:
  /// **'Report sent. Reference {ref}'**
  String gcReportSent(String ref);

  /// gcReportFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send the report. Try again.'**
  String get gcReportFailed;

  /// gcBlockedNote
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked'**
  String gcBlockedNote(String name);

  /// gcBlockFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t block. Try again.'**
  String get gcBlockFailed;

  /// gcMutedNote
  ///
  /// In en, this message translates to:
  /// **'{name} is muted'**
  String gcMutedNote(String name);

  /// gcMutedTitle
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get gcMutedTitle;

  /// gcBlockedTitle
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get gcBlockedTitle;

  /// gcNobody
  ///
  /// In en, this message translates to:
  /// **'Nobody here'**
  String get gcNobody;

  /// gcUnblock
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get gcUnblock;

  /// gcProfileUnavailable
  ///
  /// In en, this message translates to:
  /// **'Profile unavailable for this message.'**
  String get gcProfileUnavailable;

  /// gcLockedTeenTitle
  ///
  /// In en, this message translates to:
  /// **'Global chat opens at 18'**
  String get gcLockedTeenTitle;

  /// gcLockedTeenBody
  ///
  /// In en, this message translates to:
  /// **'To keep you safe, open chat with strangers is for adults. You can still practice with LingAI and your class.'**
  String get gcLockedTeenBody;

  /// gcLockedChildTitle
  ///
  /// In en, this message translates to:
  /// **'Global chat isn’t available'**
  String get gcLockedChildTitle;

  /// gcLockedChildBody
  ///
  /// In en, this message translates to:
  /// **'Child accounts can’t use open chat. Keep learning with lessons, games and LingAI.'**
  String get gcLockedChildBody;

  /// gcLockedUnknownTitle
  ///
  /// In en, this message translates to:
  /// **'We need your age first'**
  String get gcLockedUnknownTitle;

  /// gcLockedUnknownBody
  ///
  /// In en, this message translates to:
  /// **'Global chat is for adults. It will appear here once your account’s age is confirmed.'**
  String get gcLockedUnknownBody;

  /// gcPracticeLingAI
  ///
  /// In en, this message translates to:
  /// **'Practice with LingAI'**
  String get gcPracticePolie;

  /// gcChecking
  ///
  /// In en, this message translates to:
  /// **'Checking access…'**
  String get gcChecking;

  /// gcMessagesLabel
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No messages} =1{1 message} other{{n} messages}}'**
  String gcMessagesLabel(int n);

  /// gcOpenProfile
  ///
  /// In en, this message translates to:
  /// **'Open {name}’s profile'**
  String gcOpenProfile(String name);

  /// rbReasons
  ///
  /// In en, this message translates to:
  /// **'Report reasons'**
  String get rbReasons;

  /// rbSendReport
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get rbSendReport;

  /// rbSending
  ///
  /// In en, this message translates to:
  /// **'Sending report'**
  String get rbSending;

  /// rbReceived
  ///
  /// In en, this message translates to:
  /// **'Report received. Reference {ref}'**
  String rbReceived(String ref);

  /// rbSendFailed
  ///
  /// In en, this message translates to:
  /// **'Could not send that. Try again.'**
  String get rbSendFailed;

  /// rbBlockConfirm
  ///
  /// In en, this message translates to:
  /// **'Block this person? You will not see their new messages or snaps.'**
  String get rbBlockConfirm;

  /// rbConfirmBlock
  ///
  /// In en, this message translates to:
  /// **'Confirm block'**
  String get rbConfirmBlock;

  /// rbBlockUser
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get rbBlockUser;

  /// rbBlockedNote
  ///
  /// In en, this message translates to:
  /// **'Blocked. You will not see their new messages.'**
  String get rbBlockedNote;

  /// rbBlockFailed
  ///
  /// In en, this message translates to:
  /// **'Could not block this person. Try again.'**
  String get rbBlockFailed;

  /// rbBlockedPeople
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get rbBlockedPeople;

  /// rbNoBlocked
  ///
  /// In en, this message translates to:
  /// **'No blocked people'**
  String get rbNoBlocked;

  /// rbHate
  ///
  /// In en, this message translates to:
  /// **'Hate'**
  String get rbHate;

  /// rbOther
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get rbOther;

  /// gcHeroTitle
  ///
  /// In en, this message translates to:
  /// **'Welcome to #{channel}'**
  String gcHeroTitle(String channel);

  /// gcHeroBody
  ///
  /// In en, this message translates to:
  /// **'This is the start of #{channel}. Be kind: moderators review every report.'**
  String gcHeroBody(String channel);

  /// gcGreetingIn
  ///
  /// In en, this message translates to:
  /// **'Say it like a local: {greeting}'**
  String gcGreetingIn(String greeting);

  /// gcHintShort
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get gcHintShort;

  /// gcErrorServerTitle
  ///
  /// In en, this message translates to:
  /// **'Global chat didn\'t load'**
  String get gcErrorServerTitle;

  /// gcErrorServerBody
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Nothing you wrote was lost. Try again in a moment.'**
  String get gcErrorServerBody;

  /// gfamToolsTitle
  ///
  /// In en, this message translates to:
  /// **'Family tools'**
  String get gfamToolsTitle;

  /// gfamToolsApprovals
  ///
  /// In en, this message translates to:
  /// **'Group approvals'**
  String get gfamToolsApprovals;

  /// gfamToolsApprovalsSub
  ///
  /// In en, this message translates to:
  /// **'Circles and classrooms waiting for you'**
  String get gfamToolsApprovalsSub;

  /// gfamToolsGuide
  ///
  /// In en, this message translates to:
  /// **'How messaging works'**
  String get gfamToolsGuide;

  /// gfamToolsGuideSub
  ///
  /// In en, this message translates to:
  /// **'What is checked, and who can message'**
  String get gfamToolsGuideSub;

  /// gfamToolsCircles
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get gfamToolsCircles;

  /// gfamToolsCirclesSub
  ///
  /// In en, this message translates to:
  /// **'Study circles you belong to'**
  String get gfamToolsCirclesSub;

  /// gfamWhoMessages
  ///
  /// In en, this message translates to:
  /// **'Who messages learner #{id}'**
  String gfamWhoMessages(int id);

  /// gdmTitle
  ///
  /// In en, this message translates to:
  /// **'Who is messaging your learner'**
  String get gdmTitle;

  /// gdmIntro
  ///
  /// In en, this message translates to:
  /// **'You see who, when and any reports. You never see message text.'**
  String get gdmIntro;

  /// gdmEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No direct messages yet'**
  String get gdmEmptyTitle;

  /// gdmEmptyBody
  ///
  /// In en, this message translates to:
  /// **'Only teachers and members of groups you approved can message your learner.'**
  String get gdmEmptyBody;

  /// gdmError
  ///
  /// In en, this message translates to:
  /// **'We could not load messages. Try again.'**
  String get gdmError;

  /// gdmRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get gdmRetry;

  /// gdmRoleTeacher
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get gdmRoleTeacher;

  /// gdmRoleClassmate
  ///
  /// In en, this message translates to:
  /// **'Classmate'**
  String get gdmRoleClassmate;

  /// gdmRoleContact
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get gdmRoleContact;

  /// gdmLastActive
  ///
  /// In en, this message translates to:
  /// **'Last message {when}'**
  String gdmLastActive(String when);

  /// gdmMessages
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message} other{{count} messages}}'**
  String gdmMessages(int count);

  /// gdmReports
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reports} =1{1 report} other{{count} reports}}'**
  String gdmReports(int count);

  /// gdmBlocked
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message stopped by safety checks} other{{count} messages stopped by safety checks}}'**
  String gdmBlocked(int count);

  /// gdmHeld
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo or voice note waiting for a moderator} other{{count} photos or voice notes waiting for a moderator}}'**
  String gdmHeld(int count);

  /// gdmStop
  ///
  /// In en, this message translates to:
  /// **'Stop messages'**
  String get gdmStop;

  /// gdmAllow
  ///
  /// In en, this message translates to:
  /// **'Allow again'**
  String get gdmAllow;

  /// gdmStopped
  ///
  /// In en, this message translates to:
  /// **'Messages stopped'**
  String get gdmStopped;

  /// gdmStopConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Stop messages from {name}?'**
  String gdmStopConfirmTitle(String name);

  /// gdmStopConfirmBody
  ///
  /// In en, this message translates to:
  /// **'They will not be able to message your learner, and your learner cannot message them. You can allow it again later.'**
  String get gdmStopConfirmBody;

  /// gdmCancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get gdmCancel;

  /// gdmActionFailed
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again.'**
  String get gdmActionFailed;

  /// gdmUnknownName
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get gdmUnknownName;

  /// gccJoinButton
  ///
  /// In en, this message translates to:
  /// **'Enter class code'**
  String get gccJoinButton;

  /// gccTitle
  ///
  /// In en, this message translates to:
  /// **'Join a class'**
  String get gccTitle;

  /// gccHint
  ///
  /// In en, this message translates to:
  /// **'Ask your teacher for the class code.'**
  String get gccHint;

  /// gccLabel
  ///
  /// In en, this message translates to:
  /// **'Class code'**
  String get gccLabel;

  /// gccSubmit
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get gccSubmit;

  /// gccJoined
  ///
  /// In en, this message translates to:
  /// **'You joined the class.'**
  String get gccJoined;

  /// gccWaitingTitle
  ///
  /// In en, this message translates to:
  /// **'Waiting for your guardian'**
  String get gccWaitingTitle;

  /// gccWaitingBody
  ///
  /// In en, this message translates to:
  /// **'We asked your guardian to approve this class. You can join once they say yes.'**
  String get gccWaitingBody;

  /// gccNeedLink
  ///
  /// In en, this message translates to:
  /// **'Ask a parent or guardian to link to your account in Family hub first.'**
  String get gccNeedLink;

  /// gccNeedAge
  ///
  /// In en, this message translates to:
  /// **'Confirm your age in settings before joining a class.'**
  String get gccNeedAge;

  /// gccNotFound
  ///
  /// In en, this message translates to:
  /// **'No class has that code. Check it with your teacher.'**
  String get gccNotFound;

  /// gccAlready
  ///
  /// In en, this message translates to:
  /// **'You are already in this class.'**
  String get gccAlready;

  /// gccError
  ///
  /// In en, this message translates to:
  /// **'Could not join right now. Try again.'**
  String get gccError;

  /// gccEmpty
  ///
  /// In en, this message translates to:
  /// **'Enter the code first.'**
  String get gccEmpty;

  /// gccDone
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get gccDone;

  /// gtpTitle
  ///
  /// In en, this message translates to:
  /// **'Student requests'**
  String get gtpTitle;

  /// gtpOpen
  ///
  /// In en, this message translates to:
  /// **'Student requests'**
  String get gtpOpen;

  /// gtpWaitingSection
  ///
  /// In en, this message translates to:
  /// **'Waiting for a guardian'**
  String get gtpWaitingSection;

  /// gtpWaitingHelp
  ///
  /// In en, this message translates to:
  /// **'These students used your class code. Their guardian decides; you do not need to do anything.'**
  String get gtpWaitingHelp;

  /// gtpWaitingEmpty
  ///
  /// In en, this message translates to:
  /// **'No one is waiting.'**
  String get gtpWaitingEmpty;

  /// gtpSchoolSection
  ///
  /// In en, this message translates to:
  /// **'School accounts'**
  String get gtpSchoolSection;

  /// gtpSchoolHelp
  ///
  /// In en, this message translates to:
  /// **'Teacher messages are off until you turn them on for each student. Only you can message them, and every message is checked.'**
  String get gtpSchoolHelp;

  /// gtpSchoolEmpty
  ///
  /// In en, this message translates to:
  /// **'No school accounts in this class.'**
  String get gtpSchoolEmpty;

  /// gtpTeacherDm
  ///
  /// In en, this message translates to:
  /// **'Teacher messages'**
  String get gtpTeacherDm;

  /// gtpPendingConsent
  ///
  /// In en, this message translates to:
  /// **'School consent pending'**
  String get gtpPendingConsent;

  /// gtpStudent
  ///
  /// In en, this message translates to:
  /// **'Student #{id}'**
  String gtpStudent(int id);

  /// gtpSince
  ///
  /// In en, this message translates to:
  /// **'Asked {when}'**
  String gtpSince(String when);

  /// gtpError
  ///
  /// In en, this message translates to:
  /// **'We could not load requests. Try again.'**
  String get gtpError;

  /// gtpNotTeacher
  ///
  /// In en, this message translates to:
  /// **'Only this class\'s teacher can see requests.'**
  String get gtpNotTeacher;

  /// gccClose
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get gccClose;

  /// gccOpenFamilyHub
  ///
  /// In en, this message translates to:
  /// **'Open Family hub'**
  String get gccOpenFamilyHub;

  /// gtpEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No student requests yet'**
  String get gtpEmptyTitle;

  /// gtpEmptyBody
  ///
  /// In en, this message translates to:
  /// **'Share your class code. Students who join will show up here.'**
  String get gtpEmptyBody;

  /// gtpLocked
  ///
  /// In en, this message translates to:
  /// **'Locked until the school confirms consent'**
  String get gtpLocked;

  /// gmeTitle
  ///
  /// In en, this message translates to:
  /// **'How messages work for young learners'**
  String get gmeTitle;

  /// gmeBody
  ///
  /// In en, this message translates to:
  /// **'Messages from learners under 18 are not end-to-end encrypted so automated checks and moderators can help before harmful content is delivered.'**
  String get gmeBody;

  /// gmeModHeading
  ///
  /// In en, this message translates to:
  /// **'What moderators may review'**
  String get gmeModHeading;

  /// gmeMod1
  ///
  /// In en, this message translates to:
  /// **'Message text in chats you approved'**
  String get gmeMod1;

  /// gmeMod2
  ///
  /// In en, this message translates to:
  /// **'Safety signals from automated screening'**
  String get gmeMod2;

  /// gmeMod3
  ///
  /// In en, this message translates to:
  /// **'Reports from learners or guardians'**
  String get gmeMod3;

  /// gmeTradeoff
  ///
  /// In en, this message translates to:
  /// **'Adult encrypted chats hide content from moderation; child accounts stay on moderated messaging.'**
  String get gmeTradeoff;

  /// gmeLoadError
  ///
  /// In en, this message translates to:
  /// **'We could not load this guide right now. Pull to refresh or try again when you are online.'**
  String get gmeLoadError;

  /// gmeOffline
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing the last saved explanation.'**
  String get gmeOffline;

  /// gmeLoading
  ///
  /// In en, this message translates to:
  /// **'Loading messaging guide'**
  String get gmeLoading;

  /// gmeRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get gmeRetry;

  /// gmeTileTitle
  ///
  /// In en, this message translates to:
  /// **'How learner messages stay safe'**
  String get gmeTileTitle;

  /// gmeTileSubtitle
  ///
  /// In en, this message translates to:
  /// **'Why chats are moderated and not encrypted'**
  String get gmeTileSubtitle;

  /// gcirTitle
  ///
  /// In en, this message translates to:
  /// **'Your circles'**
  String get gcirTitle;

  /// gcirLoadError
  ///
  /// In en, this message translates to:
  /// **'We could not load your circles right now.'**
  String get gcirLoadError;

  /// gcirOffline
  ///
  /// In en, this message translates to:
  /// **'You are offline. Your circles will appear when you reconnect.'**
  String get gcirOffline;

  /// gcirRetry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get gcirRetry;

  /// gcirEmpty
  ///
  /// In en, this message translates to:
  /// **'Start a study circle or join a language village to learn together.'**
  String get gcirEmpty;

  /// gcirEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No circles yet'**
  String get gcirEmptyTitle;

  /// gcirOpen
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} members · Open'**
  String gcirOpen(int count, int max);

  /// gcirFull
  ///
  /// In en, this message translates to:
  /// **'Full · {count} members'**
  String gcirFull(int count);

  /// gcirOpensAt
  ///
  /// In en, this message translates to:
  /// **'{count} members · Opens at {min}'**
  String gcirOpensAt(int count, int min);

  /// gcirFallbackName
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get gcirFallbackName;

  /// gapTitle
  ///
  /// In en, this message translates to:
  /// **'Group approvals'**
  String get gapTitle;

  /// gapLearnerFallback
  ///
  /// In en, this message translates to:
  /// **'Your learner'**
  String get gapLearnerFallback;

  /// gapDenyConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Deny this request?'**
  String get gapDenyConfirmTitle;

  /// gapDenyConfirmBody
  ///
  /// In en, this message translates to:
  /// **'{child} will not join {group}. They can ask again later.'**
  String gapDenyConfirmBody(String child, String group);

  /// gapCancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get gapCancel;

  /// gapDeny
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get gapDeny;

  /// gapApprove
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get gapApprove;

  /// gapRevoke
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get gapRevoke;

  /// gapApprovedToast
  ///
  /// In en, this message translates to:
  /// **'Approved: {group}'**
  String gapApprovedToast(String group);

  /// gapDeniedToast
  ///
  /// In en, this message translates to:
  /// **'Denied: {group}'**
  String gapDeniedToast(String group);

  /// gapRevokedToast
  ///
  /// In en, this message translates to:
  /// **'Approval revoked: {group}'**
  String gapRevokedToast(String group);

  /// gapActionFailed
  ///
  /// In en, this message translates to:
  /// **'That did not go through. Please try again.'**
  String get gapActionFailed;

  /// gapReview
  ///
  /// In en, this message translates to:
  /// **'Needs your review'**
  String get gapReview;

  /// gapDecided
  ///
  /// In en, this message translates to:
  /// **'Decided'**
  String get gapDecided;

  /// gapLoadError
  ///
  /// In en, this message translates to:
  /// **'Approvals could not load. Check your connection and try again.'**
  String get gapLoadError;

  /// gapEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'No requests right now'**
  String get gapEmptyTitle;

  /// gapEmptyBody
  ///
  /// In en, this message translates to:
  /// **'When your learner asks to join a circle or class, it will appear here for you to approve or deny.'**
  String get gapEmptyBody;

  /// gapRefresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get gapRefresh;

  /// gapOffline
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing the last list we loaded.'**
  String get gapOffline;

  /// gapLoading
  ///
  /// In en, this message translates to:
  /// **'Loading approvals'**
  String get gapLoading;

  /// gapRetry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get gapRetry;

  /// gapStatusApproved
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get gapStatusApproved;

  /// gapStatusExpired
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get gapStatusExpired;

  /// gapStatusRevoked
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get gapStatusRevoked;

  /// gapStatusDenied
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get gapStatusDenied;

  /// gapStatusReapprove
  ///
  /// In en, this message translates to:
  /// **'Approve again'**
  String get gapStatusReapprove;

  /// gapStatusWaiting
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get gapStatusWaiting;

  /// gapModerated
  ///
  /// In en, this message translates to:
  /// **'Messages are checked by moderators'**
  String get gapModerated;

  /// gapApprovalRequired
  ///
  /// In en, this message translates to:
  /// **'Joining needs your approval'**
  String get gapApprovalRequired;

  /// gapOpenCommunity
  ///
  /// In en, this message translates to:
  /// **'Open community'**
  String get gapOpenCommunity;

  /// gapKindCircle
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get gapKindCircle;

  /// gapKindClassroom
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get gapKindClassroom;

  /// gapWhyCircle
  ///
  /// In en, this message translates to:
  /// **'{child} wants to join the circle {group}'**
  String gapWhyCircle(String child, String group);

  /// gapWhyClass
  ///
  /// In en, this message translates to:
  /// **'{child} wants to join the class {group}'**
  String gapWhyClass(String child, String group);

  /// gapMembers
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String gapMembers(int count);

  /// gapAdults
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 adult} other{{count} adults}}'**
  String gapAdults(int count);

  /// gapExpires
  ///
  /// In en, this message translates to:
  /// **'Approval ends {date}'**
  String gapExpires(String date);

  /// gccFormatHint
  ///
  /// In en, this message translates to:
  /// **'6–8 letters or numbers, from your teacher'**
  String get gccFormatHint;

  /// gccChecking
  ///
  /// In en, this message translates to:
  /// **'Checking the code…'**
  String get gccChecking;

  /// gcirLoading
  ///
  /// In en, this message translates to:
  /// **'Loading circles'**
  String get gcirLoading;

  /// No description provided for @gcirUseInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Use invite link'**
  String get gcirUseInviteLink;

  /// gcirJoinWithCode
  ///
  /// In en, this message translates to:
  /// **'Join with a class code'**
  String get gcirJoinWithCode;

  /// gcirExplore
  ///
  /// In en, this message translates to:
  /// **'Explore villages'**
  String get gcirExplore;

  /// gcirPillOpen
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get gcirPillOpen;

  /// gcirPillFull
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get gcirPillFull;

  /// gcirPillSoon
  ///
  /// In en, this message translates to:
  /// **'Starting soon'**
  String get gcirPillSoon;

  /// Circles list section header for circles the learner already joined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get gcirJoined;

  /// Circles list section header for circles suggested to the learner.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get gcirSuggested;

  /// Circles list count subtitle when only a stored member_count is available.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String gcirMemberCount(int count);

  /// gdmLoading
  ///
  /// In en, this message translates to:
  /// **'Loading contacts'**
  String get gdmLoading;

  /// gdmTitleFor
  ///
  /// In en, this message translates to:
  /// **'Who is messaging {name}'**
  String gdmTitleFor(String name);

  /// gfamHubTitle
  ///
  /// In en, this message translates to:
  /// **'Family hub'**
  String get gfamHubTitle;

  /// gfamModeHub
  ///
  /// In en, this message translates to:
  /// **'Guardian hub'**
  String get gfamModeHub;

  /// gfamModeInvite
  ///
  /// In en, this message translates to:
  /// **'Learner invite'**
  String get gfamModeInvite;

  /// gfamStatusActive
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get gfamStatusActive;

  /// gfamStatusVerifying
  ///
  /// In en, this message translates to:
  /// **'Needs your consent'**
  String get gfamStatusVerifying;

  /// gfamStatusWithdrawn
  ///
  /// In en, this message translates to:
  /// **'Consent withdrawn'**
  String get gfamStatusWithdrawn;

  /// gfamWhoMessagesName
  ///
  /// In en, this message translates to:
  /// **'Who messages {name}'**
  String gfamWhoMessagesName(String name);

  /// gfamWhoMessagesYours
  ///
  /// In en, this message translates to:
  /// **'Who messages your learner'**
  String get gfamWhoMessagesYours;

  /// gmeSecCheckedTitle
  ///
  /// In en, this message translates to:
  /// **'Messages are checked first'**
  String get gmeSecCheckedTitle;

  /// gmeSecHeldTitle
  ///
  /// In en, this message translates to:
  /// **'Photos, voice notes and links wait for review'**
  String get gmeSecHeldTitle;

  /// gmeSecHeldBody
  ///
  /// In en, this message translates to:
  /// **'When an adult sends a photo, voice note or link to a young learner, it is held until a moderator checks it. Your learner sees it only after it is cleared.'**
  String get gmeSecHeldBody;

  /// gmeSecStopTitle
  ///
  /// In en, this message translates to:
  /// **'You can stop a contact'**
  String get gmeSecStopTitle;

  /// gmeSecStopBody
  ///
  /// In en, this message translates to:
  /// **'In Family hub, open Messages and choose Stop. That person can no longer message your learner.'**
  String get gmeSecStopBody;

  /// gmeSecTeacherTitle
  ///
  /// In en, this message translates to:
  /// **'Teachers need your approval'**
  String get gmeSecTeacherTitle;

  /// gmeSecTeacherBody
  ///
  /// In en, this message translates to:
  /// **'A teacher can message your learner only in a class you approved, or when the school has consent and the teacher turns on messages. That permission ends on its expiry date.'**
  String get gmeSecTeacherBody;

  /// gtpDmOnTitle
  ///
  /// In en, this message translates to:
  /// **'Turn on messages with {name}?'**
  String gtpDmOnTitle(String name);

  /// gtpDmOffTitle
  ///
  /// In en, this message translates to:
  /// **'Turn off messages with {name}?'**
  String gtpDmOffTitle(String name);

  /// gtpDmOnBody
  ///
  /// In en, this message translates to:
  /// **'The school\'s consent covers this. Messages stay moderated, and this lasts one year unless you turn it off.'**
  String get gtpDmOnBody;

  /// gtpDmOffBody
  ///
  /// In en, this message translates to:
  /// **'You will no longer be able to message this student directly.'**
  String get gtpDmOffBody;

  /// gtpDmOnAction
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get gtpDmOnAction;

  /// gtpDmOffAction
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get gtpDmOffAction;

  /// gtpDmUntil
  ///
  /// In en, this message translates to:
  /// **'Messages on until {date}'**
  String gtpDmUntil(String date);

  /// gtpLoading
  ///
  /// In en, this message translates to:
  /// **'Loading students'**
  String get gtpLoading;

  /// gfamModeHubLabel
  ///
  /// In en, this message translates to:
  /// **'Guardian hub, show linked learners'**
  String get gfamModeHubLabel;

  /// gfamModeInviteLabel
  ///
  /// In en, this message translates to:
  /// **'Learner invite, create a code to share'**
  String get gfamModeInviteLabel;

  /// Guardian hub (family) screen text.
  ///
  /// In en, this message translates to:
  /// **'Learner waiting for you?'**
  String get gfamInviteSectionTitle;

  /// Guardian hub (family) screen text.
  ///
  /// In en, this message translates to:
  /// **'Paste the invite code from their LingAfriq app.'**
  String get gfamAcceptInviteHint;

  /// Guardian hub (family) screen text.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get gfamInviteCodeLabel;

  /// Guardian hub (family) screen text.
  ///
  /// In en, this message translates to:
  /// **'Your name (shown to the learner)'**
  String get gfamYourNameHint;

  /// Guardian hub (family) screen text.
  ///
  /// In en, this message translates to:
  /// **'Linked learners'**
  String get gfamLinkedLearners;

  /// Guardian hub (family) screen text.
  ///
  /// In en, this message translates to:
  /// **'Link learner'**
  String get gfamLinkLearner;

  /// Guarded family screens.
  ///
  /// In en, this message translates to:
  /// **'How messaging works'**
  String get gdmEmptyAction;

  /// Class code sheet success state.
  ///
  /// In en, this message translates to:
  /// **'You joined {className}'**
  String gccJoinedNamed(String className);

  /// Class code sheet success state.
  ///
  /// In en, this message translates to:
  /// **'Your teacher can now share lessons and messages with you here.'**
  String get gccJoinedNext;

  /// Circles list row activity line.
  ///
  /// In en, this message translates to:
  /// **'Last activity {date}'**
  String gcirLastActivity(String date);

  /// gfamRegimeNdpa
  ///
  /// In en, this message translates to:
  /// **'Nigeria data protection law (NDPA 2023)'**
  String get gfamRegimeNdpa;

  /// gfamRegimeOther
  ///
  /// In en, this message translates to:
  /// **'Child privacy rules'**
  String get gfamRegimeOther;

  /// gfamMembersTitle
  ///
  /// In en, this message translates to:
  /// **'Your family'**
  String get gfamMembersTitle;

  /// gfamYou
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get gfamYou;

  /// gfamYouInitial
  ///
  /// In en, this message translates to:
  /// **'Y'**
  String get gfamYouInitial;

  /// gfamRoleGuardian
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get gfamRoleGuardian;

  /// gfamRoleLearner
  ///
  /// In en, this message translates to:
  /// **'Learner'**
  String get gfamRoleLearner;

  /// gfamNeedsYou
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 request needs you} other{{count} requests need you}}'**
  String gfamNeedsYou(int count);

  /// gfamNeedsYouAction
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get gfamNeedsYouAction;

  /// gapNotNow
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get gapNotNow;

  /// gapNotNowToast
  ///
  /// In en, this message translates to:
  /// **'Saved for later. It stays in your list.'**
  String get gapNotNowToast;

  /// gapShowAgain
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get gapShowAgain;

  /// gapApprovingAs
  ///
  /// In en, this message translates to:
  /// **'You\'re approving as {name} (Parent)'**
  String gapApprovingAs(String name);

  /// gapApprovingAsYou
  ///
  /// In en, this message translates to:
  /// **'You\'re approving as the parent on this account'**
  String get gapApprovingAsYou;

  /// gapAudit
  ///
  /// In en, this message translates to:
  /// **'{status} by you · {time}'**
  String gapAudit(String status, String time);

  /// gapAuditThisPhone
  ///
  /// In en, this message translates to:
  /// **'{status} by you · {time} · this phone'**
  String gapAuditThisPhone(String status, String time);

  /// gapPendingSync
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get gapPendingSync;

  /// gapSavedOffline
  ///
  /// In en, this message translates to:
  /// **'Saved offline. We\'ll send it when you\'re back online.'**
  String get gapSavedOffline;

  /// gdmSummary
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contact} other{{count} contacts}} · {fresh} new this week'**
  String gdmSummary(int count, int fresh);

  /// gdmFilterAll
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get gdmFilterAll;

  /// gdmFilterNew
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get gdmFilterNew;

  /// gdmFilterStopped
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get gdmFilterStopped;

  /// gdmFilterMedia
  ///
  /// In en, this message translates to:
  /// **'Media waiting'**
  String get gdmFilterMedia;

  /// gdmFilterEmpty
  ///
  /// In en, this message translates to:
  /// **'No contacts match this filter.'**
  String get gdmFilterEmpty;

  /// gdmStoppedToast
  ///
  /// In en, this message translates to:
  /// **'{name} can\'t message your learner now'**
  String gdmStoppedToast(String name);

  /// gdmUndo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get gdmUndo;

  /// gccCheck
  ///
  /// In en, this message translates to:
  /// **'Check code'**
  String get gccCheck;

  /// gccPreviewTitle
  ///
  /// In en, this message translates to:
  /// **'Is this your class?'**
  String get gccPreviewTitle;

  /// gccPreviewTeacher
  ///
  /// In en, this message translates to:
  /// **'Teacher: {name}'**
  String gccPreviewTeacher(String name);

  /// gccPreviewMembers
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No learners yet} =1{1 learner} other{{count} learners}}'**
  String gccPreviewMembers(int count);

  /// gccPreviewChange
  ///
  /// In en, this message translates to:
  /// **'Use a different code'**
  String get gccPreviewChange;

  /// gtpVerified
  ///
  /// In en, this message translates to:
  /// **'Verified by school'**
  String get gtpVerified;

  /// gtpAllowUntil
  ///
  /// In en, this message translates to:
  /// **'Allow until {date}'**
  String gtpAllowUntil(String date);

  /// gtpExpiresIn
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Expires today} =1{Expires in 1 day} other{Expires in {count} days}}'**
  String gtpExpiresIn(int count);

  /// common.action.continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonActionContinue;

  /// common.action.save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonActionSave;

  /// common.action.tryAgain
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonActionTryAgain;

  /// common.action.close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonActionClose;

  /// common.action.showMore
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get commonActionShowMore;

  /// common.state.unavailable
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get commonStateUnavailable;

  /// onboarding. Continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// onboarding. Select birth year
  ///
  /// In en, this message translates to:
  /// **'Select birth year'**
  String get onboardingSelectBirthYear;

  /// onboarding. Birth year, {value}
  ///
  /// In en, this message translates to:
  /// **'Birth year, {value}'**
  String onboardingBirthYearValue(String value);

  /// onboarding. Continue to lessons
  ///
  /// In en, this message translates to:
  /// **'Continue to lessons'**
  String get onboardingContinueToLessons;

  /// onboarding. We could not save that year. Try again.
  ///
  /// In en, this message translates to:
  /// **'We could not save that year. Try again.'**
  String get onboardingWeCouldNotSaveThatYear;

  /// onboarding. Choose the year you were born to continue.
  ///
  /// In en, this message translates to:
  /// **'Choose the year you were born to continue.'**
  String get onboardingChooseTheYearYouWereBorn;

  /// onboarding. Your account is ready for lessons, but chat, Village, and purchases stay paused
  ///
  /// In en, this message translates to:
  /// **'Your account is ready for lessons, but chat, Village, and purchases stay paused until a guardian approves.'**
  String get onboardingYourAccountIsReadyForLessons;

  /// onboarding. We need a guardian
  ///
  /// In en, this message translates to:
  /// **'We need a guardian'**
  String get onboardingWeNeedAGuardian;

  /// onboarding. You already entered a birth year on this device. If something looks wrong, ask a
  ///
  /// In en, this message translates to:
  /// **'You already entered a birth year on this device. If something looks wrong, ask a guardian to help from their account.'**
  String get onboardingYouAlreadyEnteredABirthYear;

  /// onboarding. We use this to keep learners safe and unlock the right features for your age. We
  ///
  /// In en, this message translates to:
  /// **'We use this to keep learners safe and unlock the right features for your age. We only ask for the year, and we store your age group, not the year itself.'**
  String get onboardingWeUseThisToKeepLearners;

  /// onboarding. What year were you born?
  ///
  /// In en, this message translates to:
  /// **'What year were you born?'**
  String get onboardingWhatYearWereYouBorn;

  /// onboarding. {pendingSyncs} pending sync{value}
  ///
  /// In en, this message translates to:
  /// **'{pendingSyncs} pending sync{value}'**
  String onboardingPendingsyncsPendingSyncValue(
    String pendingSyncs,
    String value,
  );

  /// onboarding. Could not verify availability. You can still continue.
  ///
  /// In en, this message translates to:
  /// **'Could not verify availability. You can still continue.'**
  String get onboardingCouldNotVerifyAvailabilityYouCan;

  /// onboarding. Only letters, numbers, and underscores are allowed
  ///
  /// In en, this message translates to:
  /// **'Only letters, numbers, and underscores are allowed'**
  String get onboardingOnlyLettersNumbersAndUnderscoresAre;

  /// onboarding. Username must be 30 characters or less
  ///
  /// In en, this message translates to:
  /// **'Username must be 30 characters or less'**
  String get onboardingUsernameMustBe30CharactersOr;

  /// onboarding. Username must be at least 3 characters
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get onboardingUsernameMustBeAtLeast3;

  /// onboarding. ✗ Username is already taken
  ///
  /// In en, this message translates to:
  /// **'✗ Username is already taken'**
  String get onboardingUsernameIsAlreadyTaken;

  /// onboarding. ✓ Username is available
  ///
  /// In en, this message translates to:
  /// **'✓ Username is available'**
  String get onboardingUsernameIsAvailable;

  /// onboarding. Checking availability...
  ///
  /// In en, this message translates to:
  /// **'Checking availability...'**
  String get onboardingCheckingAvailability;

  /// onboarding. Enter a username (3-30 characters, letters, numbers, and underscores only)
  ///
  /// In en, this message translates to:
  /// **'Enter a username (3-30 characters, letters, numbers, and underscores only)'**
  String get onboardingEnterAUsername330Characters;

  /// onboarding. Complete Onboarding
  ///
  /// In en, this message translates to:
  /// **'Complete Onboarding'**
  String get onboardingCompleteOnboarding;

  /// onboarding. Choose a unique username
  ///
  /// In en, this message translates to:
  /// **'Choose a unique username'**
  String get onboardingChooseAUniqueUsername;

  /// onboarding. Username
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get onboardingUsername;

  /// onboarding. Change Avatar
  ///
  /// In en, this message translates to:
  /// **'Change Avatar'**
  String get onboardingChangeAvatar;

  /// onboarding. Set your username (avatar is optional)
  ///
  /// In en, this message translates to:
  /// **'Set your username (avatar is optional)'**
  String get onboardingSetYourUsernameAvatarIsOptional;

  /// onboarding. Complete Your Profile
  ///
  /// In en, this message translates to:
  /// **'Complete Your Profile'**
  String get onboardingCompleteYourProfile;

  /// onboarding. Enable Reminders
  ///
  /// In en, this message translates to:
  /// **'Enable Reminders'**
  String get onboardingEnableReminders;

  /// onboarding. Preferred Time of Day
  ///
  /// In en, this message translates to:
  /// **'Preferred Time of Day'**
  String get onboardingPreferredTimeOfDay;

  /// onboarding. {value} minutes per day
  ///
  /// In en, this message translates to:
  /// **'{value} minutes per day'**
  String onboardingValueMinutesPerDay(String value);

  /// onboarding. {value} minutes
  ///
  /// In en, this message translates to:
  /// **'{value} minutes'**
  String onboardingValueMinutes(String value);

  /// onboarding. Daily Duration (minutes)
  ///
  /// In en, this message translates to:
  /// **'Daily Duration (minutes)'**
  String get onboardingDailyDurationMinutes;

  /// onboarding. When and how long do you want to learn?
  ///
  /// In en, this message translates to:
  /// **'When and how long do you want to learn?'**
  String get onboardingWhenAndHowLongDoYou;

  /// onboarding. Set your learning schedule
  ///
  /// In en, this message translates to:
  /// **'Set your learning schedule'**
  String get onboardingSetYourLearningSchedule;

  /// onboarding. How should LingAI communicate with you?
  ///
  /// In en, this message translates to:
  /// **'How should LingAI communicate with you?'**
  String get onboardingHowShouldPolieCommunicateWithYou;

  /// onboarding. What tone do you prefer?
  ///
  /// In en, this message translates to:
  /// **'What tone do you prefer?'**
  String get onboardingWhatToneDoYouPrefer;

  /// onboarding. How fast do you want to learn?
  ///
  /// In en, this message translates to:
  /// **'How fast do you want to learn?'**
  String get onboardingHowFastDoYouWantTo;

  /// onboarding. What pace do you prefer?
  ///
  /// In en, this message translates to:
  /// **'What pace do you prefer?'**
  String get onboardingWhatPaceDoYouPrefer;

  /// onboarding. Select your preferred learning style
  ///
  /// In en, this message translates to:
  /// **'Select your preferred learning style'**
  String get onboardingSelectYourPreferredLearningStyle;

  /// onboarding. How do you learn best?
  ///
  /// In en, this message translates to:
  /// **'How do you learn best?'**
  String get onboardingHowDoYouLearnBest;

  /// onboarding. Choose your main learning objective
  ///
  /// In en, this message translates to:
  /// **'Choose your main learning objective'**
  String get onboardingChooseYourMainLearningObjective;

  /// onboarding. What's your primary goal?
  ///
  /// In en, this message translates to:
  /// **'What\'s your primary goal?'**
  String get onboardingWhatSYourPrimaryGoal;

  /// onboarding. Choose your daily learning goal
  ///
  /// In en, this message translates to:
  /// **'Choose your daily learning goal'**
  String get onboardingChooseYourDailyLearningGoal;

  /// onboarding. How much time can you commit daily?
  ///
  /// In en, this message translates to:
  /// **'How much time can you commit daily?'**
  String get onboardingHowMuchTimeCanYouCommit;

  /// onboarding. Dedicated study
  ///
  /// In en, this message translates to:
  /// **'Dedicated study'**
  String get onboardingDedicatedStudy;

  /// onboarding. 20 min
  ///
  /// In en, this message translates to:
  /// **'20 min'**
  String get onboardingText20Min;

  /// onboarding. Balanced
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get onboardingBalanced;

  /// onboarding. 15 min
  ///
  /// In en, this message translates to:
  /// **'15 min'**
  String get onboardingText15Min;

  /// onboarding. Light learning
  ///
  /// In en, this message translates to:
  /// **'Light learning'**
  String get onboardingLightLearning;

  /// onboarding. 10 min
  ///
  /// In en, this message translates to:
  /// **'10 min'**
  String get onboardingText10Min;

  /// onboarding. Quick practice
  ///
  /// In en, this message translates to:
  /// **'Quick practice'**
  String get onboardingQuickPractice;

  /// onboarding. 5 min
  ///
  /// In en, this message translates to:
  /// **'5 min'**
  String get onboardingText5Min;

  /// onboarding. Select all that apply
  ///
  /// In en, this message translates to:
  /// **'Select all that apply'**
  String get onboardingSelectAllThatApply;

  /// onboarding. Why are you learning?
  ///
  /// In en, this message translates to:
  /// **'Why are you learning?'**
  String get onboardingWhyAreYouLearning;

  /// onboarding. This helps us personalize your experience
  ///
  /// In en, this message translates to:
  /// **'This helps us personalize your experience'**
  String get onboardingThisHelpsUsPersonalizeYourExperience;

  /// onboarding. What's your age category?
  ///
  /// In en, this message translates to:
  /// **'What\'s your age category?'**
  String get onboardingWhatSYourAgeCategory;

  /// onboarding. Select the language you want to learn
  ///
  /// In en, this message translates to:
  /// **'Select the language you want to learn'**
  String get onboardingSelectTheLanguageYouWantTo;

  /// onboarding. What language do you wish to learn first?
  ///
  /// In en, this message translates to:
  /// **'What language do you wish to learn first?'**
  String get onboardingWhatLanguageDoYouWishTo;

  /// onboarding. Xhosa
  ///
  /// In en, this message translates to:
  /// **'Xhosa'**
  String get onboardingXhosa;

  /// onboarding. Zulu
  ///
  /// In en, this message translates to:
  /// **'Zulu'**
  String get onboardingZulu;

  /// onboarding. Swahili
  ///
  /// In en, this message translates to:
  /// **'Swahili'**
  String get onboardingSwahili;

  /// onboarding. Nigerian Pidgin English
  ///
  /// In en, this message translates to:
  /// **'Nigerian Pidgin English'**
  String get onboardingNigerianPidginEnglish;

  /// onboarding. Igbo
  ///
  /// In en, this message translates to:
  /// **'Igbo'**
  String get onboardingIgbo;

  /// onboarding. Hausa
  ///
  /// In en, this message translates to:
  /// **'Hausa'**
  String get onboardingHausa;

  /// onboarding. Yoruba
  ///
  /// In en, this message translates to:
  /// **'Yoruba'**
  String get onboardingYoruba;

  /// onboarding. Help us personalize your learning experience
  ///
  /// In en, this message translates to:
  /// **'Help us personalize your learning experience'**
  String get onboardingHelpUsPersonalizeYourLearningExperienc;

  /// onboarding. What's your current level?
  ///
  /// In en, this message translates to:
  /// **'What\'s your current level?'**
  String get onboardingWhatSYourCurrentLevel;

  /// onboarding. I speak this language natively
  ///
  /// In en, this message translates to:
  /// **'I speak this language natively'**
  String get onboardingISpeakThisLanguageNatively;

  /// onboarding. Native
  ///
  /// In en, this message translates to:
  /// **'Native'**
  String get onboardingNative;

  /// onboarding. I'm quite fluent
  ///
  /// In en, this message translates to:
  /// **'I\'m quite fluent'**
  String get onboardingIMQuiteFluent;

  /// onboarding. Advanced
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get onboardingAdvanced;

  /// onboarding. I can have basic conversations
  ///
  /// In en, this message translates to:
  /// **'I can have basic conversations'**
  String get onboardingICanHaveBasicConversations;

  /// onboarding. Intermediate
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get onboardingIntermediate;

  /// onboarding. I know a few words
  ///
  /// In en, this message translates to:
  /// **'I know a few words'**
  String get onboardingIKnowAFewWords;

  /// onboarding. Elementary
  ///
  /// In en, this message translates to:
  /// **'Elementary'**
  String get onboardingElementary;

  /// onboarding. I'm just starting out
  ///
  /// In en, this message translates to:
  /// **'I\'m just starting out'**
  String get onboardingIMJustStartingOut;

  /// onboarding. Beginner
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get onboardingBeginner;

  /// onboarding. Continue to next step
  ///
  /// In en, this message translates to:
  /// **'Continue to next step'**
  String get onboardingContinueToNextStep;

  /// onboarding. Search languages...
  ///
  /// In en, this message translates to:
  /// **'Search languages...'**
  String get onboardingSearchLanguages;

  /// onboarding. Search languages
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get onboardingSearchLanguagesea93;

  /// onboarding. All Languages
  ///
  /// In en, this message translates to:
  /// **'All Languages'**
  String get onboardingAllLanguages;

  /// onboarding. Show All Languages ({value} more)
  ///
  /// In en, this message translates to:
  /// **'Show All Languages ({value} more)'**
  String onboardingShowAllLanguagesValueMore(String value);

  /// onboarding. Show all languages. {value} more languages available.
  ///
  /// In en, this message translates to:
  /// **'Show all languages. {value} more languages available.'**
  String onboardingShowAllLanguagesValueMoreLanguages(String value);

  /// onboarding. Select {value} as proficiency language. {value2}
  ///
  /// In en, this message translates to:
  /// **'Select {value} as proficiency language. {value2}'**
  String onboardingSelectValueAsProficiencyLanguageValue2(
    String value,
    String value2,
  );

  /// onboarding. Popular Languages
  ///
  /// In en, this message translates to:
  /// **'Popular Languages'**
  String get onboardingPopularLanguages;

  /// onboarding. We'll translate all in-app content to this language
  ///
  /// In en, this message translates to:
  /// **'We\'ll translate all in-app content to this language'**
  String get onboardingWeLlTranslateAllInApp;

  /// onboarding. What language do you speak?
  ///
  /// In en, this message translates to:
  /// **'What language do you speak?'**
  String get onboardingWhatLanguageDoYouSpeak;

  /// onboarding. Polish
  ///
  /// In en, this message translates to:
  /// **'Polish'**
  String get onboardingPolish;

  /// onboarding. Dutch
  ///
  /// In en, this message translates to:
  /// **'Dutch'**
  String get onboardingDutch;

  /// onboarding. Turkish
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get onboardingTurkish;

  /// onboarding. Russian
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get onboardingRussian;

  /// onboarding. Hindi
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get onboardingHindi;

  /// onboarding. Korean
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get onboardingKorean;

  /// onboarding. Japanese
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get onboardingJapanese;

  /// onboarding. Chinese
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get onboardingChinese;

  /// onboarding. Italian
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get onboardingItalian;

  /// onboarding. German
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get onboardingGerman;

  /// onboarding. Berber
  ///
  /// In en, this message translates to:
  /// **'Berber'**
  String get onboardingBerber;

  /// onboarding. Arabic
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get onboardingArabic;

  /// onboarding. Sango
  ///
  /// In en, this message translates to:
  /// **'Sango'**
  String get onboardingSango;

  /// onboarding. Kongo
  ///
  /// In en, this message translates to:
  /// **'Kongo'**
  String get onboardingKongo;

  /// onboarding. Lingala
  ///
  /// In en, this message translates to:
  /// **'Lingala'**
  String get onboardingLingala;

  /// onboarding. Chichewa
  ///
  /// In en, this message translates to:
  /// **'Chichewa'**
  String get onboardingChichewa;

  /// onboarding. Ndebele
  ///
  /// In en, this message translates to:
  /// **'Ndebele'**
  String get onboardingNdebele;

  /// onboarding. Swati
  ///
  /// In en, this message translates to:
  /// **'Swati'**
  String get onboardingSwati;

  /// onboarding. Tsonga
  ///
  /// In en, this message translates to:
  /// **'Tsonga'**
  String get onboardingTsonga;

  /// onboarding. Venda
  ///
  /// In en, this message translates to:
  /// **'Venda'**
  String get onboardingVenda;

  /// onboarding. Setswana
  ///
  /// In en, this message translates to:
  /// **'Setswana'**
  String get onboardingSetswana;

  /// onboarding. Sesotho
  ///
  /// In en, this message translates to:
  /// **'Sesotho'**
  String get onboardingSesotho;

  /// onboarding. Afrikaans
  ///
  /// In en, this message translates to:
  /// **'Afrikaans'**
  String get onboardingAfrikaans;

  /// onboarding. Somali
  ///
  /// In en, this message translates to:
  /// **'Somali'**
  String get onboardingSomali;

  /// onboarding. Oromo
  ///
  /// In en, this message translates to:
  /// **'Oromo'**
  String get onboardingOromo;

  /// onboarding. Tigrinya
  ///
  /// In en, this message translates to:
  /// **'Tigrinya'**
  String get onboardingTigrinya;

  /// onboarding. Amharic
  ///
  /// In en, this message translates to:
  /// **'Amharic'**
  String get onboardingAmharic;

  /// onboarding. Kirundi
  ///
  /// In en, this message translates to:
  /// **'Kirundi'**
  String get onboardingKirundi;

  /// onboarding. Kinyarwanda
  ///
  /// In en, this message translates to:
  /// **'Kinyarwanda'**
  String get onboardingKinyarwanda;

  /// onboarding. Luganda
  ///
  /// In en, this message translates to:
  /// **'Luganda'**
  String get onboardingLuganda;

  /// onboarding. Luo
  ///
  /// In en, this message translates to:
  /// **'Luo'**
  String get onboardingLuo;

  /// onboarding. Kikuyu
  ///
  /// In en, this message translates to:
  /// **'Kikuyu'**
  String get onboardingKikuyu;

  /// onboarding. Fon
  ///
  /// In en, this message translates to:
  /// **'Fon'**
  String get onboardingFon;

  /// onboarding. Ewe
  ///
  /// In en, this message translates to:
  /// **'Ewe'**
  String get onboardingEwe;

  /// onboarding. Akan
  ///
  /// In en, this message translates to:
  /// **'Akan'**
  String get onboardingAkan;

  /// onboarding. Bambara
  ///
  /// In en, this message translates to:
  /// **'Bambara'**
  String get onboardingBambara;

  /// onboarding. Fulfulde
  ///
  /// In en, this message translates to:
  /// **'Fulfulde'**
  String get onboardingFulfulde;

  /// onboarding. Twi
  ///
  /// In en, this message translates to:
  /// **'Twi'**
  String get onboardingTwi;

  /// onboarding. Wolof
  ///
  /// In en, this message translates to:
  /// **'Wolof'**
  String get onboardingWolof;

  /// onboarding. Nigerian Pidgin
  ///
  /// In en, this message translates to:
  /// **'Nigerian Pidgin'**
  String get onboardingNigerianPidgin;

  /// onboarding. Spanish
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get onboardingSpanish;

  /// onboarding. Portuguese
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get onboardingPortuguese;

  /// onboarding. French
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get onboardingFrench;

  /// onboarding. English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get onboardingEnglish;

  /// onboarding. Take Test
  ///
  /// In en, this message translates to:
  /// **'Take Test'**
  String get onboardingTakeTest;

  /// onboarding. Skip
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// onboarding. Would you like to take a placement test to assess your current level in {learnin
  ///
  /// In en, this message translates to:
  /// **'Would you like to take a placement test to assess your current level in {learningLanguage}? You can skip this and take it later.'**
  String onboardingWouldYouLikeToTakeA(String learningLanguage);

  /// onboarding. Take Placement Test?
  ///
  /// In en, this message translates to:
  /// **'Take Placement Test?'**
  String get onboardingTakePlacementTest;

  /// onboarding. {progressPercent}%
  ///
  /// In en, this message translates to:
  /// **'{progressPercent}%'**
  String onboardingProgresspercent(String progressPercent);

  /// onboarding. Step {value} of {totalSteps}
  ///
  /// In en, this message translates to:
  /// **'Step {value} of {totalSteps}'**
  String onboardingStepValueOfTotalsteps(String value, String totalSteps);

  /// onboarding. Skip onboarding
  ///
  /// In en, this message translates to:
  /// **'Skip onboarding'**
  String get onboardingSkipOnboarding;

  /// onboarding. Onboarding
  ///
  /// In en, this message translates to:
  /// **'Onboarding'**
  String get onboardingOnboarding;

  /// onboarding. Go back to previous step
  ///
  /// In en, this message translates to:
  /// **'Go back to previous step'**
  String get onboardingGoBackToPreviousStep;

  /// onboarding. Onboarding progress. Step {value} of {totalSteps}. {progressPercent} percent com
  ///
  /// In en, this message translates to:
  /// **'Onboarding progress. Step {value} of {totalSteps}. {progressPercent} percent complete.'**
  String onboardingOnboardingProgressStepValueOfTotalstep(
    String value,
    String totalSteps,
    String progressPercent,
  );

  /// onboarding. Skip test
  ///
  /// In en, this message translates to:
  /// **'Skip test'**
  String get onboardingSkipTest;

  /// onboarding. Question {value} of {totalQuestions}
  ///
  /// In en, this message translates to:
  /// **'Question {value} of {totalQuestions}'**
  String onboardingQuestionValueOfTotalquestions(
    String value,
    String totalQuestions,
  );

  /// onboarding. Skip for now (start as beginner)
  ///
  /// In en, this message translates to:
  /// **'Skip for now (start as beginner)'**
  String get onboardingSkipForNowStartAsBeginner;

  /// onboarding. Start Assessment
  ///
  /// In en, this message translates to:
  /// **'Start Assessment'**
  String get onboardingStartAssessment;

  /// onboarding. Answer 3 quick questions to help us personalize your learning journey.
  ///
  /// In en, this message translates to:
  /// **'Answer 3 quick questions to help us personalize your learning journey.'**
  String get onboardingAnswer3QuickQuestionsToHelp;

  /// onboarding. Let us see where you stand, traveler.
  ///
  /// In en, this message translates to:
  /// **'Let us see where you stand, traveler.'**
  String get onboardingLetUsSeeWhereYouStand;

  /// onboarding. Understand complex discussions
  ///
  /// In en, this message translates to:
  /// **'Understand complex discussions'**
  String get onboardingUnderstandComplexDiscussions;

  /// onboarding. Understand most everyday conversations
  ///
  /// In en, this message translates to:
  /// **'Understand most everyday conversations'**
  String get onboardingUnderstandMostEverydayConversations;

  /// onboarding. Understand short, simple conversations
  ///
  /// In en, this message translates to:
  /// **'Understand short, simple conversations'**
  String get onboardingUnderstandShortSimpleConversations;

  /// onboarding. Understand greetings and simple words
  ///
  /// In en, this message translates to:
  /// **'Understand greetings and simple words'**
  String get onboardingUnderstandGreetingsAndSimpleWords;

  /// onboarding. Cannot understand anything
  ///
  /// In en, this message translates to:
  /// **'Cannot understand anything'**
  String get onboardingCannotUnderstandAnything;

  /// onboarding. How confident are you in understanding spoken African languages?
  ///
  /// In en, this message translates to:
  /// **'How confident are you in understanding spoken African languages?'**
  String get onboardingHowConfidentAreYouInUnderstanding;

  /// onboarding. I can read fluently
  ///
  /// In en, this message translates to:
  /// **'I can read fluently'**
  String get onboardingICanReadFluently;

  /// onboarding. I can read sentences
  ///
  /// In en, this message translates to:
  /// **'I can read sentences'**
  String get onboardingICanReadSentences;

  /// onboarding. I can read simple words
  ///
  /// In en, this message translates to:
  /// **'I can read simple words'**
  String get onboardingICanReadSimpleWords;

  /// onboarding. I can recognize some letters/characters
  ///
  /// In en, this message translates to:
  /// **'I can recognize some letters/characters'**
  String get onboardingICanRecognizeSomeLettersCharacters;

  /// onboarding. Not at all
  ///
  /// In en, this message translates to:
  /// **'Not at all'**
  String get onboardingNotAtAll;

  /// onboarding. Can you read or write in the African language you want to learn?
  ///
  /// In en, this message translates to:
  /// **'Can you read or write in the African language you want to learn?'**
  String get onboardingCanYouReadOrWriteIn;

  /// onboarding. Advanced - speak fluently
  ///
  /// In en, this message translates to:
  /// **'Advanced - speak fluently'**
  String get onboardingAdvancedSpeakFluently;

  /// onboarding. Intermediate - can hold conversations
  ///
  /// In en, this message translates to:
  /// **'Intermediate - can hold conversations'**
  String get onboardingIntermediateCanHoldConversations;

  /// onboarding. Basic - can introduce myself
  ///
  /// In en, this message translates to:
  /// **'Basic - can introduce myself'**
  String get onboardingBasicCanIntroduceMyself;

  /// onboarding. Some exposure - know a few words
  ///
  /// In en, this message translates to:
  /// **'Some exposure - know a few words'**
  String get onboardingSomeExposureKnowAFewWords;

  /// onboarding. Complete beginner - never learned one
  ///
  /// In en, this message translates to:
  /// **'Complete beginner - never learned one'**
  String get onboardingCompleteBeginnerNeverLearnedOne;

  /// onboarding. How would you describe your familiarity with African languages?
  ///
  /// In en, this message translates to:
  /// **'How would you describe your familiarity with African languages?'**
  String get onboardingHowWouldYouDescribeYourFamiliarity;

  /// onboarding. Next
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// onboarding. Enter your username
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get onboardingEnterYourUsername;

  /// onboarding. A learner without a name is a drum without a rhythm!
  /// Tell us what you wish to be
  ///
  /// In en, this message translates to:
  /// **'A learner without a name is a drum without a rhythm!\nTell us what you wish to be called.'**
  String get onboardingALearnerWithoutANameIs;

  /// onboarding. Build your clan.
  ///
  /// In en, this message translates to:
  /// **'Build your clan.'**
  String get onboardingBuildYourClan;

  /// onboarding. I am the Healer.
  /// Let me make your journey smooth.
  ///
  /// In en, this message translates to:
  /// **'I am the Healer.\nLet me make your journey smooth.'**
  String get onboardingIAmTheHealerLetMe;

  /// onboarding. Gamification
  ///
  /// In en, this message translates to:
  /// **'Gamification'**
  String get onboardingGamification;

  /// onboarding. Tone Preference
  ///
  /// In en, this message translates to:
  /// **'Tone Preference'**
  String get onboardingTonePreference;

  /// onboarding. I am Amina the Griot.
  /// How shall I speak to you?
  ///
  /// In en, this message translates to:
  /// **'I am Amina the Griot.\nHow shall I speak to you?'**
  String get onboardingIAmAminaTheGriotHow;

  /// onboarding. Choose your path.
  ///
  /// In en, this message translates to:
  /// **'Choose your path.'**
  String get onboardingChooseYourPath;

  /// onboarding. Brain Training
  ///
  /// In en, this message translates to:
  /// **'Brain Training'**
  String get onboardingBrainTraining;

  /// onboarding. Confidence
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get onboardingConfidence;

  /// onboarding. Academic
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get onboardingAcademic;

  /// onboarding. Business
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get onboardingBusiness;

  /// onboarding. Heritage
  ///
  /// In en, this message translates to:
  /// **'Heritage'**
  String get onboardingHeritage;

  /// onboarding. Travel
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get onboardingTravel;

  /// onboarding. I am Zawadi, keeper of time.
  /// When shall we train your tongue?
  ///
  /// In en, this message translates to:
  /// **'I am Zawadi, keeper of time.\nWhen shall we train your tongue?'**
  String get onboardingIAmZawadiKeeperOfTime;

  /// onboarding. I am Nuru the Rhythm Master.
  /// Tap the drum that sings to your spirit.
  ///
  /// In en, this message translates to:
  /// **'I am Nuru the Rhythm Master.\nTap the drum that sings to your spirit.'**
  String get onboardingIAmNuruTheRhythmMaster;

  /// onboarding. What's your level?
  ///
  /// In en, this message translates to:
  /// **'What\'s your level?'**
  String get onboardingWhatSYourLevel;

  /// onboarding. Select Language
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get onboardingSelectLanguage;

  /// onboarding. I am Adisa, the Weaver.
  /// Choose the threads of your voice.
  ///
  /// In en, this message translates to:
  /// **'I am Adisa, the Weaver.\nChoose the threads of your voice.'**
  String get onboardingIAmAdisaTheWeaverChoose;

  /// onboarding. Tell me: who are you?
  ///
  /// In en, this message translates to:
  /// **'Tell me: who are you?'**
  String get onboardingTellMeWhoAreYou;

  /// onboarding. Welcome, traveler. I am Pa LingAfriq,
  /// keeper of the village memory.
  ///
  /// In en, this message translates to:
  /// **'Welcome, traveler. I am Pa LingAfriq,\nkeeper of the village memory.'**
  String get onboardingWelcomeTravelerIAmPaLingafriq;

  /// onboarding. Begin Journey
  ///
  /// In en, this message translates to:
  /// **'Begin Journey'**
  String get onboardingBeginJourney;

  /// onboarding. The Language Village
  /// Your journey begins here
  ///
  /// In en, this message translates to:
  /// **'The Language Village\nYour journey begins here'**
  String get onboardingTheLanguageVillageYourJourneyBegins;

  /// onboarding. Welcome to
  /// Kijiji cha Lugha
  ///
  /// In en, this message translates to:
  /// **'Welcome to\nKijiji cha Lugha'**
  String get onboardingWelcomeToKijijiChaLugha;

  /// onboarding. Loading...
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get onboardingLoading;

  /// onboarding. Already learning? Log in
  ///
  /// In en, this message translates to:
  /// **'Already learning? Log in'**
  String get onboardingAlreadyLearningLogIn;

  /// onboarding. Get Started
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// onboarding. Choose your path and unlock new opportunities
  ///
  /// In en, this message translates to:
  /// **'Choose your path and unlock new opportunities'**
  String get onboardingChooseYourPathAndUnlockNew;

  /// onboarding. Your Language Journey
  /// Starts Here!
  ///
  /// In en, this message translates to:
  /// **'Your Language Journey\nStarts Here!'**
  String get onboardingYourLanguageJourneyStartsHere;

  /// onboarding. Prioritize how your community really speaks
  ///
  /// In en, this message translates to:
  /// **'Prioritize how your community really speaks'**
  String get onboardingPrioritizeHowYourCommunityReallySpeaks;

  /// onboarding. Local Dialect & Heritage
  ///
  /// In en, this message translates to:
  /// **'Local Dialect & Heritage'**
  String get onboardingLocalDialectHeritage;

  /// onboarding. Prepare for studies and broaden knowledge
  ///
  /// In en, this message translates to:
  /// **'Prepare for studies and broaden knowledge'**
  String get onboardingPrepareForStudiesAndBroadenKnowledge;

  /// onboarding. Excel Academically
  ///
  /// In en, this message translates to:
  /// **'Excel Academically'**
  String get onboardingExcelAcademically;

  /// onboarding. Open doors to international opportunities
  ///
  /// In en, this message translates to:
  /// **'Open doors to international opportunities'**
  String get onboardingOpenDoorsToInternationalOpportunities;

  /// onboarding. Boost Your Career
  ///
  /// In en, this message translates to:
  /// **'Boost Your Career'**
  String get onboardingBoostYourCareer;

  /// onboarding. Discover the rich heritage of African languages
  ///
  /// In en, this message translates to:
  /// **'Discover the rich heritage of African languages'**
  String get onboardingDiscoverTheRichHeritageOfAfrican;

  /// onboarding. Explore Cultures
  ///
  /// In en, this message translates to:
  /// **'Explore Cultures'**
  String get onboardingExploreCultures;

  /// onboarding. Explore 54 countries, 2000+ languages,
  /// and connect with 1+ billion voices
  ///
  /// In en, this message translates to:
  /// **'Explore 54 countries, 2000+ languages,\nand connect with 1+ billion voices'**
  String get onboardingExplore54Countries2000LanguagesAnd;

  /// onboarding. Ready for a
  /// pan-African adventure?
  ///
  /// In en, this message translates to:
  /// **'Ready for a\npan-African adventure?'**
  String get onboardingReadyForAPanAfricanAdventure;

  /// onboarding. Learn a new language,
  /// the fun way
  ///
  /// In en, this message translates to:
  /// **'Learn a new language,\nthe fun way'**
  String get onboardingLearnANewLanguageTheFun;

  /// onboarding. Learn about history, traditions, and cultural expressions
  ///
  /// In en, this message translates to:
  /// **'Learn about history, traditions, and cultural expressions'**
  String get onboardingLearnAboutHistoryTraditionsAndCultural;

  /// onboarding. Connect with culture
  ///
  /// In en, this message translates to:
  /// **'Connect with culture'**
  String get onboardingConnectWithCulture;

  /// onboarding. Stay motivated with personalized challenges and daily goals
  ///
  /// In en, this message translates to:
  /// **'Stay motivated with personalized challenges and daily goals'**
  String get onboardingStayMotivatedWithPersonalizedChallenge;

  /// onboarding. Track your progress
  ///
  /// In en, this message translates to:
  /// **'Track your progress'**
  String get onboardingTrackYourProgress;

  /// onboarding. Fun, bite-sized lessons make learning addictive and effective
  ///
  /// In en, this message translates to:
  /// **'Fun, bite-sized lessons make learning addictive and effective'**
  String get onboardingFunBiteSizedLessonsMakeLearning;

  /// onboarding. Learn languages, play games
  ///
  /// In en, this message translates to:
  /// **'Learn languages, play games'**
  String get onboardingLearnLanguagesPlayGames;

  /// onboarding. Discover the beauty of African languages
  ///
  /// In en, this message translates to:
  /// **'Discover the beauty of African languages'**
  String get onboardingDiscoverTheBeautyOfAfricanLanguages;

  /// onboarding. Your journey to fluency
  /// starts now!
  ///
  /// In en, this message translates to:
  /// **'Your journey to fluency\nstarts now!'**
  String get onboardingYourJourneyToFluencyStartsNow;

  /// onboarding. What Do We Offer Uniqely
  ///
  /// In en, this message translates to:
  /// **'What Do We Offer Uniqely'**
  String get onboardingWhatDoWeOfferUniqely;

  /// onboarding. 54 countries, 2000+ languages, 1+ billion voices. One origin.
  ///
  /// In en, this message translates to:
  /// **'54 countries, 2000+ languages, 1+ billion voices. One origin. '**
  String get onboardingText54Countries2000Languages1Billion;

  /// onboarding. {value} / {value2}
  ///
  /// In en, this message translates to:
  /// **'{value} / {value2}'**
  String onboardingValueValue2(String value, String value2);

  /// onboarding. Placement Test
  ///
  /// In en, this message translates to:
  /// **'Placement Test'**
  String get onboardingPlacementTest;

  /// onboarding. Go Back
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get onboardingGoBack;

  /// onboarding. Please try again later.
  ///
  /// In en, this message translates to:
  /// **'Please try again later.'**
  String get onboardingPleaseTryAgainLater;

  /// onboarding. Placement questions are not available right now.
  ///
  /// In en, this message translates to:
  /// **'Placement questions are not available right now.'**
  String get onboardingPlacementQuestionsAreNotAvailableRight;

  /// onboarding. Loading placement test...
  ///
  /// In en, this message translates to:
  /// **'Loading placement test...'**
  String get onboardingLoadingPlacementTest;

  /// onboarding. Areas for Improvement
  ///
  /// In en, this message translates to:
  /// **'Areas for Improvement'**
  String get onboardingAreasForImprovement;

  /// onboarding. Your Proficiency Level
  ///
  /// In en, this message translates to:
  /// **'Your Proficiency Level'**
  String get onboardingYourProficiencyLevel;

  /// onboarding. Placement Test Complete!
  ///
  /// In en, this message translates to:
  /// **'Placement Test Complete!'**
  String get onboardingPlacementTestComplete;

  /// onboarding. Previous
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get onboardingPrevious;

  /// onboarding. Your Answer
  ///
  /// In en, this message translates to:
  /// **'Your Answer'**
  String get onboardingYourAnswer;

  /// onboarding. Selected
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get onboardingSelected;

  /// onboarding. Answer option: {option}{value}
  ///
  /// In en, this message translates to:
  /// **'Answer option: {option}{value}'**
  String onboardingAnswerOptionOptionValue(String option, String value);

  /// onboarding. Question {value} of {value2}
  ///
  /// In en, this message translates to:
  /// **'Question {value} of {value2}'**
  String onboardingQuestionValueOfValue2(String value, String value2);

  /// onboarding. {value} of {value2}
  ///
  /// In en, this message translates to:
  /// **'{value} of {value2}'**
  String onboardingValueOfValue2(String value, String value2);

  /// onboarding. Progress: question {value} of {value2}
  ///
  /// In en, this message translates to:
  /// **'Progress: question {value} of {value2}'**
  String onboardingProgressQuestionValueOfValue2(String value, String value2);

  /// onboarding. Loading test...
  ///
  /// In en, this message translates to:
  /// **'Loading test...'**
  String get onboardingLoadingTest;

  /// onboarding. Try Again
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get onboardingTryAgain;

  /// onboarding. Continue Without Test
  ///
  /// In en, this message translates to:
  /// **'Continue Without Test'**
  String get onboardingContinueWithoutTest;

  /// onboarding. We couldn't connect to the server to generate your placement test. You can conti
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t connect to the server to generate your placement test. You can continue without it and take it later from your profile.'**
  String get onboardingWeCouldnTConnectToThe;

  /// onboarding. Unable to Generate Placement Test
  ///
  /// In en, this message translates to:
  /// **'Unable to Generate Placement Test'**
  String get onboardingUnableToGeneratePlacementTest;

  /// onboarding. Generating your placement test...
  ///
  /// In en, this message translates to:
  /// **'Generating your placement test...'**
  String get onboardingGeneratingYourPlacementTest;

  /// onboarding. Please answer all questions
  ///
  /// In en, this message translates to:
  /// **'Please answer all questions'**
  String get onboardingPleaseAnswerAllQuestions;

  /// onboarding. Engage with native content
  ///
  /// In en, this message translates to:
  /// **'Engage with native content'**
  String get onboardingEngageWithNativeContent;

  /// onboarding. Focus on fluency and nuance
  ///
  /// In en, this message translates to:
  /// **'Focus on fluency and nuance'**
  String get onboardingFocusOnFluencyAndNuance;

  /// onboarding. Advanced lessons recommended
  ///
  /// In en, this message translates to:
  /// **'Advanced lessons recommended'**
  String get onboardingAdvancedLessonsRecommended;

  /// onboarding. Expand vocabulary in specific topics
  ///
  /// In en, this message translates to:
  /// **'Expand vocabulary in specific topics'**
  String get onboardingExpandVocabularyInSpecificTopics;

  /// onboarding. Practice conversation skills
  ///
  /// In en, this message translates to:
  /// **'Practice conversation skills'**
  String get onboardingPracticeConversationSkills;

  /// onboarding. Continue with intermediate content
  ///
  /// In en, this message translates to:
  /// **'Continue with intermediate content'**
  String get onboardingContinueWithIntermediateContent;

  /// onboarding. Practice pronunciation daily
  ///
  /// In en, this message translates to:
  /// **'Practice pronunciation daily'**
  String get onboardingPracticePronunciationDaily;

  /// onboarding. Focus on vocabulary building
  ///
  /// In en, this message translates to:
  /// **'Focus on vocabulary building'**
  String get onboardingFocusOnVocabularyBuilding;

  /// onboarding. Start with beginner lessons
  ///
  /// In en, this message translates to:
  /// **'Start with beginner lessons'**
  String get onboardingStartWithBeginnerLessons;

  /// onboarding. Start with the first lessons. A level waits until calibrated items are available
  ///
  /// In en, this message translates to:
  /// **'Start with the first lessons. A level waits until calibrated items are available.'**
  String get onboardingStartWithTheFirstLessonsA;

  /// onboarding. Some grammar concepts need review
  ///
  /// In en, this message translates to:
  /// **'Some grammar concepts need review'**
  String get onboardingSomeGrammarConceptsNeedReview;

  /// onboarding. Grammar fundamentals needed
  ///
  /// In en, this message translates to:
  /// **'Grammar fundamentals needed'**
  String get onboardingGrammarFundamentalsNeeded;

  /// onboarding. Need to build vocabulary
  ///
  /// In en, this message translates to:
  /// **'Need to build vocabulary'**
  String get onboardingNeedToBuildVocabulary;

  /// onboarding. Willingness to learn
  ///
  /// In en, this message translates to:
  /// **'Willingness to learn'**
  String get onboardingWillingnessToLearn;

  /// onboarding. Basic vocabulary knowledge
  ///
  /// In en, this message translates to:
  /// **'Basic vocabulary knowledge'**
  String get onboardingBasicVocabularyKnowledge;

  /// onboarding. Good understanding of basic grammar
  ///
  /// In en, this message translates to:
  /// **'Good understanding of basic grammar'**
  String get onboardingGoodUnderstandingOfBasicGrammar;

  /// onboarding. Strong vocabulary foundation
  ///
  /// In en, this message translates to:
  /// **'Strong vocabulary foundation'**
  String get onboardingStrongVocabularyFoundation;

  /// onboarding. A precise level needs more calibrated items
  ///
  /// In en, this message translates to:
  /// **'A precise level needs more calibrated items'**
  String get onboardingAPreciseLevelNeedsMoreCalibrated;

  /// onboarding. Keep learning. My parent will add it later
  ///
  /// In en, this message translates to:
  /// **'Keep learning. My parent will add it later'**
  String get onboardingKeepLearningMyParentWillAdd;

  /// onboarding. Parent's email
  ///
  /// In en, this message translates to:
  /// **'Parent\'s email'**
  String get onboardingParentSEmail;

  /// onboarding. A parent or guardian says yes before you chat or share. Add their email so they
  ///
  /// In en, this message translates to:
  /// **'A parent or guardian says yes before you chat or share. Add their email so they can approve your account.'**
  String get onboardingAParentOrGuardianSaysYes;

  /// onboarding. Ask a parent
  ///
  /// In en, this message translates to:
  /// **'Ask a parent'**
  String get onboardingAskAParent;

  /// onboarding. Your profile stays private, and adults cannot send you direct messages.
  ///
  /// In en, this message translates to:
  /// **'Your profile stays private, and adults cannot send you direct messages.'**
  String get onboardingYourProfileStaysPrivateAndAdults;

  /// onboarding. Type it instead
  ///
  /// In en, this message translates to:
  /// **'Type it instead'**
  String get onboardingTypeItInstead;

  /// onboarding. {value}
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String onboardingValue(String value);

  /// onboarding. Swipe up or down to change the year
  ///
  /// In en, this message translates to:
  /// **'Swipe up or down to change the year'**
  String get onboardingSwipeUpOrDownToChange;

  /// onboarding. Birth year
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get onboardingBirthYear;

  /// onboarding. Use the year wheel
  ///
  /// In en, this message translates to:
  /// **'Use the year wheel'**
  String get onboardingUseTheYearWheel;

  /// onboarding. For example {value}
  ///
  /// In en, this message translates to:
  /// **'For example {value}'**
  String onboardingForExampleValue(String value);

  /// onboarding. This helps us keep LingAfriq right for you. We only ask for the year.
  ///
  /// In en, this message translates to:
  /// **'This helps us keep LingAfriq right for you. We only ask for the year.'**
  String get onboardingThisHelpsUsKeepLingafriqRight;

  /// onboarding. {minutes} min
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String onboardingMinutesMin(String minutes);

  /// onboarding. You can change this any time in Settings.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time in Settings.'**
  String get onboardingYouCanChangeThisAnyTime;

  /// onboarding. How much time a day feels right?
  ///
  /// In en, this message translates to:
  /// **'How much time a day feels right?'**
  String get onboardingHowMuchTimeADayFeels;

  /// onboarding. For a trip or a big day soon
  ///
  /// In en, this message translates to:
  /// **'For a trip or a big day soon'**
  String get onboardingForATripOrABig;

  /// onboarding. Hold a short chat in weeks
  ///
  /// In en, this message translates to:
  /// **'Hold a short chat in weeks'**
  String get onboardingHoldAShortChatInWeeks;

  /// onboarding. A good daily start
  ///
  /// In en, this message translates to:
  /// **'A good daily start'**
  String get onboardingAGoodDailyStart;

  /// onboarding. A greeting a day
  ///
  /// In en, this message translates to:
  /// **'A greeting a day'**
  String get onboardingAGreetingADay;

  /// onboarding. Can't speak now
  ///
  /// In en, this message translates to:
  /// **'Can\'t speak now'**
  String get onboardingCanTSpeakNow;

  /// onboarding. I said it
  ///
  /// In en, this message translates to:
  /// **'I said it'**
  String get onboardingISaidIt;

  /// onboarding. Mark that you said {value}
  ///
  /// In en, this message translates to:
  /// **'Mark that you said {value}'**
  String onboardingMarkThatYouSaidValue(String value);

  /// onboarding. Say it with LingAI
  ///
  /// In en, this message translates to:
  /// **'Say it with LingAI'**
  String get onboardingSayItWithPolie;

  /// onboarding. Tap the greeting
  ///
  /// In en, this message translates to:
  /// **'Tap the greeting'**
  String get onboardingTapTheGreeting;

  /// onboarding. We could not play sound right now. You can still continue.
  ///
  /// In en, this message translates to:
  /// **'We could not play sound right now. You can still continue.'**
  String get onboardingWeCouldNotPlaySoundRight;

  /// onboarding. Play greeting
  ///
  /// In en, this message translates to:
  /// **'Play greeting'**
  String get onboardingPlayGreeting;

  /// onboarding. Audio unavailable
  ///
  /// In en, this message translates to:
  /// **'Audio unavailable'**
  String get onboardingAudioUnavailable;

  /// onboarding. Heard it
  ///
  /// In en, this message translates to:
  /// **'Heard it'**
  String get onboardingHeardIt;

  /// onboarding. Play greeting {value}
  ///
  /// In en, this message translates to:
  /// **'Play greeting {value}'**
  String onboardingPlayGreetingValue(String value);

  /// onboarding. Playing greeting
  ///
  /// In en, this message translates to:
  /// **'Playing greeting'**
  String get onboardingPlayingGreeting;

  /// onboarding. Greeting played
  ///
  /// In en, this message translates to:
  /// **'Greeting played'**
  String get onboardingGreetingPlayed;

  /// onboarding. Hear: {value}
  ///
  /// In en, this message translates to:
  /// **'Hear: {value}'**
  String onboardingHearValue(String value);

  /// onboarding. A 60-second taste of {value}. Hear, tap, say.
  ///
  /// In en, this message translates to:
  /// **'A 60-second taste of {value}. Hear, tap, say.'**
  String onboardingA60SecondTasteOfValue(String value);

  /// onboarding. Your first win
  ///
  /// In en, this message translates to:
  /// **'Your first win'**
  String get onboardingYourFirstWin;

  /// onboarding. Lesson done
  ///
  /// In en, this message translates to:
  /// **'Lesson done'**
  String get onboardingLessonDone;

  /// onboarding. New word
  ///
  /// In en, this message translates to:
  /// **'New word'**
  String get onboardingNewWord;

  /// onboarding. Celebrate progress, not perfection.
  ///
  /// In en, this message translates to:
  /// **'Celebrate progress, not perfection.'**
  String get onboardingCelebrateProgressNotPerfection;

  /// onboarding. You did it!
  ///
  /// In en, this message translates to:
  /// **'You did it!'**
  String get onboardingYouDidIt;

  /// onboarding. Keep going
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get onboardingKeepGoing;

  /// onboarding. Ina kwana
  ///
  /// In en, this message translates to:
  /// **'Ina kwana'**
  String get onboardingInaKwana;

  /// onboarding. {words} words in your basket
  ///
  /// In en, this message translates to:
  /// **'{words} words in your basket'**
  String onboardingWordsWordsInYourBasket(String words);

  /// onboarding. LingAI is keeping your seat in the village.
  ///
  /// In en, this message translates to:
  /// **'LingAI is keeping your seat in the village.'**
  String get onboardingPolieIsKeepingYourSeatIn;

  /// onboarding. Ẹ kú àbọ̀
  ///
  /// In en, this message translates to:
  /// **'Ẹ kú àbọ̀'**
  String get onboardingKB;

  /// onboarding. እንኳን ደህና መጡ
  ///
  /// In en, this message translates to:
  /// **'እንኳን ደህና መጡ'**
  String get onboardingText;

  /// onboarding. How far?
  ///
  /// In en, this message translates to:
  /// **'How far?'**
  String get onboardingHowFar;

  /// onboarding. Dalal ak jàmm
  ///
  /// In en, this message translates to:
  /// **'Dalal ak jàmm'**
  String get onboardingDalalAkJMm;

  /// onboarding. {value} · {value2}
  ///
  /// In en, this message translates to:
  /// **'{value} · {value2}'**
  String onboardingValueValue26468(String value, String value2);

  /// onboarding. Try a region, a script name, or clear the box.
  ///
  /// In en, this message translates to:
  /// **'Try a region, a script name, or clear the box.'**
  String get onboardingTryARegionAScriptName;

  /// onboarding. No languages match that search.
  ///
  /// In en, this message translates to:
  /// **'No languages match that search.'**
  String get onboardingNoLanguagesMatchThatSearch;

  /// onboarding. No languages match your search
  ///
  /// In en, this message translates to:
  /// **'No languages match your search'**
  String get onboardingNoLanguagesMatchYourSearch;

  /// onboarding. I speak
  ///
  /// In en, this message translates to:
  /// **'I speak'**
  String get onboardingISpeak;

  /// onboarding. What do you want to learn?
  ///
  /// In en, this message translates to:
  /// **'What do you want to learn?'**
  String get onboardingWhatDoYouWantToLearn;

  /// onboarding. North Africa
  ///
  /// In en, this message translates to:
  /// **'North Africa'**
  String get onboardingNorthAfrica;

  /// onboarding. ⵜⴰⵎⴰⵣⵉⵖⵜ
  ///
  /// In en, this message translates to:
  /// **'ⵜⴰⵎⴰⵣⵉⵖⵜ'**
  String get onboardingText526f;

  /// onboarding. Tamazight
  ///
  /// In en, this message translates to:
  /// **'Tamazight'**
  String get onboardingTamazight;

  /// onboarding. الدارجة
  ///
  /// In en, this message translates to:
  /// **'الدارجة'**
  String get onboardingTextd271;

  /// onboarding. Darija
  ///
  /// In en, this message translates to:
  /// **'Darija'**
  String get onboardingDarija;

  /// onboarding. Southern Africa
  ///
  /// In en, this message translates to:
  /// **'Southern Africa'**
  String get onboardingSouthernAfrica;

  /// onboarding. isiXhosa
  ///
  /// In en, this message translates to:
  /// **'isiXhosa'**
  String get onboardingIsixhosa;

  /// onboarding. isiZulu
  ///
  /// In en, this message translates to:
  /// **'isiZulu'**
  String get onboardingIsizulu;

  /// onboarding. East Africa
  ///
  /// In en, this message translates to:
  /// **'East Africa'**
  String get onboardingEastAfrica;

  /// onboarding. አማርኛ
  ///
  /// In en, this message translates to:
  /// **'አማርኛ'**
  String get onboardingText91cf;

  /// onboarding. Kiswahili
  ///
  /// In en, this message translates to:
  /// **'Kiswahili'**
  String get onboardingKiswahili;

  /// onboarding. West Africa
  ///
  /// In en, this message translates to:
  /// **'West Africa'**
  String get onboardingWestAfrica;

  /// onboarding. Naijá
  ///
  /// In en, this message translates to:
  /// **'Naijá'**
  String get onboardingNaij;

  /// onboarding. Asụsụ Igbo
  ///
  /// In en, this message translates to:
  /// **'Asụsụ Igbo'**
  String get onboardingAsSIgbo;

  /// onboarding. Èdè Yorùbá
  ///
  /// In en, this message translates to:
  /// **'Èdè Yorùbá'**
  String get onboardingDYorB;

  /// onboarding. العربية
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get onboardingText9970;

  /// onboarding. Português
  ///
  /// In en, this message translates to:
  /// **'Português'**
  String get onboardingPortuguS;

  /// onboarding. Français
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get onboardingFranAis;

  /// onboarding. Pick the style that feels most natural.
  ///
  /// In en, this message translates to:
  /// **'Pick the style that feels most natural.'**
  String get onboardingPickTheStyleThatFeelsMost;

  /// onboarding. Variety of methods
  ///
  /// In en, this message translates to:
  /// **'Variety of methods'**
  String get onboardingVarietyOfMethods;

  /// onboarding. Mixed
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get onboardingMixed;

  /// onboarding. Talk to learn
  ///
  /// In en, this message translates to:
  /// **'Talk to learn'**
  String get onboardingTalkToLearn;

  /// onboarding. Conversation
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get onboardingConversation;

  /// onboarding. Repetition & drills
  ///
  /// In en, this message translates to:
  /// **'Repetition & drills'**
  String get onboardingRepetitionDrills;

  /// onboarding. Practice
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get onboardingPractice;

  /// onboarding. Narrative learning
  ///
  /// In en, this message translates to:
  /// **'Narrative learning'**
  String get onboardingNarrativeLearning;

  /// onboarding. Stories
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get onboardingStories;

  /// onboarding. See to remember
  ///
  /// In en, this message translates to:
  /// **'See to remember'**
  String get onboardingSeeToRemember;

  /// onboarding. Visual
  ///
  /// In en, this message translates to:
  /// **'Visual'**
  String get onboardingVisual;

  /// onboarding. Learn by ear
  ///
  /// In en, this message translates to:
  /// **'Learn by ear'**
  String get onboardingLearnByEar;

  /// onboarding. Listening
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get onboardingListening;

  /// onboarding. Ẹ káàárọ̀
  ///
  /// In en, this message translates to:
  /// **'Ẹ káàárọ̀'**
  String get onboardingKR;

  /// onboarding. Na gode
  ///
  /// In en, this message translates to:
  /// **'Na gode'**
  String get onboardingNaGode;

  /// onboarding. Quick check: tap each word you recognize.
  ///
  /// In en, this message translates to:
  /// **'Quick check: tap each word you recognize.'**
  String get onboardingQuickCheckTapEachWordYou;

  /// onboarding. Not sure? Take a 1‑minute check
  ///
  /// In en, this message translates to:
  /// **'Not sure? Take a 1‑minute check'**
  String get onboardingNotSureTakeA1Minute;

  /// onboarding. How much {langName} do you know?
  ///
  /// In en, this message translates to:
  /// **'How much {langName} do you know?'**
  String onboardingHowMuchLangnameDoYouKnow(String langName);

  /// onboarding. this language
  ///
  /// In en, this message translates to:
  /// **'this language'**
  String get onboardingThisLanguage;

  /// onboarding. I can hold a conversation
  ///
  /// In en, this message translates to:
  /// **'I can hold a conversation'**
  String get onboardingICanHoldAConversation;

  /// onboarding. I can talk about various topics
  ///
  /// In en, this message translates to:
  /// **'I can talk about various topics'**
  String get onboardingICanTalkAboutVariousTopics;

  /// onboarding. I know some common words
  ///
  /// In en, this message translates to:
  /// **'I know some common words'**
  String get onboardingIKnowSomeCommonWords;

  /// onboarding. I'm new
  ///
  /// In en, this message translates to:
  /// **'I\'m new'**
  String get onboardingIMNew;

  /// onboarding. Best time
  ///
  /// In en, this message translates to:
  /// **'Best time'**
  String get onboardingBestTime;

  /// onboarding. See the reminder below. Turn it on only if it helps you keep your streak. You pi
  ///
  /// In en, this message translates to:
  /// **'See the reminder below. Turn it on only if it helps you keep your streak. You pick the time.'**
  String get onboardingSeeTheReminderBelowTurnIt;

  /// onboarding. A soft nudge when it matters
  ///
  /// In en, this message translates to:
  /// **'A soft nudge when it matters'**
  String get onboardingASoftNudgeWhenItMatters;

  /// onboarding. Not now
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onboardingNotNow;

  /// onboarding. Turn on reminders
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get onboardingTurnOnReminders;

  /// onboarding. {dailyMinutes} minutes
  ///
  /// In en, this message translates to:
  /// **'{dailyMinutes} minutes'**
  String onboardingDailyminutesMinutes(String dailyMinutes);

  /// onboarding. 5 minutes
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get onboardingText5Minutes;

  /// onboarding. 8–10 PM
  ///
  /// In en, this message translates to:
  /// **'8–10 PM'**
  String get onboardingText810Pm;

  /// onboarding. Night
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get onboardingNight;

  /// onboarding. 5–7 PM
  ///
  /// In en, this message translates to:
  /// **'5–7 PM'**
  String get onboardingText57Pm;

  /// onboarding. Sunset
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get onboardingSunset;

  /// onboarding. 12–2 PM
  ///
  /// In en, this message translates to:
  /// **'12–2 PM'**
  String get onboardingText122Pm;

  /// onboarding. Midday
  ///
  /// In en, this message translates to:
  /// **'Midday'**
  String get onboardingMidday;

  /// onboarding. 6–9 AM
  ///
  /// In en, this message translates to:
  /// **'6–9 AM'**
  String get onboardingText69Am;

  /// onboarding. Sunrise
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get onboardingSunrise;

  /// onboarding. Preview: how you appear in the village, {shown}
  ///
  /// In en, this message translates to:
  /// **'Preview: how you appear in the village, {shown}'**
  String onboardingPreviewHowYouAppearInThe(String shown);

  /// onboarding. Your name
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get onboardingYourName;

  /// onboarding. We couldn't check that just now, but you can still continue
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check that just now, but you can still continue'**
  String get onboardingWeCouldnTCheckThatJust;

  /// onboarding. Only letters, numbers, and underscores, please
  ///
  /// In en, this message translates to:
  /// **'Only letters, numbers, and underscores, please'**
  String get onboardingOnlyLettersNumbersAndUnderscoresPlease;

  /// onboarding. Keep it to 30 characters or fewer
  ///
  /// In en, this message translates to:
  /// **'Keep it to 30 characters or fewer'**
  String get onboardingKeepItTo30CharactersOr;

  /// onboarding. Needs at least 3 characters
  ///
  /// In en, this message translates to:
  /// **'Needs at least 3 characters'**
  String get onboardingNeedsAtLeast3Characters;

  /// onboarding. Someone's already using that one, try another
  ///
  /// In en, this message translates to:
  /// **'Someone\'s already using that one, try another'**
  String get onboardingSomeoneSAlreadyUsingThatOne;

  /// onboarding. That name is yours
  ///
  /// In en, this message translates to:
  /// **'That name is yours'**
  String get onboardingThatNameIsYours;

  /// onboarding. Checking if that name is free…
  ///
  /// In en, this message translates to:
  /// **'Checking if that name is free…'**
  String get onboardingCheckingIfThatNameIsFree;

  /// onboarding. Use 3 to 30 letters, numbers, or underscores
  ///
  /// In en, this message translates to:
  /// **'Use 3 to 30 letters, numbers, or underscores'**
  String get onboardingUse3To30LettersNumbers;

  /// onboarding. Use the name {idea}
  ///
  /// In en, this message translates to:
  /// **'Use the name {idea}'**
  String onboardingUseTheNameIdea(String idea);

  /// onboarding. Ideas from your language
  ///
  /// In en, this message translates to:
  /// **'Ideas from your language'**
  String get onboardingIdeasFromYourLanguage;

  /// onboarding. Add a photo (optional)
  ///
  /// In en, this message translates to:
  /// **'Add a photo (optional)'**
  String get onboardingAddAPhotoOptional;

  /// onboarding. Add a profile photo, optional
  ///
  /// In en, this message translates to:
  /// **'Add a profile photo, optional'**
  String get onboardingAddAProfilePhotoOptional;

  /// onboarding. A learner without a name is a drum without a rhythm.
  ///
  /// In en, this message translates to:
  /// **'A learner without a name is a drum without a rhythm.'**
  String get onboardingALearnerWithoutANameIs56f4;

  /// onboarding. Pick a name
  ///
  /// In en, this message translates to:
  /// **'Pick a name'**
  String get onboardingPickAName;

  /// onboarding. Skip for now
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkipForNow;

  /// onboarding. Complete setup
  ///
  /// In en, this message translates to:
  /// **'Complete setup'**
  String get onboardingCompleteSetup;

  /// onboarding. Pick all that fit. Your first lessons follow your answer.
  ///
  /// In en, this message translates to:
  /// **'Pick all that fit. Your first lessons follow your answer.'**
  String get onboardingPickAllThatFitYourFirst;

  /// onboarding. Why are you learning {languageName}?
  ///
  /// In en, this message translates to:
  /// **'Why are you learning {languageName}?'**
  String onboardingWhyAreYouLearningLanguagename(String languageName);

  /// onboarding. Colleagues, clients and community
  ///
  /// In en, this message translates to:
  /// **'Colleagues, clients and community'**
  String get onboardingColleaguesClientsAndCommunity;

  /// onboarding. Markets, directions and small talk
  ///
  /// In en, this message translates to:
  /// **'Markets, directions and small talk'**
  String get onboardingMarketsDirectionsAndSmallTalk;

  /// onboarding. Proverbs, names, music and stories
  ///
  /// In en, this message translates to:
  /// **'Proverbs, names, music and stories'**
  String get onboardingProverbsNamesMusicAndStories;

  /// onboarding. Heritage and culture
  ///
  /// In en, this message translates to:
  /// **'Heritage and culture'**
  String get onboardingHeritageAndCulture;

  /// onboarding. Greet elders and keep up at gatherings
  ///
  /// In en, this message translates to:
  /// **'Greet elders and keep up at gatherings'**
  String get onboardingGreetEldersAndKeepUpAt;

  /// onboarding. Talk to family
  ///
  /// In en, this message translates to:
  /// **'Talk to family'**
  String get onboardingTalkToFamily;

  /// onboarding. Retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get onboardingRetry;

  /// onboarding. You're offline. Your answers are saved on this phone. Connect, then try again.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Your answers are saved on this phone. Connect, then try again.'**
  String get onboardingYouReOfflineYourAnswersAre;

  /// onboarding. Couldn't reach sign-in
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach sign-in'**
  String get onboardingCouldnTReachSignIn;

  /// onboarding. Error
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get onboardingError;

  /// onboarding. Saving your progress…
  ///
  /// In en, this message translates to:
  /// **'Saving your progress…'**
  String get onboardingSavingYourProgress;

  /// onboarding. I already have an account
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get onboardingIAlreadyHaveAnAccount;

  /// onboarding. Sign up with email
  ///
  /// In en, this message translates to:
  /// **'Sign up with email'**
  String get onboardingSignUpWithEmail;

  /// onboarding. Continue with Apple
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get onboardingContinueWithApple;

  /// onboarding. Continue with Google
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get onboardingContinueWithGoogle;

  /// onboarding. You finished your first lesson and learned {words}. An account keeps your progre
  ///
  /// In en, this message translates to:
  /// **'You finished your first lesson and learned {words}. An account keeps your progress safe if you change phones.'**
  String onboardingYouFinishedYourFirstLessonAnd(String words);

  /// onboarding. Save your progress?
  ///
  /// In en, this message translates to:
  /// **'Save your progress?'**
  String get onboardingSaveYourProgress;

  /// onboarding. Later. My answers stay on this phone
  ///
  /// In en, this message translates to:
  /// **'Later. My answers stay on this phone'**
  String get onboardingLaterMyAnswersStayOnThis;

  /// onboarding. {wordsLearned} words
  ///
  /// In en, this message translates to:
  /// **'{wordsLearned} words'**
  String onboardingWordslearnedWords(String wordsLearned);

  /// onboarding. You're offline. Keep going: your answers are saved on this phone and sync when y
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Keep going: your answers are saved on this phone and sync when you reconnect.'**
  String get onboardingYouReOfflineKeepGoingYour;

  /// onboarding. Double tap to choose
  ///
  /// In en, this message translates to:
  /// **'Double tap to choose'**
  String get onboardingDoubleTapToChoose;

  /// onboarding. Saving…
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get onboardingSaving;

  /// onboarding. How much game feel?
  ///
  /// In en, this message translates to:
  /// **'How much game feel?'**
  String get onboardingHowMuchGameFeel;

  /// onboarding. Pick the voice that feels like a good study buddy.
  ///
  /// In en, this message translates to:
  /// **'Pick the voice that feels like a good study buddy.'**
  String get onboardingPickTheVoiceThatFeelsLike;

  /// onboarding. How should LingAI sound?
  ///
  /// In en, this message translates to:
  /// **'How should LingAI sound?'**
  String get onboardingHowShouldPolieSound;

  /// onboarding. Just learning
  ///
  /// In en, this message translates to:
  /// **'Just learning'**
  String get onboardingJustLearning;

  /// onboarding. Minimal
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get onboardingMinimal;

  /// onboarding. Progress tracking
  ///
  /// In en, this message translates to:
  /// **'Progress tracking'**
  String get onboardingProgressTracking;

  /// onboarding. Moderate
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get onboardingModerate;

  /// onboarding. XP, badges, streaks
  ///
  /// In en, this message translates to:
  /// **'XP, badges, streaks'**
  String get onboardingXpBadgesStreaks;

  /// onboarding. Full
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get onboardingFull;

  /// onboarding. Warm & casual
  ///
  /// In en, this message translates to:
  /// **'Warm & casual'**
  String get onboardingWarmCasual;

  /// onboarding. Friendly
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get onboardingFriendly;

  /// onboarding. Direct & efficient
  ///
  /// In en, this message translates to:
  /// **'Direct & efficient'**
  String get onboardingDirectEfficient;

  /// onboarding. Focused
  ///
  /// In en, this message translates to:
  /// **'Focused'**
  String get onboardingFocused;

  /// onboarding. Supportive
  ///
  /// In en, this message translates to:
  /// **'Supportive'**
  String get onboardingSupportive;

  /// onboarding. Encouraging
  ///
  /// In en, this message translates to:
  /// **'Encouraging'**
  String get onboardingEncouraging;

  /// onboarding. Fun & light
  ///
  /// In en, this message translates to:
  /// **'Fun & light'**
  String get onboardingFunLight;

  /// onboarding. Playful
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get onboardingPlayful;

  /// onboarding. Get started
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted90e4;

  /// onboarding. Works offline · about 2 MB per unit
  ///
  /// In en, this message translates to:
  /// **'Works offline · about 2 MB per unit'**
  String get onboardingWorksOfflineAbout2MbPer;

  /// onboarding. Works offline, about 2 megabytes per unit
  ///
  /// In en, this message translates to:
  /// **'Works offline, about 2 megabytes per unit'**
  String get onboardingWorksOfflineAbout2MegabytesPer;

  /// onboarding. Short lessons with LingAI. Hear, tap, and say real phrases.
  ///
  /// In en, this message translates to:
  /// **'Short lessons with LingAI. Hear, tap, and say real phrases.'**
  String get onboardingShortLessonsWithPolieHearTap;

  /// onboarding. The language village that gets you speaking.
  ///
  /// In en, this message translates to:
  /// **'The language village that gets you speaking.'**
  String get onboardingTheLanguageVillageThatGetsYou;

  /// onboarding. LingAfriq
  ///
  /// In en, this message translates to:
  /// **'LingAfriq'**
  String get onboardingLingafriq;

  /// onboarding. Welcome to
  ///
  /// In en, this message translates to:
  /// **'Welcome to'**
  String get onboardingWelcomeTo;

  /// onboarding. Ẹ kú àbọ̀ · Sannu · Nnọọ · Karibu · Akwaaba
  ///
  /// In en, this message translates to:
  /// **'Ẹ kú àbọ̀ · Sannu · Nnọọ · Karibu · Akwaaba'**
  String get onboardingKBSannuNnKaribuAkwaaba;

  /// onboarding. LingAI greets you: welcome, in Yoruba, Hausa, Igbo, Swahili and Twi.
  ///
  /// In en, this message translates to:
  /// **'LingAI greets you: welcome, in Yoruba, Hausa, Igbo, Swahili and Twi.'**
  String get onboardingPolieGreetsYouWelcomeInYoruba;

  /// onboarding. LingAfriq. Speak African languages with confidence. Learn with LingAI. Works offl
  ///
  /// In en, this message translates to:
  /// **'LingAfriq. Speak African languages with confidence. Learn with LingAI. Works offline.'**
  String get onboardingLingafriqSpeakAfricanLanguagesWithConf;

  /// onboarding. Step {value} of {total}
  ///
  /// In en, this message translates to:
  /// **'Step {value} of {total}'**
  String onboardingStepValueOfTotal(String value, String total);

  /// onboarding. Onboarding progress
  ///
  /// In en, this message translates to:
  /// **'Onboarding progress'**
  String get onboardingOnboardingProgress;

  /// onboarding. Go back to the previous step
  ///
  /// In en, this message translates to:
  /// **'Go back to the previous step'**
  String get onboardingGoBackToThePreviousStep;

  /// onboarding. Take the test
  ///
  /// In en, this message translates to:
  /// **'Take the test'**
  String get onboardingTakeTheTest;

  /// onboarding. Maybe later
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get onboardingMaybeLater;

  /// onboarding. We'll ask a few short questions to find your starting level in {learningLanguage
  ///
  /// In en, this message translates to:
  /// **'We\'ll ask a few short questions to find your starting level in {learningLanguage}. You can always take it later from your profile.'**
  String onboardingWeLlAskAFewShort(String learningLanguage);

  /// onboarding. Take a quick placement test?
  ///
  /// In en, this message translates to:
  /// **'Take a quick placement test?'**
  String get onboardingTakeAQuickPlacementTest;

  /// onboarding. You're offline right now, but we've saved your answers and will sync them the mo
  ///
  /// In en, this message translates to:
  /// **'You\'re offline right now, but we\'ve saved your answers and will sync them the moment you reconnect.'**
  String get onboardingYouReOfflineRightNowBut;

  /// onboarding. Ẹ kú àárọ̀! 5 minutes of Yoruba?
  ///
  /// In en, this message translates to:
  /// **'Ẹ kú àárọ̀! 5 minutes of Yoruba?'**
  String get onboardingKR5MinutesOfYoruba;

  /// onboarding. Báwo, Hello
  ///
  /// In en, this message translates to:
  /// **'Báwo, Hello'**
  String get onboardingBWoHello;

  /// onboarding. Báwo ni
  ///
  /// In en, this message translates to:
  /// **'Báwo ni'**
  String get onboardingBWoNi;

  /// onboarding. Sawubona! 5 minutes of Zulu?
  ///
  /// In en, this message translates to:
  /// **'Sawubona! 5 minutes of Zulu?'**
  String get onboardingSawubona5MinutesOfZulu;

  /// onboarding. Sawubona, Hello
  ///
  /// In en, this message translates to:
  /// **'Sawubona, Hello'**
  String get onboardingSawubonaHello;

  /// onboarding. ሰላም! 5 minutes of Amharic?
  ///
  /// In en, this message translates to:
  /// **'ሰላም! 5 minutes of Amharic?'**
  String get onboardingText5MinutesOfAmharic;

  /// onboarding. ሰላም, Hello
  ///
  /// In en, this message translates to:
  /// **'ሰላም, Hello'**
  String get onboardingHello;

  /// onboarding. Habari! 5 minutes of Swahili?
  ///
  /// In en, this message translates to:
  /// **'Habari! 5 minutes of Swahili?'**
  String get onboardingHabari5MinutesOfSwahili;

  /// onboarding. Habari, Hello
  ///
  /// In en, this message translates to:
  /// **'Habari, Hello'**
  String get onboardingHabariHello;

  /// onboarding. Ndewo! 5 minutes of Igbo?
  ///
  /// In en, this message translates to:
  /// **'Ndewo! 5 minutes of Igbo?'**
  String get onboardingNdewo5MinutesOfIgbo;

  /// onboarding. Ndewo, Hello
  ///
  /// In en, this message translates to:
  /// **'Ndewo, Hello'**
  String get onboardingNdewoHello;

  /// onboarding. Sannu! 5 minutes of Hausa?
  ///
  /// In en, this message translates to:
  /// **'Sannu! 5 minutes of Hausa?'**
  String get onboardingSannu5MinutesOfHausa;

  /// onboarding. Sannu, Hello
  ///
  /// In en, this message translates to:
  /// **'Sannu, Hello'**
  String get onboardingSannuHello;

  /// onboarding. The ancestors smile upon your dedication.
  ///
  /// In en, this message translates to:
  /// **'The ancestors smile upon your dedication.'**
  String get onboardingTheAncestorsSmileUponYourDedication;

  /// onboarding. May your journey be filled with discovery.
  ///
  /// In en, this message translates to:
  /// **'May your journey be filled with discovery.'**
  String get onboardingMayYourJourneyBeFilledWith;

  /// onboarding. Village Elder
  ///
  /// In en, this message translates to:
  /// **'Village Elder'**
  String get onboardingVillageElder;

  /// onboarding. Pa LingAfriq
  ///
  /// In en, this message translates to:
  /// **'Pa LingAfriq'**
  String get onboardingPaLingafriq;

  /// onboarding. Choose wisely — it will be known across the village.
  ///
  /// In en, this message translates to:
  /// **'Choose wisely — it will be known across the village.'**
  String get onboardingChooseWiselyItWillBeKnown;

  /// onboarding. Every villager must have a name.
  ///
  /// In en, this message translates to:
  /// **'Every villager must have a name.'**
  String get onboardingEveryVillagerMustHaveAName;

  /// onboarding. Now it is time for your naming ceremony.
  ///
  /// In en, this message translates to:
  /// **'Now it is time for your naming ceremony.'**
  String get onboardingNowItIsTimeForYour;

  /// onboarding. How does your spirit best receive knowledge?
  ///
  /// In en, this message translates to:
  /// **'How does your spirit best receive knowledge?'**
  String get onboardingHowDoesYourSpiritBestReceive;

  /// onboarding. Each soul dances differently to the rhythm of words.
  ///
  /// In en, this message translates to:
  /// **'Each soul dances differently to the rhythm of words.'**
  String get onboardingEachSoulDancesDifferentlyToThe;

  /// onboarding. Language is music, traveler!
  ///
  /// In en, this message translates to:
  /// **'Language is music, traveler!'**
  String get onboardingLanguageIsMusicTraveler;

  /// onboarding. The Rhythm Master
  ///
  /// In en, this message translates to:
  /// **'The Rhythm Master'**
  String get onboardingTheRhythmMaster;

  /// onboarding. For in every word lies the wisdom of generations.
  ///
  /// In en, this message translates to:
  /// **'For in every word lies the wisdom of generations.'**
  String get onboardingForInEveryWordLiesThe;

  /// onboarding. Let me tell you the story of our languages...
  ///
  /// In en, this message translates to:
  /// **'Let me tell you the story of our languages...'**
  String get onboardingLetMeTellYouTheStory;

  /// onboarding. Ah, a new student! I am Amara, the griot.
  ///
  /// In en, this message translates to:
  /// **'Ah, a new student! I am Amara, the griot.'**
  String get onboardingAhANewStudentIAm;

  /// onboarding. The Griot
  ///
  /// In en, this message translates to:
  /// **'The Griot'**
  String get onboardingTheGriot;

  /// onboarding. How much time can you dedicate each day?
  ///
  /// In en, this message translates to:
  /// **'How much time can you dedicate each day?'**
  String get onboardingHowMuchTimeCanYouDedicate;

  /// onboarding. Consistency is the heartbeat of learning.
  ///
  /// In en, this message translates to:
  /// **'Consistency is the heartbeat of learning.'**
  String get onboardingConsistencyIsTheHeartbeatOfLearning;

  /// onboarding. I am Kofi, keeper of time and rhythm.
  ///
  /// In en, this message translates to:
  /// **'I am Kofi, keeper of time and rhythm.'**
  String get onboardingIAmKofiKeeperOfTime;

  /// onboarding. The Timekeeper
  ///
  /// In en, this message translates to:
  /// **'The Timekeeper'**
  String get onboardingTheTimekeeper;

  /// onboarding. What brings you to learn this beautiful language?
  ///
  /// In en, this message translates to:
  /// **'What brings you to learn this beautiful language?'**
  String get onboardingWhatBringsYouToLearnThis;

  /// onboarding. Every great journey needs a destination.
  ///
  /// In en, this message translates to:
  /// **'Every great journey needs a destination.'**
  String get onboardingEveryGreatJourneyNeedsADestination;

  /// onboarding. Greetings, traveler! I am Zuri, your pathfinder.
  ///
  /// In en, this message translates to:
  /// **'Greetings, traveler! I am Zuri, your pathfinder.'**
  String get onboardingGreetingsTravelerIAmZuriYour;

  /// onboarding. The Pathfinder
  ///
  /// In en, this message translates to:
  /// **'The Pathfinder'**
  String get onboardingThePathfinder;

  /// onboarding. Which thread shall we weave into your story?
  ///
  /// In en, this message translates to:
  /// **'Which thread shall we weave into your story?'**
  String get onboardingWhichThreadShallWeWeaveInto;

  /// onboarding. Each language is a thread in the tapestry of Africa.
  ///
  /// In en, this message translates to:
  /// **'Each language is a thread in the tapestry of Africa.'**
  String get onboardingEachLanguageIsAThreadIn;

  /// onboarding. I am Adisa, weaver of words and keeper of tongues.
  ///
  /// In en, this message translates to:
  /// **'I am Adisa, weaver of words and keeper of tongues.'**
  String get onboardingIAmAdisaWeaverOfWords;

  /// onboarding. The Weaver
  ///
  /// In en, this message translates to:
  /// **'The Weaver'**
  String get onboardingTheWeaver;

  /// onboarding. Your journey to connect with your roots begins here.
  ///
  /// In en, this message translates to:
  /// **'Your journey to connect with your roots begins here.'**
  String get onboardingYourJourneyToConnectWithYour;

  /// onboarding. I am Pa LingAfriq, guardian of our ancestral tongues.
  ///
  /// In en, this message translates to:
  /// **'I am Pa LingAfriq, guardian of our ancestral tongues.'**
  String get onboardingIAmPaLingafriqGuardianOf;

  /// onboarding. Welcome, young one, to our village of languages.
  ///
  /// In en, this message translates to:
  /// **'Welcome, young one, to our village of languages.'**
  String get onboardingWelcomeYoungOneToOurVillage;

  /// shell. Logout
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get shellLogout;

  /// shell. Cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get shellCancel;

  /// shell. Are you sure you want to logout?
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get shellAreYouSureYouWantTo;

  /// shell. Switch between light and dark theme
  ///
  /// In en, this message translates to:
  /// **'Switch between light and dark theme'**
  String get shellSwitchBetweenLightAndDarkTheme;

  /// shell. Dark Mode
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get shellDarkMode;

  /// shell. Friend Quests
  ///
  /// In en, this message translates to:
  /// **'Friend Quests'**
  String get shellFriendQuests;

  /// shell. Social Hub
  ///
  /// In en, this message translates to:
  /// **'Social Hub'**
  String get shellSocialHub;

  /// shell. Micro-mentor reports
  ///
  /// In en, this message translates to:
  /// **'Micro-mentor reports'**
  String get shellMicroMentorReports;

  /// shell. Persona Missions
  ///
  /// In en, this message translates to:
  /// **'Persona Missions'**
  String get shellPersonaMissions;

  /// shell. Historical Personas
  ///
  /// In en, this message translates to:
  /// **'Historical Personas'**
  String get shellHistoricalPersonas;

  /// shell. My Tribes
  ///
  /// In en, this message translates to:
  /// **'My Tribes'**
  String get shellMyTribes;

  /// shell. Language Villages
  ///
  /// In en, this message translates to:
  /// **'Language Villages'**
  String get shellLanguageVillages;

  /// shell. Private Chat
  ///
  /// In en, this message translates to:
  /// **'Private Chat'**
  String get shellPrivateChat;

  /// shell. Community Feed
  ///
  /// In en, this message translates to:
  /// **'Community Feed'**
  String get shellCommunityFeed;

  /// shell. Global Chat
  ///
  /// In en, this message translates to:
  /// **'Global Chat'**
  String get shellGlobalChat;

  /// shell. Create Content
  ///
  /// In en, this message translates to:
  /// **'Create Content'**
  String get shellCreateContent;

  /// shell. Live translate
  ///
  /// In en, this message translates to:
  /// **'Live translate'**
  String get shellLiveTranslate;

  /// shell. Point & Say
  ///
  /// In en, this message translates to:
  /// **'Point & Say'**
  String get shellPointSay;

  /// shell. Import Media
  ///
  /// In en, this message translates to:
  /// **'Import Media'**
  String get shellImportMedia;

  /// shell. Cultural Magazine
  ///
  /// In en, this message translates to:
  /// **'Cultural Magazine'**
  String get shellCulturalMagazine;

  /// shell. Cultural Hub
  ///
  /// In en, this message translates to:
  /// **'Cultural Hub'**
  String get shellCulturalHub;

  /// shell. Add words in Vocabulary Builder to start flashcard review.
  ///
  /// In en, this message translates to:
  /// **'Add words in Vocabulary Builder to start flashcard review.'**
  String get shellAddWordsInVocabularyBuilderTo;

  /// shell. Please select a language first
  ///
  /// In en, this message translates to:
  /// **'Please select a language first'**
  String get shellPleaseSelectALanguageFirst;

  /// shell. Flashcard Review
  ///
  /// In en, this message translates to:
  /// **'Flashcard Review'**
  String get shellFlashcardReview;

  /// shell. Writing Practice
  ///
  /// In en, this message translates to:
  /// **'Writing Practice'**
  String get shellWritingPractice;

  /// shell. Listening Practice
  ///
  /// In en, this message translates to:
  /// **'Listening Practice'**
  String get shellListeningPractice;

  /// shell. Conversation Scenarios
  ///
  /// In en, this message translates to:
  /// **'Conversation Scenarios'**
  String get shellConversationScenarios;

  /// shell. Vocabulary Builder
  ///
  /// In en, this message translates to:
  /// **'Vocabulary Builder'**
  String get shellVocabularyBuilder;

  /// shell. Learning Path
  ///
  /// In en, this message translates to:
  /// **'Learning Path'**
  String get shellLearningPath;

  /// shell. Grammar Hub
  ///
  /// In en, this message translates to:
  /// **'Grammar Hub'**
  String get shellGrammarHub;

  /// shell. AI Chat
  ///
  /// In en, this message translates to:
  /// **'AI Chat'**
  String get shellAiChat;

  /// shell. Tutor Mode
  ///
  /// In en, this message translates to:
  /// **'Tutor Mode'**
  String get shellTutorMode;

  /// shell. Native content review
  ///
  /// In en, this message translates to:
  /// **'Native content review'**
  String get shellNativeContentReview;

  /// shell. Authentic Path (A1–C1)
  ///
  /// In en, this message translates to:
  /// **'Authentic Path (A1–C1)'**
  String get shellAuthenticPathA1C1;

  /// shell. Toggle Dark Mode
  ///
  /// In en, this message translates to:
  /// **'Toggle Dark Mode'**
  String get shellToggleDarkMode;

  /// shell. Dark mode {value}
  ///
  /// In en, this message translates to:
  /// **'Dark mode {value}'**
  String shellDarkModeValue(String value);

  /// shell. {title} section
  ///
  /// In en, this message translates to:
  /// **'{title} section'**
  String shellTitleSection(String title);

  /// shell. Toggle theme
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get shellToggleTheme;

  /// shell. Dark mode
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get shellDarkMode9cf8;

  /// shell. Practice Rooms
  ///
  /// In en, this message translates to:
  /// **'Practice Rooms'**
  String get shellPracticeRooms;

  /// shell. Live Classroom
  ///
  /// In en, this message translates to:
  /// **'Live Classroom'**
  String get shellLiveClassroom;

  /// shell. Dialect preference
  ///
  /// In en, this message translates to:
  /// **'Dialect preference'**
  String get shellDialectPreference;

  /// shell. Heritage milestones
  ///
  /// In en, this message translates to:
  /// **'Heritage milestones'**
  String get shellHeritageMilestones;

  /// shell. Living Dictionary
  ///
  /// In en, this message translates to:
  /// **'Living Dictionary'**
  String get shellLivingDictionary;

  /// shell. Tone & Rhythm
  ///
  /// In en, this message translates to:
  /// **'Tone & Rhythm'**
  String get shellToneRhythm;

  /// shell. Phrase DNA
  ///
  /// In en, this message translates to:
  /// **'Phrase DNA'**
  String get shellPhraseDna;

  /// shell. LingAI Tutor
  ///
  /// In en, this message translates to:
  /// **'LingAI Tutor'**
  String get shellPolieTutor;

  /// shell. Email: {value}
  ///
  /// In en, this message translates to:
  /// **'Email: {value}'**
  String shellEmailValue(String value);

  /// shell. Username: {value}
  ///
  /// In en, this message translates to:
  /// **'Username: {value}'**
  String shellUsernameValue(String value);

  /// shell. User avatar
  ///
  /// In en, this message translates to:
  /// **'User avatar'**
  String get shellUserAvatar;

  /// shell. Lessons completed: {value} • Points earned: {value2}
  ///
  /// In en, this message translates to:
  /// **'Lessons completed: {value} • Points earned: {value2}'**
  String shellLessonsCompletedValuePointsEarnedValue2(
    String value,
    String value2,
  );

  /// shell. Loading Courses ...
  ///
  /// In en, this message translates to:
  /// **'Loading Courses ...'**
  String get shellLoadingCourses;

  /// shell. Start a course to see your progress
  ///
  /// In en, this message translates to:
  /// **'Start a course to see your progress'**
  String get shellStartACourseToSeeYour;

  /// shell. No Course started yet
  ///
  /// In en, this message translates to:
  /// **'No Course started yet'**
  String get shellNoCourseStartedYet;

  /// shell. Hi {value}
  ///
  /// In en, this message translates to:
  /// **'Hi {value}'**
  String shellHiValue(String value);

  /// shell. Your Courses!
  ///
  /// In en, this message translates to:
  /// **'Your Courses!'**
  String get shellYourCourses;

  /// shell. {value}%
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String shellValue(String value);

  /// shell. Progress
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get shellProgress;

  /// shell. Progress {value}%
  ///
  /// In en, this message translates to:
  /// **'Progress {value}%'**
  String shellProgressValue(String value);

  /// shell. Lessons completed: {value} • Points: {value2}
  ///
  /// In en, this message translates to:
  /// **'Lessons completed: {value} • Points: {value2}'**
  String shellLessonsCompletedValuePointsValue2(String value, String value2);

  /// shell. {value}, {value2}% complete. Tap to open.
  ///
  /// In en, this message translates to:
  /// **'{value}, {value2}% complete. Tap to open.'**
  String shellValueValue2CompleteTapToOpen(String value, String value2);

  /// shell. Loading Courses...
  ///
  /// In en, this message translates to:
  /// **'Loading Courses...'**
  String get shellLoadingCourses7098;

  /// shell. No languages available
  ///
  /// In en, this message translates to:
  /// **'No languages available'**
  String get shellNoLanguagesAvailable;

  /// shell. Your Progress
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get shellYourProgress;

  /// shell. Menu
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get shellMenu;

  /// shell. Open menu
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get shellOpenMenu;

  /// shell. Your Courses
  ///
  /// In en, this message translates to:
  /// **'Your Courses'**
  String get shellYourCourses9648;

  /// shell. Nanga def
  ///
  /// In en, this message translates to:
  /// **'Nanga def'**
  String get shellNangaDef;

  /// shell. How far
  ///
  /// In en, this message translates to:
  /// **'How far'**
  String get shellHowFar;

  /// shell. Asụsụ Igbo
  ///
  /// In en, this message translates to:
  /// **'Asụsụ Igbo'**
  String get shellAsSIgbo;

  /// shell. Harshen Hausa
  ///
  /// In en, this message translates to:
  /// **'Harshen Hausa'**
  String get shellHarshenHausa;

  /// shell. Ẹ káàbọ̀
  ///
  /// In en, this message translates to:
  /// **'Ẹ káàbọ̀'**
  String get shellKB;

  /// shell. {value}. Tap to open.
  ///
  /// In en, this message translates to:
  /// **'{value}. Tap to open.'**
  String shellValueTapToOpen(String value);

  /// shell. {label}: {value}
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String shellLabelValue(String label, String value);

  /// shell. {title}. {subtitle}
  ///
  /// In en, this message translates to:
  /// **'{title}. {subtitle}'**
  String shellTitleSubtitle(String title, String subtitle);

  /// shell. View dashboard
  ///
  /// In en, this message translates to:
  /// **'View dashboard'**
  String get shellViewDashboard;

  /// shell. Conversation with LingAI
  ///
  /// In en, this message translates to:
  /// **'Conversation with LingAI'**
  String get shellConversationWithPolie;

  /// shell. LingAI modes & skills
  ///
  /// In en, this message translates to:
  /// **'LingAI modes & skills'**
  String get shellPolieModesSkills;

  /// shell. AI Tutor
  ///
  /// In en, this message translates to:
  /// **'AI Tutor'**
  String get shellAiTutor;

  /// shell. Quick Actions
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get shellQuickActions;

  /// shell. {value} languages
  ///
  /// In en, this message translates to:
  /// **'{value} languages'**
  String shellValueLanguages(String value);

  /// shell. {value} badges
  ///
  /// In en, this message translates to:
  /// **'{value} badges'**
  String shellValueBadges(String value);

  /// shell. {value} day streak
  ///
  /// In en, this message translates to:
  /// **'{value} day streak'**
  String shellValueDayStreak(String value);

  /// shell. {value} XP to next level
  ///
  /// In en, this message translates to:
  /// **'{value} XP to next level'**
  String shellValueXpToNextLevel(String value);

  /// shell. XP {value}
  ///
  /// In en, this message translates to:
  /// **'XP {value}'**
  String shellXpValue(String value);

  /// shell. Level
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get shellLevel;

  /// shell. {value}
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String shellValue75ce(String value);

  /// shell. Level {value}. XP {value2}. {value3} XP to next level. {value4} day streak. {val
  ///
  /// In en, this message translates to:
  /// **'Level {value}. XP {value2}. {value3} XP to next level. {value4} day streak. {value5} badges. {value6} languages.'**
  String shellLevelValueXpValue2Value3Xp(
    String value,
    String value2,
    String value3,
    String value4,
    String value5,
    String value6,
  );

  /// shell. {title}{value}
  ///
  /// In en, this message translates to:
  /// **'{title}{value}'**
  String shellTitleValue(String title, String value);

  /// shell. Loading Languages ...
  ///
  /// In en, this message translates to:
  /// **'Loading Languages ...'**
  String get shellLoadingLanguages;

  /// shell. Search languages
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get shellSearchLanguages;

  /// shell. Explore More
  ///
  /// In en, this message translates to:
  /// **'Explore More'**
  String get shellExploreMore;

  /// shell. Featured Languages
  ///
  /// In en, this message translates to:
  /// **'Featured Languages'**
  String get shellFeaturedLanguages;

  /// shell. Ẹ Káàbọ
  ///
  /// In en, this message translates to:
  /// **'Ẹ Káàbọ'**
  String get shellKBd95e;

  /// shell. Wehcome o
  ///
  /// In en, this message translates to:
  /// **'Wehcome o'**
  String get shellWehcomeO;

  /// shell. Sannu da zuwa
  ///
  /// In en, this message translates to:
  /// **'Sannu da zuwa'**
  String get shellSannuDaZuwa;

  /// shell. {percent}%
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String shellPercent(String percent);

  /// shell. Ẹ Káàbọ̀
  ///
  /// In en, this message translates to:
  /// **'Ẹ Káàbọ̀'**
  String get shellKBf733;

  /// shell. Welcome o
  ///
  /// In en, this message translates to:
  /// **'Welcome o'**
  String get shellWelcomeO;

  /// shell. connection timed out
  ///
  /// In en, this message translates to:
  /// **'connection timed out'**
  String get shellConnectionTimedOut;

  /// shell. connection refused
  ///
  /// In en, this message translates to:
  /// **'connection refused'**
  String get shellConnectionRefused;

  /// shell. failed host lookup
  ///
  /// In en, this message translates to:
  /// **'failed host lookup'**
  String get shellFailedHostLookup;

  /// shell. network is unreachable
  ///
  /// In en, this message translates to:
  /// **'network is unreachable'**
  String get shellNetworkIsUnreachable;

  /// shell. no internet
  ///
  /// In en, this message translates to:
  /// **'no internet'**
  String get shellNoInternet;

  /// shell. Authentic Path
  ///
  /// In en, this message translates to:
  /// **'Authentic Path'**
  String get shellAuthenticPath;

  /// shell. Take Quiz
  ///
  /// In en, this message translates to:
  /// **'Take Quiz'**
  String get shellTakeQuiz;

  /// shell. Back
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get shellBack;

  /// shell. Pick where you want to learn
  ///
  /// In en, this message translates to:
  /// **'Pick where you want to learn'**
  String get shellPickWhereYouWantToLearn;

  /// shell. Start learning
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get shellStartLearning;

  /// shell. {value} pts
  ///
  /// In en, this message translates to:
  /// **'{value} pts'**
  String shellValuePts(String value);

  /// shell. Try a different search term
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get shellTryADifferentSearchTerm;

  /// shell. No languages found
  ///
  /// In en, this message translates to:
  /// **'No languages found'**
  String get shellNoLanguagesFound;

  /// shell. Clear search
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get shellClearSearch;

  /// shell. Search languages...
  ///
  /// In en, this message translates to:
  /// **'Search languages...'**
  String get shellSearchLanguages2580;

  /// shell. {value}
  ///
  /// In en, this message translates to:
  /// **'{value} '**
  String shellValuea1d1(String value);

  /// shell. Retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get shellRetry;

  /// shell. Failed to load quizzes. Please try again.
  ///
  /// In en, this message translates to:
  /// **'Failed to load quizzes. Please try again.'**
  String get shellFailedToLoadQuizzesPleaseTry;

  /// shell. Connection timed out
  ///
  /// In en, this message translates to:
  /// **'Connection timed out'**
  String get shellConnectionTimedOut52c8;

  /// shell. We're working to add random quizzes for {value}!
  ///
  /// In en, this message translates to:
  /// **'We\'re working to add random quizzes for {value}!'**
  String shellWeReWorkingToAddRandom(String value);

  /// shell. Loading quizzes for {value}...
  ///
  /// In en, this message translates to:
  /// **'Loading quizzes for {value}...'**
  String shellLoadingQuizzesForValue(String value);

  /// shell. Choose a quiz type
  ///
  /// In en, this message translates to:
  /// **'Choose a quiz type'**
  String get shellChooseAQuizType;

  /// shell. App Policy
  ///
  /// In en, this message translates to:
  /// **'App Policy'**
  String get shellAppPolicy;

  /// shell. Change Password
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get shellChangePassword;

  /// shell. Password Changed
  ///
  /// In en, this message translates to:
  /// **'Password Changed'**
  String get shellPasswordChanged;

  /// shell. Confirm your new password
  ///
  /// In en, this message translates to:
  /// **'Confirm your new password'**
  String get shellConfirmYourNewPassword;

  /// shell. Confirm Password
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get shellConfirmPassword;

  /// shell. Enter new password
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get shellEnterNewPassword;

  /// shell. New Password
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get shellNewPassword;

  /// shell. Enter your current password
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get shellEnterYourCurrentPassword;

  /// shell. Current Password
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get shellCurrentPassword;

  /// shell. Delete Now
  ///
  /// In en, this message translates to:
  /// **'Delete Now'**
  String get shellDeleteNow;

  /// shell. Enter Current Password
  ///
  /// In en, this message translates to:
  /// **'Enter Current Password'**
  String get shellEnterCurrentPassword;

  /// shell. Confirmation
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get shellConfirmation;

  /// shell. Yes
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get shellYes;

  /// shell. No
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get shellNo;

  /// shell. Are you sure you want to DELETE account?
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to DELETE account?'**
  String get shellAreYouSureYouWantToecc5;

  /// shell. Account Deleted
  ///
  /// In en, this message translates to:
  /// **'Account Deleted'**
  String get shellAccountDeleted;

  /// shell. This action is permanent
  ///
  /// In en, this message translates to:
  /// **'This action is permanent'**
  String get shellThisActionIsPermanent;

  /// shell. Delete your account
  ///
  /// In en, this message translates to:
  /// **'Delete your account'**
  String get shellDeleteYourAccount;

  /// shell. Read how your data is protected
  ///
  /// In en, this message translates to:
  /// **'Read how your data is protected'**
  String get shellReadHowYourDataIsProtected;

  /// shell. Privacy & User Policy
  ///
  /// In en, this message translates to:
  /// **'Privacy & User Policy'**
  String get shellPrivacyUserPolicy;

  /// shell. Learn about the LingAfriq mission
  ///
  /// In en, this message translates to:
  /// **'Learn about the LingAfriq mission'**
  String get shellLearnAboutTheLingafriqMission;

  /// shell. Who are we?
  ///
  /// In en, this message translates to:
  /// **'Who are we?'**
  String get shellWhoAreWe;

  /// shell. Help us improve LingAfriq
  ///
  /// In en, this message translates to:
  /// **'Help us improve LingAfriq'**
  String get shellHelpUsImproveLingafriq;

  /// shell. Give us Feedback
  ///
  /// In en, this message translates to:
  /// **'Give us Feedback'**
  String get shellGiveUsFeedback;

  /// shell. Update your credentials securely
  ///
  /// In en, this message translates to:
  /// **'Update your credentials securely'**
  String get shellUpdateYourCredentialsSecurely;

  /// shell. #{value}
  ///
  /// In en, this message translates to:
  /// **'#{value}'**
  String shellValue12bd(String value);

  /// shell. Global rank: {value}
  ///
  /// In en, this message translates to:
  /// **'Global rank: {value}'**
  String shellGlobalRankValue(String value);

  /// shell. Global Ranking
  ///
  /// In en, this message translates to:
  /// **'Global Ranking'**
  String get shellGlobalRanking;

  /// shell. Streak {value}
  ///
  /// In en, this message translates to:
  /// **'Streak {value}'**
  String shellStreakValue(String value);

  /// shell. {value} XP
  ///
  /// In en, this message translates to:
  /// **'{value} XP'**
  String shellValueXp(String value);

  /// shell. Achievement progress: {unlockedBadges} out of {totalBadges} badges unlocked
  ///
  /// In en, this message translates to:
  /// **'Achievement progress: {unlockedBadges} out of {totalBadges} badges unlocked'**
  String shellAchievementProgressUnlockedbadgesOutOfTotal(
    String unlockedBadges,
    String totalBadges,
  );

  /// shell. {unlockedBadges}/{totalBadges}
  ///
  /// In en, this message translates to:
  /// **'{unlockedBadges}/{totalBadges}'**
  String shellUnlockedbadgesTotalbadges(
    String unlockedBadges,
    String totalBadges,
  );

  /// shell. Achievements
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get shellAchievements;

  /// shell. Level {value}
  ///
  /// In en, this message translates to:
  /// **'Level {value}'**
  String shellLevelValue(String value);

  /// shell. Profile: {value}, {value2}, Level {value3}, Streak {value4}
  ///
  /// In en, this message translates to:
  /// **'Profile: {value}, {value2}, Level {value3}, Streak {value4}'**
  String shellProfileValueValue2LevelValue3Streak(
    String value,
    String value2,
    String value3,
    String value4,
  );

  /// shell. Profile avatar. Tap to edit profile
  ///
  /// In en, this message translates to:
  /// **'Profile avatar. Tap to edit profile'**
  String get shellProfileAvatarTapToEditProfile;

  /// shell. Profile
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get shellProfile;

  /// shell. Submit
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get shellSubmit;

  /// shell. Feedback Form on Mobile App
  ///
  /// In en, this message translates to:
  /// **'Feedback Form on Mobile App'**
  String get shellFeedbackFormOnMobileApp;

  /// shell. Language Country:
  /// {country}
  ///
  ///
  ///
  /// In en, this message translates to:
  /// **'Language Country:\n{country}\n\n'**
  String shellLanguageCountryCountry(String country);

  /// shell. Would you like to suggest a language? If yes, enter language below:
  /// {suggestion}
  ///
  /// In en, this message translates to:
  /// **'Would you like to suggest a language? If yes, enter language below:\n{suggestion}\n\n'**
  String shellWouldYouLikeToSuggestA(String suggestion);

  /// shell. What would you like us to know:
  /// {reason}
  ///
  ///
  ///
  /// In en, this message translates to:
  /// **'What would you like us to know:\n{reason}\n\n'**
  String shellWhatWouldYouLikeUsTo(String reason);

  /// shell. Please fill in some fields
  ///
  /// In en, this message translates to:
  /// **'Please fill in some fields'**
  String get shellPleaseFillInSomeFields;

  /// shell. Language Country
  ///
  /// In en, this message translates to:
  /// **'Language Country'**
  String get shellLanguageCountry;

  /// shell. Write your suggestion here
  ///
  /// In en, this message translates to:
  /// **'Write your suggestion here'**
  String get shellWriteYourSuggestionHere;

  /// shell. Would you like to suggest a language? If yes, enter language below
  ///
  /// In en, this message translates to:
  /// **'Would you like to suggest a language? If yes, enter language below'**
  String get shellWouldYouLikeToSuggestAb06a;

  /// shell. Please explain What would you like us to know?
  ///
  /// In en, this message translates to:
  /// **'Please explain What would you like us to know?'**
  String get shellPleaseExplainWhatWouldYouLike;

  /// shell. What would you like us to know?
  ///
  /// In en, this message translates to:
  /// **'What would you like us to know?'**
  String get shellWhatWouldYouLikeUsTo0de8;

  /// shell. Start a course to see your country ranking
  ///
  /// In en, this message translates to:
  /// **'Start a course to see your country ranking'**
  String get shellStartACourseToSeeYoure3fc;

  /// shell. No points earned yet
  ///
  /// In en, this message translates to:
  /// **'No points earned yet'**
  String get shellNoPointsEarnedYet;

  /// shell. {space}{text}{space2}
  ///
  /// In en, this message translates to:
  /// **'{space}{text}{space2}'**
  String shellSpaceTextSpace2(String space, String text, String space2);

  /// shell. Loading Leaderboard...
  ///
  /// In en, this message translates to:
  /// **'Loading Leaderboard...'**
  String get shellLoadingLeaderboard;

  /// shell. Country
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get shellCountry;

  /// shell. Global
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get shellGlobal;

  /// shell. Leaderboard view: {value}. Switch between Global and Country.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard view: {value}. Switch between Global and Country.'**
  String shellLeaderboardViewValueSwitchBetweenGlobal(String value);

  /// shell. Leaderboard
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get shellLeaderboard;

  /// shell. Profile tab
  ///
  /// In en, this message translates to:
  /// **'Profile tab'**
  String get shellProfileTab;

  /// shell. Social
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get shellSocial;

  /// shell. Social tab
  ///
  /// In en, this message translates to:
  /// **'Social tab'**
  String get shellSocialTab;

  /// shell. AI
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get shellAi;

  /// shell. AI Tutor tab
  ///
  /// In en, this message translates to:
  /// **'AI Tutor tab'**
  String get shellAiTutorTab;

  /// shell. Courses
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get shellCourses;

  /// shell. Courses tab
  ///
  /// In en, this message translates to:
  /// **'Courses tab'**
  String get shellCoursesTab;

  /// shell. Home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get shellHome;

  /// shell. Home tab
  ///
  /// In en, this message translates to:
  /// **'Home tab'**
  String get shellHomeTab;

  /// shell. Back to learning
  ///
  /// In en, this message translates to:
  /// **'Back to learning'**
  String get shellBackToLearning;

  /// shell. Back to learning home
  ///
  /// In en, this message translates to:
  /// **'Back to learning home'**
  String get shellBackToLearningHome;

  /// shell. Not available yet
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get shellNotAvailableYet;

  /// shell. Private messages, calls, snaps, and the public feed unlock when you are 18 and y
  ///
  /// In en, this message translates to:
  /// **'Private messages, calls, snaps, and the public feed unlock when you are 18 and your age is verified. Until then, keep going on lessons, games, and LingAI.'**
  String get shellPrivateMessagesCallsSnapsAndThe;

  /// shell. Learning comes first
  ///
  /// In en, this message translates to:
  /// **'Learning comes first'**
  String get shellLearningComesFirst;

  /// onboarding. Words in the first-win basket
  ///
  /// In en, this message translates to:
  /// **'{words, plural, =1{1 word in your basket} other{{words} words in your basket}}'**
  String onboardingWordsInYourBasket(int words);

  /// onboarding. not selected
  ///
  /// In en, this message translates to:
  /// **'not selected'**
  String get onboardingNotSelected;

  /// onboarding. Add Avatar (Optional)
  ///
  /// In en, this message translates to:
  /// **'Add Avatar (Optional)'**
  String get onboardingAddAvatarOptional;

  /// onboarding. Level not precise yet
  ///
  /// In en, this message translates to:
  /// **'Level not precise yet'**
  String get onboardingLevelNotPreciseYet;

  /// onboarding. , selected
  ///
  /// In en, this message translates to:
  /// **', selected'**
  String get onboardingSelectedd7a1;

  /// onboarding. Use a year between 1900 and {nowYear}.
  ///
  /// In en, this message translates to:
  /// **'Use a year between 1900 and {nowYear}.'**
  String onboardingUseAYearBetween1900And(String nowYear);

  /// onboarding. Nice, you said it
  ///
  /// In en, this message translates to:
  /// **'Nice, you said it'**
  String get onboardingNiceYouSaidIt;

  /// onboarding. You marked the phrase as said
  ///
  /// In en, this message translates to:
  /// **'You marked the phrase as said'**
  String get onboardingYouMarkedThePhraseAsSaid;

  /// onboarding. Finish lesson
  ///
  /// In en, this message translates to:
  /// **'Finish lesson'**
  String get onboardingFinishLesson;

  /// onboarding. 1 word
  ///
  /// In en, this message translates to:
  /// **'1 word'**
  String get onboardingText1Word;

  /// shell. , {username}
  ///
  /// In en, this message translates to:
  /// **', {username}'**
  String shellUsername(String username);

  /// shell.tab.today tab label
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get shellTabToday;

  /// shell.tab.learn tab label
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get shellTabLearn;

  /// shell.tab.speak tab label
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get shellTabSpeak;

  /// shell.tab.play tab label
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get shellTabPlay;

  /// shell.tab.village tab label
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get shellTabVillage;

  /// shell. Me control
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get shellMe;

  /// shell. Search control
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get shellSearch;

  /// shell. Lens control
  ///
  /// In en, this message translates to:
  /// **'Lens'**
  String get shellLens;

  /// button that opens a section in the current tab
  ///
  /// In en, this message translates to:
  /// **'Open {tab}'**
  String shellOpenSection(String tab);

  /// shell. A tab section is open
  ///
  /// In en, this message translates to:
  /// **'{tab} is open'**
  String shellSectionOpen(String tab);

  /// shell. A line in a tab list
  ///
  /// In en, this message translates to:
  /// **'Line {index} in {tab}'**
  String shellSectionLine(int index, String tab);

  /// shell. What happened when a link misses
  ///
  /// In en, this message translates to:
  /// **'This link did not open.'**
  String get shellLinkMissedWhat;

  /// shell. Why a link missed
  ///
  /// In en, this message translates to:
  /// **'Nothing in the app matches {link}.'**
  String shellLinkMissedWhy(String link);

  /// shell. Why a link missed, with the parser detail
  ///
  /// In en, this message translates to:
  /// **'Nothing in the app matches {link}. {detail}'**
  String shellLinkMissedWhyWithDetail(String link, String detail);

  /// shell. What to do after a missed link
  ///
  /// In en, this message translates to:
  /// **'Go back to Today.'**
  String get shellLinkMissedNext;

  /// button that leaves a missed link
  ///
  /// In en, this message translates to:
  /// **'Go to Today'**
  String get shellLinkMissedAction;

  /// shell. A link had no text
  ///
  /// In en, this message translates to:
  /// **'The link was empty.'**
  String get shellLinkWasEmpty;

  /// shell. What happened while offline
  ///
  /// In en, this message translates to:
  /// **'The phone has no network.'**
  String get shellOfflineWhat;

  /// shell. Why the shell is offline
  ///
  /// In en, this message translates to:
  /// **'These tabs are not saved offline.'**
  String get shellOfflineWhy;

  /// shell. What to do while offline
  ///
  /// In en, this message translates to:
  /// **'Connect, then try again.'**
  String get shellOfflineNext;

  /// search. Field label
  ///
  /// In en, this message translates to:
  /// **'Search words, features, and content'**
  String get searchFieldLabel;

  /// search. Words group
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get searchWords;

  /// search. Features group
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get searchFeatures;

  /// search. Content group
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get searchContent;

  /// search. What happened before a query
  ///
  /// In en, this message translates to:
  /// **'Search is ready.'**
  String get searchIdleWhat;

  /// search. Why nothing is listed yet
  ///
  /// In en, this message translates to:
  /// **'The box is empty.'**
  String get searchIdleWhy;

  /// search. What to do on an empty box
  ///
  /// In en, this message translates to:
  /// **'Type a word or a feature name.'**
  String get searchIdleNext;

  /// search. Title when nothing matches
  ///
  /// In en, this message translates to:
  /// **'No match'**
  String get searchEmptyTitle;

  /// search. What happened when nothing matches
  ///
  /// In en, this message translates to:
  /// **'Nothing matches {query}.'**
  String searchEmptyWhat(String query);

  /// search. Why nothing matched
  ///
  /// In en, this message translates to:
  /// **'That name is not in words, features, or content on this phone.'**
  String get searchEmptyWhy;

  /// search. What to do when nothing matches
  ///
  /// In en, this message translates to:
  /// **'Open the directory to see every feature.'**
  String get searchEmptyNext;

  /// search. Button that opens the directory
  ///
  /// In en, this message translates to:
  /// **'Open the directory'**
  String get searchEmptyAction;

  /// search. Label on local results while offline
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing results saved on this phone.'**
  String get searchOfflineLabel;

  /// search. What happened when a feature route is not built
  ///
  /// In en, this message translates to:
  /// **'{feature} is not open yet.'**
  String searchUnlockWhat(String feature);

  /// search. Why a feature route is not open
  ///
  /// In en, this message translates to:
  /// **'It unlocks at {stage}.'**
  String searchUnlockWhy(String stage);

  /// search. What to do on an unlock preview
  ///
  /// In en, this message translates to:
  /// **'Read this preview, then go back.'**
  String get searchUnlockNext;

  /// search. Preview heading
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get searchPreviewLabel;

  /// search. Back from search
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get searchBack;

  /// search. Semantics for a word result
  ///
  /// In en, this message translates to:
  /// **'Open Word Card for {word}'**
  String searchOpenWord(String word);

  /// search. Semantics for a feature result
  ///
  /// In en, this message translates to:
  /// **'Open {feature}'**
  String searchOpenFeature(String feature);

  /// search. Semantics for a content result
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String searchOpenContent(String title);

  /// hub.h_today.title
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get hubTodayTitle;

  /// hub.h_today.lead
  ///
  /// In en, this message translates to:
  /// **'One plan for today.'**
  String get hubTodayLead;

  /// hub.h_today.daily_plan
  ///
  /// In en, this message translates to:
  /// **'Daily plan'**
  String get hubTodayDailyPlan;

  /// hub.h_today.daily_challenges
  ///
  /// In en, this message translates to:
  /// **'Daily Challenges'**
  String get hubTodayDailyChallenges;

  /// hub.h_today.quests
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get hubTodayQuests;

  /// hub.h_today.events
  ///
  /// In en, this message translates to:
  /// **'Events and Festivals'**
  String get hubTodayEvents;

  /// hub.h_today.streaks
  ///
  /// In en, this message translates to:
  /// **'Streaks'**
  String get hubTodayStreaks;

  /// hub.h_today.back
  ///
  /// In en, this message translates to:
  /// **'Back to Today'**
  String get hubTodayBack;

  /// hub.h_today.minutes
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String hubTodayMinutes(int minutes);

  /// hub.h_today.minutes_about
  ///
  /// In en, this message translates to:
  /// **'About {minutes} minutes'**
  String hubTodayMinutesAbout(int minutes);

  /// hub.h_today.due_reviews
  ///
  /// In en, this message translates to:
  /// **'Due reviews'**
  String get hubTodayDueReviews;

  /// hub.h_today.next_lesson
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get hubTodayNextLesson;

  /// hub.h_today.start
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get hubTodayStart;

  /// hub.h_today.start_plan
  ///
  /// In en, this message translates to:
  /// **'Start the {minutes} minute plan'**
  String hubTodayStartPlan(int minutes);

  /// hub.h_today.empty_title
  ///
  /// In en, this message translates to:
  /// **'No plan yet'**
  String get hubTodayEmptyTitle;

  /// hub.h_today.empty_what
  ///
  /// In en, this message translates to:
  /// **'Today has nothing queued.'**
  String get hubTodayEmptyWhat;

  /// hub.h_today.empty_why
  ///
  /// In en, this message translates to:
  /// **'There is no review due, and no lesson is chosen.'**
  String get hubTodayEmptyWhy;

  /// hub.h_today.empty_next
  ///
  /// In en, this message translates to:
  /// **'Open Path and start the first lesson.'**
  String get hubTodayEmptyNext;

  /// hub.h_today.open_path
  ///
  /// In en, this message translates to:
  /// **'Open Path'**
  String get hubTodayOpenPath;

  /// hub.h_today.not_built_what
  ///
  /// In en, this message translates to:
  /// **'This part is not available yet.'**
  String get hubTodayNotBuiltWhat;

  /// hub.h_today.not_built_why
  ///
  /// In en, this message translates to:
  /// **'It is not built yet.'**
  String get hubTodayNotBuiltWhy;

  /// hub.h_today.not_built_next
  ///
  /// In en, this message translates to:
  /// **'Go back to Today.'**
  String get hubTodayNotBuiltNext;

  /// hub.h_today.provider_what
  ///
  /// In en, this message translates to:
  /// **'The daily plan is not available.'**
  String get hubTodayProviderWhat;

  /// hub.h_today.provider_why
  ///
  /// In en, this message translates to:
  /// **'The plan provider is not here.'**
  String get hubTodayProviderWhy;

  /// hub.h_today.provider_next
  ///
  /// In en, this message translates to:
  /// **'Come back when the plan is ready.'**
  String get hubTodayProviderNext;

  /// hub.h_today.range_what
  ///
  /// In en, this message translates to:
  /// **'This plan cannot be shown.'**
  String get hubTodayRangeWhat;

  /// hub.h_today.range_why
  ///
  /// In en, this message translates to:
  /// **'A shown plan is 10 to 15 minutes and lists due reviews and the next lesson.'**
  String get hubTodayRangeWhy;

  /// hub.h_today.range_next
  ///
  /// In en, this message translates to:
  /// **'Come back when the plan is ready.'**
  String get hubTodayRangeNext;

  /// hub.h_today.error_what
  ///
  /// In en, this message translates to:
  /// **'The plan did not open.'**
  String get hubTodayErrorWhat;

  /// hub.h_today.error_why
  ///
  /// In en, this message translates to:
  /// **'The lesson list did not come back.'**
  String get hubTodayErrorWhy;

  /// hub.h_today.error_next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get hubTodayErrorNext;

  /// hub.h_today.offline_what
  ///
  /// In en, this message translates to:
  /// **'The phone has no network.'**
  String get hubTodayOfflineWhat;

  /// hub.h_today.offline_why
  ///
  /// In en, this message translates to:
  /// **'This plan is not saved on the phone.'**
  String get hubTodayOfflineWhy;

  /// hub.h_today.offline_next
  ///
  /// In en, this message translates to:
  /// **'Connect, then try again.'**
  String get hubTodayOfflineNext;

  /// hub.h_learn. Path and lessons
  ///
  /// In en, this message translates to:
  /// **'Path and lessons'**
  String get hubLearnPathAndLessons;

  /// hub.h_learn. Lesson Recap
  ///
  /// In en, this message translates to:
  /// **'Lesson Recap'**
  String get hubLearnLessonRecap;

  /// hub.h_learn. Words and Review
  ///
  /// In en, this message translates to:
  /// **'Words and Review'**
  String get hubLearnWordsAndReview;

  /// hub.h_learn. Review Rush
  ///
  /// In en, this message translates to:
  /// **'Review Rush'**
  String get hubLearnReviewRush;

  /// hub.h_learn. Grammar
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get hubLearnGrammar;

  /// hub.h_learn. Phrase DNA
  ///
  /// In en, this message translates to:
  /// **'Phrase DNA'**
  String get hubLearnPhraseDna;

  /// hub.h_learn. Listening
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get hubLearnListening;

  /// hub.h_learn. Writing
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get hubLearnWriting;

  /// hub.h_learn. Tone Gym
  ///
  /// In en, this message translates to:
  /// **'Tone Gym'**
  String get hubLearnToneGym;

  /// hub.h_learn. Culture shelf
  ///
  /// In en, this message translates to:
  /// **'Culture shelf'**
  String get hubLearnCultureShelf;

  /// hub.h_learn. Magazine
  ///
  /// In en, this message translates to:
  /// **'Magazine'**
  String get hubLearnMagazine;

  /// hub.h_learn. Heritage
  ///
  /// In en, this message translates to:
  /// **'Heritage'**
  String get hubLearnHeritage;

  /// hub.h_learn. History
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get hubLearnHistory;

  /// hub.h_learn. Mannerisms
  ///
  /// In en, this message translates to:
  /// **'Mannerisms'**
  String get hubLearnMannerisms;

  /// No description provided for @culturalHub025Proverbs.
  ///
  /// In en, this message translates to:
  /// **'Proverbs'**
  String get culturalHub025Proverbs;

  /// No description provided for @culturalHub025Music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get culturalHub025Music;

  /// No description provided for @stewardMute.
  ///
  /// In en, this message translates to:
  /// **'Mute sender'**
  String get stewardMute;

  /// No description provided for @stewardTimeoutHour.
  ///
  /// In en, this message translates to:
  /// **'Time out sender for 1 hour'**
  String get stewardTimeoutHour;

  /// No description provided for @stewardSlowMode30.
  ///
  /// In en, this message translates to:
  /// **'Slow mode: 30 seconds'**
  String get stewardSlowMode30;

  /// No description provided for @stewardEscalate.
  ///
  /// In en, this message translates to:
  /// **'Escalate to staff'**
  String get stewardEscalate;

  /// No description provided for @stewardEscalated.
  ///
  /// In en, this message translates to:
  /// **'Escalated to staff.'**
  String get stewardEscalated;

  /// No description provided for @stewardActionSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on the server.'**
  String get stewardActionSaved;

  /// No description provided for @stewardActionFailed.
  ///
  /// In en, this message translates to:
  /// **'The action was not saved. Try again.'**
  String get stewardActionFailed;

  /// hub.h_learn. Cultural Hub
  ///
  /// In en, this message translates to:
  /// **'Cultural Hub'**
  String get hubLearnCulturalHub;

  /// hub.h_learn. Passport
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get hubLearnPassport;

  /// hub.h_learn. Downloads
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get hubLearnDownloads;

  /// hub.h_learn. Back to Learn
  ///
  /// In en, this message translates to:
  /// **'Back to Learn'**
  String get hubLearnBack;

  /// hub.h_learn. What happened when a destination is not built
  ///
  /// In en, this message translates to:
  /// **'This part is not built yet.'**
  String get hubLearnNotAvailableWhat;

  /// hub.h_learn. Why a destination shows nothing
  ///
  /// In en, this message translates to:
  /// **'There is nothing to show.'**
  String get hubLearnNotAvailableWhy;

  /// hub.h_learn. What to do when a destination is not built
  ///
  /// In en, this message translates to:
  /// **'Go back to Learn.'**
  String get hubLearnNotAvailableNext;

  /// hub.h_learn. Empty hub title
  ///
  /// In en, this message translates to:
  /// **'Nothing is here yet'**
  String get hubLearnEmptyTitle;

  /// hub.h_learn. What happened when the hub is empty
  ///
  /// In en, this message translates to:
  /// **'Learn has no lessons yet.'**
  String get hubLearnEmptyWhat;

  /// hub.h_learn. Why the hub is empty
  ///
  /// In en, this message translates to:
  /// **'No units came back.'**
  String get hubLearnEmptyWhy;

  /// hub.h_learn. Next step when the hub is empty
  ///
  /// In en, this message translates to:
  /// **'Open Path and start the first lesson.'**
  String get hubLearnEmptyNext;

  /// hub.h_learn. Button that opens Path
  ///
  /// In en, this message translates to:
  /// **'Open Path'**
  String get hubLearnOpenPath;

  /// hub.h_learn. Empty path title
  ///
  /// In en, this message translates to:
  /// **'This path has no lessons'**
  String get hubLearnPathEmptyTitle;

  /// hub.h_learn. What happened when Path has no units
  ///
  /// In en, this message translates to:
  /// **'No units are on this path.'**
  String get hubLearnPathEmptyWhat;

  /// hub.h_learn. Why Path has no units
  ///
  /// In en, this message translates to:
  /// **'No units came back to group.'**
  String get hubLearnPathEmptyWhy;

  /// hub.h_learn. Next step when Path has no units
  ///
  /// In en, this message translates to:
  /// **'Try again later.'**
  String get hubLearnPathEmptyNext;

  /// hub.h_learn. Empty grammar title
  ///
  /// In en, this message translates to:
  /// **'No pattern yet'**
  String get hubLearnGrammarEmptyTitle;

  /// hub.h_learn. What happened when Grammar has no pattern
  ///
  /// In en, this message translates to:
  /// **'Grammar has no pattern yet.'**
  String get hubLearnGrammarEmptyWhat;

  /// hub.h_learn. Why Grammar has no pattern
  ///
  /// In en, this message translates to:
  /// **'No drill came back.'**
  String get hubLearnGrammarEmptyWhy;

  /// hub.h_learn. Next step when Grammar has no pattern
  ///
  /// In en, this message translates to:
  /// **'Open Path and start a lesson.'**
  String get hubLearnGrammarEmptyNext;

  /// hub.h_learn. CEFR band heading
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String hubLearnLevel(String level);

  /// hub.h_learn. Heading when a unit has no CEFR band
  ///
  /// In en, this message translates to:
  /// **'Level not set'**
  String get hubLearnLevelNotSet;

  /// hub.h_learn. What happened when Learn fails
  ///
  /// In en, this message translates to:
  /// **'Learn did not open.'**
  String get hubLearnErrorWhat;

  /// hub.h_learn. Why Learn failed
  ///
  /// In en, this message translates to:
  /// **'The lesson list did not come back.'**
  String get hubLearnErrorWhy;

  /// hub.h_learn. What to do when Learn fails
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get hubLearnErrorNext;

  /// hub.h_learn. Why Learn is offline
  ///
  /// In en, this message translates to:
  /// **'This path is not saved on the phone.'**
  String get hubLearnOfflineWhy;

  /// hub.h_learn. What to do when Learn is offline
  ///
  /// In en, this message translates to:
  /// **'Connect, then try again.'**
  String get hubLearnOfflineNext;

  /// hub.h_speak.title
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get hubHSpeakTitle;

  /// hub.h_speak.polie
  ///
  /// In en, this message translates to:
  /// **'LingAI'**
  String get hubHSpeakPolie;

  /// hub.h_speak.scenarios
  ///
  /// In en, this message translates to:
  /// **'Scenarios'**
  String get hubHSpeakScenarios;

  /// hub.h_speak.personas
  ///
  /// In en, this message translates to:
  /// **'Personas and Missions'**
  String get hubHSpeakPersonas;

  /// hub.h_speak.shadowing
  ///
  /// In en, this message translates to:
  /// **'Shadowing'**
  String get hubHSpeakShadowing;

  /// hub.h_speak.codeSwitch
  ///
  /// In en, this message translates to:
  /// **'Code-Switch and Respect'**
  String get hubHSpeakCodeSwitch;

  /// hub.h_speak.missions
  ///
  /// In en, this message translates to:
  /// **'Speak Missions'**
  String get hubHSpeakMissions;

  /// hub.h_speak.coach
  ///
  /// In en, this message translates to:
  /// **'Coach insights'**
  String get hubHSpeakCoach;

  /// hub.h_speak.back
  ///
  /// In en, this message translates to:
  /// **'Back to Speak'**
  String get hubHSpeakBack;

  /// hub.h_speak.notAvailable.title
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get hubHSpeakNotAvailableTitle;

  /// hub.h_speak.notAvailable.what
  ///
  /// In en, this message translates to:
  /// **'{name} is not available yet.'**
  String hubHSpeakNotAvailableWhat(String name);

  /// hub.h_speak.notAvailable.why
  ///
  /// In en, this message translates to:
  /// **'This screen is not built yet.'**
  String get hubHSpeakNotAvailableWhy;

  /// hub.h_speak.notAvailable.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Speak.'**
  String get hubHSpeakNotAvailableNext;

  /// hub.h_speak.empty.what
  ///
  /// In en, this message translates to:
  /// **'Speak has nothing to open yet.'**
  String get hubHSpeakEmptyWhat;

  /// hub.h_speak.empty.why
  ///
  /// In en, this message translates to:
  /// **'No speaking place is listed.'**
  String get hubHSpeakEmptyWhy;

  /// hub.h_speak.empty.next
  ///
  /// In en, this message translates to:
  /// **'Open LingAI and hold to talk.'**
  String get hubHSpeakEmptyNext;

  /// hub.h_speak.openLingAI
  ///
  /// In en, this message translates to:
  /// **'Open LingAI'**
  String get hubHSpeakOpenPolie;

  /// hub.h_speak.error.what
  ///
  /// In en, this message translates to:
  /// **'Speak did not open.'**
  String get hubHSpeakErrorWhat;

  /// hub.h_speak.error.why
  ///
  /// In en, this message translates to:
  /// **'The list did not come back.'**
  String get hubHSpeakErrorWhy;

  /// hub.h_speak.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get hubHSpeakErrorNext;

  /// hub.h_speak.offline.why
  ///
  /// In en, this message translates to:
  /// **'Speak is not saved on the phone.'**
  String get hubHSpeakOfflineWhy;

  /// hub.h_speak.polie.talk
  ///
  /// In en, this message translates to:
  /// **'Talk with LingAI.'**
  String get hubHSpeakTalk;

  /// hub.h_speak.mode.chat
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get hubHSpeakModeChat;

  /// hub.h_speak.mode.explain
  ///
  /// In en, this message translates to:
  /// **'Explain'**
  String get hubHSpeakModeExplain;

  /// hub.h_speak.mode.correct
  ///
  /// In en, this message translates to:
  /// **'Correct me'**
  String get hubHSpeakModeCorrect;

  /// hub.h_speak.mode.roleplay
  ///
  /// In en, this message translates to:
  /// **'Roleplay'**
  String get hubHSpeakModeRoleplay;

  /// hub.h_speak.mode.story
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get hubHSpeakModeStory;

  /// hub.h_speak.mode.translate
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get hubHSpeakModeTranslate;

  /// hub.h_speak.mode.on
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get hubHSpeakOn;

  /// hub.h_speak.mode.onLabel
  ///
  /// In en, this message translates to:
  /// **'{mode}, on'**
  String hubHSpeakModeOn(String mode);

  /// hub.h_speak.polie.empty.title
  ///
  /// In en, this message translates to:
  /// **'No reply yet'**
  String get hubHSpeakNoReply;

  /// hub.h_speak.polie.empty.what
  ///
  /// In en, this message translates to:
  /// **'LingAI has not spoken.'**
  String get hubHSpeakPolieEmptyWhat;

  /// hub.h_speak.polie.empty.why
  ///
  /// In en, this message translates to:
  /// **'You have not held to talk.'**
  String get hubHSpeakPolieEmptyWhy;

  /// hub.h_speak.polie.empty.next
  ///
  /// In en, this message translates to:
  /// **'Hold to talk when you are ready.'**
  String get hubHSpeakPolieEmptyNext;

  /// hub.h_speak.polie.hold
  ///
  /// In en, this message translates to:
  /// **'Hold to talk'**
  String get hubHSpeakHoldToTalk;

  /// hub.h_speak.polie.error.what
  ///
  /// In en, this message translates to:
  /// **'The voice screen did not load.'**
  String get hubHSpeakPolieErrorWhat;

  /// hub.h_speak.polie.error.why
  ///
  /// In en, this message translates to:
  /// **'The tutor screen did not come back.'**
  String get hubHSpeakPolieErrorWhy;

  /// hub.h_speak.polie.offline.why
  ///
  /// In en, this message translates to:
  /// **'LingAI needs the network to answer.'**
  String get hubHSpeakPolieOfflineWhy;

  /// hub.h_play.title
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get hubHPlayTitle;

  /// hub.h_play.subtitle
  ///
  /// In en, this message translates to:
  /// **'Games sit on skill shelves.'**
  String get hubHPlaySubtitle;

  /// hub.h_play.shelf.tone
  ///
  /// In en, this message translates to:
  /// **'Tone & Sound'**
  String get hubHPlayShelfTone;

  /// hub.h_play.shelf.words
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get hubHPlayShelfWords;

  /// hub.h_play.shelf.grammar
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get hubHPlayShelfGrammar;

  /// hub.h_play.shelf.speaking
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get hubHPlayShelfSpeaking;

  /// hub.h_play.shelf.culture
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get hubHPlayShelfCulture;

  /// hub.h_play.shelf.traditional
  ///
  /// In en, this message translates to:
  /// **'Traditional'**
  String get hubHPlayShelfTraditional;

  /// hub.h_play.shelf.multiplayer
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get hubHPlayShelfMultiplayer;

  /// hub.h_play.toneForge
  ///
  /// In en, this message translates to:
  /// **'Tone Forge'**
  String get hubHPlayToneForge;

  /// hub.h_play.game.games
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get hubHPlayGameGames;

  /// hub.h_play.game.challengeFriend
  ///
  /// In en, this message translates to:
  /// **'Challenge Friend'**
  String get hubHPlayGameChallengeFriend;

  /// hub.h_play.game.flashcardFocus
  ///
  /// In en, this message translates to:
  /// **'Flashcard Focus'**
  String get hubHPlayGameFlashcardFocus;

  /// hub.h_play.game.apiLanguages
  ///
  /// In en, this message translates to:
  /// **'Games API Languages'**
  String get hubHPlayGameApiLanguages;

  /// hub.h_play.game.enhancedCatalog
  ///
  /// In en, this message translates to:
  /// **'Games Enhanced Catalog'**
  String get hubHPlayGameEnhancedCatalog;

  /// hub.h_play.game.matchingPairs
  ///
  /// In en, this message translates to:
  /// **'Matching Pairs'**
  String get hubHPlayGameMatchingPairs;

  /// hub.h_play.back
  ///
  /// In en, this message translates to:
  /// **'Back to Play'**
  String get hubHPlayBack;

  /// hub.h_play.notAvailable.title
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get hubHPlayNotAvailableTitle;

  /// hub.h_play.notAvailable.what
  ///
  /// In en, this message translates to:
  /// **'{name} is not available yet.'**
  String hubHPlayNotAvailableWhat(String name);

  /// hub.h_play.notAvailable.why
  ///
  /// In en, this message translates to:
  /// **'This screen is not built yet.'**
  String get hubHPlayNotAvailableWhy;

  /// hub.h_play.notAvailable.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Play.'**
  String get hubHPlayNotAvailableNext;

  /// hub.h_play.empty.what
  ///
  /// In en, this message translates to:
  /// **'The shelves have no games.'**
  String get hubHPlayEmptyWhat;

  /// hub.h_play.empty.why
  ///
  /// In en, this message translates to:
  /// **'No game came back.'**
  String get hubHPlayEmptyWhy;

  /// hub.h_play.empty.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get hubHPlayEmptyNext;

  /// hub.h_play.error.what
  ///
  /// In en, this message translates to:
  /// **'The game list did not open.'**
  String get hubHPlayErrorWhat;

  /// hub.h_play.error.why
  ///
  /// In en, this message translates to:
  /// **'The list did not come back.'**
  String get hubHPlayErrorWhy;

  /// hub.h_play.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get hubHPlayErrorNext;

  /// hub.h_play.offline.why
  ///
  /// In en, this message translates to:
  /// **'These games are not saved on the phone.'**
  String get hubHPlayOfflineWhy;

  /// hub.h_play.shelfEmpty.what
  ///
  /// In en, this message translates to:
  /// **'This shelf has no game.'**
  String get hubHPlayShelfEmptyWhat;

  /// hub.h_play.shelfEmpty.why
  ///
  /// In en, this message translates to:
  /// **'No game is listed on this shelf.'**
  String get hubHPlayShelfEmptyWhy;

  /// hub.h_play.shelfEmpty.next
  ///
  /// In en, this message translates to:
  /// **'Open the Arcade.'**
  String get hubHPlayShelfEmptyNext;

  /// hub.h_play.openArcade
  ///
  /// In en, this message translates to:
  /// **'Open the Arcade'**
  String get hubHPlayOpenArcade;

  /// hub.h_village.title
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get hubHVillageTitle;

  /// hub.h_village.map
  ///
  /// In en, this message translates to:
  /// **'Village map'**
  String get hubHVillageMap;

  /// hub.h_village.circles
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get hubHVillageCircles;

  /// hub.h_village.square
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get hubHVillageSquare;

  /// hub.h_village.chats
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get hubHVillageChats;

  /// hub.h_village.status
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get hubHVillageStatus;

  /// hub.h_village.clips
  ///
  /// In en, this message translates to:
  /// **'Clips'**
  String get hubHVillageClips;

  /// hub.h_village.radio
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get hubHVillageRadio;

  /// hub.h_village.school
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get hubHVillageSchool;

  /// hub.h_village.elderHut
  ///
  /// In en, this message translates to:
  /// **'Elder Hut'**
  String get hubHVillageElderHut;

  /// hub.h_village.corrections
  ///
  /// In en, this message translates to:
  /// **'Corrections'**
  String get hubHVillageCorrections;

  /// hub.h_village.create
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get hubHVillageCreate;

  /// hub.h_village.verify
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get hubHVillageVerify;

  /// hub.h_village.back
  ///
  /// In en, this message translates to:
  /// **'Back to Village'**
  String get hubHVillageBack;

  /// hub.h_village.locked
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get hubHVillageLocked;

  /// hub.h_village.preview
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get hubHVillagePreview;

  /// hub.h_village.openAnyway
  ///
  /// In en, this message translates to:
  /// **'Open anyway'**
  String get hubHVillageOpenAnyway;

  /// hub.h_village.guardian
  ///
  /// In en, this message translates to:
  /// **'A guardian must open this.'**
  String get hubHVillageGuardian;

  /// hub.h_village.unlocksA2
  ///
  /// In en, this message translates to:
  /// **'Unlocks at A2.'**
  String get hubHVillageUnlocksA2;

  /// hub.h_village.unlocksB1
  ///
  /// In en, this message translates to:
  /// **'Unlocks at B1.'**
  String get hubHVillageUnlocksB1;

  /// hub.h_village.lockedSemantics
  ///
  /// In en, this message translates to:
  /// **'{name}, Locked. {line}'**
  String hubHVillageLockedSemantics(String name, String line);

  /// hub.h_village.notAvailable.title
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get hubHVillageNotAvailableTitle;

  /// hub.h_village.notAvailable.what
  ///
  /// In en, this message translates to:
  /// **'{name} is not available yet.'**
  String hubHVillageNotAvailableWhat(String name);

  /// hub.h_village.notAvailable.why
  ///
  /// In en, this message translates to:
  /// **'This screen is not built yet.'**
  String get hubHVillageNotAvailableWhy;

  /// hub.h_village.notAvailable.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Village.'**
  String get hubHVillageNotAvailableNext;

  /// hub.h_village.empty.what
  ///
  /// In en, this message translates to:
  /// **'No places yet.'**
  String get hubHVillageEmptyWhat;

  /// hub.h_village.empty.why
  ///
  /// In en, this message translates to:
  /// **'The place list is empty.'**
  String get hubHVillageEmptyWhy;

  /// hub.h_village.empty.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get hubHVillageEmptyNext;

  /// hub.h_village.error.what
  ///
  /// In en, this message translates to:
  /// **'Village did not open.'**
  String get hubHVillageErrorWhat;

  /// hub.h_village.error.why
  ///
  /// In en, this message translates to:
  /// **'The place list did not come back.'**
  String get hubHVillageErrorWhy;

  /// hub.h_village.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get hubHVillageErrorNext;

  /// hub.h_village.offline.why
  ///
  /// In en, this message translates to:
  /// **'Village is not saved on the phone.'**
  String get hubHVillageOfflineWhy;

  /// hub.h_me.title
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get hubHMeTitle;

  /// hub.h_me.profile
  ///
  /// In en, this message translates to:
  /// **'Profile and avatar'**
  String get hubHMeProfile;

  /// hub.h_me.progress
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get hubHMeProgress;

  /// hub.h_me.achievements
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get hubHMeAchievements;

  /// hub.h_me.leagues
  ///
  /// In en, this message translates to:
  /// **'Leagues'**
  String get hubHMeLeagues;

  /// hub.h_me.family
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get hubHMeFamily;

  /// hub.h_me.plus
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get hubHMePlus;

  /// hub.h_me.settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get hubHMeSettings;

  /// hub.h_me.about
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get hubHMeAbout;

  /// hub.h_me.back
  ///
  /// In en, this message translates to:
  /// **'Back to Me'**
  String get hubHMeBack;

  /// hub.h_me.leave
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get hubHMeLeave;

  /// hub.h_me.notAvailable.title
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get hubHMeNotAvailableTitle;

  /// hub.h_me.notAvailable.what
  ///
  /// In en, this message translates to:
  /// **'{name} is not available yet.'**
  String hubHMeNotAvailableWhat(String name);

  /// hub.h_me.notAvailable.why
  ///
  /// In en, this message translates to:
  /// **'This screen is not built yet.'**
  String get hubHMeNotAvailableWhy;

  /// hub.h_me.notAvailable.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Me.'**
  String get hubHMeNotAvailableNext;

  /// hub.h_me.empty.what
  ///
  /// In en, this message translates to:
  /// **'Me has nothing to open yet.'**
  String get hubHMeEmptyWhat;

  /// hub.h_me.empty.why
  ///
  /// In en, this message translates to:
  /// **'No profile is saved.'**
  String get hubHMeEmptyWhy;

  /// hub.h_me.empty.next
  ///
  /// In en, this message translates to:
  /// **'Open Profile and avatar.'**
  String get hubHMeEmptyNext;

  /// hub.h_me.openProfile
  ///
  /// In en, this message translates to:
  /// **'Open Profile'**
  String get hubHMeOpenProfile;

  /// hub.h_me.error.what
  ///
  /// In en, this message translates to:
  /// **'Me did not open.'**
  String get hubHMeErrorWhat;

  /// hub.h_me.error.why
  ///
  /// In en, this message translates to:
  /// **'The list did not come back.'**
  String get hubHMeErrorWhy;

  /// hub.h_me.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get hubHMeErrorNext;

  /// hub.h_me.offline.why
  ///
  /// In en, this message translates to:
  /// **'Me is not saved on the phone.'**
  String get hubHMeOfflineWhy;

  /// hub.h_me.profile.noName
  ///
  /// In en, this message translates to:
  /// **'No name is saved.'**
  String get hubHMeNoName;

  /// hub.h_me.profile.noAvatar
  ///
  /// In en, this message translates to:
  /// **'No avatar is saved.'**
  String get hubHMeNoAvatar;

  /// hub.h_me.profile.avatar
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get hubHMeAvatar;

  /// hub.h_me.profile.empty.what
  ///
  /// In en, this message translates to:
  /// **'No profile is saved on this phone.'**
  String get hubHMeProfileEmptyWhat;

  /// hub.h_me.profile.empty.why
  ///
  /// In en, this message translates to:
  /// **'A name and avatar have not been saved.'**
  String get hubHMeProfileEmptyWhy;

  /// hub.h_me.profile.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Me.'**
  String get hubHMeProfileEmptyNext;

  /// lens.bridge
  ///
  /// In en, this message translates to:
  /// **'Conversation Bridge'**
  String get lensBridge;

  /// lens.permission.what
  ///
  /// In en, this message translates to:
  /// **'The camera is blocked.'**
  String get lensPermissionWhat;

  /// lens.permission.why
  ///
  /// In en, this message translates to:
  /// **'LingAfriq does not have permission to use the camera.'**
  String get lensPermissionWhy;

  /// lens.permission.next
  ///
  /// In en, this message translates to:
  /// **'Open Settings and allow the camera.'**
  String get lensPermissionNext;

  /// lens.offline.translate.why
  ///
  /// In en, this message translates to:
  /// **'Live Translate needs the network to listen and translate.'**
  String get lensOfflineTranslateWhy;

  /// lens.recognizer.missing.what
  ///
  /// In en, this message translates to:
  /// **'Point & Say cannot name this offline.'**
  String get lensRecognizerMissingWhat;

  /// lens.recognizer.missing.why
  ///
  /// In en, this message translates to:
  /// **'The on-device recognizer is not on this phone.'**
  String get lensRecognizerMissingWhy;

  /// lens.recognizer.missing.next
  ///
  /// In en, this message translates to:
  /// **'Connect, then open Point & Say again. This phone has no on-device recognizer.'**
  String get lensRecognizerMissingNext;

  /// lens.dictionary.empty.what
  ///
  /// In en, this message translates to:
  /// **'No word is open.'**
  String get lensNoWordWhat;

  /// lens.dictionary.empty.why
  ///
  /// In en, this message translates to:
  /// **'Point & Say has not named a word.'**
  String get lensNoWordWhy;

  /// lens.dictionary.empty.next
  ///
  /// In en, this message translates to:
  /// **'Point at one thing, then open Living Dictionary.'**
  String get lensNoWordNext;

  /// practice.game.playing
  ///
  /// In en, this message translates to:
  /// **'Practice game'**
  String get practiceGamePlayingLabel;

  /// practice.game.save_failed.what
  ///
  /// In en, this message translates to:
  /// **'This round was not saved.'**
  String get practiceGameSaveFailedWhat;

  /// practice.game.save_failed.why
  ///
  /// In en, this message translates to:
  /// **'The learner record did not reach the outbox.'**
  String get practiceGameSaveFailedWhy;

  /// practice.game.save_failed.next
  ///
  /// In en, this message translates to:
  /// **'Try again. This round is not marked saved.'**
  String get practiceGameSaveFailedNext;

  /// practice.game.retry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get practiceGameRetry;

  /// practice.game.saved
  ///
  /// In en, this message translates to:
  /// **'Saved to your learner record.'**
  String get practiceGameSaved;

  /// practice.game.unavailable
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get practiceGameUnavailable;

  /// directory. Title of the All features list
  ///
  /// In en, this message translates to:
  /// **'All features'**
  String get directoryTitle;

  /// directory. Spoken name for the All features button
  ///
  /// In en, this message translates to:
  /// **'Open all features'**
  String get directoryOpenSemantics;

  /// directory. Search field label
  ///
  /// In en, this message translates to:
  /// **'Search features'**
  String get directorySearchLabel;

  /// directory. Word on a locked feature
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get directoryLocked;

  /// directory. Unlock line for a locked feature
  ///
  /// In en, this message translates to:
  /// **'Unlocks at {stage}.'**
  String directoryUnlocksAt(String stage);

  /// directory. Preview button
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get directoryPreview;

  /// directory. Spoken name for an open feature
  ///
  /// In en, this message translates to:
  /// **'Open {feature}'**
  String directoryOpenFeature(String feature);

  /// directory. Spoken name for a locked feature
  ///
  /// In en, this message translates to:
  /// **'{feature}, Locked. Unlocks at {stage}. {preview}'**
  String directoryLockedSemantics(String feature, String stage, String preview);

  /// directory. Title when search matches nothing
  ///
  /// In en, this message translates to:
  /// **'No match'**
  String get directoryEmptyTitle;

  /// directory. What happened when search matches nothing
  ///
  /// In en, this message translates to:
  /// **'Nothing matches {query}.'**
  String directoryEmptyWhat(String query);

  /// directory. Why search matches nothing
  ///
  /// In en, this message translates to:
  /// **'That name is not in the directory.'**
  String get directoryEmptyWhy;

  /// directory. What to do when search matches nothing
  ///
  /// In en, this message translates to:
  /// **'Try another name.'**
  String get directoryEmptyNext;

  /// directory. Button that clears the search
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get directoryEmptyAction;

  /// directory. Back from All features
  ///
  /// In en, this message translates to:
  /// **'Back to Me'**
  String get directoryBack;

  /// rev.rv_me.handle.title
  ///
  /// In en, this message translates to:
  /// **'Global handle'**
  String get revRvMeHandleTitle;

  /// rev.rv_me.handle.empty.what
  ///
  /// In en, this message translates to:
  /// **'No handle is saved.'**
  String get revRvMeHandleEmptyWhat;

  /// rev.rv_me.handle.empty.why
  ///
  /// In en, this message translates to:
  /// **'Friends cannot find you by a handle yet.'**
  String get revRvMeHandleEmptyWhy;

  /// rev.rv_me.handle.empty.next
  ///
  /// In en, this message translates to:
  /// **'Choose a handle.'**
  String get revRvMeHandleEmptyNext;

  /// rev.rv_me.handle.choose
  ///
  /// In en, this message translates to:
  /// **'Choose a handle'**
  String get revRvMeHandleChoose;

  /// rev.rv_me.handle.error.what
  ///
  /// In en, this message translates to:
  /// **'The handle did not open.'**
  String get revRvMeHandleErrorWhat;

  /// rev.rv_me.handle.error.why
  ///
  /// In en, this message translates to:
  /// **'The saved handle did not come back.'**
  String get revRvMeHandleErrorWhy;

  /// rev.rv_me.handle.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvMeHandleErrorNext;

  /// rev.rv_me.handle.offline.why
  ///
  /// In en, this message translates to:
  /// **'The handle is not saved on the phone.'**
  String get revRvMeHandleOfflineWhy;

  /// rev.rv_me.handle.current
  ///
  /// In en, this message translates to:
  /// **'Current handle'**
  String get revRvMeHandleCurrent;

  /// rev.rv_me.handle.field
  ///
  /// In en, this message translates to:
  /// **'Handle'**
  String get revRvMeHandleField;

  /// rev.rv_me.handle.hint
  ///
  /// In en, this message translates to:
  /// **'Type the handle you want.'**
  String get revRvMeHandleHint;

  /// rev.rv_me.handle.server
  ///
  /// In en, this message translates to:
  /// **'The server checks that this handle is unique and not profane.'**
  String get revRvMeHandleServer;

  /// rev.rv_me.handle.save
  ///
  /// In en, this message translates to:
  /// **'Save handle'**
  String get revRvMeHandleSave;

  /// rev.rv_me.handle.saved
  ///
  /// In en, this message translates to:
  /// **'Handle saved.'**
  String get revRvMeHandleSaved;

  /// rev.rv_me.handle.needed
  ///
  /// In en, this message translates to:
  /// **'Enter a handle before saving.'**
  String get revRvMeHandleNeeded;

  /// Call history row: stored target-language minutes for a call.
  ///
  /// In en, this message translates to:
  /// **'{count} target-language min'**
  String callHistory115TargetMinutes(int count);

  /// Call history row: stored words learned during a call.
  ///
  /// In en, this message translates to:
  /// **'{count} words learned'**
  String callHistory115WordsLearned(int count);

  /// rev.rv_me.handle.rejected
  ///
  /// In en, this message translates to:
  /// **'The server rejected this handle.'**
  String get revRvMeHandleRejected;

  /// Inline note under the handle field when the server says the typed handle is free.
  ///
  /// In en, this message translates to:
  /// **'This handle is available.'**
  String get handleAvailableInline;

  /// rev.rv_me.handle.check.what
  ///
  /// In en, this message translates to:
  /// **'The handle was not saved.'**
  String get revRvMeHandleCheckWhat;

  /// rev.rv_me.handle.check.why
  ///
  /// In en, this message translates to:
  /// **'Uniqueness and profanity could not be checked.'**
  String get revRvMeHandleCheckWhy;

  /// rev.rv_me.handle.check.next
  ///
  /// In en, this message translates to:
  /// **'Try again. Nothing was saved.'**
  String get revRvMeHandleCheckNext;

  /// rev.rv_me.handle.saveError.what
  ///
  /// In en, this message translates to:
  /// **'The handle was not saved.'**
  String get revRvMeHandleSaveWhat;

  /// rev.rv_me.handle.saveError.why
  ///
  /// In en, this message translates to:
  /// **'The server did not keep this handle.'**
  String get revRvMeHandleSaveWhy;

  /// rev.rv_me.handle.saveError.next
  ///
  /// In en, this message translates to:
  /// **'Try again. Nothing was saved.'**
  String get revRvMeHandleSaveNext;

  /// rev.rv_me.about.empty.what
  ///
  /// In en, this message translates to:
  /// **'No story is saved.'**
  String get revRvMeAboutEmptyWhat;

  /// rev.rv_me.about.empty.why
  ///
  /// In en, this message translates to:
  /// **'About has nothing to show.'**
  String get revRvMeAboutEmptyWhy;

  /// rev.rv_me.about.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Me.'**
  String get revRvMeAboutEmptyNext;

  /// rev.rv_me.about.error.what
  ///
  /// In en, this message translates to:
  /// **'About did not open.'**
  String get revRvMeAboutErrorWhat;

  /// rev.rv_me.about.error.why
  ///
  /// In en, this message translates to:
  /// **'The story did not come back.'**
  String get revRvMeAboutErrorWhy;

  /// rev.rv_me.about.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvMeAboutErrorNext;

  /// rev.rv_me.about.offline.why
  ///
  /// In en, this message translates to:
  /// **'About is not saved on the phone.'**
  String get revRvMeAboutOfflineWhy;

  /// rev.rv_today.challenges.empty.what
  ///
  /// In en, this message translates to:
  /// **'No challenges are saved.'**
  String get revRvTodayChallengesEmptyWhat;

  /// rev.rv_today.challenges.empty.why
  ///
  /// In en, this message translates to:
  /// **'Today has no challenge list yet.'**
  String get revRvTodayChallengesEmptyWhy;

  /// rev.rv_today.challenges.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Today.'**
  String get revRvTodayChallengesEmptyNext;

  /// rev.rv_today.challenges.error.what
  ///
  /// In en, this message translates to:
  /// **'Challenges did not open.'**
  String get revRvTodayChallengesErrorWhat;

  /// rev.rv_today.challenges.error.why
  ///
  /// In en, this message translates to:
  /// **'The challenge list did not come back.'**
  String get revRvTodayChallengesErrorWhy;

  /// rev.rv_today.challenges.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvTodayChallengesErrorNext;

  /// rev.rv_today.challenges.offline.why
  ///
  /// In en, this message translates to:
  /// **'Challenges are not saved on the phone.'**
  String get revRvTodayChallengesOfflineWhy;

  /// rev.rv_today.challenges.progress
  ///
  /// In en, this message translates to:
  /// **'{current} of {target}'**
  String revRvTodayChallengesProgress(int current, int target);

  /// rev.rv_learn.review.title
  ///
  /// In en, this message translates to:
  /// **'Review dashboard'**
  String get revRvLearnReviewDashboard;

  /// rev.rv_learn.review.empty.what
  ///
  /// In en, this message translates to:
  /// **'No review is saved.'**
  String get revRvLearnReviewEmptyWhat;

  /// rev.rv_learn.review.empty.why
  ///
  /// In en, this message translates to:
  /// **'There is no review to show.'**
  String get revRvLearnReviewEmptyWhy;

  /// rev.rv_learn.review.empty.next
  ///
  /// In en, this message translates to:
  /// **'Open Path and start a lesson.'**
  String get revRvLearnReviewEmptyNext;

  /// rev.rv_learn.review.fail.what
  ///
  /// In en, this message translates to:
  /// **'The review did not open.'**
  String get revRvLearnReviewFailWhat;

  /// rev.rv_learn.review.fail.why
  ///
  /// In en, this message translates to:
  /// **'The review list did not come back.'**
  String get revRvLearnReviewFailWhy;

  /// rev.rv_learn.review.fail.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvLearnReviewFailNext;

  /// rev.rv_learn.review.offline.why
  ///
  /// In en, this message translates to:
  /// **'This review is not saved on the phone.'**
  String get revRvLearnReviewOfflineWhy;

  /// rev.rv_learn.vocab.title
  ///
  /// In en, this message translates to:
  /// **'Vocabulary dashboard'**
  String get revRvLearnVocabDashboard;

  /// rev.rv_learn.vocab.empty.what
  ///
  /// In en, this message translates to:
  /// **'No saved word yet.'**
  String get revRvLearnVocabEmptyWhat;

  /// rev.rv_learn.vocab.empty.why
  ///
  /// In en, this message translates to:
  /// **'Words you save show up here.'**
  String get revRvLearnVocabEmptyWhy;

  /// rev.rv_learn.vocab.empty.next
  ///
  /// In en, this message translates to:
  /// **'Long-press a target-language word and save it.'**
  String get revRvLearnVocabEmptyNext;

  /// rev.rv_learn.vocab.fail.what
  ///
  /// In en, this message translates to:
  /// **'The word list did not open.'**
  String get revRvLearnVocabFailWhat;

  /// rev.rv_learn.vocab.fail.why
  ///
  /// In en, this message translates to:
  /// **'The saved words did not come back.'**
  String get revRvLearnVocabFailWhy;

  /// rev.rv_learn.vocab.fail.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvLearnVocabFailNext;

  /// rev.rv_learn.vocab.offline.why
  ///
  /// In en, this message translates to:
  /// **'These words are not saved on the phone.'**
  String get revRvLearnVocabOfflineWhy;

  /// rev.rv_learn.recap.empty.title
  ///
  /// In en, this message translates to:
  /// **'No recap yet'**
  String get revRvLearnRecapEmptyTitle;

  /// rev.rv_learn.recap.empty.what
  ///
  /// In en, this message translates to:
  /// **'This lesson has no recap.'**
  String get revRvLearnRecapEmptyWhat;

  /// rev.rv_learn.recap.empty.why
  ///
  /// In en, this message translates to:
  /// **'The lesson has not been finished.'**
  String get revRvLearnRecapEmptyWhy;

  /// rev.rv_learn.recap.empty.next
  ///
  /// In en, this message translates to:
  /// **'Open Path and start a lesson.'**
  String get revRvLearnRecapEmptyNext;

  /// rev.rv_learn.recap.fail.what
  ///
  /// In en, this message translates to:
  /// **'The recap did not open.'**
  String get revRvLearnRecapFailWhat;

  /// rev.rv_learn.recap.fail.why
  ///
  /// In en, this message translates to:
  /// **'The lesson recap did not come back.'**
  String get revRvLearnRecapFailWhy;

  /// rev.rv_learn.recap.fail.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvLearnRecapFailNext;

  /// rev.rv_learn.recap.offline.why
  ///
  /// In en, this message translates to:
  /// **'This recap is not saved on the phone.'**
  String get revRvLearnRecapOfflineWhy;

  /// rev.rv_learn.recap.words
  ///
  /// In en, this message translates to:
  /// **'Words from this lesson'**
  String get revRvLearnRecapWords;

  /// rev.rv_learn.downloads.empty.title
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved'**
  String get revRvLearnDownloadsEmptyTitle;

  /// rev.rv_learn.downloads.empty.what
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved on the phone.'**
  String get revRvLearnDownloadsEmptyWhat;

  /// rev.rv_learn.downloads.empty.why
  ///
  /// In en, this message translates to:
  /// **'No lesson pack is on this phone.'**
  String get revRvLearnDownloadsEmptyWhy;

  /// rev.rv_learn.downloads.empty.next
  ///
  /// In en, this message translates to:
  /// **'Open Path and choose a lesson to save.'**
  String get revRvLearnDownloadsEmptyNext;

  /// rev.rv_learn.downloads.fail.what
  ///
  /// In en, this message translates to:
  /// **'The download did not finish.'**
  String get revRvLearnDownloadsFailWhat;

  /// rev.rv_learn.downloads.fail.why
  ///
  /// In en, this message translates to:
  /// **'The lesson pack did not come back.'**
  String get revRvLearnDownloadsFailWhy;

  /// rev.rv_learn.downloads.fail.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvLearnDownloadsFailNext;

  /// rev.rv_learn.downloads.storage.unknown
  ///
  /// In en, this message translates to:
  /// **'Storage use is unknown.'**
  String get revRvLearnDownloadsStorageUnknown;

  /// rev.rv_learn.downloads.storage
  ///
  /// In en, this message translates to:
  /// **'Storage use: {size}'**
  String revRvLearnDownloadsStorage(String size);

  /// rev.rv_learn.downloads.progress
  ///
  /// In en, this message translates to:
  /// **'Download in progress.'**
  String get revRvLearnDownloadsInProgress;

  /// rev.rv_shadow.empty.what
  ///
  /// In en, this message translates to:
  /// **'No clip is ready.'**
  String get revRvShadowEmptyWhat;

  /// rev.rv_shadow.empty.why
  ///
  /// In en, this message translates to:
  /// **'Shadowing has nothing to play.'**
  String get revRvShadowEmptyWhy;

  /// rev.rv_shadow.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Speak.'**
  String get revRvShadowEmptyNext;

  /// rev.rv_shadow.attempt.empty.what
  ///
  /// In en, this message translates to:
  /// **'No attempt yet.'**
  String get revRvShadowNoAttemptWhat;

  /// rev.rv_shadow.attempt.empty.why
  ///
  /// In en, this message translates to:
  /// **'You have not spoken this clip.'**
  String get revRvShadowNoAttemptWhy;

  /// rev.rv_shadow.attempt.empty.next
  ///
  /// In en, this message translates to:
  /// **'Record when you are ready.'**
  String get revRvShadowNoAttemptNext;

  /// rev.rv_shadow.record
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get revRvShadowRecord;

  /// rev.rv_shadow.error.what
  ///
  /// In en, this message translates to:
  /// **'Shadowing did not open.'**
  String get revRvShadowErrorWhat;

  /// rev.rv_shadow.error.why
  ///
  /// In en, this message translates to:
  /// **'The clip did not come back.'**
  String get revRvShadowErrorWhy;

  /// rev.rv_shadow.scoreError.what
  ///
  /// In en, this message translates to:
  /// **'The attempt was not scored.'**
  String get revRvShadowScoreErrorWhat;

  /// rev.rv_shadow.scoreError.why
  ///
  /// In en, this message translates to:
  /// **'Nothing from that attempt is still on screen.'**
  String get revRvShadowScoreErrorWhy;

  /// rev.rv_shadow.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvShadowErrorNext;

  /// rev.rv_shadow.practice
  ///
  /// In en, this message translates to:
  /// **'Pronunciation scoring is unavailable. You can keep practicing without a ranked score.'**
  String get revRvShadowPractice;

  /// rev.rv_shadow.unsure
  ///
  /// In en, this message translates to:
  /// **'We could not score this clearly. No score is shown.'**
  String get revRvShadowUnsure;

  /// rev.rv_shadow.score.label
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get revRvShadowScoreLabel;

  /// rev.rv_shadow.score.value
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String revRvShadowScoreValue(int percent);

  /// rev.rv_shadow.offline.why
  ///
  /// In en, this message translates to:
  /// **'Shadowing is not saved on the phone.'**
  String get revRvShadowOfflineWhy;

  /// rev.rv_audio.following
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get revRvAudioFollowing;

  /// rev.rv_audio.followers
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get revRvAudioFollowers;

  /// rev.rv_audio.scheduled
  ///
  /// In en, this message translates to:
  /// **'Scheduled sessions'**
  String get revRvAudioScheduled;

  /// rev.rv_audio.speak
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get revRvAudioSpeak;

  /// rev.rv_audio.host
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get revRvAudioHost;

  /// rev.rv_audio.back
  ///
  /// In en, this message translates to:
  /// **'Back to Radio'**
  String get revRvAudioBack;

  /// rev.rv_audio.following.empty.what
  ///
  /// In en, this message translates to:
  /// **'No one is on this list.'**
  String get revRvAudioFollowingEmptyWhat;

  /// rev.rv_audio.following.empty.why
  ///
  /// In en, this message translates to:
  /// **'There is no one to show.'**
  String get revRvAudioFollowingEmptyWhy;

  /// rev.rv_audio.following.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Radio.'**
  String get revRvAudioFollowingEmptyNext;

  /// rev.rv_audio.following.fail.what
  ///
  /// In en, this message translates to:
  /// **'The list did not open.'**
  String get revRvAudioFollowingFailWhat;

  /// rev.rv_audio.following.fail.why
  ///
  /// In en, this message translates to:
  /// **'The list did not come back.'**
  String get revRvAudioFollowingFailWhy;

  /// rev.rv_audio.following.fail.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvAudioFollowingFailNext;

  /// rev.rv_audio.following.offline.why
  ///
  /// In en, this message translates to:
  /// **'This list is not saved on the phone.'**
  String get revRvAudioFollowingOfflineWhy;

  /// rev.rv_audio.scheduled.empty.what
  ///
  /// In en, this message translates to:
  /// **'No session is scheduled.'**
  String get revRvAudioScheduledEmptyWhat;

  /// rev.rv_audio.scheduled.empty.why
  ///
  /// In en, this message translates to:
  /// **'There is no session to show.'**
  String get revRvAudioScheduledEmptyWhy;

  /// rev.rv_audio.scheduled.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Radio.'**
  String get revRvAudioScheduledEmptyNext;

  /// rev.rv_audio.scheduled.fail.what
  ///
  /// In en, this message translates to:
  /// **'The sessions did not open.'**
  String get revRvAudioScheduledFailWhat;

  /// rev.rv_audio.scheduled.fail.why
  ///
  /// In en, this message translates to:
  /// **'The session list did not come back.'**
  String get revRvAudioScheduledFailWhy;

  /// rev.rv_audio.scheduled.fail.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvAudioScheduledFailNext;

  /// rev.rv_audio.scheduled.offline.why
  ///
  /// In en, this message translates to:
  /// **'These sessions are not saved on the phone.'**
  String get revRvAudioScheduledOfflineWhy;

  /// rev.rv_audio.hostedBy
  ///
  /// In en, this message translates to:
  /// **'Hosted by {name}'**
  String revRvAudioHostedBy(String name);

  /// rev.rv_audio.session.semantics
  ///
  /// In en, this message translates to:
  /// **'Scheduled session: {name}.'**
  String revRvAudioSessionSemantics(String name);

  /// rev.rv_audio.session.when
  ///
  /// In en, this message translates to:
  /// **'{date} {time}'**
  String revRvAudioSessionWhen(String date, String time);

  /// unlock.locked
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get unlockLocked;

  /// unlock.unlocksAt
  ///
  /// In en, this message translates to:
  /// **'Unlocks at {stage}.'**
  String unlockUnlocksAt(String stage);

  /// unlock.stage.day1
  ///
  /// In en, this message translates to:
  /// **'Day 1'**
  String get unlockStageDay1;

  /// unlock.stage.account
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get unlockStageAccount;

  /// unlock.stage.week1
  ///
  /// In en, this message translates to:
  /// **'Week 1 or A1 unit 3'**
  String get unlockStageWeek1;

  /// unlock.stage.a2
  ///
  /// In en, this message translates to:
  /// **'A2'**
  String get unlockStageA2;

  /// unlock.stage.b1
  ///
  /// In en, this message translates to:
  /// **'B1'**
  String get unlockStageB1;

  /// unlock.native
  ///
  /// In en, this message translates to:
  /// **'Unlocks for native speakers.'**
  String get unlockNative;

  /// unlock.preview
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get unlockPreview;

  /// unlock.openAnyway
  ///
  /// In en, this message translates to:
  /// **'Open anyway'**
  String get unlockOpenAnyway;

  /// unlock.preview.note
  ///
  /// In en, this message translates to:
  /// **'This preview does not mark a lesson done.'**
  String get unlockPreviewNote;

  /// unlock.opened
  ///
  /// In en, this message translates to:
  /// **'{name} is open.'**
  String unlockOpened(String name);

  /// unlock.safety
  ///
  /// In en, this message translates to:
  /// **'A guardian must open this.'**
  String get unlockSafety;

  /// unlock.semantics
  ///
  /// In en, this message translates to:
  /// **'{name}, Locked. {line}'**
  String unlockSemantics(String name, String line);

  /// unlock.back
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get unlockBack;

  /// unlock.feature.today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get unlockFeatureToday;

  /// unlock.feature.firstUnit
  ///
  /// In en, this message translates to:
  /// **'First unit'**
  String get unlockFeatureFirstUnit;

  /// unlock.feature.polieBasic
  ///
  /// In en, this message translates to:
  /// **'LingAI basic'**
  String get unlockFeaturePolieBasic;

  /// unlock.feature.lens
  ///
  /// In en, this message translates to:
  /// **'Lens'**
  String get unlockFeatureLens;

  /// unlock.feature.games
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get unlockFeatureGames;

  /// unlock.feature.wordCard
  ///
  /// In en, this message translates to:
  /// **'Word Card'**
  String get unlockFeatureWordCard;

  /// unlock.feature.magazine
  ///
  /// In en, this message translates to:
  /// **'Magazine'**
  String get unlockFeatureMagazine;

  /// unlock.feature.events
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get unlockFeatureEvents;

  /// unlock.feature.streaks
  ///
  /// In en, this message translates to:
  /// **'Streaks'**
  String get unlockFeatureStreaks;

  /// unlock.feature.circles
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get unlockFeatureCircles;

  /// unlock.feature.square
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get unlockFeatureSquare;

  /// unlock.feature.globalHandle
  ///
  /// In en, this message translates to:
  /// **'Global handle'**
  String get unlockFeatureGlobalHandle;

  /// unlock.feature.personas
  ///
  /// In en, this message translates to:
  /// **'Personas'**
  String get unlockFeaturePersonas;

  /// unlock.feature.scenarios
  ///
  /// In en, this message translates to:
  /// **'Scenarios'**
  String get unlockFeatureScenarios;

  /// unlock.feature.chats
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get unlockFeatureChats;

  /// unlock.feature.status
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get unlockFeatureStatus;

  /// unlock.feature.practice
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get unlockFeaturePractice;

  /// unlock.feature.clips
  ///
  /// In en, this message translates to:
  /// **'Clips'**
  String get unlockFeatureClips;

  /// unlock.feature.nativeCorrections
  ///
  /// In en, this message translates to:
  /// **'Native Corrections'**
  String get unlockFeatureNativeCorrections;

  /// unlock.feature.passport
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get unlockFeaturePassport;

  /// unlock.feature.codeSwitch
  ///
  /// In en, this message translates to:
  /// **'Code-Switch'**
  String get unlockFeatureCodeSwitch;

  /// unlock.feature.respect
  ///
  /// In en, this message translates to:
  /// **'Respect'**
  String get unlockFeatureRespect;

  /// unlock.feature.radio
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get unlockFeatureRadio;

  /// unlock.feature.create
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get unlockFeatureCreate;

  /// unlock.feature.hostRooms
  ///
  /// In en, this message translates to:
  /// **'Host rooms'**
  String get unlockFeatureHostRooms;

  /// unlock.feature.mentoring
  ///
  /// In en, this message translates to:
  /// **'Mentoring'**
  String get unlockFeatureMentoring;

  /// unlock.feature.contribute
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get unlockFeatureContribute;

  /// unlock.feature.verify
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get unlockFeatureVerify;

  /// unlock.feature.calls
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get unlockFeatureCalls;

  /// unlock.feature.publicPost
  ///
  /// In en, this message translates to:
  /// **'Public post'**
  String get unlockFeaturePublicPost;

  /// unlock.feature.unknown
  ///
  /// In en, this message translates to:
  /// **'This feature'**
  String get unlockFeatureUnknown;

  /// hub.h_speak.roleplaySummary
  ///
  /// In en, this message translates to:
  /// **'Scenario summary'**
  String get hubHSpeakRoleplaySummary;

  /// hub.h_speak.roleplayProgress
  ///
  /// In en, this message translates to:
  /// **'Roleplay progress'**
  String get hubHSpeakRoleplayProgress;

  /// rev.rv_speak.coach.empty.what
  ///
  /// In en, this message translates to:
  /// **'No conversation is saved.'**
  String get revRvSpeakCoachEmptyWhat;

  /// rev.rv_speak.coach.empty.why
  ///
  /// In en, this message translates to:
  /// **'There is no conversation story to show.'**
  String get revRvSpeakCoachEmptyWhy;

  /// rev.rv_speak.coach.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Speak.'**
  String get revRvSpeakCoachEmptyNext;

  /// rev.rv_speak.coach.error.what
  ///
  /// In en, this message translates to:
  /// **'Coach insights did not open.'**
  String get revRvSpeakCoachErrorWhat;

  /// rev.rv_speak.coach.error.why
  ///
  /// In en, this message translates to:
  /// **'The conversation story did not come back.'**
  String get revRvSpeakCoachErrorWhy;

  /// rev.rv_speak.coach.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvSpeakCoachErrorNext;

  /// rev.rv_speak.coach.offline.why
  ///
  /// In en, this message translates to:
  /// **'Coach insights are not saved on the phone.'**
  String get revRvSpeakCoachOfflineWhy;

  /// rev.rv_speak.summary.empty.what
  ///
  /// In en, this message translates to:
  /// **'No scenario summary is ready.'**
  String get revRvSpeakSummaryEmptyWhat;

  /// rev.rv_speak.summary.empty.why
  ///
  /// In en, this message translates to:
  /// **'No completed scenario is saved.'**
  String get revRvSpeakSummaryEmptyWhy;

  /// rev.rv_speak.summary.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Speak.'**
  String get revRvSpeakSummaryEmptyNext;

  /// rev.rv_speak.summary.error.what
  ///
  /// In en, this message translates to:
  /// **'The scenario summary did not open.'**
  String get revRvSpeakSummaryErrorWhat;

  /// rev.rv_speak.summary.error.why
  ///
  /// In en, this message translates to:
  /// **'Nothing from that scenario is still on screen.'**
  String get revRvSpeakSummaryErrorWhy;

  /// rev.rv_speak.summary.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvSpeakSummaryErrorNext;

  /// rev.rv_speak.summary.offline.why
  ///
  /// In en, this message translates to:
  /// **'This summary is not saved on the phone.'**
  String get revRvSpeakSummaryOfflineWhy;

  /// rev.rv_speak.progress.empty.what
  ///
  /// In en, this message translates to:
  /// **'No scenarios are listed.'**
  String get revRvSpeakProgressEmptyWhat;

  /// rev.rv_speak.progress.empty.why
  ///
  /// In en, this message translates to:
  /// **'No completed scenario is saved.'**
  String get revRvSpeakProgressEmptyWhy;

  /// rev.rv_speak.progress.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Speak.'**
  String get revRvSpeakProgressEmptyNext;

  /// rev.rv_speak.progress.error.what
  ///
  /// In en, this message translates to:
  /// **'Roleplay progress did not open.'**
  String get revRvSpeakProgressErrorWhat;

  /// rev.rv_speak.progress.error.why
  ///
  /// In en, this message translates to:
  /// **'The scenario list did not come back.'**
  String get revRvSpeakProgressErrorWhy;

  /// rev.rv_speak.progress.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvSpeakProgressErrorNext;

  /// rev.rv_speak.progress.offline.why
  ///
  /// In en, this message translates to:
  /// **'Roleplay progress is not saved on the phone.'**
  String get revRvSpeakProgressOfflineWhy;

  /// rev.rv_speak.pronunciation
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get revRvSpeakPronunciation;

  /// rev.rv_speak.tone
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get revRvSpeakTone;

  /// rev.rv_speak.score.value
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String revRvSpeakScoreValue(int percent);

  /// rev.rv_speak.unsure
  ///
  /// In en, this message translates to:
  /// **'We could not score this clearly. No score is shown.'**
  String get revRvSpeakUnsure;

  /// rev.rv_speak.practice
  ///
  /// In en, this message translates to:
  /// **'Pronunciation scoring is unavailable. You can keep practicing without a ranked score.'**
  String get revRvSpeakPractice;

  /// rev.rv_speak.topics
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get revRvSpeakTopics;

  /// rev.rv_speak.vocabulary
  ///
  /// In en, this message translates to:
  /// **'Words from this scenario'**
  String get revRvSpeakVocabulary;

  /// rev.rv_speak.grammar
  ///
  /// In en, this message translates to:
  /// **'Grammar from this scenario'**
  String get revRvSpeakGrammar;

  /// rev.rv_speak.corrections
  ///
  /// In en, this message translates to:
  /// **'Corrections'**
  String get revRvSpeakCorrections;

  /// rev.rv_speak.refresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get revRvSpeakRefresh;

  /// rev.rv_speak.sessionCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String revRvSpeakSessionCount(int count);

  /// rev.rv_speak.messageCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message} other{{count} messages}}'**
  String revRvSpeakMessageCount(int count);

  /// rev.rv_speak.wordCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String revRvSpeakWordCount(int count);

  /// rev.rv_speak.turnCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 turn} other{{count} turns}}'**
  String revRvSpeakTurnCount(int count);

  /// rev.rv_speak.completedCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Completed 1 time} other{Completed {count} times}}'**
  String revRvSpeakCompletedCount(int count);

  /// rev.rv_speak.scene.semantics
  ///
  /// In en, this message translates to:
  /// **'Scenario: {name}.'**
  String revRvSpeakSceneSemantics(String name);

  /// rev.rv_play.empty.what
  ///
  /// In en, this message translates to:
  /// **'No word is ready.'**
  String get revRvPlayEmptyWhat;

  /// rev.rv_play.empty.why
  ///
  /// In en, this message translates to:
  /// **'Tone Forge has nothing to play.'**
  String get revRvPlayEmptyWhy;

  /// rev.rv_play.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Play.'**
  String get revRvPlayEmptyNext;

  /// rev.rv_play.error.what
  ///
  /// In en, this message translates to:
  /// **'Tone Forge did not open.'**
  String get revRvPlayErrorWhat;

  /// rev.rv_play.error.why
  ///
  /// In en, this message translates to:
  /// **'The word did not come back.'**
  String get revRvPlayErrorWhy;

  /// rev.rv_play.error.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvPlayErrorNext;

  /// rev.rv_play.scoreError.what
  ///
  /// In en, this message translates to:
  /// **'The attempt was not scored.'**
  String get revRvPlayScoreErrorWhat;

  /// rev.rv_play.scoreError.why
  ///
  /// In en, this message translates to:
  /// **'Nothing from that attempt is still on screen.'**
  String get revRvPlayScoreErrorWhy;

  /// rev.rv_play.unsure
  ///
  /// In en, this message translates to:
  /// **'We could not score this clearly. No score is shown.'**
  String get revRvPlayUnsure;

  /// rev.rv_play.practice
  ///
  /// In en, this message translates to:
  /// **'Practice mode. Tone scores are for learning only until the live scorer is enabled.'**
  String get revRvPlayPractice;

  /// rev.rv_play.score.label
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get revRvPlayScoreLabel;

  /// rev.rv_play.score.value
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String revRvPlayScoreValue(int percent);

  /// rev.rv_play.score.returned
  ///
  /// In en, this message translates to:
  /// **'The scorer returned {percent}%.'**
  String revRvPlayScoreReturned(int percent);

  /// rev.rv_play.offline.why
  ///
  /// In en, this message translates to:
  /// **'Tone Forge is not saved on the phone.'**
  String get revRvPlayOfflineWhy;

  /// rev.rv_play.mastery.title
  ///
  /// In en, this message translates to:
  /// **'Round results'**
  String get revRvPlayMasteryTitle;

  /// rev.rv_play.mastery.empty.what
  ///
  /// In en, this message translates to:
  /// **'No round is ready.'**
  String get revRvPlayMasteryEmptyWhat;

  /// rev.rv_play.mastery.empty.why
  ///
  /// In en, this message translates to:
  /// **'There is no result to show.'**
  String get revRvPlayMasteryEmptyWhy;

  /// rev.rv_play.mastery.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Play.'**
  String get revRvPlayMasteryEmptyNext;

  /// rev.rv_play.mastery.error.what
  ///
  /// In en, this message translates to:
  /// **'The results did not open.'**
  String get revRvPlayMasteryErrorWhat;

  /// rev.rv_play.mastery.error.why
  ///
  /// In en, this message translates to:
  /// **'The round did not come back.'**
  String get revRvPlayMasteryErrorWhy;

  /// rev.rv_play.mastery.scoreError.what
  ///
  /// In en, this message translates to:
  /// **'The round was not scored.'**
  String get revRvPlayMasteryScoreErrorWhat;

  /// rev.rv_play.mastery.scoreError.why
  ///
  /// In en, this message translates to:
  /// **'Nothing from that round is still on screen.'**
  String get revRvPlayMasteryScoreErrorWhy;

  /// rev.rv_play.mastery.offline.why
  ///
  /// In en, this message translates to:
  /// **'Round results are not saved on the phone.'**
  String get revRvPlayMasteryOfflineWhy;

  /// Shown when a finished game has no measured skill results.
  ///
  /// In en, this message translates to:
  /// **'Mastery details are not available for this round.'**
  String get gamesMasteryResultsUnavailableWhat;

  /// Why the shared results screen cannot list skill deltas.
  ///
  /// In en, this message translates to:
  /// **'This session finished without measured skill changes.'**
  String get gamesMasteryResultsUnavailableWhy;

  /// Next step when mastery results are unavailable.
  ///
  /// In en, this message translates to:
  /// **'Go back to Play.'**
  String get gamesMasteryResultsUnavailableNext;

  /// rev.rv_contrib.title
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get revRvContribTitle;

  /// rev.rv_contrib.verify.title
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get revRvContribVerifyTitle;

  /// rev.rv_contrib.teacher.title
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get revRvContribTeacherTitle;

  /// rev.rv_contrib.verify.empty.what
  ///
  /// In en, this message translates to:
  /// **'No lesson item is waiting.'**
  String get revRvContribVerifyEmptyWhat;

  /// rev.rv_contrib.verify.empty.why
  ///
  /// In en, this message translates to:
  /// **'There is nothing to check.'**
  String get revRvContribVerifyEmptyWhy;

  /// rev.rv_contrib.verify.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Village.'**
  String get revRvContribVerifyEmptyNext;

  /// rev.rv_contrib.verify.fail.what
  ///
  /// In en, this message translates to:
  /// **'The queue did not open.'**
  String get revRvContribVerifyFailWhat;

  /// rev.rv_contrib.verify.fail.why
  ///
  /// In en, this message translates to:
  /// **'The lesson items did not come back.'**
  String get revRvContribVerifyFailWhy;

  /// rev.rv_contrib.verify.fail.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvContribVerifyFailNext;

  /// rev.rv_contrib.verify.offline.why
  ///
  /// In en, this message translates to:
  /// **'This queue is not saved on the phone.'**
  String get revRvContribVerifyOfflineWhy;

  /// rev.rv_contrib.verify.limited.what
  ///
  /// In en, this message translates to:
  /// **'Verify is limited.'**
  String get revRvContribVerifyLimitedWhat;

  /// rev.rv_contrib.verify.limited.why
  ///
  /// In en, this message translates to:
  /// **'This account is not a verified native speaker.'**
  String get revRvContribVerifyLimitedWhy;

  /// rev.rv_contrib.verify.limited.next
  ///
  /// In en, this message translates to:
  /// **'A verified native speaker can check lesson items.'**
  String get revRvContribVerifyLimitedNext;

  /// rev.rv_contrib.empty.what
  ///
  /// In en, this message translates to:
  /// **'No prompt is ready.'**
  String get revRvContribEmptyWhat;

  /// rev.rv_contrib.empty.why
  ///
  /// In en, this message translates to:
  /// **'There is nothing to record.'**
  String get revRvContribEmptyWhy;

  /// rev.rv_contrib.empty.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Village.'**
  String get revRvContribEmptyNext;

  /// rev.rv_contrib.fail.what
  ///
  /// In en, this message translates to:
  /// **'The prompts did not open.'**
  String get revRvContribFailWhat;

  /// rev.rv_contrib.fail.why
  ///
  /// In en, this message translates to:
  /// **'The prompt list did not come back.'**
  String get revRvContribFailWhy;

  /// rev.rv_contrib.fail.next
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revRvContribFailNext;

  /// rev.rv_contrib.offline.why
  ///
  /// In en, this message translates to:
  /// **'These prompts are not saved on the phone.'**
  String get revRvContribOfflineWhy;

  /// rev.rv_contrib.teacher.denied.what
  ///
  /// In en, this message translates to:
  /// **'This dashboard is closed.'**
  String get revRvContribTeacherDeniedWhat;

  /// rev.rv_contrib.teacher.denied.why
  ///
  /// In en, this message translates to:
  /// **'This account is not a teacher.'**
  String get revRvContribTeacherDeniedWhy;

  /// rev.rv_contrib.teacher.denied.next
  ///
  /// In en, this message translates to:
  /// **'Go back to Village.'**
  String get revRvContribTeacherDeniedNext;

  /// Random mode from the old AI mode picker.
  ///
  /// In en, this message translates to:
  /// **'Surprise Me'**
  String get polieSurpriseMe;

  /// Conversation auto-correction is on.
  ///
  /// In en, this message translates to:
  /// **'Auto-correction on. Double tap to turn off.'**
  String get polieAutoCorrectionOn;

  /// Conversation auto-correction is off.
  ///
  /// In en, this message translates to:
  /// **'Auto-correction off. Double tap to turn on.'**
  String get polieAutoCorrectionOff;

  /// Fills the composer when a topic chip is chosen.
  ///
  /// In en, this message translates to:
  /// **'Let\'s talk about {topic}'**
  String polieLetsTalkAbout(String topic);

  /// No description provided for @polieTopicGreetings.
  ///
  /// In en, this message translates to:
  /// **'Greetings'**
  String get polieTopicGreetings;

  /// No description provided for @polieTopicFood.
  ///
  /// In en, this message translates to:
  /// **'Food & Dining'**
  String get polieTopicFood;

  /// No description provided for @polieTopicShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get polieTopicShopping;

  /// No description provided for @polieTopicWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get polieTopicWeather;

  /// No description provided for @polieTopicHobbies.
  ///
  /// In en, this message translates to:
  /// **'Hobbies'**
  String get polieTopicHobbies;

  /// No description provided for @polieTopicWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get polieTopicWork;

  /// No description provided for @polieTopicHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get polieTopicHealth;

  /// No description provided for @polieTutorPracticeTopic.
  ///
  /// In en, this message translates to:
  /// **'Tutor Practice'**
  String get polieTutorPracticeTopic;

  /// No description provided for @polieGrammarTense.
  ///
  /// In en, this message translates to:
  /// **'Tense'**
  String get polieGrammarTense;

  /// No description provided for @polieGrammarVerb.
  ///
  /// In en, this message translates to:
  /// **'Verb usage'**
  String get polieGrammarVerb;

  /// No description provided for @polieGrammarAgreement.
  ///
  /// In en, this message translates to:
  /// **'Agreement'**
  String get polieGrammarAgreement;

  /// No description provided for @polieGrammarWordOrder.
  ///
  /// In en, this message translates to:
  /// **'Word order'**
  String get polieGrammarWordOrder;

  /// No description provided for @revChatToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat tools'**
  String get revChatToolsTitle;

  /// No description provided for @revChatSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search chats'**
  String get revChatSearchTitle;

  /// No description provided for @revChatSearchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages'**
  String get revChatSearchEmptyTitle;

  /// No description provided for @revChatSearchEmptyWhat.
  ///
  /// In en, this message translates to:
  /// **'Nothing matched that search.'**
  String get revChatSearchEmptyWhat;

  /// No description provided for @revChatSearchEmptyWhy.
  ///
  /// In en, this message translates to:
  /// **'The search returned no messages.'**
  String get revChatSearchEmptyWhy;

  /// No description provided for @revChatSearchEmptyDo.
  ///
  /// In en, this message translates to:
  /// **'Try another word.'**
  String get revChatSearchEmptyDo;

  /// No description provided for @revChatSearchEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get revChatSearchEmptyAction;

  /// No description provided for @revChatErrorWhat.
  ///
  /// In en, this message translates to:
  /// **'That did not finish.'**
  String get revChatErrorWhat;

  /// No description provided for @revChatErrorWhy.
  ///
  /// In en, this message translates to:
  /// **'The server did not return a result.'**
  String get revChatErrorWhy;

  /// No description provided for @revChatErrorDo.
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get revChatErrorDo;

  /// No description provided for @revChatErrorAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get revChatErrorAction;

  /// No description provided for @revChatLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get revChatLockedTitle;

  /// No description provided for @revChatLockedBody.
  ///
  /// In en, this message translates to:
  /// **'A guardian must open this.'**
  String get revChatLockedBody;

  /// No description provided for @revChatBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get revChatBlock;

  /// No description provided for @revChatReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get revChatReport;

  /// No description provided for @revChatRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get revChatRetry;

  /// No description provided for @revChatBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked on the server.'**
  String get revChatBlocked;

  /// No description provided for @revChatReported.
  ///
  /// In en, this message translates to:
  /// **'Report sent to the server.'**
  String get revChatReported;

  /// No description provided for @revChatActionFailed.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept that. Try again.'**
  String get revChatActionFailed;

  /// No description provided for @revChatModerationTitle.
  ///
  /// In en, this message translates to:
  /// **'Moderation'**
  String get revChatModerationTitle;

  /// No description provided for @revChatNotModerator.
  ///
  /// In en, this message translates to:
  /// **'You are not a moderator.'**
  String get revChatNotModerator;

  /// No description provided for @revChatWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat guidelines'**
  String get revChatWelcomeTitle;

  /// No description provided for @revChatWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Be kind. Do not share private information. Report a problem if someone is unsafe.'**
  String get revChatWelcomeBody;

  /// No description provided for @revChatWelcomeAccept.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get revChatWelcomeAccept;

  /// No description provided for @revChatWelcomeAccepted.
  ///
  /// In en, this message translates to:
  /// **'Guidelines accepted.'**
  String get revChatWelcomeAccepted;

  /// No description provided for @revFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get revFamilyTitle;

  /// No description provided for @revFamilyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No linked children'**
  String get revFamilyEmptyTitle;

  /// No description provided for @revFamilyEmptyWhat.
  ///
  /// In en, this message translates to:
  /// **'This guardian has no linked child accounts.'**
  String get revFamilyEmptyWhat;

  /// No description provided for @revFamilyEmptyWhy.
  ///
  /// In en, this message translates to:
  /// **'The server returned an empty list.'**
  String get revFamilyEmptyWhy;

  /// No description provided for @revFamilyEmptyDo.
  ///
  /// In en, this message translates to:
  /// **'Link a child from the family hub.'**
  String get revFamilyEmptyDo;

  /// No description provided for @revFamilyEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get revFamilyEmptyAction;

  /// No description provided for @revFamilyDenied.
  ///
  /// In en, this message translates to:
  /// **'This dashboard is for a guardian.'**
  String get revFamilyDenied;

  /// No description provided for @revFamilyErrorWhat.
  ///
  /// In en, this message translates to:
  /// **'The family list did not load.'**
  String get revFamilyErrorWhat;

  /// No description provided for @revPlusTitle.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get revPlusTitle;

  /// No description provided for @revPlusUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments are unavailable'**
  String get revPlusUnavailableTitle;

  /// No description provided for @revPlusUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'The store is not configured. A purchase was not started.'**
  String get revPlusUnavailableBody;

  /// No description provided for @revPlusUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Plus was not confirmed by the server. Nothing was unlocked.'**
  String get revPlusUnconfirmed;

  /// No description provided for @revPlusEntitled.
  ///
  /// In en, this message translates to:
  /// **'Plus is confirmed by the server.'**
  String get revPlusEntitled;

  /// No description provided for @revPlusBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy Plus'**
  String get revPlusBuy;

  /// Shown when a saved onboarding record cannot be read. The flow starts again at step 1.
  ///
  /// In en, this message translates to:
  /// **'The saved answers could not be read.'**
  String get onboardingTheSavedAnswersCouldNotBeRead;

  /// Wordmark on the GameKit loading frame
  ///
  /// In en, this message translates to:
  /// **'LingAfriq'**
  String get gamekitBrand;

  /// Title above a GameKit loading fact
  ///
  /// In en, this message translates to:
  /// **'Did You Know?'**
  String get gamekitDidYouKnow;

  /// Skip the GameKit loading frame
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get gamekitSkip;

  /// Start-guide label for the mission objective
  ///
  /// In en, this message translates to:
  /// **'Mission Objective'**
  String get gamekitMissionObjective;

  /// Start-guide label for the steps
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get gamekitHowToPlay;

  /// Start-guide label for the cultural tip
  ///
  /// In en, this message translates to:
  /// **'Cultural Tip'**
  String get gamekitCulturalTip;

  /// Starts the GameKit mission
  ///
  /// In en, this message translates to:
  /// **'Start Mission'**
  String get gamekitStartMission;

  /// Opens the GameKit vocabulary review
  ///
  /// In en, this message translates to:
  /// **'Review Vocabulary'**
  String get gamekitReviewVocabulary;

  /// Victory frame status
  ///
  /// In en, this message translates to:
  /// **'Mission complete'**
  String get gamekitMissionComplete;

  /// Victory frame title
  ///
  /// In en, this message translates to:
  /// **'Mission Complete!'**
  String get gamekitMissionCompleteTitle;

  /// Victory frame reward line
  ///
  /// In en, this message translates to:
  /// **'You\'ve earned your rewards'**
  String get gamekitRewardsEarned;

  /// Label beside the XP total
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get gamekitXp;

  /// Label beside the vocabulary total
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get gamekitVocabulary;

  /// Label beside the mission score
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get gamekitScore;

  /// Victory frame mastery heading
  ///
  /// In en, this message translates to:
  /// **'Mastery Insights'**
  String get gamekitMasteryInsights;

  /// Label beside the idiom total
  ///
  /// In en, this message translates to:
  /// **'Idioms Learnt'**
  String get gamekitIdiomsLearnt;

  /// Label beside the griot rank
  ///
  /// In en, this message translates to:
  /// **'Griot Rank'**
  String get gamekitGriotRank;

  /// Claims the GameKit rewards
  ///
  /// In en, this message translates to:
  /// **'Claim Rewards'**
  String get gamekitClaimRewards;

  /// Replays the GameKit mission
  ///
  /// In en, this message translates to:
  /// **'Replay Mission'**
  String get gamekitReplayMission;

  /// Numbered step in the GameKit start guide
  ///
  /// In en, this message translates to:
  /// **'{number}. {step}'**
  String gamekitStepLine(int number, String step);

  /// Subtitle on the Words tab Review Rush entry
  ///
  /// In en, this message translates to:
  /// **'Open Review Rush'**
  String get learnWordsReviewRushSubtitle;

  /// Snackbar when a vocabulary word has no native audio
  ///
  /// In en, this message translates to:
  /// **'Native audio is not available for this word.'**
  String get practiceNativeAudioUnavailableWord;

  /// Listening player copy when an item has no native audio
  ///
  /// In en, this message translates to:
  /// **'Native audio is not available for this item.'**
  String get practiceNativeAudioUnavailableItem;

  /// Default empty title for practice screens
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get practiceStatusEmptyTitle;

  /// Default empty what-happened for practice screens
  ///
  /// In en, this message translates to:
  /// **'No reviewed items came back.'**
  String get practiceStatusEmptyWhat;

  /// Default empty why for practice screens
  ///
  /// In en, this message translates to:
  /// **'This screen does not invent practice content.'**
  String get practiceStatusEmptyWhy;

  /// Default empty next step for practice screens
  ///
  /// In en, this message translates to:
  /// **'Try again after content is published.'**
  String get practiceStatusEmptyNext;

  /// Offline why for practice screens
  ///
  /// In en, this message translates to:
  /// **'This practice list is not saved on the phone.'**
  String get practiceStatusOfflineWhy;

  /// Error what-happened for practice screens
  ///
  /// In en, this message translates to:
  /// **'This practice list did not load.'**
  String get practiceStatusErrorWhat;

  /// Error why for practice screens
  ///
  /// In en, this message translates to:
  /// **'The request failed or returned unreadable data.'**
  String get practiceStatusErrorWhy;

  /// Grammar hub empty title
  ///
  /// In en, this message translates to:
  /// **'No grammar topics yet'**
  String get practiceGrammarEmptyTitle;

  /// Grammar hub empty what-happened
  ///
  /// In en, this message translates to:
  /// **'No reviewed grammar topics came back.'**
  String get practiceGrammarEmptyWhat;

  /// Grammar hub empty why
  ///
  /// In en, this message translates to:
  /// **'This hub does not invent grammar explanations.'**
  String get practiceGrammarEmptyWhy;

  /// Grammar hub empty next step
  ///
  /// In en, this message translates to:
  /// **'Try again after grammar content is published.'**
  String get practiceGrammarEmptyNext;

  /// Vocabulary builder empty title
  ///
  /// In en, this message translates to:
  /// **'No vocabulary packs yet'**
  String get practiceVocabEmptyTitle;

  /// Vocabulary builder empty what-happened
  ///
  /// In en, this message translates to:
  /// **'No reviewed words came back.'**
  String get practiceVocabEmptyWhat;

  /// Vocabulary builder empty why
  ///
  /// In en, this message translates to:
  /// **'This screen does not invent words, images, or audio.'**
  String get practiceVocabEmptyWhy;

  /// Vocabulary builder empty next step
  ///
  /// In en, this message translates to:
  /// **'Try again after vocabulary is published.'**
  String get practiceVocabEmptyNext;

  /// Listening practice empty title
  ///
  /// In en, this message translates to:
  /// **'No listening exercises yet'**
  String get practiceListeningEmptyTitle;

  /// Listening practice empty what-happened
  ///
  /// In en, this message translates to:
  /// **'No reviewed listening items came back.'**
  String get practiceListeningEmptyWhat;

  /// Listening practice empty why
  ///
  /// In en, this message translates to:
  /// **'This screen does not invent audio or transcripts.'**
  String get practiceListeningEmptyWhy;

  /// Listening practice empty next step
  ///
  /// In en, this message translates to:
  /// **'Try again after listening audio is published.'**
  String get practiceListeningEmptyNext;

  /// Writing practice empty title
  ///
  /// In en, this message translates to:
  /// **'No writing exercises yet'**
  String get practiceWritingEmptyTitle;

  /// Writing practice empty what-happened
  ///
  /// In en, this message translates to:
  /// **'No reviewed writing items came back.'**
  String get practiceWritingEmptyWhat;

  /// Writing practice empty why
  ///
  /// In en, this message translates to:
  /// **'This screen does not invent translations or prompts.'**
  String get practiceWritingEmptyWhy;

  /// Writing practice empty next step
  ///
  /// In en, this message translates to:
  /// **'Try again after writing content is published.'**
  String get practiceWritingEmptyNext;

  /// Cultural hub empty title
  ///
  /// In en, this message translates to:
  /// **'No cultural articles yet'**
  String get practiceCultureEmptyTitle;

  /// Cultural hub empty what-happened
  ///
  /// In en, this message translates to:
  /// **'No reviewed culture items came back.'**
  String get practiceCultureEmptyWhat;

  /// Cultural hub empty why
  ///
  /// In en, this message translates to:
  /// **'This hub does not invent culture articles.'**
  String get practiceCultureEmptyWhy;

  /// Cultural hub empty next step
  ///
  /// In en, this message translates to:
  /// **'Open Magazine, Heritage, History, or Mannerisms, or try again.'**
  String get practiceCultureEmptyNext;

  /// Writing practice free-writing feedback when AI is unavailable
  ///
  /// In en, this message translates to:
  /// **'AI writing feedback is not available on this device. Your text was kept exactly as typed.'**
  String get writingAiFeedbackUnavailable;

  /// Writing practice suggestion that learner text was not rewritten
  ///
  /// In en, this message translates to:
  /// **'Keep your spelling and tone marks as you wrote them.'**
  String get writingKeepToneMarks;

  /// Writing practice exact-match success feedback
  ///
  /// In en, this message translates to:
  /// **'Correct! Well done.'**
  String get writingAnswerCorrect;

  /// Writing practice exact-match miss feedback
  ///
  /// In en, this message translates to:
  /// **'Not quite right. Try again.'**
  String get writingAnswerNotQuite;

  /// Writing practice suggestion after a missed comparison
  ///
  /// In en, this message translates to:
  /// **'Check tone marks and spelling. Your text was not rewritten.'**
  String get writingCheckToneMarks;

  /// Writing practice shows the reviewed answer after a miss
  ///
  /// In en, this message translates to:
  /// **'Reviewed answer: {answer}'**
  String writingReviewedAnswer(String answer);

  /// Culture magazine empty state when no reviewed articles loaded
  ///
  /// In en, this message translates to:
  /// **'No reviewed culture articles are available yet.'**
  String get magazineNoReviewedArticles;

  /// Culture magazine load error
  ///
  /// In en, this message translates to:
  /// **'Unable to load cultural magazine. Please check your connection and try again.'**
  String get magazineLoadFailed;

  /// Magazine reader when no reviewed translation is stored
  ///
  /// In en, this message translates to:
  /// **'No reviewed translation is available for this article.'**
  String get magazineNoReviewedTranslation;

  /// Cultural hub when History cannot open without a language list
  ///
  /// In en, this message translates to:
  /// **'History needs a selected language. No language list came back.'**
  String get cultureHistoryNeedsLanguage;

  /// Cultural hub when Mannerisms cannot open without a language list
  ///
  /// In en, this message translates to:
  /// **'Mannerisms need a selected language. No language list came back.'**
  String get cultureMannerismsNeedsLanguage;

  /// Cultural hub when History fails to open
  ///
  /// In en, this message translates to:
  /// **'History could not open. Try again.'**
  String get cultureHistoryOpenFailed;

  /// Cultural hub when Mannerisms fails to open
  ///
  /// In en, this message translates to:
  /// **'Mannerisms could not open. Try again.'**
  String get cultureMannerismsOpenFailed;

  /// Culture magazine empty-state next step
  ///
  /// In en, this message translates to:
  /// **'Check back soon for cultural content.'**
  String get magazineCheckBackSoon;

  /// Placement skip that starts the learner at A1 with no score
  ///
  /// In en, this message translates to:
  /// **'Skip, I\'m a beginner'**
  String get learnF012SkipBeginner;

  /// Placement empty title when reviewed items are missing
  ///
  /// In en, this message translates to:
  /// **'Placement is not ready'**
  String get learnF012EmptyTitle;

  /// Placement empty what-happened line
  ///
  /// In en, this message translates to:
  /// **'No reviewed placement items came back.'**
  String get learnF012EmptyWhat;

  /// Placement empty why line
  ///
  /// In en, this message translates to:
  /// **'This screen does not invent questions, audio, or a level.'**
  String get learnF012EmptyWhy;

  /// Placement empty next-step line
  ///
  /// In en, this message translates to:
  /// **'Skip to start at A1, or try again after items are published.'**
  String get learnF012EmptyNext;

  /// Placement load-failure title
  ///
  /// In en, this message translates to:
  /// **'Placement could not load'**
  String get learnF012LoadFailedTitle;

  /// Placement load-failure what-happened line
  ///
  /// In en, this message translates to:
  /// **'The placement items did not come back.'**
  String get learnF012LoadFailedWhat;

  /// Placement load-failure why line
  ///
  /// In en, this message translates to:
  /// **'The request failed before a reviewed item list arrived.'**
  String get learnF012LoadFailedWhy;

  /// Placement load-failure next-step line
  ///
  /// In en, this message translates to:
  /// **'Try again, or skip to start at A1.'**
  String get learnF012LoadFailedNext;

  /// Placement offline title
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get learnF012OfflineTitle;

  /// Placement offline what-happened line
  ///
  /// In en, this message translates to:
  /// **'Placement items are not saved on this phone.'**
  String get learnF012OfflineWhat;

  /// Placement offline why line
  ///
  /// In en, this message translates to:
  /// **'A reviewed item list needs a connection.'**
  String get learnF012OfflineWhy;

  /// Placement offline next-step line
  ///
  /// In en, this message translates to:
  /// **'Connect, then try again. You can also skip to start at A1.'**
  String get learnF012OfflineNext;

  /// Placement retry button
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get learnF012Retry;

  /// Placement beginner skip confirmation with no score
  ///
  /// In en, this message translates to:
  /// **'You will start at A1. No score was recorded.'**
  String get learnF012BeginnerStart;

  /// Placement result when a precise level cannot be given
  ///
  /// In en, this message translates to:
  /// **'No level or score is shown. Reviewed calibrated items are not available.'**
  String get learnF012NoLevelYet;

  /// Placement speaking unavailable line
  ///
  /// In en, this message translates to:
  /// **'A reviewed speaking prompt is not available. No speaking score was recorded.'**
  String get learnF012SpeakingUnavailable;

  /// Placement listening item skipped when audio is missing
  ///
  /// In en, this message translates to:
  /// **'This listening item has no reviewed audio, so it is not used.'**
  String get learnF012ListeningUnavailable;

  /// Placement retake when Path must not claim a server update
  ///
  /// In en, this message translates to:
  /// **'Path was not updated. A server result did not come back.'**
  String get learnF012PathNotUpdated;

  /// Placement retake when the server returned a validated result
  ///
  /// In en, this message translates to:
  /// **'Path was updated from the server result.'**
  String get learnF012PathUpdated;

  /// Placement continue button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get learnF012Continue;

  /// Placement listening play button
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get learnF012PlayAudio;

  /// Placement speaking prompt with no fabricated score
  ///
  /// In en, this message translates to:
  /// **'Say this out loud. This prompt is not scored.'**
  String get learnF012SpeakingPrompt;

  /// Placement speaking acknowledge button with no score
  ///
  /// In en, this message translates to:
  /// **'I said it'**
  String get learnF012SpeakingDone;

  /// Word Match app bar title
  ///
  /// In en, this message translates to:
  /// **'Word Match - {language}'**
  String wordMatch057Title(String language);

  /// Word Match loading copy while learner words load
  ///
  /// In en, this message translates to:
  /// **'Loading due and reviewed words.'**
  String get wordMatch057Loading;

  /// Word Match empty title when no learner words exist
  ///
  /// In en, this message translates to:
  /// **'No due or reviewed words'**
  String get wordMatch057EmptyTitle;

  /// Word Match empty what-happened
  ///
  /// In en, this message translates to:
  /// **'Word Match has no due or reviewed words for this language.'**
  String get wordMatch057EmptyWhat;

  /// Word Match empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only words already saved for review. It does not invent a sample word list.'**
  String get wordMatch057EmptyWhy;

  /// Word Match empty next step
  ///
  /// In en, this message translates to:
  /// **'Review some words, then try again.'**
  String get wordMatch057EmptyNext;

  /// Word Match unavailable what-happened
  ///
  /// In en, this message translates to:
  /// **'Due and reviewed words could not be loaded.'**
  String get wordMatch057UnavailableWhat;

  /// Word Match unavailable why
  ///
  /// In en, this message translates to:
  /// **'The local vocabulary store did not open.'**
  String get wordMatch057UnavailableWhy;

  /// Word Match unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Try again to reload your words.'**
  String get wordMatch057UnavailableNext;

  /// Word Match notice when a tapped word has no audio file
  ///
  /// In en, this message translates to:
  /// **'Audio is unavailable for this word.'**
  String get wordMatch057AudioMissing;

  /// Word Match progress label for matched pairs
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get wordMatch057Matches;

  /// Word Match matched-card icon label
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get wordMatch057Matched;

  /// Word Match semantics for a matched card
  ///
  /// In en, this message translates to:
  /// **'Matched word: {word}'**
  String wordMatch057MatchedWord(String word);

  /// Word Match semantics for an unmatched card
  ///
  /// In en, this message translates to:
  /// **'Word option: {word}'**
  String wordMatch057WordOption(String word);

  /// Word Match Audio empty title when no learner words exist
  ///
  /// In en, this message translates to:
  /// **'No due or reviewed words'**
  String get wordMatch058EmptyTitle;

  /// Word Match Audio empty what-happened
  ///
  /// In en, this message translates to:
  /// **'Word Match Audio has no due or reviewed words, and no loaded cards, for this language.'**
  String get wordMatch058EmptyWhat;

  /// Word Match Audio empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only words already saved for review or cards already loaded for the session. It does not invent a sample word list.'**
  String get wordMatch058EmptyWhy;

  /// Word Match Audio empty next step
  ///
  /// In en, this message translates to:
  /// **'Review some words, then try again.'**
  String get wordMatch058EmptyNext;

  /// Word Match Audio unavailable what-happened
  ///
  /// In en, this message translates to:
  /// **'Due and reviewed words could not be loaded.'**
  String get wordMatch058UnavailableWhat;

  /// Word Match Audio unavailable why
  ///
  /// In en, this message translates to:
  /// **'The local vocabulary store did not open.'**
  String get wordMatch058UnavailableWhy;

  /// Word Match Audio unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Try again to reload your words.'**
  String get wordMatch058UnavailableNext;

  /// Word Match Audio unavailable when learner words have no audio files
  ///
  /// In en, this message translates to:
  /// **'This round has no real audio for the target-language words.'**
  String get wordMatch058AudioUnavailableWhat;

  /// Word Match Audio missing-audio why
  ///
  /// In en, this message translates to:
  /// **'Word Match Audio plays only existing recordings. It does not invent speech.'**
  String get wordMatch058AudioUnavailableWhy;

  /// Word Match Audio notice when a prompt has no audio file
  ///
  /// In en, this message translates to:
  /// **'Audio is unavailable for this word.'**
  String get wordMatch058AudioMissing;

  /// Word Match Audio button that checks the selected pair
  ///
  /// In en, this message translates to:
  /// **'Check pairs'**
  String get wordMatch058CheckPairs;

  /// Word Match Audio badge after consecutive correct matches
  ///
  /// In en, this message translates to:
  /// **'Perfect streak'**
  String get wordMatch058PerfectStreak;

  /// Fill in the Blank app bar title
  ///
  /// In en, this message translates to:
  /// **'Fill in the Blank - {language}'**
  String fillBlank059Title(String language);

  /// Fill in the Blank loading copy while reviewed items load
  ///
  /// In en, this message translates to:
  /// **'Loading reviewed cloze items.'**
  String get fillBlank059Loading;

  /// Fill in the Blank empty title when no reviewed items exist
  ///
  /// In en, this message translates to:
  /// **'No reviewed cloze items'**
  String get fillBlank059EmptyTitle;

  /// Fill in the Blank empty what-happened
  ///
  /// In en, this message translates to:
  /// **'Fill in the Blank has no reviewed dialogue or cloze items for this language.'**
  String get fillBlank059EmptyWhat;

  /// Fill in the Blank empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only reviewed cloze or dialogue items. It does not invent a sample word list.'**
  String get fillBlank059EmptyWhy;

  /// Fill in the Blank empty next step
  ///
  /// In en, this message translates to:
  /// **'Try again after reviewed cloze items are available.'**
  String get fillBlank059EmptyNext;

  /// Fill in the Blank unavailable what-happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed cloze items could not be loaded.'**
  String get fillBlank059UnavailableWhat;

  /// Fill in the Blank unavailable why
  ///
  /// In en, this message translates to:
  /// **'The cloze item source did not open.'**
  String get fillBlank059UnavailableWhy;

  /// Fill in the Blank unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Try again to reload reviewed cloze items.'**
  String get fillBlank059UnavailableNext;

  /// Fill in the Blank prompt above the cloze sentence
  ///
  /// In en, this message translates to:
  /// **'Complete the sentence:'**
  String get fillBlank059Prompt;

  /// Fill in the Blank typed-answer field label
  ///
  /// In en, this message translates to:
  /// **'Type the missing word'**
  String get fillBlank059AnswerLabel;

  /// Fill in the Blank button that checks the typed answer
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get fillBlank059Check;

  /// Fill in the Blank hint that replays line audio without revealing the answer
  ///
  /// In en, this message translates to:
  /// **'Play hint audio'**
  String get fillBlank059Hint;

  /// Fill in the Blank notice when hint audio is missing
  ///
  /// In en, this message translates to:
  /// **'Hint audio is unavailable for this line.'**
  String get fillBlank059AudioMissing;

  /// Fill in the Blank feedback when the typed answer matches, including diacritics
  ///
  /// In en, this message translates to:
  /// **'That matches the expected answer.'**
  String get fillBlank059Correct;

  /// Fill in the Blank feedback showing typed versus expected, keeping diacritics
  ///
  /// In en, this message translates to:
  /// **'You typed \"{typed}\". The expected answer is \"{expected}\".'**
  String fillBlank059Incorrect(String typed, String expected);

  /// Fill in the Blank button that advances after feedback
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get fillBlank059Next;

  /// Fill in the Blank progress label
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String fillBlank059QuestionProgress(int current, int total);

  /// Picture-Word Association app bar progress
  ///
  /// In en, this message translates to:
  /// **'Picture-Word ({current}/{total})'**
  String pictureWord060Progress(int current, int total);

  /// Picture-Word practice-mode notice when no verified speech scorer result exists
  ///
  /// In en, this message translates to:
  /// **'Practice mode. Pronunciation scoring is unavailable, so no score is shown.'**
  String get pictureWord060PracticeMode;

  /// Shown on a Picture-Word card when a reviewed illustration is missing
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get pictureWord060UnderReview;

  /// Explains why a Picture-Word card has no illustration
  ///
  /// In en, this message translates to:
  /// **'A reviewed illustration is not available for this word.'**
  String get pictureWord060UnderReviewDetail;

  /// Picture-Word empty title when reviewed illustrations are missing
  ///
  /// In en, this message translates to:
  /// **'No reviewed illustrations'**
  String get pictureWord060EmptyTitle;

  /// Picture-Word empty what-happened copy
  ///
  /// In en, this message translates to:
  /// **'Picture-Word Association has no reviewed illustrations for this language.'**
  String get pictureWord060EmptyWhat;

  /// Picture-Word empty why copy
  ///
  /// In en, this message translates to:
  /// **'This game uses only reviewed illustrations. It does not invent placeholder or sample images.'**
  String get pictureWord060EmptyWhy;

  /// Picture-Word empty next-step copy
  ///
  /// In en, this message translates to:
  /// **'Try again after reviewed illustrations are available.'**
  String get pictureWord060EmptyNext;

  /// Picture-Word unavailable what-happened copy
  ///
  /// In en, this message translates to:
  /// **'Reviewed illustrations could not be loaded.'**
  String get pictureWord060UnavailableWhat;

  /// Picture-Word unavailable why copy
  ///
  /// In en, this message translates to:
  /// **'The illustration source did not open.'**
  String get pictureWord060UnavailableWhy;

  /// Picture-Word unavailable next-step copy
  ///
  /// In en, this message translates to:
  /// **'Try again to reload reviewed illustrations.'**
  String get pictureWord060UnavailableNext;

  /// pictureWord060SayIt
  ///
  /// In en, this message translates to:
  /// **'Say it'**
  String get pictureWord060SayIt;

  /// pictureWord060SayItStop
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get pictureWord060SayItStop;

  /// pictureWord060SayItVerifiedScore
  ///
  /// In en, this message translates to:
  /// **'Server pronunciation score: {score}'**
  String pictureWord060SayItVerifiedScore(String score);

  /// Picture-Word button that checks the selected illustration
  ///
  /// In en, this message translates to:
  /// **'Check selection'**
  String get pictureWord060Check;

  /// Picture-Word feedback after a correct match
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get pictureWord060Correct;

  /// Picture-Word feedback after an incorrect match
  ///
  /// In en, this message translates to:
  /// **'Not quite. The matching illustration is highlighted.'**
  String get pictureWord060Incorrect;

  /// Memory Map app bar progress
  ///
  /// In en, this message translates to:
  /// **'Memory Map ({found}/{total})'**
  String memoryMap061Progress(int found, int total);

  /// Memory Map empty title
  ///
  /// In en, this message translates to:
  /// **'No reviewed words'**
  String get memoryMap061EmptyTitle;

  /// Memory Map empty what-happened copy
  ///
  /// In en, this message translates to:
  /// **'Memory Map has no reviewed words, and no loaded cards, for this language.'**
  String get memoryMap061EmptyWhat;

  /// Memory Map empty why copy
  ///
  /// In en, this message translates to:
  /// **'This game uses only words already saved for review or cards already loaded for the session. It does not invent a sample or fallback word list.'**
  String get memoryMap061EmptyWhy;

  /// Memory Map empty next-step copy
  ///
  /// In en, this message translates to:
  /// **'Review some words, then try again.'**
  String get memoryMap061EmptyNext;

  /// Memory Map unavailable what-happened copy
  ///
  /// In en, this message translates to:
  /// **'Reviewed words could not be loaded.'**
  String get memoryMap061UnavailableWhat;

  /// Memory Map unavailable why copy
  ///
  /// In en, this message translates to:
  /// **'The local vocabulary store did not open.'**
  String get memoryMap061UnavailableWhy;

  /// Memory Map unavailable next-step copy
  ///
  /// In en, this message translates to:
  /// **'Try again to reload your words.'**
  String get memoryMap061UnavailableNext;

  /// Memory Map family deck unavailable title
  ///
  /// In en, this message translates to:
  /// **'Family deck unavailable'**
  String get memoryMap061FamilyUnavailableTitle;

  /// Memory Map family deck unavailable what-happened copy
  ///
  /// In en, this message translates to:
  /// **'The family deck has no reviewed kinship words for this language.'**
  String get memoryMap061FamilyUnavailableWhat;

  /// Memory Map family deck unavailable why copy
  ///
  /// In en, this message translates to:
  /// **'Memory Map does not invent a family or kinship word list.'**
  String get memoryMap061FamilyUnavailableWhy;

  /// Memory Map family deck unavailable next-step copy
  ///
  /// In en, this message translates to:
  /// **'Review family words, then try again.'**
  String get memoryMap061FamilyUnavailableNext;

  /// Shown when a flipped Memory Map card has no real target-language audio
  ///
  /// In en, this message translates to:
  /// **'Audio is unavailable for this word.'**
  String get memoryMap061AudioMissing;

  /// Memory Map elapsed time label
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get memoryMap061Time;

  /// Memory Map matched pairs label
  ///
  /// In en, this message translates to:
  /// **'Pairs'**
  String get memoryMap061Pairs;

  /// Memory Map moves label
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get memoryMap061Moves;

  /// Memory Map reset button
  ///
  /// In en, this message translates to:
  /// **'Reset Map'**
  String get memoryMap061Reset;

  /// Memory Map button that finishes a completed board
  ///
  /// In en, this message translates to:
  /// **'See results'**
  String get memoryMap061Finish;

  /// Memory Map close button tooltip
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get memoryMap061Close;

  /// Speed Challenge app bar title
  ///
  /// In en, this message translates to:
  /// **'Speed Challenge - {language}'**
  String speedChallenge062Title(String language);

  /// Speed Challenge intro headline
  ///
  /// In en, this message translates to:
  /// **'Speed Challenge'**
  String get speedChallenge062Headline;

  /// Speed Challenge loading copy while learner words load
  ///
  /// In en, this message translates to:
  /// **'Loading due and reviewed words.'**
  String get speedChallenge062Loading;

  /// Speed Challenge empty title when no learner words exist
  ///
  /// In en, this message translates to:
  /// **'No due or reviewed words'**
  String get speedChallenge062EmptyTitle;

  /// Speed Challenge empty what-happened
  ///
  /// In en, this message translates to:
  /// **'Speed Challenge has no due or reviewed words for this language.'**
  String get speedChallenge062EmptyWhat;

  /// Speed Challenge empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only words already saved for review. It does not invent a sample word list.'**
  String get speedChallenge062EmptyWhy;

  /// Speed Challenge empty next step
  ///
  /// In en, this message translates to:
  /// **'Review some words, then try again.'**
  String get speedChallenge062EmptyNext;

  /// Speed Challenge unavailable what-happened
  ///
  /// In en, this message translates to:
  /// **'Due and reviewed words could not be loaded.'**
  String get speedChallenge062UnavailableWhat;

  /// Speed Challenge unavailable why
  ///
  /// In en, this message translates to:
  /// **'The local vocabulary store did not open.'**
  String get speedChallenge062UnavailableWhy;

  /// Speed Challenge unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Try again to reload your words.'**
  String get speedChallenge062UnavailableNext;

  /// Speed Challenge intro copy with no sample pool and no score
  ///
  /// In en, this message translates to:
  /// **'Answer as many reviewed words as you can before the countdown ends.'**
  String get speedChallenge062Intro;

  /// Speed Challenge mode: timed multiple-choice sprint
  ///
  /// In en, this message translates to:
  /// **'Sprint'**
  String get speedChallenge062ModeSprint;

  /// Speed Challenge mode: Speed Round style rounds
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get speedChallenge062ModeRounds;

  /// Speed Challenge accessibility switch that removes the countdown timer
  ///
  /// In en, this message translates to:
  /// **'Calm mode (no timer)'**
  String get speedChallenge062CalmMode;

  /// No description provided for @speedChallenge062AdaptiveMode.
  ///
  /// In en, this message translates to:
  /// **'Adaptive pace'**
  String get speedChallenge062AdaptiveMode;

  /// Speed Challenge start button
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get speedChallenge062Start;

  /// Speed Challenge question prompt for a reviewed word
  ///
  /// In en, this message translates to:
  /// **'What is \"{word}\"?'**
  String speedChallenge062Prompt(String word);

  /// Speed Challenge countdown icon label
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get speedChallenge062Timer;

  /// Speed Challenge countdown semantics
  ///
  /// In en, this message translates to:
  /// **'Time remaining: {seconds} seconds'**
  String speedChallenge062TimeRemaining(int seconds);

  /// Speed Challenge semantics for an answer option
  ///
  /// In en, this message translates to:
  /// **'Answer option: {word}'**
  String speedChallenge062AnswerOption(String word);

  /// Speed Challenge back button label
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get speedChallenge062Back;

  /// Speed Challenge close button label during a round
  ///
  /// In en, this message translates to:
  /// **'Close and exit game'**
  String get speedChallenge062Close;

  /// Speed Challenge exit confirmation title
  ///
  /// In en, this message translates to:
  /// **'Exit Game?'**
  String get speedChallenge062ExitTitle;

  /// Speed Challenge exit confirmation body
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit? Your progress will not be saved.'**
  String get speedChallenge062ExitBody;

  /// Speed Challenge exit confirmation action
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get speedChallenge062Exit;

  /// Speed Round app bar progress
  ///
  /// In en, this message translates to:
  /// **'Speed Round ({current}/{total})'**
  String speedRound063Progress(int current, int total);

  /// Speed Round empty title when no learner words exist
  ///
  /// In en, this message translates to:
  /// **'No reviewed words'**
  String get speedRound063EmptyTitle;

  /// Speed Round empty what-happened
  ///
  /// In en, this message translates to:
  /// **'Speed Round has no reviewed words, and no loaded cards, for this language.'**
  String get speedRound063EmptyWhat;

  /// Speed Round empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only words already saved for review or cards already loaded for the session. It does not invent a sample or fallback word list.'**
  String get speedRound063EmptyWhy;

  /// Speed Round empty next step
  ///
  /// In en, this message translates to:
  /// **'Review some words, then try again.'**
  String get speedRound063EmptyNext;

  /// Speed Round unavailable what-happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed words could not be loaded.'**
  String get speedRound063UnavailableWhat;

  /// Speed Round unavailable why
  ///
  /// In en, this message translates to:
  /// **'The local vocabulary store did not open.'**
  String get speedRound063UnavailableWhy;

  /// Speed Round unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Try again to reload your words.'**
  String get speedRound063UnavailableNext;

  /// Speed Round notice when a word has no real audio path
  ///
  /// In en, this message translates to:
  /// **'Audio is unavailable for this word.'**
  String get speedRound063AudioMissing;

  /// Speed Round self-report correct action
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get speedRound063Correct;

  /// Speed Round self-report incorrect action
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get speedRound063Incorrect;

  /// Speed Round close button tooltip
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get speedRound063Close;

  /// Speed Round phonetic hint when IPA is already on the item
  ///
  /// In en, this message translates to:
  /// **'Phonetic: {ipa}'**
  String speedRound063Phonetic(String ipa);

  /// Story Builder screen title
  ///
  /// In en, this message translates to:
  /// **'Story Builder'**
  String get storyBuilder064Title;

  /// Story Builder canvas heading
  ///
  /// In en, this message translates to:
  /// **'Story Canvas'**
  String get storyBuilder064Canvas;

  /// No description provided for @gamesLearnerProgressNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your learning progress from this round could not be saved.'**
  String get gamesLearnerProgressNotSaved;

  /// No description provided for @storyBuilder064ShareToCircle.
  ///
  /// In en, this message translates to:
  /// **'Share to a circle'**
  String get storyBuilder064ShareToCircle;

  /// No description provided for @storyBuilder064ShareBlockedUnder18.
  ///
  /// In en, this message translates to:
  /// **'Sharing stories to a circle is not available for learners under 18, so nothing was sent. Your story stays private.'**
  String get storyBuilder064ShareBlockedUnder18;

  /// No description provided for @storyBuilder064SharePolicyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not check sharing rules, so nothing was sent.'**
  String get storyBuilder064SharePolicyUnavailable;

  /// No description provided for @storyBuilder064ShareCirclesFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not load your circles.'**
  String get storyBuilder064ShareCirclesFailed;

  /// No description provided for @storyBuilder064ShareNoCircles.
  ///
  /// In en, this message translates to:
  /// **'You have not joined a circle yet, so there is nowhere to share this story.'**
  String get storyBuilder064ShareNoCircles;

  /// No description provided for @storyBuilder064SharePickCircle.
  ///
  /// In en, this message translates to:
  /// **'Choose a circle'**
  String get storyBuilder064SharePickCircle;

  /// No description provided for @storyBuilder064ShareSent.
  ///
  /// In en, this message translates to:
  /// **'Story shared with your circle.'**
  String get storyBuilder064ShareSent;

  /// No description provided for @storyBuilder064ShareSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Your story was not shared.'**
  String get storyBuilder064ShareSendFailed;

  /// Story Builder cultural note heading when a reviewed note exists
  ///
  /// In en, this message translates to:
  /// **'Griot\'s Insight'**
  String get storyBuilder064Insight;

  /// Story Builder read-aloud control tooltip
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get storyBuilder064ReadAloud;

  /// Story Builder empty title when no reviewed dialogue or story items exist
  ///
  /// In en, this message translates to:
  /// **'No reviewed stories'**
  String get storyBuilder064EmptyTitle;

  /// Story Builder empty what-happened
  ///
  /// In en, this message translates to:
  /// **'Story Builder has no reviewed dialogue or story items for this language.'**
  String get storyBuilder064EmptyWhat;

  /// Story Builder empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only reviewed dialogue or story items already in the learner store. It does not invent a sample, fallback, or unreviewed bundled story pool.'**
  String get storyBuilder064EmptyWhy;

  /// Story Builder empty next step
  ///
  /// In en, this message translates to:
  /// **'Try again after reviewed dialogue or story items are available.'**
  String get storyBuilder064EmptyNext;

  /// Story Builder unavailable what-happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed story items could not be loaded.'**
  String get storyBuilder064UnavailableWhat;

  /// Story Builder unavailable why
  ///
  /// In en, this message translates to:
  /// **'The learner store did not open.'**
  String get storyBuilder064UnavailableWhy;

  /// Story Builder unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Try again to reload reviewed story items.'**
  String get storyBuilder064UnavailableNext;

  /// Story Builder notice when a line has no real audio path
  ///
  /// In en, this message translates to:
  /// **'Audio is unavailable for this story line.'**
  String get storyBuilder064AudioMissing;

  /// Grammar Detective screen title
  ///
  /// In en, this message translates to:
  /// **'Grammar Detective'**
  String get grammarDetective065Title;

  /// Grammar Detective prompt to mark error words
  ///
  /// In en, this message translates to:
  /// **'Find the errors'**
  String get grammarDetective065FindErrors;

  /// Grammar Detective submit marked words
  ///
  /// In en, this message translates to:
  /// **'Submit Corrections'**
  String get grammarDetective065Submit;

  /// Grammar Detective advance to the next reviewed case
  ///
  /// In en, this message translates to:
  /// **'Next Sentence'**
  String get grammarDetective065Next;

  /// Grammar Detective end the round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get grammarDetective065Finish;

  /// Grammar Detective correction guide title
  ///
  /// In en, this message translates to:
  /// **'Griot\'s Guide'**
  String get grammarDetective065Guide;

  /// Grammar Detective error column label
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get grammarDetective065Error;

  /// Grammar Detective correction column label
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get grammarDetective065Correction;

  /// Grammar Detective cultural note title when a reviewed note exists
  ///
  /// In en, this message translates to:
  /// **'Heritage Insight'**
  String get grammarDetective065Insight;

  /// Grammar Detective play existing case audio
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get grammarDetective065PlayAudio;

  /// Grammar Detective empty title
  ///
  /// In en, this message translates to:
  /// **'No reviewed grammar cases'**
  String get grammarDetective065EmptyTitle;

  /// Grammar Detective empty what happened
  ///
  /// In en, this message translates to:
  /// **'Grammar Detective has no reviewed grammar cases for this language.'**
  String get grammarDetective065EmptyWhat;

  /// Grammar Detective empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only reviewed grammar cases already in the learner store. It does not invent sample, fallback, or unreviewed bundled sentences, and it does not mangle words to create errors.'**
  String get grammarDetective065EmptyWhy;

  /// Grammar Detective empty next step
  ///
  /// In en, this message translates to:
  /// **'Try again after reviewed grammar cases are available.'**
  String get grammarDetective065EmptyNext;

  /// Grammar Detective unavailable what happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed grammar cases could not be loaded.'**
  String get grammarDetective065UnavailableWhat;

  /// Grammar Detective unavailable why
  ///
  /// In en, this message translates to:
  /// **'The learner store did not open.'**
  String get grammarDetective065UnavailableWhy;

  /// Grammar Detective unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Try again to reload reviewed grammar cases.'**
  String get grammarDetective065UnavailableNext;

  /// Grammar Detective notice when a case has no real audio path
  ///
  /// In en, this message translates to:
  /// **'Audio is unavailable for this grammar case.'**
  String get grammarDetective065AudioMissing;

  /// Grammar Detective notice when a wrong accusation has no real mistake recording
  ///
  /// In en, this message translates to:
  /// **'Mistake audio is unavailable because no recording exists for this case.'**
  String get grammarDetective065MistakeAudioMissing;

  /// Grammar Jam back button tooltip
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get grammarJam066Back;

  /// Grammar Jam notice when licensed beat assets are missing
  ///
  /// In en, this message translates to:
  /// **'Rhythm audio is unavailable. Licensed beat files are not in this build.'**
  String get grammarJam066RhythmUnavailable;

  /// Grammar Jam empty title when Word Forge cannot start
  ///
  /// In en, this message translates to:
  /// **'Grammar Jam unavailable'**
  String get grammarJam066EmptyTitle;

  /// Grammar Jam empty what happened
  ///
  /// In en, this message translates to:
  /// **'Word Forge cannot start for this language.'**
  String get grammarJam066EmptyWhat;

  /// Grammar Jam empty why
  ///
  /// In en, this message translates to:
  /// **'Grammar Jam uses expert-reviewed Word Forge items for Yoruba, Swahili, and Zulu. It does not load sample grammar rounds.'**
  String get grammarJam066EmptyWhy;

  /// Grammar Jam empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry, or pick Yoruba, Swahili, or Zulu.'**
  String get grammarJam066EmptyNext;

  /// Grammar Jam retry action on the unavailable state
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get grammarJam066Retry;

  /// Greeting Diplomacy back button tooltip
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get greetingDiplomacy067Back;

  /// Greeting Diplomacy notice when greeting lines have no real recordings
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no recordings for these greeting lines.'**
  String get greetingDiplomacy067AudioMissing;

  /// Greeting Diplomacy empty title when reviewed register rounds cannot load
  ///
  /// In en, this message translates to:
  /// **'Greeting Diplomacy unavailable'**
  String get greetingDiplomacy067EmptyTitle;

  /// Greeting Diplomacy empty what happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed greeting rounds cannot load for this language.'**
  String get greetingDiplomacy067EmptyWhat;

  /// Greeting Diplomacy empty why
  ///
  /// In en, this message translates to:
  /// **'Greeting Diplomacy uses expert-reviewed register greetings. It does not load sample greetings or unreviewed bundled scenarios.'**
  String get greetingDiplomacy067EmptyWhy;

  /// Greeting Diplomacy empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry, or pick a language that has reviewed greeting rounds.'**
  String get greetingDiplomacy067EmptyNext;

  /// Greeting Diplomacy retry action on the unavailable state
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get greetingDiplomacy067Retry;

  /// Market Bargaining shelf title
  ///
  /// In en, this message translates to:
  /// **'Market Bargaining'**
  String get marketBargaining068Title;

  /// Market Bargaining back button tooltip
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get marketBargaining068Back;

  /// Market Bargaining empty title when reviewed register phrases cannot load
  ///
  /// In en, this message translates to:
  /// **'Market Bargaining unavailable'**
  String get marketBargaining068EmptyTitle;

  /// Market Bargaining empty what happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed market phrases cannot load for this language.'**
  String get marketBargaining068EmptyWhat;

  /// Market Bargaining empty why
  ///
  /// In en, this message translates to:
  /// **'Market Bargaining uses expert-reviewed register phrases. It does not load fallback market scenarios or unreviewed bundled MarketBargaining content.'**
  String get marketBargaining068EmptyWhy;

  /// Market Bargaining empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry, or pick a language that has reviewed market phrases.'**
  String get marketBargaining068EmptyNext;

  /// Market Bargaining retry action on the unavailable state
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get marketBargaining068Retry;

  /// Market Bargaining load error when register phrases fail to open
  ///
  /// In en, this message translates to:
  /// **'We could not load this market round. Check your connection and try again.'**
  String get marketBargaining068LoadError;

  /// Shown instead of a fabricated politeness percent when the scorer is unavailable
  ///
  /// In en, this message translates to:
  /// **'Politeness is not scored while the scorer is unavailable.'**
  String get marketBargaining068PolitenessUnavailable;

  /// Practice copy shown instead of fabricated score percents when the scorer is unavailable
  ///
  /// In en, this message translates to:
  /// **'Practice mode. Goal, politeness, and correctness percents are not shown while the scorer is unavailable.'**
  String get marketBargaining068ScoresUnavailable;

  /// Shown when Market Bargaining cannot offer a reviewed ask, budget, or counter-offer
  ///
  /// In en, this message translates to:
  /// **'The price step is unavailable. This build has no reviewed market price list.'**
  String get marketBargaining068PriceUnavailable;

  /// Market Bargaining instructions when greeting practice runs without invented prices
  ///
  /// In en, this message translates to:
  /// **'Greet the trader respectfully. Price bargaining stays closed until a reviewed price list is available.'**
  String get marketBargaining068PracticeInstructions;

  /// Continue a Market Bargaining practice round without a fabricated score
  ///
  /// In en, this message translates to:
  /// **'Continue practice'**
  String get marketBargaining068ContinuePractice;

  /// Quiz Chef screen title
  ///
  /// In en, this message translates to:
  /// **'Quiz Chef'**
  String get quizChef069Title;

  /// Quiz Chef empty title
  ///
  /// In en, this message translates to:
  /// **'No reviewed recipes'**
  String get quizChef069EmptyTitle;

  /// Quiz Chef empty what happened
  ///
  /// In en, this message translates to:
  /// **'Quiz Chef has no expert-reviewed recipe or listening items for this language.'**
  String get quizChef069EmptyWhat;

  /// Quiz Chef empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed recipe or listening items already in the repo. It does not load unreviewed bundled QuizChef scenarios, hardcoded recipe templates, padded options, or invented notes.'**
  String get quizChef069EmptyWhy;

  /// Quiz Chef empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry after reviewed recipe or listening items are available.'**
  String get quizChef069EmptyNext;

  /// Retry loading reviewed Quiz Chef items
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get quizChef069Retry;

  /// Quiz Chef unavailable what happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed recipe or listening items could not be loaded.'**
  String get quizChef069UnavailableWhat;

  /// Quiz Chef unavailable why
  ///
  /// In en, this message translates to:
  /// **'The reviewed recipe pack did not open.'**
  String get quizChef069UnavailableWhy;

  /// Quiz Chef unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed recipe or listening items.'**
  String get quizChef069UnavailableNext;

  /// Shown when a reviewed Quiz Chef step has no real recording
  ///
  /// In en, this message translates to:
  /// **'Recipe-step audio is missing. This build has no real recording for this reviewed step.'**
  String get quizChef069AudioMissing;

  /// Play existing reviewed recipe-step audio
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get quizChef069PlayAudio;

  /// Correct Quiz Chef feedback for a reviewed step
  ///
  /// In en, this message translates to:
  /// **'That matches the reviewed step.'**
  String get quizChef069Correct;

  /// Wrong Quiz Chef feedback that names the reviewed step
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the reviewed step: {step}'**
  String quizChef069WrongFeedback(String step);

  /// Advance to the next reviewed Quiz Chef step
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get quizChef069Next;

  /// Finish a completed Quiz Chef round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get quizChef069Finish;

  /// Title for a cultural note stored on a reviewed Quiz Chef item
  ///
  /// In en, this message translates to:
  /// **'Reviewed note'**
  String get quizChef069ReviewedNote;

  /// Quiz Chef step progress without XP or a made-up score
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String quizChef069Progress(int current, int total);

  /// Roleplay Adventure screen title
  ///
  /// In en, this message translates to:
  /// **'Roleplay Adventure'**
  String get roleplayAdventure070Title;

  /// Roleplay Adventure empty title
  ///
  /// In en, this message translates to:
  /// **'No reviewed adventure scenes'**
  String get roleplayAdventure070EmptyTitle;

  /// Roleplay Adventure empty what happened
  ///
  /// In en, this message translates to:
  /// **'Roleplay Adventure has no expert-reviewed adventure or roleplay scenes for this language.'**
  String get roleplayAdventure070EmptyWhat;

  /// Roleplay Adventure empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed adventure or roleplay scenes already in the repo. It does not load unreviewed bundled RoleplayAdventure scenarios, hardcoded fallback scenes, invented options, invented cultural notes, respect points, or a respect percent.'**
  String get roleplayAdventure070EmptyWhy;

  /// Roleplay Adventure empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry after reviewed adventure or roleplay scenes are available.'**
  String get roleplayAdventure070EmptyNext;

  /// Retry loading reviewed Roleplay Adventure scenes
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get roleplayAdventure070Retry;

  /// Roleplay Adventure unavailable what happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed adventure or roleplay scenes could not be loaded.'**
  String get roleplayAdventure070UnavailableWhat;

  /// Roleplay Adventure unavailable why
  ///
  /// In en, this message translates to:
  /// **'The reviewed scene pack did not open.'**
  String get roleplayAdventure070UnavailableWhy;

  /// Roleplay Adventure unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed adventure or roleplay scenes.'**
  String get roleplayAdventure070UnavailableNext;

  /// Shown when a reviewed Roleplay Adventure scene has no real recording
  ///
  /// In en, this message translates to:
  /// **'Scene audio is missing. This build has no real recording for this reviewed scene.'**
  String get roleplayAdventure070AudioMissing;

  /// Play existing reviewed Roleplay Adventure scene audio
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get roleplayAdventure070PlayAudio;

  /// Correct Roleplay Adventure feedback for a reviewed scene
  ///
  /// In en, this message translates to:
  /// **'That matches the reviewed scene.'**
  String get roleplayAdventure070Correct;

  /// Wrong Roleplay Adventure feedback that names the reviewed choice
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the reviewed scene: {choice}'**
  String roleplayAdventure070WrongFeedback(String choice);

  /// Advance to the next reviewed Roleplay Adventure scene
  ///
  /// In en, this message translates to:
  /// **'Next scene'**
  String get roleplayAdventure070Next;

  /// Finish a completed Roleplay Adventure round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get roleplayAdventure070Finish;

  /// Title for a cultural note stored on a reviewed Roleplay Adventure scene
  ///
  /// In en, this message translates to:
  /// **'Reviewed note'**
  String get roleplayAdventure070ReviewedNote;

  /// Roleplay Adventure scene progress without respect points or a made-up score
  ///
  /// In en, this message translates to:
  /// **'Scene {current} of {total}'**
  String roleplayAdventure070Progress(int current, int total);

  /// Taxi Survival / Danfo Rush screen title
  ///
  /// In en, this message translates to:
  /// **'Taxi Survival'**
  String get taxiSurvival071Title;

  /// Taxi Survival empty title when no reviewed recorded calls exist
  ///
  /// In en, this message translates to:
  /// **'No reviewed conductor calls'**
  String get taxiSurvival071EmptyTitle;

  /// Taxi Survival empty what happened
  ///
  /// In en, this message translates to:
  /// **'Taxi Survival has no expert-reviewed conductor calls with a real human recording for this language.'**
  String get taxiSurvival071EmptyWhat;

  /// Taxi Survival empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed conductor calls that already have a real human recording in the repo. It does not play unreviewed hardcoded stop names, invented phrases, or synthetic voice.'**
  String get taxiSurvival071EmptyWhy;

  /// Taxi Survival empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry after reviewed conductor recordings are available.'**
  String get taxiSurvival071EmptyNext;

  /// Retry loading reviewed Taxi Survival conductor calls
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get taxiSurvival071Retry;

  /// Taxi Survival unavailable what happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed conductor calls could not be loaded.'**
  String get taxiSurvival071UnavailableWhat;

  /// Taxi Survival unavailable why
  ///
  /// In en, this message translates to:
  /// **'The conductor call list did not open.'**
  String get taxiSurvival071UnavailableWhy;

  /// Taxi Survival unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed conductor calls.'**
  String get taxiSurvival071UnavailableNext;

  /// Shown when a Taxi Survival conductor recording is missing
  ///
  /// In en, this message translates to:
  /// **'This conductor call has no real human recording. Synthetic voice is not used.'**
  String get taxiSurvival071AudioMissing;

  /// Taxi Survival completion copy without an invented score
  ///
  /// In en, this message translates to:
  /// **'Round finished. Listening progress is not updated until GameKit writeback is available.'**
  String get taxiSurvival071Complete;

  /// Leave Taxi Survival and return to the arcade
  ///
  /// In en, this message translates to:
  /// **'Back to Arcade'**
  String get taxiSurvival071Back;

  /// Tone Trainer screen title
  ///
  /// In en, this message translates to:
  /// **'Tone Trainer'**
  String get toneTrainer072Title;

  /// Tone Trainer title with round progress
  ///
  /// In en, this message translates to:
  /// **'Tone Trainer ({current}/{total})'**
  String toneTrainer072Progress(int current, int total);

  /// Tone Trainer empty title when the verified tone pool is empty
  ///
  /// In en, this message translates to:
  /// **'No verified tonal words'**
  String get toneTrainer072EmptyTitle;

  /// Tone Trainer empty what happened
  ///
  /// In en, this message translates to:
  /// **'Tone Trainer has no verified tonal words ready for this language.'**
  String get toneTrainer072EmptyWhat;

  /// Tone Trainer empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only verified tonal lexemes from the existing tone game pool. It does not invent words, tones, minimal pairs, cultural notes, audio, or scores.'**
  String get toneTrainer072EmptyWhy;

  /// Tone Trainer empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry after verified tonal words are available.'**
  String get toneTrainer072EmptyNext;

  /// Retry loading Tone Trainer verified words
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get toneTrainer072Retry;

  /// Tone Trainer unavailable what happened
  ///
  /// In en, this message translates to:
  /// **'Tone Trainer could not load a verified tone inventory for this language.'**
  String get toneTrainer072UnavailableWhat;

  /// Tone Trainer unavailable why
  ///
  /// In en, this message translates to:
  /// **'The language is not a Stage 1 tonal trainer language, or the tone catalog or verified lexicon request failed.'**
  String get toneTrainer072UnavailableWhy;

  /// Tone Trainer unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Retry to reload the tone inventory and verified words.'**
  String get toneTrainer072UnavailableNext;

  /// Shown when a verified Tone Trainer lexeme has no real recording
  ///
  /// In en, this message translates to:
  /// **'This word has no real recording. Synthetic voice is not used.'**
  String get toneTrainer072AudioMissing;

  /// Play the real recording for the current Tone Trainer word
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get toneTrainer072PlayAudio;

  /// Prompt to choose a tone from the language inventory
  ///
  /// In en, this message translates to:
  /// **'Select the correct tone pattern:'**
  String get toneTrainer072SelectTone;

  /// Submit the selected tone for the current word
  ///
  /// In en, this message translates to:
  /// **'Check Selection'**
  String get toneTrainer072CheckSelection;

  /// Advance to the next verified Tone Trainer word
  ///
  /// In en, this message translates to:
  /// **'Next Word'**
  String get toneTrainer072NextWord;

  /// Finish a completed Tone Trainer round
  ///
  /// In en, this message translates to:
  /// **'Finish Game'**
  String get toneTrainer072Finish;

  /// Syllable index label when the syllable text is missing
  ///
  /// In en, this message translates to:
  /// **'Syllable {index}'**
  String toneTrainer072Syllable(int index);

  /// Syllable index label with the verified syllable text
  ///
  /// In en, this message translates to:
  /// **'Syllable {index}: {syllable}'**
  String toneTrainer072SyllableNamed(int index, String syllable);

  /// Pronunciation Duel screen title
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Duel'**
  String get pronunciationDuel073Title;

  /// Pronunciation Duel title with round progress
  ///
  /// In en, this message translates to:
  /// **'Pronunciation ({current}/{total})'**
  String pronunciationDuel073Progress(int current, int total);

  /// Pronunciation Duel empty title when no real learner or verified cards are available
  ///
  /// In en, this message translates to:
  /// **'No verified pronunciation cards'**
  String get pronunciationDuel073EmptyTitle;

  /// Pronunciation Duel empty what happened
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Duel has no real learner cards or verified cards ready for this session.'**
  String get pronunciationDuel073EmptyWhat;

  /// Pronunciation Duel empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only real learner cards or verified cards already available to the session. It does not use universal-fallback or language-words cards, and it does not invent audio or scores.'**
  String get pronunciationDuel073EmptyWhy;

  /// Pronunciation Duel empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry after real learner cards or verified cards are available.'**
  String get pronunciationDuel073EmptyNext;

  /// Retry loading Pronunciation Duel cards or scoring
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get pronunciationDuel073Retry;

  /// Shown when a Pronunciation Duel card has no real recording
  ///
  /// In en, this message translates to:
  /// **'This word has no real recording. Synthetic voice is not used.'**
  String get pronunciationDuel073AudioMissing;

  /// Play the real native recording for the current Pronunciation Duel word
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get pronunciationDuel073PlayRecording;

  /// Label for the native recording panel
  ///
  /// In en, this message translates to:
  /// **'Native Speaker'**
  String get pronunciationDuel073NativeSpeaker;

  /// Label for the learner recording panel
  ///
  /// In en, this message translates to:
  /// **'Your Attempt'**
  String get pronunciationDuel073YourAttempt;

  /// Prompt to start a learner recording
  ///
  /// In en, this message translates to:
  /// **'Tap the record button to begin'**
  String get pronunciationDuel073TapToRecord;

  /// Advance to the next Pronunciation Duel word
  ///
  /// In en, this message translates to:
  /// **'Next Word'**
  String get pronunciationDuel073NextWord;

  /// Finish a completed Pronunciation Duel round
  ///
  /// In en, this message translates to:
  /// **'Finish Game'**
  String get pronunciationDuel073Finish;

  /// Title for a card context example shown as a pronunciation tip
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Tip'**
  String get pronunciationDuel073Tip;

  /// Honest scoring result copy with no numeric score
  ///
  /// In en, this message translates to:
  /// **'Scoring returned a result for this attempt.'**
  String get pronunciationDuel073ScoringResult;

  /// Pronunciation Practice screen title with the selected language
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Practice - {language}'**
  String pronunciationGame074Title(String language);

  /// Pronunciation Practice loading copy
  ///
  /// In en, this message translates to:
  /// **'Loading reviewed pronunciation words.'**
  String get pronunciationGame074Loading;

  /// Pronunciation Practice empty title when no real learner or verified items are available
  ///
  /// In en, this message translates to:
  /// **'No reviewed pronunciation words'**
  String get pronunciationGame074EmptyTitle;

  /// Pronunciation Practice empty what happened
  ///
  /// In en, this message translates to:
  /// **'Pronunciation Practice has no real learner cards or reviewed words ready for this language.'**
  String get pronunciationGame074EmptyWhat;

  /// Pronunciation Practice empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only real learner cards or reviewed words already available. It does not use the static word pool, universal-fallback, or language-words cards, and it does not invent audio, scores, or points.'**
  String get pronunciationGame074EmptyWhy;

  /// Pronunciation Practice empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry after real learner cards or reviewed words are available.'**
  String get pronunciationGame074EmptyNext;

  /// Retry loading Pronunciation Practice words
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get pronunciationGame074Retry;

  /// Pronunciation Practice unavailable what happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed pronunciation words could not be loaded.'**
  String get pronunciationGame074UnavailableWhat;

  /// Pronunciation Practice unavailable why
  ///
  /// In en, this message translates to:
  /// **'The local vocabulary store or loaded cards did not open.'**
  String get pronunciationGame074UnavailableWhy;

  /// Pronunciation Practice unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed words.'**
  String get pronunciationGame074UnavailableNext;

  /// Shown when a Pronunciation Practice item has no real recording
  ///
  /// In en, this message translates to:
  /// **'This word has no real recording. Synthetic voice is not used.'**
  String get pronunciationGame074AudioMissing;

  /// Play the real recording for the current Pronunciation Practice word
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get pronunciationGame074PlayRecording;

  /// Prompt to play the real recording
  ///
  /// In en, this message translates to:
  /// **'Tap to hear the recording'**
  String get pronunciationGame074HearPrompt;

  /// Prompt to choose the meaning of the current word
  ///
  /// In en, this message translates to:
  /// **'What word is this?'**
  String get pronunciationGame074WhatWord;

  /// Pronunciation Practice round position without a percent or score
  ///
  /// In en, this message translates to:
  /// **'Word {current} of {total}'**
  String pronunciationGame074Progress(int current, int total);

  /// Advance to the next Pronunciation Practice word
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get pronunciationGame074Next;

  /// Finish a completed Pronunciation Practice round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get pronunciationGame074Finish;

  /// Pronunciation Practice exit dialog title
  ///
  /// In en, this message translates to:
  /// **'Exit game?'**
  String get pronunciationGame074ExitTitle;

  /// Pronunciation Practice exit dialog body
  ///
  /// In en, this message translates to:
  /// **'Leave this practice round? No score will be saved.'**
  String get pronunciationGame074ExitBody;

  /// Cancel leaving Pronunciation Practice
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pronunciationGame074Cancel;

  /// Confirm leaving Pronunciation Practice
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get pronunciationGame074Exit;

  /// Close Pronunciation Practice
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get pronunciationGame074Close;

  /// Semantics label for a Pronunciation Practice answer option
  ///
  /// In en, this message translates to:
  /// **'Answer option: {word}'**
  String pronunciationGame074AnswerOption(String word);

  /// Echo Karaoke screen title
  ///
  /// In en, this message translates to:
  /// **'Echo Karaoke'**
  String get echoKaraoke075Title;

  /// Echo Karaoke play instructions
  ///
  /// In en, this message translates to:
  /// **'Follow the pitch line and sing the phrase with the scrolling words.'**
  String get echoKaraoke075Instructions;

  /// Echo Karaoke why-wrong copy after a low verified score
  ///
  /// In en, this message translates to:
  /// **'Your pitch drifted from the target contour — listen and try a smoother line.'**
  String get echoKaraoke075WhyWrong;

  /// Honest practice copy when Echo Karaoke scoring is not ranked
  ///
  /// In en, this message translates to:
  /// **'Practice — ranked scores need a verified pronunciation check.'**
  String get echoKaraoke075Practice;

  /// Echo Karaoke load error
  ///
  /// In en, this message translates to:
  /// **'We could not load songs for this language yet. Check your connection and try again.'**
  String get echoKaraoke075Error;

  /// Echo Karaoke empty state when this language has no licensed pieces
  ///
  /// In en, this message translates to:
  /// **'No licensed karaoke pieces are ready for this language.'**
  String get echoKaraoke075Empty;

  /// Echo Karaoke state when licensed pieces lack a real recording
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get echoKaraoke075UnderReview;

  /// Echo Karaoke offline scoring copy
  ///
  /// In en, this message translates to:
  /// **'Pronunciation scoring is offline. Practice only — no ranked score.'**
  String get echoKaraoke075Offline;

  /// Retry Echo Karaoke load or scoring
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get echoKaraoke075Retry;

  /// Retry Echo Karaoke after a load error
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get echoKaraoke075TryAgain;

  /// Echo Karaoke microphone permission error
  ///
  /// In en, this message translates to:
  /// **'Microphone access is needed to sing along.'**
  String get echoKaraoke075MicNeeded;

  /// Start an Echo Karaoke phrase
  ///
  /// In en, this message translates to:
  /// **'Start phrase'**
  String get echoKaraoke075StartPhrase;

  /// Hold the mic to sing an Echo Karaoke phrase
  ///
  /// In en, this message translates to:
  /// **'Hold to sing'**
  String get echoKaraoke075HoldToSing;

  /// Semantics label for the Echo Karaoke mic button
  ///
  /// In en, this message translates to:
  /// **'Hold to sing along'**
  String get echoKaraoke075HoldToSingAlong;

  /// Open Echo Karaoke results after why-wrong
  ///
  /// In en, this message translates to:
  /// **'See results'**
  String get echoKaraoke075SeeResults;

  /// Echo Karaoke results heading
  ///
  /// In en, this message translates to:
  /// **'Phrase complete'**
  String get echoKaraoke075PhraseComplete;

  /// Leave Echo Karaoke results
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get echoKaraoke075Done;

  /// Verified Echo Karaoke tone score label
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get echoKaraoke075Tone;

  /// Verified Echo Karaoke rhythm score label
  ///
  /// In en, this message translates to:
  /// **'Rhythm'**
  String get echoKaraoke075Rhythm;

  /// Verified Echo Karaoke fluency score label
  ///
  /// In en, this message translates to:
  /// **'Fluency'**
  String get echoKaraoke075Fluency;

  /// Emoji Translator empty title when no reviewed emoji mapping is available
  ///
  /// In en, this message translates to:
  /// **'No reviewed emoji items'**
  String get emojiTranslator076EmptyTitle;

  /// Emoji Translator empty what-happened copy
  ///
  /// In en, this message translates to:
  /// **'Emoji Translator has no reviewed emoji-to-sentence items for this language.'**
  String get emojiTranslator076EmptyWhat;

  /// Emoji Translator empty why copy
  ///
  /// In en, this message translates to:
  /// **'This game uses only reviewed emoji mappings already in the repo, or learner cards that already carry a reviewed emoji mapping. It does not invent emoji sets, English fallback riddles, scores, or audio.'**
  String get emojiTranslator076EmptyWhy;

  /// Emoji Translator empty next-step copy
  ///
  /// In en, this message translates to:
  /// **'Retry after reviewed emoji items are available.'**
  String get emojiTranslator076EmptyNext;

  /// Retry loading Emoji Translator items
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get emojiTranslator076Retry;

  /// Emoji Translator unavailable what-happened copy
  ///
  /// In en, this message translates to:
  /// **'Reviewed emoji items could not be loaded.'**
  String get emojiTranslator076UnavailableWhat;

  /// Emoji Translator unavailable why copy
  ///
  /// In en, this message translates to:
  /// **'The reviewed emoji source or loaded cards did not open.'**
  String get emojiTranslator076UnavailableWhy;

  /// Emoji Translator unavailable next-step copy
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed emoji items.'**
  String get emojiTranslator076UnavailableNext;

  /// Shown when an Emoji Translator item has no real recording
  ///
  /// In en, this message translates to:
  /// **'This item has no real recording. Synthetic voice is not used.'**
  String get emojiTranslator076AudioMissing;

  /// Play the real recording for the current Emoji Translator item
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get emojiTranslator076PlayRecording;

  /// Prompt above the current Emoji Translator sequence
  ///
  /// In en, this message translates to:
  /// **'Translate this emoji sequence'**
  String get emojiTranslator076DecodePrompt;

  /// Hint for the Emoji Translator answer field
  ///
  /// In en, this message translates to:
  /// **'Type the sentence'**
  String get emojiTranslator076AnswerHint;

  /// Emoji Translator correct-answer feedback without a score
  ///
  /// In en, this message translates to:
  /// **'That matches the reviewed sentence.'**
  String get emojiTranslator076Correct;

  /// Emoji Translator incorrect-answer feedback showing the reviewed sentence
  ///
  /// In en, this message translates to:
  /// **'The reviewed sentence is: {sentence}'**
  String emojiTranslator076Incorrect(String sentence);

  /// Emoji Translator round position without a percent or score
  ///
  /// In en, this message translates to:
  /// **'Item {current} of {total}'**
  String emojiTranslator076Progress(int current, int total);

  /// Elders' Blessings game title
  ///
  /// In en, this message translates to:
  /// **'Elders\' Blessings'**
  String get eldersBlessings077Title;

  /// Elders' Blessings title when reviewed blessing or etiquette scenarios are missing
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get eldersBlessings077UnderReview;

  /// Elders' Blessings empty what-happened copy
  ///
  /// In en, this message translates to:
  /// **'Elders\' Blessings has no expert-reviewed blessing or etiquette scenarios for this language.'**
  String get eldersBlessings077EmptyWhat;

  /// Elders' Blessings empty why copy
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed blessing or etiquette scenarios already in the repo. It does not load unreviewed bundled EldersBlessings scenarios, hardcoded fallback scenes, invented answers, invented cultural notes, respect points, or ranks.'**
  String get eldersBlessings077EmptyWhy;

  /// Elders' Blessings empty next-step copy
  ///
  /// In en, this message translates to:
  /// **'Retry after reviewed blessing or etiquette scenarios are available.'**
  String get eldersBlessings077EmptyNext;

  /// Retry loading Elders' Blessings scenarios
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get eldersBlessings077Retry;

  /// Elders' Blessings unavailable what-happened copy
  ///
  /// In en, this message translates to:
  /// **'Reviewed blessing or etiquette scenarios could not be loaded.'**
  String get eldersBlessings077UnavailableWhat;

  /// Elders' Blessings unavailable why copy
  ///
  /// In en, this message translates to:
  /// **'The reviewed scenario pack did not open.'**
  String get eldersBlessings077UnavailableWhy;

  /// Elders' Blessings unavailable next-step copy
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed blessing or etiquette scenarios.'**
  String get eldersBlessings077UnavailableNext;

  /// Shown when Elders' Blessings has no real recording
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no real recording for these blessing or etiquette lines. Synthetic voice is not used.'**
  String get eldersBlessings077AudioMissing;

  /// Play the real recording for the current Elders' Blessings scenario
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get eldersBlessings077PlayAudio;

  /// Elders' Blessings correct-answer feedback without a score or rank
  ///
  /// In en, this message translates to:
  /// **'That matches the reviewed response.'**
  String get eldersBlessings077Correct;

  /// Elders' Blessings incorrect-answer feedback showing the reviewed response
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the reviewed response: {choice}'**
  String eldersBlessings077WrongFeedback(String choice);

  /// Advance to the next reviewed Elders' Blessings scenario
  ///
  /// In en, this message translates to:
  /// **'Next scenario'**
  String get eldersBlessings077Next;

  /// Finish a reviewed Elders' Blessings round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get eldersBlessings077Finish;

  /// Title for a cultural note stored on a reviewed Elders' Blessings scenario
  ///
  /// In en, this message translates to:
  /// **'Reviewed note'**
  String get eldersBlessings077ReviewedNote;

  /// Elders' Blessings round position without respect points or a rank
  ///
  /// In en, this message translates to:
  /// **'Scenario {current} of {total}'**
  String eldersBlessings077Progress(int current, int total);

  /// Folktale Reconstruction game title
  ///
  /// In en, this message translates to:
  /// **'Folktale Reconstruction'**
  String get folktale078Title;

  /// Folktale Reconstruction title when reviewed folktale scenes are missing
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get folktale078UnderReview;

  /// What happened when reviewed folktale scenes are missing
  ///
  /// In en, this message translates to:
  /// **'Folktale Reconstruction has no expert-reviewed folktale scenes with a stored order for this language.'**
  String get folktale078EmptyWhat;

  /// Why Folktale Reconstruction stays empty without reviewed tales
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed folktale scenes already in the repo. It does not load fallback cards, unreviewed available cards, invented captions, invented scene order, invented illustrations, or TTS as a recording.'**
  String get folktale078EmptyWhy;

  /// What to do when reviewed folktale scenes are missing
  ///
  /// In en, this message translates to:
  /// **'Retry after reviewed folktale scenes are available.'**
  String get folktale078EmptyNext;

  /// Retry loading reviewed folktale scenes
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get folktale078Retry;

  /// What happened when the reviewed folktale pack failed to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed folktale scenes could not be loaded.'**
  String get folktale078UnavailableWhat;

  /// Why Folktale Reconstruction is unavailable
  ///
  /// In en, this message translates to:
  /// **'The reviewed folktale pack did not open.'**
  String get folktale078UnavailableWhy;

  /// What to do when reviewed folktale scenes fail to load
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed folktale scenes.'**
  String get folktale078UnavailableNext;

  /// Named notice when reviewed folktale scenes have no real recording
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no real recording for these folktale scenes. Synthetic voice is not used.'**
  String get folktale078AudioMissing;

  /// Named notice when reviewed folktale scenes have no stored illustration
  ///
  /// In en, this message translates to:
  /// **'Illustration is missing. This build has no stored illustration for these folktale scenes.'**
  String get folktale078IllustrationMissing;

  /// Play a real recording for the current reviewed folktale
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get folktale078PlayAudio;

  /// Check the reconstructed folktale scene order
  ///
  /// In en, this message translates to:
  /// **'Check order'**
  String get folktale078CheckOrder;

  /// Retry the same reviewed folktale after an incorrect order
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get folktale078TryAgain;

  /// Advance to the next reviewed folktale
  ///
  /// In en, this message translates to:
  /// **'Next tale'**
  String get folktale078Next;

  /// Finish a completed reviewed folktale round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get folktale078Finish;

  /// Heading for the folktale reconstruction timeline
  ///
  /// In en, this message translates to:
  /// **'Thread of time'**
  String get folktale078ThreadOfTime;

  /// Empty timeline slot prompt
  ///
  /// In en, this message translates to:
  /// **'Drop scene {index} here'**
  String folktale078DropScene(int index);

  /// Result copy when the stored folktale order is correct
  ///
  /// In en, this message translates to:
  /// **'The reviewed folktale order is restored.'**
  String get folktale078Restored;

  /// Result copy when the reconstructed order is incorrect
  ///
  /// In en, this message translates to:
  /// **'The timeline does not match the stored folktale order. Try rearranging the scenes.'**
  String get folktale078NotQuite;

  /// Clan Lineage Story Builder game title
  ///
  /// In en, this message translates to:
  /// **'Clan Lineage Story Builder'**
  String get clanLineage079Title;

  /// Empty-state title when no reviewed clan lineage pack is available
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get clanLineage079UnderReview;

  /// Empty-state explanation when reviewed clan lineage content is missing
  ///
  /// In en, this message translates to:
  /// **'Clan Lineage has no expert-reviewed clan, kinship, or lineage pack for this language.'**
  String get clanLineage079EmptyWhat;

  /// Empty-state reason Clan Lineage will not invent content
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed clan, kinship, or lineage packs already in the repo. It does not load VillageQuest scenarios, fallback cards, unreviewed available cards, invented ancestors, invented roles, invented narrative choices, invented journal lines, or TTS as a recording.'**
  String get clanLineage079EmptyWhy;

  /// Empty-state next step for Clan Lineage
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed clan lineage pack is available.'**
  String get clanLineage079EmptyNext;

  /// Retry loading reviewed clan lineage content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get clanLineage079Retry;

  /// Unavailable-state explanation when the reviewed clan lineage pack fails to open
  ///
  /// In en, this message translates to:
  /// **'Reviewed clan lineage content could not be loaded.'**
  String get clanLineage079UnavailableWhat;

  /// Unavailable-state reason for Clan Lineage
  ///
  /// In en, this message translates to:
  /// **'The reviewed clan lineage pack did not open.'**
  String get clanLineage079UnavailableWhy;

  /// Unavailable-state next step for Clan Lineage
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed clan lineage content.'**
  String get clanLineage079UnavailableNext;

  /// Notice when a reviewed clan lineage item has no real recording
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no real recording for this clan lineage item. Synthetic voice is not used.'**
  String get clanLineage079AudioMissing;

  /// Button that plays a stored clan lineage recording
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get clanLineage079PlayAudio;

  /// Prompt above stored clan lineage choices
  ///
  /// In en, this message translates to:
  /// **'Choose the stored lineage line'**
  String get clanLineage079Choose;

  /// Result copy when the learner picks the stored correct clan lineage choice
  ///
  /// In en, this message translates to:
  /// **'That matches the stored lineage line.'**
  String get clanLineage079Correct;

  /// Result copy when the learner picks a stored incorrect clan lineage choice
  ///
  /// In en, this message translates to:
  /// **'That does not match the stored lineage line.'**
  String get clanLineage079Incorrect;

  /// Advance to the next reviewed clan lineage item
  ///
  /// In en, this message translates to:
  /// **'Next item'**
  String get clanLineage079Next;

  /// Finish a reviewed clan lineage round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get clanLineage079Finish;

  /// Clan Lineage round position without a family-tree score
  ///
  /// In en, this message translates to:
  /// **'Item {current} of {total}'**
  String clanLineage079Progress(int current, int total);

  /// Conversation Relay shelf title
  ///
  /// In en, this message translates to:
  /// **'Conversation Relay'**
  String get conversationRelay080Title;

  /// Conversation Relay empty title when no expert-reviewed pack is available
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get conversationRelay080UnderReview;

  /// Conversation Relay empty what happened
  ///
  /// In en, this message translates to:
  /// **'Conversation Relay has no expert-reviewed Conversation Relay pack for this language.'**
  String get conversationRelay080EmptyWhat;

  /// Conversation Relay empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Conversation Relay packs already in the repo. It does not load unreviewed bundled ConversationRelay rows, fallback cards, unreviewed available cards, invented greeting chains, invented partner replies, or TTS as a recording.'**
  String get conversationRelay080EmptyWhy;

  /// Conversation Relay empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Conversation Relay pack is available.'**
  String get conversationRelay080EmptyNext;

  /// Conversation Relay retry action on the empty or unavailable state
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get conversationRelay080Retry;

  /// Conversation Relay unavailable what happened
  ///
  /// In en, this message translates to:
  /// **'Reviewed Conversation Relay content could not be loaded.'**
  String get conversationRelay080UnavailableWhat;

  /// Conversation Relay unavailable why
  ///
  /// In en, this message translates to:
  /// **'The reviewed Conversation Relay pack did not open.'**
  String get conversationRelay080UnavailableWhy;

  /// Conversation Relay unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Conversation Relay content.'**
  String get conversationRelay080UnavailableNext;

  /// Named missing-audio notice; TTS is not used as a recording
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no real recording for this Conversation Relay prompt. Synthetic voice is not used.'**
  String get conversationRelay080AudioMissing;

  /// Play the stored Conversation Relay recording
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get conversationRelay080PlayAudio;

  /// Conversation Relay learner input hint
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get conversationRelay080YourTurn;

  /// Submit the learner Conversation Relay turn
  ///
  /// In en, this message translates to:
  /// **'Send turn'**
  String get conversationRelay080Send;

  /// Shown when a reviewed Conversation Relay turn cannot get a verified gateway reply
  ///
  /// In en, this message translates to:
  /// **'The check is unavailable. A partner reply is not shown.'**
  String get conversationRelay080CheckUnavailable;

  /// Conversation Relay round position without a mastery score
  ///
  /// In en, this message translates to:
  /// **'Turn {current} of {total}'**
  String conversationRelay080Progress(int current, int total);

  /// Title for Market Monopoly Challenge
  ///
  /// In en, this message translates to:
  /// **'Market Monopoly Challenge'**
  String get boardWord081MarketTitle;

  /// Title for Scrabble Sprint Arena
  ///
  /// In en, this message translates to:
  /// **'Scrabble Sprint Arena'**
  String get boardWord081ScrabbleTitle;

  /// Empty-state title when reviewed board-word or market packs are missing
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get boardWord081UnderReview;

  /// What happened when Market Monopoly has no reviewed pack
  ///
  /// In en, this message translates to:
  /// **'Market Monopoly Challenge has no expert-reviewed market pack for this language.'**
  String get boardWord081MarketEmptyWhat;

  /// Why Market Monopoly stays empty without a reviewed pack
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed market packs already in the repo. It does not invent market events, bids, cowrie banks, profit, scores, or TTS as a recording.'**
  String get boardWord081MarketEmptyWhy;

  /// What happened when Scrabble Sprint has no reviewed pack
  ///
  /// In en, this message translates to:
  /// **'Scrabble Sprint Arena has no expert-reviewed board-word pack for this language.'**
  String get boardWord081ScrabbleEmptyWhat;

  /// Why Scrabble Sprint stays empty without a reviewed pack
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed board-word packs already in the repo. It does not load hardcoded word banks, a Swahili fallback bank, unreviewed hints, fallback cards, or TTS as a recording.'**
  String get boardWord081ScrabbleEmptyWhy;

  /// What to do when board-word or market content is under review
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed board-word or market pack is available.'**
  String get boardWord081EmptyNext;

  /// Retry loading reviewed board-word or market content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get boardWord081Retry;

  /// What happened when a reviewed market pack failed to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Market Monopoly content could not be loaded.'**
  String get boardWord081MarketUnavailableWhat;

  /// What happened when a reviewed board-word pack failed to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Scrabble Sprint content could not be loaded.'**
  String get boardWord081ScrabbleUnavailableWhat;

  /// Why reviewed board-word or market content is unavailable
  ///
  /// In en, this message translates to:
  /// **'The reviewed board-word or market pack did not open.'**
  String get boardWord081UnavailableWhy;

  /// What to do when reviewed board-word or market content is unavailable
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed board-word or market content.'**
  String get boardWord081UnavailableNext;

  /// Shown when a reviewed board-word or market item has no real recording
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no real recording for this board-word or market item. Synthetic voice is not used.'**
  String get boardWord081AudioMissing;

  /// Play a real recording for the current board-word or market item
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get boardWord081PlayAudio;

  /// Board-word or market round position without a mastery score
  ///
  /// In en, this message translates to:
  /// **'Round {current} of {total}'**
  String boardWord081Progress(int current, int total);

  /// Label for a stored reviewed market event
  ///
  /// In en, this message translates to:
  /// **'Market event'**
  String get boardWord081MarketEventLabel;

  /// Stored starting bank from a reviewed market pack
  ///
  /// In en, this message translates to:
  /// **'Market bank: {bank}'**
  String boardWord081MarketBank(int bank);

  /// Label for the learner bid field
  ///
  /// In en, this message translates to:
  /// **'Your bid'**
  String get boardWord081MarketBidLabel;

  /// Submit the learner bid for the current reviewed market round
  ///
  /// In en, this message translates to:
  /// **'Place bid'**
  String get boardWord081MarketPlaceBid;

  /// Feedback when the learner bid matches the reviewed market target
  ///
  /// In en, this message translates to:
  /// **'Your bid matches the stored reviewed target.'**
  String get boardWord081MarketMatch;

  /// Feedback when the learner bid misses the reviewed market target
  ///
  /// In en, this message translates to:
  /// **'Your bid does not match the stored reviewed target.'**
  String get boardWord081MarketMiss;

  /// Label for stored reviewed board letters
  ///
  /// In en, this message translates to:
  /// **'Board letters'**
  String get boardWord081ScrabbleLettersLabel;

  /// Label for the Scrabble Sprint answer field
  ///
  /// In en, this message translates to:
  /// **'Build the stored word'**
  String get boardWord081ScrabbleInputLabel;

  /// Submit the learner word for the current reviewed board
  ///
  /// In en, this message translates to:
  /// **'Check word'**
  String get boardWord081ScrabbleCheck;

  /// Feedback when the learner word matches the reviewed board word
  ///
  /// In en, this message translates to:
  /// **'That matches the stored reviewed word.'**
  String get boardWord081ScrabbleMatch;

  /// Feedback when the learner word misses the reviewed board word
  ///
  /// In en, this message translates to:
  /// **'That does not match the stored reviewed word.'**
  String get boardWord081ScrabbleMiss;

  /// Advance to the next reviewed market round
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get boardWord081NextRound;

  /// Advance to the next reviewed Scrabble board
  ///
  /// In en, this message translates to:
  /// **'Next board'**
  String get boardWord081NextBoard;

  /// Finish a reviewed board-word or market round
  ///
  /// In en, this message translates to:
  /// **'Finish game'**
  String get boardWord081Finish;

  /// Title for the Cultural Games collection shelf
  ///
  /// In en, this message translates to:
  /// **'Cultural Games'**
  String get culturalGames082Title;

  /// Reveal the next page of launchable cultural games
  ///
  /// In en, this message translates to:
  /// **'Load More Cultural Games'**
  String get culturalGames082LoadMore;

  /// Honesty note on the Cultural Games collection launcher
  ///
  /// In en, this message translates to:
  /// **'This shelf lists launchable cultural games. It does not show scores, accuracy, reviewed packs, or recordings.'**
  String get culturalGames082Honesty;

  /// Empty-state title when no launchable cultural games are available
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get culturalGames082UnderReview;

  /// What happened when the Cultural Games collection has no launchable games
  ///
  /// In en, this message translates to:
  /// **'The Cultural Games collection has no launchable games right now.'**
  String get culturalGames082EmptyWhat;

  /// Why the Cultural Games collection stays empty without launchable games
  ///
  /// In en, this message translates to:
  /// **'This collection lists only catalog cultural games the Play hub can open. It does not invent scores, accuracy percents, reviewed packs, recordings, or mastery.'**
  String get culturalGames082EmptyWhy;

  /// What to do when the Cultural Games collection is under review
  ///
  /// In en, this message translates to:
  /// **'Retry after launchable cultural games are available.'**
  String get culturalGames082EmptyNext;

  /// Retry loading the Cultural Games collection
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get culturalGames082Retry;

  /// What happened when the Cultural Games collection failed to load
  ///
  /// In en, this message translates to:
  /// **'The Cultural Games collection could not be loaded.'**
  String get culturalGames082UnavailableWhat;

  /// Why the Cultural Games collection is unavailable
  ///
  /// In en, this message translates to:
  /// **'Launchable cultural games did not open.'**
  String get culturalGames082UnavailableWhy;

  /// What to do when the Cultural Games collection is unavailable
  ///
  /// In en, this message translates to:
  /// **'Retry to reload the Cultural Games collection.'**
  String get culturalGames082UnavailableNext;

  /// Accent Decoding Puzzle game title
  ///
  /// In en, this message translates to:
  /// **'Accent Decoding Puzzle'**
  String get accentPuzzle083Title;

  /// Accent Puzzle title when reviewed accent packs are missing
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get accentPuzzle083UnderReview;

  /// What happened when reviewed accent puzzles are missing
  ///
  /// In en, this message translates to:
  /// **'Accent Decoding Puzzle has no expert-reviewed accent pack with a stored phrase, stored regional options, stored correct region, and a real recording for this language.'**
  String get accentPuzzle083EmptyWhat;

  /// Why Accent Puzzle stays empty without reviewed accent content
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed accent puzzles already in the repo. It does not load WordMatch bundled words, LingAI-generated puzzles, fallback words, invented regions, fallback cards, unreviewed available cards, invented accuracy percents, or TTS as a recording.'**
  String get accentPuzzle083EmptyWhy;

  /// What to do when reviewed accent puzzles are missing
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed accent pack is available.'**
  String get accentPuzzle083EmptyNext;

  /// Retry loading reviewed accent puzzles
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get accentPuzzle083Retry;

  /// What happened when the reviewed accent pack failed to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed accent puzzles could not be loaded.'**
  String get accentPuzzle083UnavailableWhat;

  /// Why Accent Puzzle is unavailable
  ///
  /// In en, this message translates to:
  /// **'The reviewed accent pack did not open.'**
  String get accentPuzzle083UnavailableWhy;

  /// What to do when reviewed accent puzzles fail to load
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed accent puzzles.'**
  String get accentPuzzle083UnavailableNext;

  /// Named missing-audio notice; TTS is not used as a recording
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no real recording for these accent puzzles. Synthetic voice is not used.'**
  String get accentPuzzle083AudioMissing;

  /// Play the stored accent recording
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get accentPuzzle083PlayAudio;

  /// Prompt to match a stored accent recording to a stored region
  ///
  /// In en, this message translates to:
  /// **'Listen to the stored recording and match the accent to its stored region.'**
  String get accentPuzzle083ListenPrompt;

  /// Instruction to choose among stored regional options
  ///
  /// In en, this message translates to:
  /// **'Select the stored region:'**
  String get accentPuzzle083SelectRegion;

  /// Feedback when the selected region matches the stored correct region
  ///
  /// In en, this message translates to:
  /// **'That matches the stored region.'**
  String get accentPuzzle083Correct;

  /// Feedback when the selected region does not match the stored correct region
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the stored region: {region}'**
  String accentPuzzle083WrongFeedback(String region);

  /// Advance to the next reviewed accent puzzle
  ///
  /// In en, this message translates to:
  /// **'Next puzzle'**
  String get accentPuzzle083Next;

  /// Finish a reviewed accent puzzle round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get accentPuzzle083Finish;

  /// Accent Puzzle round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Puzzle {current} of {total}'**
  String accentPuzzle083Progress(int current, int total);

  /// Call and Response game title
  ///
  /// In en, this message translates to:
  /// **'Call & Response'**
  String get callResponse084Title;

  /// Empty-state title when no expert-reviewed call-and-response pack is available
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get callResponse084UnderReview;

  /// Empty-state explanation of missing reviewed call-and-response content
  ///
  /// In en, this message translates to:
  /// **'Call & Response has no expert-reviewed pack with a stored call, stored response options, stored correct response, and a real recording for this language.'**
  String get callResponse084EmptyWhat;

  /// Empty-state reason that unreviewed and invented call-and-response content is not used
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed call-and-response packs already in the repo. It does not load unreviewed bundled CallAndResponse rows, LingAI-generated content, fallback calls, fallback responses, fallback cards, unreviewed available cards, invented accuracy percents, or TTS as a recording.'**
  String get callResponse084EmptyWhy;

  /// Empty-state next step for Call and Response
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed call-and-response pack is available.'**
  String get callResponse084EmptyNext;

  /// Retry loading reviewed call-and-response content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get callResponse084Retry;

  /// Unavailable-state explanation when reviewed call-and-response packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed call-and-response packs could not be loaded.'**
  String get callResponse084UnavailableWhat;

  /// Unavailable-state reason for Call and Response
  ///
  /// In en, this message translates to:
  /// **'The reviewed call-and-response pack did not open.'**
  String get callResponse084UnavailableWhy;

  /// Unavailable-state next step for Call and Response
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed call-and-response packs.'**
  String get callResponse084UnavailableNext;

  /// Named missing-audio notice; TTS is not used as a recording
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no real recording for these call-and-response items. Synthetic voice is not used.'**
  String get callResponse084AudioMissing;

  /// Play the stored call recording
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get callResponse084PlayAudio;

  /// Instruction to listen to the stored call recording
  ///
  /// In en, this message translates to:
  /// **'Listen to the stored recording and choose the stored response.'**
  String get callResponse084ListenPrompt;

  /// Prompt to choose among stored response options
  ///
  /// In en, this message translates to:
  /// **'Select the stored response:'**
  String get callResponse084SelectResponse;

  /// Feedback when the selected option matches the stored correct response
  ///
  /// In en, this message translates to:
  /// **'That matches the stored response.'**
  String get callResponse084MatchesStored;

  /// Feedback when the selected option does not match the stored correct response
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the stored response: {response}'**
  String callResponse084DoesNotMatchStored(String response);

  /// Honest unavailable state when the speaking scorer cannot score a call-and-response round
  ///
  /// In en, this message translates to:
  /// **'The scorer is unavailable. No rhythm or tone score is shown.'**
  String get callResponse084ScorerUnavailable;

  /// Advance to the next reviewed call-and-response item
  ///
  /// In en, this message translates to:
  /// **'Next call'**
  String get callResponse084Next;

  /// Finish a reviewed call-and-response round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get callResponse084Finish;

  /// Call and Response round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Call {current} of {total}'**
  String callResponse084Progress(int current, int total);

  /// Cultural Etiquette game title
  ///
  /// In en, this message translates to:
  /// **'Cultural Etiquette'**
  String get culturalEtiquette085Title;

  /// Empty-state title when no expert-reviewed cultural etiquette pack is available
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get culturalEtiquette085UnderReview;

  /// Empty-state explanation of missing reviewed cultural etiquette content
  ///
  /// In en, this message translates to:
  /// **'Cultural Etiquette has no expert-reviewed pack with a stored scenario, stored response options, stored correct response, stored kind consequence copy, and a real recording for this language.'**
  String get culturalEtiquette085EmptyWhat;

  /// Empty-state reason that unreviewed and invented cultural etiquette content is not used
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed cultural etiquette packs already in the repo. It does not load unreviewed bundled CulturalEtiquette rows, LingAI-generated content, fallback scenarios, fallback options, fallback cards, unreviewed available cards, invented accuracy percents, or TTS as a recording.'**
  String get culturalEtiquette085EmptyWhy;

  /// Empty-state next step for Cultural Etiquette
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed cultural etiquette pack is available.'**
  String get culturalEtiquette085EmptyNext;

  /// Retry loading reviewed cultural etiquette content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get culturalEtiquette085Retry;

  /// Unavailable-state explanation when reviewed cultural etiquette packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed cultural etiquette packs could not be loaded.'**
  String get culturalEtiquette085UnavailableWhat;

  /// Unavailable-state reason for Cultural Etiquette
  ///
  /// In en, this message translates to:
  /// **'The reviewed cultural etiquette pack did not open.'**
  String get culturalEtiquette085UnavailableWhy;

  /// Unavailable-state next step for Cultural Etiquette
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed cultural etiquette packs.'**
  String get culturalEtiquette085UnavailableNext;

  /// Named missing-audio notice; TTS is not used as a recording
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no real recording for these cultural etiquette scenarios. Synthetic voice is not used.'**
  String get culturalEtiquette085AudioMissing;

  /// Play the stored cultural etiquette recording
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get culturalEtiquette085PlayAudio;

  /// Instruction to listen to the stored cultural etiquette recording
  ///
  /// In en, this message translates to:
  /// **'Listen to the stored recording and choose the stored response.'**
  String get culturalEtiquette085ListenPrompt;

  /// Prompt to choose among stored cultural etiquette response options
  ///
  /// In en, this message translates to:
  /// **'Select the stored response:'**
  String get culturalEtiquette085SelectResponse;

  /// Feedback when the selected option matches the stored correct response
  ///
  /// In en, this message translates to:
  /// **'That matches the stored response.'**
  String get culturalEtiquette085MatchesStored;

  /// Feedback when the selected option does not match the stored correct response
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the stored response: {response}'**
  String culturalEtiquette085DoesNotMatchStored(String response);

  /// Advance to the next reviewed cultural etiquette scenario
  ///
  /// In en, this message translates to:
  /// **'Next scenario'**
  String get culturalEtiquette085Next;

  /// Finish a reviewed cultural etiquette round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get culturalEtiquette085Finish;

  /// Cultural Etiquette round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Scenario {current} of {total}'**
  String culturalEtiquette085Progress(int current, int total);

  /// Talking Drum shelf and app bar title
  ///
  /// In en, this message translates to:
  /// **'Talking Drum'**
  String get talkingDrum920Title;

  /// Talking Drum round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Talking Drum ({current}/{total})'**
  String talkingDrum920Progress(int current, int total);

  /// Talking Drum empty title when fewer than 3 verified tone-marked phrases are ready
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get talkingDrum920UnderReview;

  /// Talking Drum empty what happened
  ///
  /// In en, this message translates to:
  /// **'Talking Drum has no verified tone-marked phrases ready for this language.'**
  String get talkingDrum920EmptyWhat;

  /// Talking Drum empty why
  ///
  /// In en, this message translates to:
  /// **'This game uses only verified tone-marked lexemes from the existing tone pool. It does not invent words, contours, scores, or audio.'**
  String get talkingDrum920EmptyWhy;

  /// Talking Drum empty next step
  ///
  /// In en, this message translates to:
  /// **'Retry after verified tone-marked phrases are available.'**
  String get talkingDrum920EmptyNext;

  /// Talking Drum retry action on the empty, unavailable, or error state
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get talkingDrum920Retry;

  /// Talking Drum unavailable what happened
  ///
  /// In en, this message translates to:
  /// **'Talking Drum could not load a verified tone inventory for this language.'**
  String get talkingDrum920UnavailableWhat;

  /// Talking Drum unavailable why
  ///
  /// In en, this message translates to:
  /// **'The language is not a Stage 1 tonal language, or the tone catalog is missing.'**
  String get talkingDrum920UnavailableWhy;

  /// Talking Drum unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Retry to reload the tone inventory and verified phrases.'**
  String get talkingDrum920UnavailableNext;

  /// Talking Drum load error what happened
  ///
  /// In en, this message translates to:
  /// **'Talking Drum could not load verified tone content.'**
  String get talkingDrum920LoadErrorWhat;

  /// Talking Drum load error why
  ///
  /// In en, this message translates to:
  /// **'The tone catalog or verified lexicon request failed.'**
  String get talkingDrum920LoadErrorWhy;

  /// Talking Drum load error next step
  ///
  /// In en, this message translates to:
  /// **'Retry to reload Talking Drum.'**
  String get talkingDrum920LoadErrorNext;

  /// Talking Drum perception prompt
  ///
  /// In en, this message translates to:
  /// **'Which phrase matches the drum tones?'**
  String get talkingDrum920MatchPrompt;

  /// Advance from a correct perception pick to spoken recall
  ///
  /// In en, this message translates to:
  /// **'Speak the phrase'**
  String get talkingDrum920SpeakPhrase;

  /// Talking Drum why-wrong heading before the verified tone-marked phrase
  ///
  /// In en, this message translates to:
  /// **'The drum was asking for:'**
  String get talkingDrum920DrumAskedFor;

  /// Advance after a wrong Talking Drum perception pick
  ///
  /// In en, this message translates to:
  /// **'Try another contour'**
  String get talkingDrum920TryAnother;

  /// Talking Drum hold-to-speak control label
  ///
  /// In en, this message translates to:
  /// **'Hold to speak'**
  String get talkingDrum920HoldToSpeak;

  /// Talking Drum hold-to-speak semantics label
  ///
  /// In en, this message translates to:
  /// **'Hold to speak the phrase'**
  String get talkingDrum920HoldToSpeakSemantics;

  /// Advance to the next Talking Drum turn
  ///
  /// In en, this message translates to:
  /// **'Next drum'**
  String get talkingDrum920NextDrum;

  /// Talking Drum practice-not-scored banner
  ///
  /// In en, this message translates to:
  /// **'Practice mode — ranked scores unlock when the live scorer is on.'**
  String get talkingDrum920PracticeBanner;

  /// Honest Talking Drum copy when the scorer is unsure; no score is invented
  ///
  /// In en, this message translates to:
  /// **'We could not score this clearly. Practice mode — try again when you are ready.'**
  String get talkingDrum920ScorerUnsure;

  /// Talking Drum scorer unavailable what happened
  ///
  /// In en, this message translates to:
  /// **'Pronunciation scoring is unavailable. Practice mode only — no ranked score.'**
  String get talkingDrum920ScorerUnavailableWhat;

  /// Talking Drum scorer unavailable why
  ///
  /// In en, this message translates to:
  /// **'The live pronunciation scorer did not return a contour.'**
  String get talkingDrum920ScorerUnavailableWhy;

  /// Talking Drum scorer unavailable next step
  ///
  /// In en, this message translates to:
  /// **'Continue in practice mode. A ranked score is not shown.'**
  String get talkingDrum920ScorerUnavailableNext;

  /// Continue Talking Drum after an honest scorer-unavailable state
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get talkingDrum920Continue;

  /// Talking Drum perception feedback after a correct pick
  ///
  /// In en, this message translates to:
  /// **'You heard the contour.'**
  String get talkingDrum920HeardContour;

  /// Talking Drum perception feedback after a wrong pick
  ///
  /// In en, this message translates to:
  /// **'Listen to the drum tones again.'**
  String get talkingDrum920ListenAgain;

  /// Talking Drum honest practice score message
  ///
  /// In en, this message translates to:
  /// **'Practice — scores are not ranked yet.'**
  String get talkingDrum920HonestPractice;

  /// Semantics label for the Talking Drum contour overlay
  ///
  /// In en, this message translates to:
  /// **'Talking drum contour with your pitch line'**
  String get talkingDrum920ContourSemantics;

  /// Semantics label when the learner pitch overlay is unavailable
  ///
  /// In en, this message translates to:
  /// **'Pitch comparison unavailable'**
  String get talkingDrum920ContourUnavailableSemantics;

  /// Flashcard Safari game title
  ///
  /// In en, this message translates to:
  /// **'Flashcard Safari'**
  String get flashcardSafari087Title;

  /// Empty-state title when no expert-reviewed Flashcard Safari pack is available
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get flashcardSafari087UnderReview;

  /// Empty-state explanation of missing reviewed Flashcard Safari content
  ///
  /// In en, this message translates to:
  /// **'Flashcard Safari has no expert-reviewed pack with a stored word, stored translation options, stored correct translation, and a real recording for this language.'**
  String get flashcardSafari087EmptyWhat;

  /// Empty-state reason that unreviewed and invented Flashcard Safari content is not used
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Flashcard Safari packs already in the repo. It does not load unreviewed bundled FlashcardSafari words, LingAI-generated content, fallback words, fallback translations, padded options, fallback cards, unreviewed available cards, invented accuracy percents, or TTS as a recording.'**
  String get flashcardSafari087EmptyWhy;

  /// Empty-state next step for Flashcard Safari
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Flashcard Safari pack is available.'**
  String get flashcardSafari087EmptyNext;

  /// Retry loading reviewed Flashcard Safari content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get flashcardSafari087Retry;

  /// Unavailable-state explanation when reviewed Flashcard Safari packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Flashcard Safari packs could not be loaded.'**
  String get flashcardSafari087UnavailableWhat;

  /// Unavailable-state reason for Flashcard Safari
  ///
  /// In en, this message translates to:
  /// **'The reviewed Flashcard Safari pack did not open.'**
  String get flashcardSafari087UnavailableWhy;

  /// Unavailable-state next step for Flashcard Safari
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Flashcard Safari packs.'**
  String get flashcardSafari087UnavailableNext;

  /// Named missing-audio notice; TTS is not used as a recording
  ///
  /// In en, this message translates to:
  /// **'Audio is missing. This build has no real recording for these Flashcard Safari cards. Synthetic voice is not used.'**
  String get flashcardSafari087AudioMissing;

  /// Play the stored Flashcard Safari recording
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get flashcardSafari087PlayAudio;

  /// Instruction to listen to the stored Flashcard Safari recording
  ///
  /// In en, this message translates to:
  /// **'Listen to the stored recording and choose the stored translation.'**
  String get flashcardSafari087ListenPrompt;

  /// Prompt to choose among stored translation options
  ///
  /// In en, this message translates to:
  /// **'Select the stored translation:'**
  String get flashcardSafari087SelectTranslation;

  /// Feedback when the selected option matches the stored correct translation
  ///
  /// In en, this message translates to:
  /// **'That matches the stored translation.'**
  String get flashcardSafari087MatchesStored;

  /// Feedback when the selected option does not match the stored correct translation
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the stored translation: {translation}'**
  String flashcardSafari087DoesNotMatchStored(String translation);

  /// Advance to the next reviewed Flashcard Safari card
  ///
  /// In en, this message translates to:
  /// **'Next card'**
  String get flashcardSafari087Next;

  /// Finish a reviewed Flashcard Safari round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get flashcardSafari087Finish;

  /// Flashcard Safari round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Card {current} of {total}'**
  String flashcardSafari087Progress(int current, int total);

  /// Food Quest game title
  ///
  /// In en, this message translates to:
  /// **'Food Quest'**
  String get foodQuest088Title;

  /// Empty-state title when no expert-reviewed Food Quest pack is available
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get foodQuest088UnderReview;

  /// Empty-state explanation of missing reviewed Food Quest content
  ///
  /// In en, this message translates to:
  /// **'Food Quest has no expert-reviewed pack with a stored food name, stored description, stored options, and stored correct answer for this language.'**
  String get foodQuest088EmptyWhat;

  /// Empty-state reason that unreviewed and invented Food Quest content is not used
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Food Quest packs already in the repo. It does not load unreviewed bundled FoodQuest rows, LingAI-generated content, fallback foods, padded options, invented scores, invented accuracy percents, or TTS as a recording.'**
  String get foodQuest088EmptyWhy;

  /// Empty-state next step for Food Quest
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Food Quest pack is available.'**
  String get foodQuest088EmptyNext;

  /// Retry loading reviewed Food Quest content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get foodQuest088Retry;

  /// Unavailable-state explanation when reviewed Food Quest packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Food Quest packs could not be loaded.'**
  String get foodQuest088UnavailableWhat;

  /// Unavailable-state reason for Food Quest
  ///
  /// In en, this message translates to:
  /// **'The reviewed Food Quest pack did not open.'**
  String get foodQuest088UnavailableWhy;

  /// Unavailable-state next step for Food Quest
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Food Quest packs.'**
  String get foodQuest088UnavailableNext;

  /// Instruction to read the stored Food Quest description
  ///
  /// In en, this message translates to:
  /// **'Read the stored description and choose the stored food.'**
  String get foodQuest088ReadPrompt;

  /// Prompt to choose among stored food options
  ///
  /// In en, this message translates to:
  /// **'Select the stored food:'**
  String get foodQuest088SelectFood;

  /// Feedback when the selected option matches the stored correct answer
  ///
  /// In en, this message translates to:
  /// **'That matches the stored food.'**
  String get foodQuest088MatchesStored;

  /// Feedback when the selected option does not match the stored correct answer
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the stored food: {food}'**
  String foodQuest088DoesNotMatchStored(String food);

  /// Advance to the next reviewed Food Quest item
  ///
  /// In en, this message translates to:
  /// **'Next food'**
  String get foodQuest088Next;

  /// Finish a reviewed Food Quest round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get foodQuest088Finish;

  /// Food Quest round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Food {current} of {total}'**
  String foodQuest088Progress(int current, int total);

  /// Liar Liar game title
  ///
  /// In en, this message translates to:
  /// **'Liar Liar'**
  String get liarLiar089Title;

  /// Empty-state title when no expert-reviewed Liar Liar pack is available
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get liarLiar089UnderReview;

  /// Empty-state explanation of missing reviewed Liar Liar content
  ///
  /// In en, this message translates to:
  /// **'Liar Liar has no expert-reviewed pack with a stored sentence, stored error flag, and stored explanation for this language.'**
  String get liarLiar089EmptyWhat;

  /// Empty-state reason that unreviewed and invented Liar Liar content is not used
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Liar Liar packs already in the repo. It does not load unreviewed bundled rounds, LingAI-generated content, fallback sentences, random error flags, invented scores, or invented accuracy percents.'**
  String get liarLiar089EmptyWhy;

  /// Empty-state next step for Liar Liar
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Liar Liar pack is available.'**
  String get liarLiar089EmptyNext;

  /// Retry loading reviewed Liar Liar content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get liarLiar089Retry;

  /// Unavailable-state explanation when reviewed Liar Liar packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Liar Liar packs could not be loaded.'**
  String get liarLiar089UnavailableWhat;

  /// Unavailable-state reason for Liar Liar
  ///
  /// In en, this message translates to:
  /// **'The reviewed Liar Liar pack did not open.'**
  String get liarLiar089UnavailableWhy;

  /// Unavailable-state next step for Liar Liar
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Liar Liar packs.'**
  String get liarLiar089UnavailableNext;

  /// Prompt to judge the stored Liar Liar sentence
  ///
  /// In en, this message translates to:
  /// **'Does this stored sentence have a grammatical error?'**
  String get liarLiar089Prompt;

  /// Choice that the stored sentence has a grammatical error
  ///
  /// In en, this message translates to:
  /// **'Has error'**
  String get liarLiar089HasError;

  /// Choice that the stored sentence has no grammatical error
  ///
  /// In en, this message translates to:
  /// **'No error'**
  String get liarLiar089NoError;

  /// Feedback when the selected choice matches the stored error flag
  ///
  /// In en, this message translates to:
  /// **'That matches the stored error flag.'**
  String get liarLiar089MatchesStored;

  /// Feedback when the selected choice does not match the stored error flag
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the stored error flag.'**
  String get liarLiar089DoesNotMatchStored;

  /// Advance to the next reviewed Liar Liar sentence
  ///
  /// In en, this message translates to:
  /// **'Next sentence'**
  String get liarLiar089Next;

  /// Finish a reviewed Liar Liar round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get liarLiar089Finish;

  /// Liar Liar round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Sentence {current} of {total}'**
  String liarLiar089Progress(int current, int total);

  /// Multilingual Relay game title
  ///
  /// In en, this message translates to:
  /// **'Multilingual Relay'**
  String get multilingualRelay090Title;

  /// Empty-state title when no expert-reviewed Multilingual Relay pack is available
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get multilingualRelay090UnderReview;

  /// Empty-state explanation of missing reviewed Multilingual Relay content
  ///
  /// In en, this message translates to:
  /// **'Multilingual Relay has no expert-reviewed pack with a stored source phrase, stored intermediate phrase, stored target options, and stored correct target for this language.'**
  String get multilingualRelay090EmptyWhat;

  /// Empty-state reason that unreviewed and invented Multilingual Relay content is not used
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Multilingual Relay packs already in the repo. It does not load GreetingDiplomacy scenarios, unreviewed bundled rows, LingAI-generated content, fallback phrases, padded options, invented scores, or invented accuracy percents.'**
  String get multilingualRelay090EmptyWhy;

  /// Empty-state next step for Multilingual Relay
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Multilingual Relay pack is available.'**
  String get multilingualRelay090EmptyNext;

  /// Retry loading reviewed Multilingual Relay content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get multilingualRelay090Retry;

  /// Unavailable-state explanation when reviewed Multilingual Relay packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Multilingual Relay packs could not be loaded.'**
  String get multilingualRelay090UnavailableWhat;

  /// Unavailable-state reason for Multilingual Relay
  ///
  /// In en, this message translates to:
  /// **'The reviewed Multilingual Relay pack did not open.'**
  String get multilingualRelay090UnavailableWhy;

  /// Unavailable-state next step for Multilingual Relay
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Multilingual Relay packs.'**
  String get multilingualRelay090UnavailableNext;

  /// Label for the stored Multilingual Relay source phrase
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get multilingualRelay090SourceLabel;

  /// Label for the stored Multilingual Relay intermediate phrase
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get multilingualRelay090IntermediateLabel;

  /// Prompt to pick a stored Multilingual Relay target option
  ///
  /// In en, this message translates to:
  /// **'Choose the stored target for this relay.'**
  String get multilingualRelay090Prompt;

  /// Feedback when the selected option matches the stored correct target
  ///
  /// In en, this message translates to:
  /// **'That matches the stored correct target.'**
  String get multilingualRelay090MatchesStored;

  /// Feedback when the selected option does not match the stored correct target
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the stored correct target.'**
  String get multilingualRelay090DoesNotMatchStored;

  /// Advance to the next reviewed Multilingual Relay round
  ///
  /// In en, this message translates to:
  /// **'Next relay'**
  String get multilingualRelay090Next;

  /// Finish a reviewed Multilingual Relay round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get multilingualRelay090Finish;

  /// Multilingual Relay round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Relay {current} of {total}'**
  String multilingualRelay090Progress(int current, int total);

  /// App bar title for Phrase Sniper
  ///
  /// In en, this message translates to:
  /// **'Phrase Sniper'**
  String get phraseSniper091Title;

  /// Empty-state title when Phrase Sniper has no reviewed pack
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get phraseSniper091UnderReview;

  /// Empty-state what happened for Phrase Sniper
  ///
  /// In en, this message translates to:
  /// **'Phrase Sniper has no expert-reviewed pack with a stored phrase, stored correct translation, and stored translation options for this language.'**
  String get phraseSniper091EmptyWhat;

  /// Empty-state why for Phrase Sniper
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Phrase Sniper packs already in the repo. It does not load unreviewed bundled rows, LingAI-generated content, fallback phrases, padded options, invented scores, or invented accuracy percents.'**
  String get phraseSniper091EmptyWhy;

  /// Empty-state next step for Phrase Sniper
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Phrase Sniper pack is available.'**
  String get phraseSniper091EmptyNext;

  /// Retry loading reviewed Phrase Sniper packs
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get phraseSniper091Retry;

  /// Unavailable-state what happened for Phrase Sniper
  ///
  /// In en, this message translates to:
  /// **'Reviewed Phrase Sniper packs could not be loaded.'**
  String get phraseSniper091UnavailableWhat;

  /// Unavailable-state why for Phrase Sniper
  ///
  /// In en, this message translates to:
  /// **'The reviewed Phrase Sniper pack did not open.'**
  String get phraseSniper091UnavailableWhy;

  /// Unavailable-state next step for Phrase Sniper
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Phrase Sniper packs.'**
  String get phraseSniper091UnavailableNext;

  /// Label for the stored Phrase Sniper phrase
  ///
  /// In en, this message translates to:
  /// **'Phrase'**
  String get phraseSniper091PhraseLabel;

  /// Prompt to pick a stored Phrase Sniper translation option
  ///
  /// In en, this message translates to:
  /// **'Choose the stored translation for this phrase.'**
  String get phraseSniper091Prompt;

  /// Feedback when the selected option matches the stored correct translation
  ///
  /// In en, this message translates to:
  /// **'That matches the stored correct translation.'**
  String get phraseSniper091MatchesStored;

  /// Feedback when the selected option does not match the stored correct translation
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the stored correct translation.'**
  String get phraseSniper091DoesNotMatchStored;

  /// Advance to the next reviewed Phrase Sniper round
  ///
  /// In en, this message translates to:
  /// **'Next phrase'**
  String get phraseSniper091Next;

  /// Finish a reviewed Phrase Sniper round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get phraseSniper091Finish;

  /// Phrase Sniper round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Phrase {current} of {total}'**
  String phraseSniper091Progress(int current, int total);

  /// Empty state title when the events API returns no live or upcoming events
  ///
  /// In en, this message translates to:
  /// **'No events right now.'**
  String get seasonalEventsEmptyTitle;

  /// Empty state body when the events API returns no usable events
  ///
  /// In en, this message translates to:
  /// **'When a live event is published, it will appear here.'**
  String get seasonalEventsEmptyBody;

  /// Error state when the events API fails or returns an unusable body
  ///
  /// In en, this message translates to:
  /// **'Could not load events right now.'**
  String get seasonalEventsLoadError;

  /// Retry button on the seasonal events empty or error state
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get seasonalEventsRetry;

  /// App bar title for Rhythm Typing
  ///
  /// In en, this message translates to:
  /// **'Rhythm Typing'**
  String get rhythmTyping093Title;

  /// Empty-state title when Rhythm Typing has no reviewed pack
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get rhythmTyping093UnderReview;

  /// Empty-state what happened for Rhythm Typing
  ///
  /// In en, this message translates to:
  /// **'Rhythm Typing has no expert-reviewed pack with a stored target text and stored rhythm pattern for this language.'**
  String get rhythmTyping093EmptyWhat;

  /// Empty-state why for Rhythm Typing
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Rhythm Typing packs already in the repo. It does not load unreviewed bundled SpeedRound words, LingAI-generated content, fallback phrases, default rhythms, invented scores, or invented accuracy percents.'**
  String get rhythmTyping093EmptyWhy;

  /// Empty-state next step for Rhythm Typing
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Rhythm Typing pack is available.'**
  String get rhythmTyping093EmptyNext;

  /// Retry loading reviewed Rhythm Typing packs
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get rhythmTyping093Retry;

  /// Unavailable-state what happened for Rhythm Typing
  ///
  /// In en, this message translates to:
  /// **'Reviewed Rhythm Typing packs could not be loaded.'**
  String get rhythmTyping093UnavailableWhat;

  /// Unavailable-state why for Rhythm Typing
  ///
  /// In en, this message translates to:
  /// **'The reviewed Rhythm Typing pack did not open.'**
  String get rhythmTyping093UnavailableWhy;

  /// Unavailable-state next step for Rhythm Typing
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Rhythm Typing packs.'**
  String get rhythmTyping093UnavailableNext;

  /// Label for the stored Rhythm Typing rhythm pattern
  ///
  /// In en, this message translates to:
  /// **'Stored rhythm'**
  String get rhythmTyping093RhythmLabel;

  /// Label for the stored Rhythm Typing target text
  ///
  /// In en, this message translates to:
  /// **'Stored text'**
  String get rhythmTyping093TargetLabel;

  /// Prompt to type the stored Rhythm Typing target text
  ///
  /// In en, this message translates to:
  /// **'Type the stored text for this rhythm.'**
  String get rhythmTyping093Prompt;

  /// Input label for typing the stored Rhythm Typing target text
  ///
  /// In en, this message translates to:
  /// **'Type the stored text'**
  String get rhythmTyping093InputLabel;

  /// Check typed input against the stored Rhythm Typing target text
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get rhythmTyping093Check;

  /// Feedback when typed input matches the stored target text
  ///
  /// In en, this message translates to:
  /// **'That matches the stored target text.'**
  String get rhythmTyping093MatchesStored;

  /// Feedback when typed input does not match the stored target text
  ///
  /// In en, this message translates to:
  /// **'That typing does not match the stored target text.'**
  String get rhythmTyping093DoesNotMatchStored;

  /// Advance to the next reviewed Rhythm Typing round
  ///
  /// In en, this message translates to:
  /// **'Next rhythm'**
  String get rhythmTyping093Next;

  /// Finish a reviewed Rhythm Typing round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get rhythmTyping093Finish;

  /// Rhythm Typing round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Rhythm {current} of {total}'**
  String rhythmTyping093Progress(int current, int total);

  /// App bar title for Tongue Twister Race
  ///
  /// In en, this message translates to:
  /// **'Tongue Twister'**
  String get tongueTwister094Title;

  /// Empty-state title when Tongue Twister Race has no reviewed pack
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get tongueTwister094UnderReview;

  /// Empty-state what happened for Tongue Twister Race
  ///
  /// In en, this message translates to:
  /// **'Tongue Twister Race has no expert-reviewed pack with a stored twister and stored pronunciation guide for this language.'**
  String get tongueTwister094EmptyWhat;

  /// Empty-state why for Tongue Twister Race
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Tongue Twister packs already in the repo. It does not load unreviewed bundled proverb rows, LingAI-generated content, fallback twisters, fallback pronunciation guides, invented scores, or invented accuracy percents.'**
  String get tongueTwister094EmptyWhy;

  /// Empty-state next step for Tongue Twister Race
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Tongue Twister pack is available.'**
  String get tongueTwister094EmptyNext;

  /// Retry loading reviewed Tongue Twister packs
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get tongueTwister094Retry;

  /// Unavailable-state what happened for Tongue Twister Race
  ///
  /// In en, this message translates to:
  /// **'Reviewed Tongue Twister packs could not be loaded.'**
  String get tongueTwister094UnavailableWhat;

  /// Unavailable-state why for Tongue Twister Race
  ///
  /// In en, this message translates to:
  /// **'The reviewed Tongue Twister pack did not open.'**
  String get tongueTwister094UnavailableWhy;

  /// Unavailable-state next step for Tongue Twister Race
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Tongue Twister packs.'**
  String get tongueTwister094UnavailableNext;

  /// Label for the stored Tongue Twister text
  ///
  /// In en, this message translates to:
  /// **'Stored twister'**
  String get tongueTwister094TwisterLabel;

  /// Label for the stored Tongue Twister pronunciation guide
  ///
  /// In en, this message translates to:
  /// **'Stored pronunciation guide'**
  String get tongueTwister094GuideLabel;

  /// Prompt to say the stored Tongue Twister
  ///
  /// In en, this message translates to:
  /// **'Say the stored twister using the stored pronunciation guide.'**
  String get tongueTwister094Prompt;

  /// Mark the current stored Tongue Twister round complete
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get tongueTwister094Complete;

  /// Feedback after marking a stored Tongue Twister complete
  ///
  /// In en, this message translates to:
  /// **'This stored twister is marked complete.'**
  String get tongueTwister094MarkedComplete;

  /// Advance to the next reviewed Tongue Twister round
  ///
  /// In en, this message translates to:
  /// **'Next twister'**
  String get tongueTwister094Next;

  /// Finish a reviewed Tongue Twister round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get tongueTwister094Finish;

  /// Tongue Twister round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Twister {current} of {total}'**
  String tongueTwister094Progress(int current, int total);

  /// App bar title for Village Quest
  ///
  /// In en, this message translates to:
  /// **'Village Quest'**
  String get villageQuest095Title;

  /// Empty-state title when Village Quest has no reviewed pack
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get villageQuest095UnderReview;

  /// Empty-state explanation of missing reviewed Village Quest content
  ///
  /// In en, this message translates to:
  /// **'Village Quest has no expert-reviewed pack with a stored NPC name, stored NPC line, stored response options, and stored correct response for this language.'**
  String get villageQuest095EmptyWhat;

  /// Empty-state reason that unreviewed and invented Village Quest content is not used
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Village Quest packs already in the repo. It does not load unreviewed bundled VillageQuest scenario rows, LingAI-generated content, fallback NPC lines, fallback responses, padded options, invented scores, or invented accuracy percents.'**
  String get villageQuest095EmptyWhy;

  /// Empty-state next step for Village Quest
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Village Quest pack is available.'**
  String get villageQuest095EmptyNext;

  /// Retry loading reviewed Village Quest content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get villageQuest095Retry;

  /// Unavailable-state explanation when reviewed Village Quest packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Village Quest packs could not be loaded.'**
  String get villageQuest095UnavailableWhat;

  /// Unavailable-state reason for Village Quest
  ///
  /// In en, this message translates to:
  /// **'The reviewed Village Quest pack did not open.'**
  String get villageQuest095UnavailableWhy;

  /// Unavailable-state next step for Village Quest
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Village Quest packs.'**
  String get villageQuest095UnavailableNext;

  /// Label for the stored Village Quest NPC name
  ///
  /// In en, this message translates to:
  /// **'Stored NPC'**
  String get villageQuest095NpcLabel;

  /// Label for the stored Village Quest NPC line
  ///
  /// In en, this message translates to:
  /// **'Stored NPC line'**
  String get villageQuest095LineLabel;

  /// Prompt to choose among stored Village Quest response options
  ///
  /// In en, this message translates to:
  /// **'Choose the stored response:'**
  String get villageQuest095SelectResponse;

  /// Feedback when the selected option matches the stored correct response
  ///
  /// In en, this message translates to:
  /// **'That matches the stored response.'**
  String get villageQuest095MatchesStored;

  /// Feedback when the selected option does not match the stored correct response
  ///
  /// In en, this message translates to:
  /// **'That choice does not match the stored response: {response}'**
  String villageQuest095DoesNotMatchStored(String response);

  /// Advance to the next reviewed Village Quest round
  ///
  /// In en, this message translates to:
  /// **'Next scenario'**
  String get villageQuest095Next;

  /// Finish a reviewed Village Quest round
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get villageQuest095Finish;

  /// Village Quest round position without an accuracy percent
  ///
  /// In en, this message translates to:
  /// **'Scenario {current} of {total}'**
  String villageQuest095Progress(int current, int total);

  /// App bar title for Ayo Mancala
  ///
  /// In en, this message translates to:
  /// **'Ayo (Mancala)'**
  String get ayoMancala096Title;

  /// Empty-state title when Ayo has no reviewed pack
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get ayoMancala096UnderReview;

  /// Empty-state explanation of missing reviewed Ayo content
  ///
  /// In en, this message translates to:
  /// **'Ayo has no expert-reviewed pack with a stored word and stored gloss for this language.'**
  String get ayoMancala096EmptyWhat;

  /// Empty-state reason that unreviewed and invented Ayo content is not used
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Ayo packs already in the repo. It does not load bundled game_content.json mancala or vocabulary words, LanguageWords, invented glosses, invented distractors, invented scores, or invented accuracy percents.'**
  String get ayoMancala096EmptyWhy;

  /// Empty-state next step for Ayo
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Ayo pack is available.'**
  String get ayoMancala096EmptyNext;

  /// Retry loading reviewed Ayo content
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get ayoMancala096Retry;

  /// Error-state explanation when reviewed Ayo packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Ayo packs could not be loaded.'**
  String get ayoMancala096UnavailableWhat;

  /// Error-state reason for a failed Ayo pack load
  ///
  /// In en, this message translates to:
  /// **'The reviewed Ayo pack did not open.'**
  String get ayoMancala096UnavailableWhy;

  /// Error-state next step for Ayo
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Ayo packs.'**
  String get ayoMancala096UnavailableNext;

  /// Status when the player taps an empty Ayo pit
  ///
  /// In en, this message translates to:
  /// **'That pit is empty. Choose another.'**
  String get ayoMancala096EmptyPit;

  /// Title of the stored-gloss capture check
  ///
  /// In en, this message translates to:
  /// **'Capture challenge'**
  String get ayoMancala096CaptureChallenge;

  /// Prompt to choose the stored gloss for a captured Ayo pit word
  ///
  /// In en, this message translates to:
  /// **'Tap the stored gloss of \"{word}\" to keep your capture.'**
  String ayoMancala096CapturePrompt(String word);

  /// Status when the stored capture gloss was not selected
  ///
  /// In en, this message translates to:
  /// **'Missed gloss. Capture forfeited to the opponent.'**
  String get ayoMancala096MissedGloss;

  /// Label for the player store count
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get ayoMancala096You;

  /// Label for the local Ayo opponent store count
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ayoMancala096Ai;

  /// Label for seeds captured by the player
  ///
  /// In en, this message translates to:
  /// **'Captures'**
  String get ayoMancala096Captures;

  /// Label for the player Ayo store
  ///
  /// In en, this message translates to:
  /// **'Your store'**
  String get ayoMancala096YourStore;

  /// Label for the local opponent Ayo store
  ///
  /// In en, this message translates to:
  /// **'AI store'**
  String get ayoMancala096AiStore;

  /// Title of the cultural Snakes and Ladders game
  ///
  /// In en, this message translates to:
  /// **'Snakes and Ladders'**
  String get snakesLadders097Title;

  /// Empty-state title when no reviewed Snakes and Ladders pack exists
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get snakesLadders097UnderReview;

  /// What happened when reviewed Snakes and Ladders content is missing
  ///
  /// In en, this message translates to:
  /// **'Snakes and Ladders has no expert-reviewed pack with stored proverb or word text and a stored gloss or translation for this language.'**
  String get snakesLadders097EmptyWhat;

  /// Why Snakes and Ladders stays empty without a reviewed pack
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Snakes and Ladders packs already in the repo. It does not load bundled game_content.json proverbs or snakes_ladders words, LanguageWords, invented distractors, invented scores, or invented accuracy percents.'**
  String get snakesLadders097EmptyWhy;

  /// What to do when reviewed Snakes and Ladders content is missing
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Snakes and Ladders pack is available.'**
  String get snakesLadders097EmptyNext;

  /// Retry loading reviewed Snakes and Ladders packs
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get snakesLadders097Retry;

  /// What happened when reviewed Snakes and Ladders packs failed to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Snakes and Ladders packs could not be loaded.'**
  String get snakesLadders097UnavailableWhat;

  /// Why reviewed Snakes and Ladders packs are unavailable
  ///
  /// In en, this message translates to:
  /// **'The reviewed Snakes and Ladders pack did not open.'**
  String get snakesLadders097UnavailableWhy;

  /// What to do when reviewed Snakes and Ladders packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Snakes and Ladders packs.'**
  String get snakesLadders097UnavailableNext;

  /// Shell score showing player and AI board squares
  ///
  /// In en, this message translates to:
  /// **'You {player} · AI {ai}'**
  String snakesLadders097Score(int player, int ai);

  /// Status after the player rolls the die
  ///
  /// In en, this message translates to:
  /// **'You rolled {roll}'**
  String snakesLadders097YouRolled(int roll);

  /// Status when the player roll would pass square 100
  ///
  /// In en, this message translates to:
  /// **'Roll too high. Try again next turn.'**
  String get snakesLadders097RollTooHigh;

  /// Status after climbing a ladder
  ///
  /// In en, this message translates to:
  /// **'Wisdom ladder. Climbed to {player}.'**
  String snakesLadders097LadderClimbed(int player);

  /// Status after missing a stored ladder language check
  ///
  /// In en, this message translates to:
  /// **'Ladder slipped. You stop at {player}.'**
  String snakesLadders097LadderSlipped(int player);

  /// Status after a correct stored snake language check
  ///
  /// In en, this message translates to:
  /// **'Snake dodged. You stay at {player}.'**
  String snakesLadders097SnakeDodged(int player);

  /// Status after a snake slide
  ///
  /// In en, this message translates to:
  /// **'Snake bite. Slid down to {player}.'**
  String snakesLadders097SnakeBite(int player);

  /// Status after a normal board move
  ///
  /// In en, this message translates to:
  /// **'Moved to {player}.'**
  String snakesLadders097MovedTo(int player);

  /// Status after the AI rolls the die
  ///
  /// In en, this message translates to:
  /// **'AI rolled {roll}'**
  String snakesLadders097AiRolled(int roll);

  /// Status when the AI roll would pass square 100
  ///
  /// In en, this message translates to:
  /// **'AI rolled too high. Stays at {ai}.'**
  String snakesLadders097AiRolledTooHigh(int ai);

  /// Status after the AI climbs a ladder
  ///
  /// In en, this message translates to:
  /// **'AI climbed a ladder to {target}.'**
  String snakesLadders097AiClimbed(int target);

  /// Status after the AI hits a snake
  ///
  /// In en, this message translates to:
  /// **'AI hit a snake. Slid to {target}.'**
  String snakesLadders097AiSnake(int target);

  /// Title of the stored ladder language check
  ///
  /// In en, this message translates to:
  /// **'Wisdom ladder'**
  String get snakesLadders097WisdomLadder;

  /// Prompt to choose the stored gloss for a ladder check
  ///
  /// In en, this message translates to:
  /// **'Pick the stored meaning of \"{text}\" to climb the ladder.'**
  String snakesLadders097LadderPrompt(String text);

  /// Title of the stored snake language check
  ///
  /// In en, this message translates to:
  /// **'Mistake correction'**
  String get snakesLadders097MistakeCorrection;

  /// Prompt to choose the stored gloss for a snake check
  ///
  /// In en, this message translates to:
  /// **'Pick the stored meaning of \"{text}\" to dodge the snake.'**
  String snakesLadders097SnakePrompt(String text);

  /// Prompt when it is the player turn
  ///
  /// In en, this message translates to:
  /// **'Your turn. Roll the die.'**
  String get snakesLadders097YourTurn;

  /// Prompt when it is the AI turn
  ///
  /// In en, this message translates to:
  /// **'AI is thinking.'**
  String get snakesLadders097AiThinking;

  /// Label on the die roll button
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get snakesLadders097Roll;

  /// Die roll button label after a roll
  ///
  /// In en, this message translates to:
  /// **'Rolled {roll}'**
  String snakesLadders097Rolled(int roll);

  /// Title of the Language Ludo game
  ///
  /// In en, this message translates to:
  /// **'Language Ludo'**
  String get languageLudo098Title;

  /// Empty-state title when no reviewed Language Ludo pack exists
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get languageLudo098UnderReview;

  /// What happened when reviewed Language Ludo content is missing
  ///
  /// In en, this message translates to:
  /// **'Language Ludo has no expert-reviewed pack with stored word text and a stored gloss or translation for this language.'**
  String get languageLudo098EmptyWhat;

  /// Why Language Ludo stays empty without a reviewed pack
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Language Ludo packs already in the repo. It does not load bundled game_content.json ludo or vocabulary words, LanguageWords, invented distractors, invented scores, or invented accuracy percents.'**
  String get languageLudo098EmptyWhy;

  /// What to do when reviewed Language Ludo content is missing
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Language Ludo pack is available.'**
  String get languageLudo098EmptyNext;

  /// Retry loading reviewed Language Ludo packs
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get languageLudo098Retry;

  /// What happened when reviewed Language Ludo packs failed to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Language Ludo packs could not be loaded.'**
  String get languageLudo098UnavailableWhat;

  /// Why reviewed Language Ludo packs are unavailable
  ///
  /// In en, this message translates to:
  /// **'The reviewed Language Ludo pack did not open.'**
  String get languageLudo098UnavailableWhy;

  /// What to do when reviewed Language Ludo packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Language Ludo packs.'**
  String get languageLudo098UnavailableNext;

  /// Shell score showing how many player tokens have finished
  ///
  /// In en, this message translates to:
  /// **'You {finished}/4'**
  String languageLudo098Score(int finished);

  /// Status after the player rolls the die
  ///
  /// In en, this message translates to:
  /// **'You rolled {roll}'**
  String languageLudo098YouRolled(int roll);

  /// Status when the player roll has no legal token move
  ///
  /// In en, this message translates to:
  /// **'No legal moves. Turn passes.'**
  String get languageLudo098NoLegalMoves;

  /// Message when the player taps a token that cannot move
  ///
  /// In en, this message translates to:
  /// **'That token cannot move this roll.'**
  String get languageLudo098IllegalToken;

  /// Message after missing a stored Language Ludo move-gate check
  ///
  /// In en, this message translates to:
  /// **'Wrong gloss. Token does not move.'**
  String get languageLudo098WrongGloss;

  /// Message after capturing an opponent token
  ///
  /// In en, this message translates to:
  /// **'Captured a {color} token.'**
  String languageLudo098Captured(String color);

  /// Status after an opponent rolls the die
  ///
  /// In en, this message translates to:
  /// **'{color} rolled {roll}'**
  String languageLudo098OpponentRolled(String color, int roll);

  /// Message when an opponent captures the player token
  ///
  /// In en, this message translates to:
  /// **'Your token was sent home by {color}.'**
  String languageLudo098TokenSentHome(String color);

  /// Title of the stored-option Language Ludo move check
  ///
  /// In en, this message translates to:
  /// **'Move gate'**
  String get languageLudo098MoveGate;

  /// Prompt asking the player to pick the stored gloss before moving
  ///
  /// In en, this message translates to:
  /// **'Pick the stored meaning of \"{text}\" to move.'**
  String languageLudo098MovePrompt(String text);

  /// Prompt when it is the player turn
  ///
  /// In en, this message translates to:
  /// **'Your turn. Tap the die to roll.'**
  String get languageLudo098YourTurn;

  /// Prompt when it is an opponent turn
  ///
  /// In en, this message translates to:
  /// **'Waiting on {color}.'**
  String languageLudo098WaitingOn(String color);

  /// Label on the die roll button
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get languageLudo098Roll;

  /// Die roll button label after a roll
  ///
  /// In en, this message translates to:
  /// **'You rolled {roll}'**
  String languageLudo098Rolled(int roll);

  /// Token chip label when the token has finished
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get languageLudo098Home;

  /// Token chip label when the token is still in base
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get languageLudo098Base;

  /// Token chip label for a home-column step
  ///
  /// In en, this message translates to:
  /// **'Col {step}'**
  String languageLudo098HomeColumn(int step);

  /// Token chip label for a shared-track square
  ///
  /// In en, this message translates to:
  /// **'#{position}'**
  String languageLudo098TrackPosition(int position);

  /// Token chip identifier
  ///
  /// In en, this message translates to:
  /// **'T{index}'**
  String languageLudo098TokenLabel(int index);

  /// Red Ludo color name
  ///
  /// In en, this message translates to:
  /// **'red'**
  String get languageLudo098ColorRed;

  /// Green Ludo color name
  ///
  /// In en, this message translates to:
  /// **'green'**
  String get languageLudo098ColorGreen;

  /// Yellow Ludo color name
  ///
  /// In en, this message translates to:
  /// **'yellow'**
  String get languageLudo098ColorYellow;

  /// Blue Ludo color name
  ///
  /// In en, this message translates to:
  /// **'blue'**
  String get languageLudo098ColorBlue;

  /// Notice when a reviewed Language Ludo word has no stored recording
  ///
  /// In en, this message translates to:
  /// **'This word has no real recording. Synthetic voice is not used.'**
  String get languageLudo098AudioMissing;

  /// Title of the Suwe hopscotch game
  ///
  /// In en, this message translates to:
  /// **'Suwe (Hopscotch)'**
  String get suwe099Title;

  /// Empty-state title when no reviewed Suwe pack exists
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get suwe099UnderReview;

  /// What happened when reviewed Suwe content is missing
  ///
  /// In en, this message translates to:
  /// **'Suwe has no expert-reviewed pack with stored word text and a stored gloss or translation for this language.'**
  String get suwe099EmptyWhat;

  /// Why Suwe stays empty without a reviewed pack
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Suwe packs already in the repo. It does not load bundled game_content.json hopscotch or vocabulary words, LanguageWords, invented distractors, invented scores, or invented accuracy percents.'**
  String get suwe099EmptyWhy;

  /// What to do when reviewed Suwe content is missing
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Suwe pack is available.'**
  String get suwe099EmptyNext;

  /// Retry loading reviewed Suwe packs
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get suwe099Retry;

  /// What happened when reviewed Suwe packs failed to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Suwe packs could not be loaded.'**
  String get suwe099UnavailableWhat;

  /// Why reviewed Suwe packs are unavailable
  ///
  /// In en, this message translates to:
  /// **'The reviewed Suwe pack did not open.'**
  String get suwe099UnavailableWhy;

  /// What to do when reviewed Suwe packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Suwe packs.'**
  String get suwe099UnavailableNext;

  /// Shell progress showing the current Suwe round
  ///
  /// In en, this message translates to:
  /// **'Round {round}/{total}'**
  String suwe099Progress(int round, int total);

  /// Prompt to toss the stone onto the current round square
  ///
  /// In en, this message translates to:
  /// **'Round {round}. Tap square {round} to toss the stone.'**
  String suwe099TossPrompt(int round);

  /// Prompt to hop the grid while avoiding the stone square
  ///
  /// In en, this message translates to:
  /// **'Tap each square to hop. Avoid square {round}, where the stone sits. Pick up the stone to advance.'**
  String suwe099HopPrompt(int round);

  /// Notice when the stone is tossed onto the wrong square
  ///
  /// In en, this message translates to:
  /// **'Aim for square {round} in this round.'**
  String suwe099AimSquare(int round);

  /// Notice when a hop is attempted before the stone is tossed
  ///
  /// In en, this message translates to:
  /// **'Toss the stone first onto square {round}.'**
  String suwe099TossFirst(int round);

  /// Notice when the player tries to hop onto the stone square too early
  ///
  /// In en, this message translates to:
  /// **'The stone square stays empty until the other squares are hopped.'**
  String get suwe099CannotHopStone;

  /// Notice when the player taps a square already hopped this round
  ///
  /// In en, this message translates to:
  /// **'That square is already hopped. Pick another.'**
  String get suwe099AlreadyHopped;

  /// Notice after the stone is picked up and the round is complete
  ///
  /// In en, this message translates to:
  /// **'Round {round} cleared.'**
  String suwe099RoundCleared(int round);

  /// Notice after a missed stored hop language check
  ///
  /// In en, this message translates to:
  /// **'Lost balance. Restarting round {round}.'**
  String suwe099LostBalance(int round);

  /// Title of the stored hop language check
  ///
  /// In en, this message translates to:
  /// **'Hop challenge'**
  String get suwe099HopChallenge;

  /// Prompt to choose the stored gloss for a hop check
  ///
  /// In en, this message translates to:
  /// **'Pick the stored meaning of \"{text}\" to stay balanced.'**
  String suwe099HopMeaningPrompt(String text);

  /// Notice when a reviewed Suwe word has no stored recording
  ///
  /// In en, this message translates to:
  /// **'This word has no real recording. Synthetic voice is not used.'**
  String get suwe099AudioMissing;

  /// Title of the Whot card game
  ///
  /// In en, this message translates to:
  /// **'Whot'**
  String get whot100Title;

  /// Empty-state title when no reviewed Whot pack exists
  ///
  /// In en, this message translates to:
  /// **'Content under review'**
  String get whot100UnderReview;

  /// What happened when reviewed Whot content is missing
  ///
  /// In en, this message translates to:
  /// **'Whot has no expert-reviewed pack with stored word text and a stored gloss or translation for this language.'**
  String get whot100EmptyWhat;

  /// Why Whot stays empty without a reviewed pack
  ///
  /// In en, this message translates to:
  /// **'This game uses only expert-reviewed Whot packs already in the repo. It does not load bundled game_content.json greetings, market, travel, numbers, or vocabulary words, LanguageWords, invented distractors, invented scores, or invented accuracy percents.'**
  String get whot100EmptyWhy;

  /// What to do when reviewed Whot content is missing
  ///
  /// In en, this message translates to:
  /// **'Retry after a reviewed Whot pack is available.'**
  String get whot100EmptyNext;

  /// Retry loading reviewed Whot packs
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get whot100Retry;

  /// What happened when reviewed Whot packs failed to load
  ///
  /// In en, this message translates to:
  /// **'Reviewed Whot packs could not be loaded.'**
  String get whot100UnavailableWhat;

  /// Why reviewed Whot packs are unavailable
  ///
  /// In en, this message translates to:
  /// **'The reviewed Whot pack did not open.'**
  String get whot100UnavailableWhy;

  /// What to do when reviewed Whot packs fail to load
  ///
  /// In en, this message translates to:
  /// **'Retry to reload reviewed Whot packs.'**
  String get whot100UnavailableNext;

  /// Shell score showing remaining hand cards and market cards
  ///
  /// In en, this message translates to:
  /// **'Hand {hand} · Market {market}'**
  String whot100Score(int hand, int market);

  /// Message when the player taps a card that cannot be played
  ///
  /// In en, this message translates to:
  /// **'That card cannot be played on the current top.'**
  String get whot100IllegalCard;

  /// Message after missing a stored Whot card-gate check
  ///
  /// In en, this message translates to:
  /// **'Wrong gloss. You draw from market instead.'**
  String get whot100WrongGloss;

  /// Title of the suit demand sheet after playing a Whot wild
  ///
  /// In en, this message translates to:
  /// **'Demand a suit'**
  String get whot100DemandSuit;

  /// Title of the stored-option Whot card check
  ///
  /// In en, this message translates to:
  /// **'Card gate'**
  String get whot100CardGate;

  /// Prompt asking the player to pick the stored gloss before playing a card
  ///
  /// In en, this message translates to:
  /// **'Pick the stored meaning of \"{text}\" to play this card.'**
  String whot100CardPrompt(String text);

  /// Status after an opponent draws from market
  ///
  /// In en, this message translates to:
  /// **'Player {player} drew from market.'**
  String whot100PlayerDrew(int player);

  /// Status after an opponent plays a card
  ///
  /// In en, this message translates to:
  /// **'Player {player} played a card.'**
  String whot100PlayerPlayed(int player);

  /// Opponent seat label
  ///
  /// In en, this message translates to:
  /// **'P{player}'**
  String whot100Player(int player);

  /// Label for the discard pile
  ///
  /// In en, this message translates to:
  /// **'Pile'**
  String get whot100Pile;

  /// Label for the draw market
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get whot100Market;

  /// Label showing the suit demanded by a Whot wild
  ///
  /// In en, this message translates to:
  /// **'Demand: {suit}'**
  String whot100DemandLabel(String suit);

  /// Label showing a pending pick-two stack
  ///
  /// In en, this message translates to:
  /// **'Pick {count}'**
  String whot100PickStack(int count);

  /// Label on a Whot wild card
  ///
  /// In en, this message translates to:
  /// **'WHOT'**
  String get whot100Wild;

  /// Circle suit name
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get whot100SuitCircle;

  /// Cross suit name
  ///
  /// In en, this message translates to:
  /// **'Cross'**
  String get whot100SuitCross;

  /// Square suit name
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get whot100SuitSquare;

  /// Star suit name
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get whot100SuitStar;

  /// Whot wild suit name
  ///
  /// In en, this message translates to:
  /// **'Whot'**
  String get whot100SuitWhot;

  /// Notice when a reviewed Whot word has no stored recording
  ///
  /// In en, this message translates to:
  /// **'This word has no real recording. Synthetic voice is not used.'**
  String get whot100AudioMissing;

  /// Title of the micro-mentor hub
  ///
  /// In en, this message translates to:
  /// **'Micro-Mentors'**
  String get microMentor124Title;

  /// Tab label for browsing stored micro-mentors
  ///
  /// In en, this message translates to:
  /// **'Find mentors'**
  String get microMentor124FindMentors;

  /// Tab label for the learner's stored micro-mentor sessions
  ///
  /// In en, this message translates to:
  /// **'My sessions'**
  String get microMentor124MySessions;

  /// Intro copy on the micro-mentor hub
  ///
  /// In en, this message translates to:
  /// **'Short, structured 1:1 practice with a community mentor. Sessions are scheduled and can include optional consented recordings.'**
  String get microMentor124Intro;

  /// Label for the mentor language filter
  ///
  /// In en, this message translates to:
  /// **'Filter language'**
  String get microMentor124FilterLanguage;

  /// Hint for the mentor language filter when a stored language is shown
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get microMentor124LanguageHint;

  /// Search mentors for the selected stored language
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get microMentor124Search;

  /// Action that opens the mentor profile sheet
  ///
  /// In en, this message translates to:
  /// **'Become a mentor'**
  String get microMentor124BecomeMentor;

  /// Mentor profile display name field
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get microMentor124DisplayName;

  /// Mentor profile bio field
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get microMentor124Bio;

  /// Mentor profile languages field
  ///
  /// In en, this message translates to:
  /// **'Languages (comma-separated)'**
  String get microMentor124Languages;

  /// Save the mentor profile
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get microMentor124Save;

  /// Confirmation after a mentor profile save succeeds
  ///
  /// In en, this message translates to:
  /// **'Mentor profile saved'**
  String get microMentor124ProfileSaved;

  /// Title when no stored learner language is available for mentor search
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get microMentor124Unavailable;

  /// Why mentor search stays unavailable without a stored language
  ///
  /// In en, this message translates to:
  /// **'No stored learner language is available, so mentors are not searched.'**
  String get microMentor124UnavailableWhy;

  /// Retry resolving language or reloading micro-mentor data
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get microMentor124Retry;

  /// Error state when the micro-mentor list request fails
  ///
  /// In en, this message translates to:
  /// **'Mentors could not be loaded.'**
  String get microMentor124LoadFailed;

  /// Error state when the micro-mentor sessions request fails
  ///
  /// In en, this message translates to:
  /// **'Sessions could not be loaded.'**
  String get microMentor124SessionsLoadFailed;

  /// Error state when a micro-mentor session fails to load
  ///
  /// In en, this message translates to:
  /// **'This session could not be loaded.'**
  String get microMentor124SessionLoadFailed;

  /// Empty state when the mentor API returns no named mentors
  ///
  /// In en, this message translates to:
  /// **'No mentors found'**
  String get microMentor124NoMentors;

  /// Empty state when the learner has no stored micro-mentor sessions
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get microMentor124NoSessions;

  /// Notice that an offline session request is queued and not confirmed
  ///
  /// In en, this message translates to:
  /// **'Request queued. This is not a confirmed booking.'**
  String get microMentor124Queued;

  /// Confirmation after the API returns a stored session id
  ///
  /// In en, this message translates to:
  /// **'Requested session: {id}'**
  String microMentor124Requested(String id);

  /// Badge shown only when the mentor API row stores a true verified flag
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get microMentor124Verified;

  /// Stored mentor rating from the API row
  ///
  /// In en, this message translates to:
  /// **'Rating {rating}'**
  String microMentor124Rating(String rating);

  /// Title of the micro-mentor session detail screen
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get microMentor124SessionTitle;

  /// Rubric rating label before the mentor chooses a score
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get microMentor124RatingUnset;

  /// Notice when a mentor tries to save a rubric without choosing ratings
  ///
  /// In en, this message translates to:
  /// **'Choose each rating before saving.'**
  String get microMentor124ChooseRatings;

  /// Rubric dimension for comprehensibility
  ///
  /// In en, this message translates to:
  /// **'Comprehensibility'**
  String get microMentor124Comprehensibility;

  /// Rubric dimension for confidence
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get microMentor124Confidence;

  /// Rubric dimension for politeness and register
  ///
  /// In en, this message translates to:
  /// **'Politeness/register'**
  String get microMentor124Politeness;

  /// F-061 AC3 heading for words matched in the finished session
  ///
  /// In en, this message translates to:
  /// **'Matched words'**
  String get gamesMasteryResultsMatchedHeading;

  /// F-056 AC2 heading for words missed in the finished session
  ///
  /// In en, this message translates to:
  /// **'Mistakes'**
  String get gamesMasteryResultsMistakesHeading;

  /// F-056 AC2 button that plays the stored recording of a mistake
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get gamesMasteryResultsPlayMistakeAudio;

  /// F-056 AC2 button that puts a mistake in the review queue
  ///
  /// In en, this message translates to:
  /// **'Add to review'**
  String get gamesMasteryResultsAddToReview;

  /// F-056 AC2 state after a mistake was put in the review queue
  ///
  /// In en, this message translates to:
  /// **'Added to review'**
  String get gamesMasteryResultsAddedToReview;

  /// Badge on a practice exercise repeated after a mistake
  ///
  /// In en, this message translates to:
  /// **'Review mistake'**
  String get practiceReviewMistake;

  /// Feedback when an answer differs only in tone marks
  ///
  /// In en, this message translates to:
  /// **'Almost! Watch the tone marks.'**
  String get practiceAlmostWatchToneMarks;

  /// Hint telling the learner which photo to find
  ///
  /// In en, this message translates to:
  /// **'Look for the photo of \"{concept}\".'**
  String practiceLookForPhoto(String concept);

  /// Button that opens the review of a missed practice exercise
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get practiceReviewNext;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Welcome. You will hear a greeting, then say it.'**
  String get onboardingWelcome;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'What do you want to learn?'**
  String get onboardingAskTarget;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'What year were you born?'**
  String get onboardingAskBirthYear;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Why are you learning this language?'**
  String get onboardingAskWhy;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Can you say this greeting out loud?'**
  String get onboardingAskSpeak;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'How much time a day feels right?'**
  String get onboardingAskTime;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Save your progress?'**
  String get onboardingAskSave;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You finished the first lesson.'**
  String get onboardingSaveDone;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'An account keeps it if you change phones.'**
  String get onboardingSaveWhy;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay on this phone.'**
  String get onboardingSaveLater;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Want a nudge at the time you practiced today?'**
  String get onboardingAskNudge;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'My family speaks this.'**
  String get onboardingFamilySpeaks;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'For my family'**
  String get onboardingGoalFamily;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'For my heritage'**
  String get onboardingGoalHeritage;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'For travel'**
  String get onboardingGoalTravel;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'For work'**
  String get onboardingGoalWork;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'For school'**
  String get onboardingGoalSchool;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'For a partner'**
  String get onboardingGoalPartner;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I am curious'**
  String get onboardingGoalCurious;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Greet elders and keep up at gatherings'**
  String get onboardingHintFamily;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Proverbs, names, music and stories'**
  String get onboardingHintHeritage;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Markets, directions and small talk'**
  String get onboardingHintTravel;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Talk with people at work.'**
  String get onboardingHintWork;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'5 minutes a day'**
  String get onboardingTime5;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'10 minutes a day'**
  String get onboardingTime10;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'15 minutes a day'**
  String get onboardingTime15;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'20 minutes a day'**
  String get onboardingTime20;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get buttonStart;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get buttonTryAgain;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get buttonClose;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get buttonSave;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk'**
  String get buttonHoldToTalk;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get buttonStop;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get buttonSkipForNow;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I said it'**
  String get buttonISaidIt;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Hear it'**
  String get buttonHearIt;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Open all features'**
  String get buttonOpenAllFeatures;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Play the audio'**
  String get buttonPlayAudio;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get buttonCheck;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Save look'**
  String get buttonSaveLook;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get stateYouAreOffline;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The phone has no network.'**
  String get errorNoNetwork;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Connect, then try again.'**
  String get errorConnectTryAgain;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The greeting did not load.'**
  String get errorFirstWhat;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The word did not come back.'**
  String get errorFirstWhy;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You can make an avatar after lesson two.'**
  String get profileAvatarLater;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The check is unsure.'**
  String get toneUnsure;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Say the word again in a quiet place.'**
  String get toneTryQuiet;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You speak now.'**
  String get firstWordTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We heard this syllable.'**
  String get firstWordHeard;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'LingAI greets you in the language.'**
  String get firstWordGreet;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The lesson is complete.'**
  String get lineLessonComplete;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You said the greeting.'**
  String get lineYouSaidGreeting;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get journeyGoOn;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get journeyBack;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get journeySkip;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String journeyProgress(int step, int total);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Loading your words'**
  String get journeyLoading;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your words did not load.'**
  String get journeyLoadWhat;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The app could not read them. Try again.'**
  String get journeyLoadWhy;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You can keep going. Your answers stay on this phone.'**
  String get journeyOfflineBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We could not read your saved answers, so we start fresh.'**
  String get journeyRecovered;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'That answer was not saved. The phone may be full. Free some space, then try again.'**
  String get journeyNotSaved;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your language.'**
  String get journeyWelcomeTop;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your roots. Your world.'**
  String get journeyWelcomeAccent;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Learn to speak with the people who matter to you. Start with one word today.'**
  String get journeyWelcomeBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Start your journey'**
  String get journeyStartJourney;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Sign in to my account'**
  String get journeyHaveAccount;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get journeyAppLanguage;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get journeyPromiseKicker;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Words you will use from day one.'**
  String get journeyPromiseTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Speak from the start'**
  String get journeyPromise1;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Short phrases for real talks at home and out.'**
  String get journeyPromise1Body;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Know the why'**
  String get journeyPromise2;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Short notes tell you when to use each phrase.'**
  String get journeyPromise2Body;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'A few minutes a day'**
  String get journeyPromise3;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Pick a pace that fits your week.'**
  String get journeyPromise3Body;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get journeyPromiseGo;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Find a language'**
  String get journeySearchLabel;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Type a name'**
  String get journeySearchHint;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get journeyRegionAll;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'West'**
  String get journeyRegionWest;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'East'**
  String get journeyRegionEast;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Central'**
  String get journeyRegionCentral;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'South'**
  String get journeyRegionSouth;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'North'**
  String get journeyRegionNorth;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Audio coming'**
  String get journeyAudioComing;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get journeyComingSoon;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'No language by that name.'**
  String get journeyNoMatch;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling or see the full list.'**
  String get journeyNoMatchBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get journeySeeAll;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Hear a greeting in {language}'**
  String journeyHearIn(String language);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We will start with words for home.'**
  String get journeyFamilyHint;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Continue with {language}'**
  String journeyChooseLanguage(String language);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'This helps us set up the app for you.'**
  String get journeyAgeBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Year of birth'**
  String get journeyAgeLabel;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'YYYY'**
  String get journeyAgeHint;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Type the year you were born.'**
  String get journeyAgeEmpty;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Type the year with four digits.'**
  String get journeyAgeBad;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'That year has not come yet. Check the year.'**
  String get journeyAgeFuture;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'That year is too far back. Check the year.'**
  String get journeyAgeEarly;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We kept your first answer. It cannot be changed now.'**
  String get journeyAgeLocked;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We use it only to set up the app.'**
  String get journeyAgePrivate;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Ask a parent to help.'**
  String get journeyGuardTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'A parent or guardian needs to say yes before you start.'**
  String get journeyGuardBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your parent\'s email'**
  String get journeyGuardLabel;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Send to my parent'**
  String get journeyGuardSend;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Check the email and type it again.'**
  String get journeyGuardBad;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We sent a note to your parent.'**
  String get journeyGuardWait;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You can start once they say yes.'**
  String get journeyGuardWaitBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get journeyGuardCheck;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'This is not open yet.'**
  String get journeyGuardOff;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We cannot ask a parent from here right now. Nothing about you was sent. Come back later with a parent.'**
  String get journeyGuardOffBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The note was not sent. The link to our side broke. Try again.'**
  String get journeyGuardFail;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Beta'**
  String get journeyBeta;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'These words are new here. Speakers are still checking them.'**
  String get journeyBetaNote;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Report a mistake'**
  String get journeyReport;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Thanks. We noted it.'**
  String get journeyReported;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Say it like'**
  String get journeySayAs;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Tone shape'**
  String get journeyToneTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'high'**
  String get journeyToneHigh;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'mid'**
  String get journeyToneMid;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'low'**
  String get journeyToneLow;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'rising'**
  String get journeyToneRising;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'falling'**
  String get journeyToneFalling;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'This language uses tone. The tones for this word are not mapped yet.'**
  String get journeyToneNone;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Play slowly'**
  String get journeySlow;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get journeyAgain;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The audio did not play. The clip may be missing. Try again.'**
  String get journeyAudioFail;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk, or tap once to start.'**
  String get journeyMicHint;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We are listening. Let go or tap to stop.'**
  String get journeyMicLive;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Checking your voice'**
  String get journeyMicCheck;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your voice is checked, then deleted.'**
  String get journeyMicPrivacy;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The mic is off.'**
  String get journeyMicOff;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You can still say it out loud. We will not record you.'**
  String get journeyMicOffBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Say it out loud.'**
  String get journeyMicNone;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Take your time. Tap the button when you have said it.'**
  String get journeyMicNoneBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get journeyOpenSettings;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Skip the mic'**
  String get journeySayWithout;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Nice and clear.'**
  String get journeyFbClear;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The sound \"{part}\" came through well.'**
  String journeyFbClearBody(String part);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Good start.'**
  String get journeyFbPractice;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Try the sound \"{part}\" once more. Take it slowly.'**
  String journeyFbPracticeBody(String part);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We cannot check your voice now.'**
  String get journeyFbOff;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The voice check did not answer. You can keep going.'**
  String get journeyFbOffBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'That is your first step in {language}.'**
  String journeyFbSelfBody(String language);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'How much {language} do you know?'**
  String journeyExpTitle(String language);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I am new to it'**
  String get journeyExpNew;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I am starting fresh.'**
  String get journeyExpNewBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I know some words'**
  String get journeyExpSome;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I know a few greetings.'**
  String get journeyExpSomeBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I can chat a bit'**
  String get journeyExpTalk;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I can get by in a short talk.'**
  String get journeyExpTalkBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I know a lot'**
  String get journeyExpMore;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'I follow most talks.'**
  String get journeyExpMoreBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Let\'s find your starting point.'**
  String get journeyPlaceTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'A few quick questions. It takes about three minutes.'**
  String get journeyPlaceBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'This is a warm-up. There is no score.'**
  String get journeyPlaceWarm;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Start at the first lesson'**
  String get journeyPlaceStart;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Skip, I don\'t know'**
  String get journeyDontKnow;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'What does this mean?'**
  String get journeyWhatMeans;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'How do you say this?'**
  String get journeyWhichMeans;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'What did you hear?'**
  String get journeyWhatHeard;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Say this out loud.'**
  String get journeySayThis;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your start is set.'**
  String get journeyPlaceDone;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You will begin with {unit}. You can change this later.'**
  String journeyPlaceDoneBody(String unit);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your first lessons are ready for you.'**
  String get journeyPlaceDoneWarm;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Pick all that fit.'**
  String get journeyGoalBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Keep up in class'**
  String get journeyHintSchool;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Talk with someone close'**
  String get journeyHintPartner;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'See where it takes you'**
  String get journeyHintCurious;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get journeyMinShort;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Good start'**
  String get journeySuggested;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Small steps, each week.'**
  String get journeyRhythmTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'How many days a week can you learn?'**
  String get journeyRhythmBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String journeyDays(int count);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'{count} days a week'**
  String journeyDaysWeek(int count);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes a week'**
  String journeyWeekTotal(int count);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'When suits you?'**
  String get journeyWhenTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get journeyMorning;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Midday'**
  String get journeyMidday;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get journeyEvening;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get journeyNight;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Making your {language} plan'**
  String journeyPrepTitle(String language);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Finding your start'**
  String get journeyPrep1;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Putting your goals first'**
  String get journeyPrep2;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Saving lessons on this phone'**
  String get journeyPrep3;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get journeyPlanKicker;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your {language} journey'**
  String journeyPlanTitle(String language);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You start at'**
  String get journeyPlanStart;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Each day'**
  String get journeyPlanDaily;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Each week'**
  String get journeyPlanWeekly;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String journeyPlanMinutes(int count);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We picked 10 minutes for you. Change it any time.'**
  String get journeyPlanSuggested;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your first lessons'**
  String get journeyPlanPath;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Words for family come first.'**
  String get journeyPlanFamily;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'First goal: {count} new words'**
  String journeyPlanGoal(int count);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Start lesson one'**
  String get journeyPlanGo;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get journeyEdit;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Lesson {count}'**
  String journeyUnitN(int count);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String journeyWords(int count);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Hello and thanks'**
  String get journeyThemeGreeting;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Family and home'**
  String get journeyThemeFamily;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'At the market'**
  String get journeyThemeMarket;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'On the road'**
  String get journeyThemeTravel;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'New word'**
  String get journeyNewWord;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'That\'s right'**
  String get journeyRight;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get journeyWrong;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The answer is {answer}.'**
  String journeyAnswerIs(String answer);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Leave lesson'**
  String get journeyLeave;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You met {count} words in {language}.'**
  String journeyDoneBody(int count, String language);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Words from this lesson'**
  String get journeyDoneWords;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a passkey'**
  String get journeyWithPasskey;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get journeyWithGoogle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get journeyWithApple;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get journeyWithEmail;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Not on this device'**
  String get journeyNotHere;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get journeyEmailLabel;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Check the email and type it again.'**
  String get journeyEmailBad;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Send me a link'**
  String get journeySendLink;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Check your email.'**
  String get journeyLinkSent;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}. Type it here.'**
  String journeyLinkSentBody(String email);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Code from the email'**
  String get journeyCodeLabel;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Confirm code'**
  String get journeyConfirm;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'First, confirm your email. Then you can add a passkey.'**
  String get journeyPasskeyNew;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Sign in with my passkey'**
  String get journeyPasskeyHave;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Add a passkey?'**
  String get journeyPasskeyAdd;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Next time, sign in with your face, finger or PIN.'**
  String get journeyPasskeyAddBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Add passkey'**
  String get journeyAddPasskey;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Sign-in did not work. The service did not let us in. Try again or pick another way.'**
  String get journeyLinkFail;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was stopped. Try again when you are ready.'**
  String get journeyLinkCancel;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Saving your progress'**
  String get journeyMerging;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your progress was not saved to your account. The link broke. It is safe on this phone, so try again.'**
  String get journeyMergeFail;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'One reminder a day, at the time you pick. You can turn it off later.'**
  String get journeyNudgeBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminder'**
  String get journeyNudgeOn;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Alerts are off on this phone.'**
  String get journeyNudgeOff;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We will remind you inside the app. You can change this in settings.'**
  String get journeyNudgeOffBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'We will remind you inside the app.'**
  String get journeyNudgeWeb;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Make your look.'**
  String get journeyAvatarTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'This is up to you. You can change it later.'**
  String get journeyAvatarBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Skin tone'**
  String get journeyAvatarSkin;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Hair'**
  String get journeyAvatarHair;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Outfit'**
  String get journeyAvatarOutfit;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get journeyAvatarExtra;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Tone {count}'**
  String journeyAvatarTone(int count);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'A look at your avatar'**
  String get journeyAvatarPreview;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Your look was not saved. The phone did not store it. Try again.'**
  String get journeyAvatarFail;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Afro'**
  String get journeyHair0;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Braids'**
  String get journeyHair1;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Locs'**
  String get journeyHair2;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Cornrows'**
  String get journeyHair3;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Twists'**
  String get journeyHair4;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get journeyHair5;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Knots'**
  String get journeyHair6;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Natural'**
  String get journeyHair7;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get journeyExtra0;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Beads'**
  String get journeyExtra1;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Earrings'**
  String get journeyExtra4;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Glasses'**
  String get journeyExtra5;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get journeyHomeKicker;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get journeyHomeNext;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You finished the starter lessons.'**
  String get journeyHomeDone;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Go over any lesson again to keep the words fresh.'**
  String get journeyHomeDoneBody;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'It is time for a little {language}.'**
  String journeyHomeDue(String language);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get journeyReview;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get journeyDone;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Keep your progress safe'**
  String get journeySaveCard;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'My plan'**
  String get journeySettingsTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Where I start'**
  String get journeySettingsStart;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String journeySettingsLevel(String level);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Take the level check'**
  String get journeyRetake;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Unlocks after lesson 2'**
  String get journeyAvatarLocked;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Edit my look'**
  String get journeyAvatarOpen;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get journeyMe;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Find any tool in the app'**
  String get journeyFeaturesHint;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Welcome. You will meet a greeting, then say it.'**
  String get journeyWelcomeQuiet;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'{count} words on this phone'**
  String journeySaveProgress(int count);

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'All features'**
  String get journeyFeaturesTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get journeyNudgeTitle;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'A short check finds where you start.'**
  String get journeyRetakeHint;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get journeyPathHere;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get journeySwitchLanguage;

  /// Onboarding v2.
  ///
  /// In en, this message translates to:
  /// **'The lessons you did stay saved.'**
  String get journeySwitchBody;

  /// F-138 title of the handle setup offer.
  ///
  /// In en, this message translates to:
  /// **'Pick a handle'**
  String get f138OfferTitle;

  /// F-138 body of the handle setup offer for adults.
  ///
  /// In en, this message translates to:
  /// **'A handle is the @name people use to find you in the app.'**
  String get f138OfferBody;

  /// F-138 body of the handle setup offer for minors or unknown age.
  ///
  /// In en, this message translates to:
  /// **'A handle is your @name in the app.'**
  String get f138OfferBodyPrivate;

  /// F-138 privacy tip for minors or unknown age.
  ///
  /// In en, this message translates to:
  /// **'Use a nickname. Keep your full name out of it.'**
  String get f138MinorTip;

  /// F-138 button that opens the handle editor.
  ///
  /// In en, this message translates to:
  /// **'Choose a handle'**
  String get f138Choose;

  /// F-138 button that skips handle setup in onboarding.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get f138Skip;

  /// F-138 note under the skip button.
  ///
  /// In en, this message translates to:
  /// **'You can add one later in your profile.'**
  String get f138Later;

  /// F-138 button that leaves the editor after saving.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get f138Done;

  /// F-138 label of the close button in the handle editor.
  ///
  /// In en, this message translates to:
  /// **'Close handle setup'**
  String get f138Close;

  /// F-138 action on the stored handle row.
  ///
  /// In en, this message translates to:
  /// **'Change handle'**
  String get f138Change;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'Tap a word to hear it. Hold it to see more.'**
  String get learnF014Hint;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'Hear {word}, meaning {meaning}'**
  String learnF014HearWord(String word, String meaning);

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'See more about {word}'**
  String learnF014OpenWord(String word);

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'Tone: {pattern}'**
  String learnF014ToneLabel(String pattern);

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'We have no checked tone for this word yet.'**
  String get learnF014ToneUnchecked;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'high'**
  String get learnF014ToneHigh;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'mid'**
  String get learnF014ToneMid;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'low'**
  String get learnF014ToneLow;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'rising'**
  String get learnF014ToneRising;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'falling'**
  String get learnF014ToneFalling;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'downstep'**
  String get learnF014ToneDownstep;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'Add all to review'**
  String get learnF014AddAll;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'Add these words to review?'**
  String get learnF014ConfirmTitle;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'Words in this list: {count}. Words you already saved keep their progress.'**
  String learnF014ConfirmBody(int count);

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'Add words'**
  String get learnF014Confirm;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'Words added to review: {count}'**
  String learnF014Added(int count);

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'These words are already in your review.'**
  String get learnF014AlreadyAdded;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'We could not add these words. Try again in a moment.'**
  String get learnF014AddFailed;

  /// Vocabulary Builder pack.
  ///
  /// In en, this message translates to:
  /// **'Open Words and Review'**
  String get learnF014OpenReview;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Open my plan'**
  String get f011Open;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Lessons done: {done} of {total}'**
  String f011OpenDone(int done, int total);

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'My plan'**
  String get f011Title;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Loading your plan'**
  String get f011Loading;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your plan did not load'**
  String get f011ErrorTitle;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Check your connection, then try again.'**
  String get f011ErrorBody;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get f011Retry;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'No lessons here yet'**
  String get f011NoLessonsTitle;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your plan will fill in when lessons arrive.'**
  String get f011NoLessonsBody;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'These lessons come from your phone. Progress may be out of date.'**
  String get f011Offline;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Set up your plan'**
  String get f011EmptyTitle;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Pick a goal and a pace. We will show when you can reach each step.'**
  String get f011EmptyBody;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Set my goal'**
  String get f011Start;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get f011GoalTitle;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get f011Edit;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Each week'**
  String get f011WeekTitle;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Lessons a week: {count}'**
  String f011WeekLessons(int count);

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Part of a lesson each week'**
  String get f011WeekPart;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'What you are aiming for'**
  String get f011EtaTitle;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'About 1 week'**
  String get f011OneWeek;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'About {count} weeks'**
  String f011Weeks(int count);

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'{time}, near {date}'**
  String f011ByDate(String time, String date);

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'This guess uses your pace and the length of each lesson.'**
  String get f011EtaNote;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'You finished every lesson on this path.'**
  String get f011AllDone;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Go to my next lesson'**
  String get f011Current;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your steps'**
  String get f011Timeline;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Unit {count}'**
  String f011Unit(int count);

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Finish this path'**
  String get f011WholePath;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get f011Done;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get f011Here;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Fits your goal'**
  String get f011Fits;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Show all steps'**
  String get f011More;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Open more plan settings'**
  String get f011Settings;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Start point, reminder time and level check'**
  String get f011SettingsHint;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Edit your plan'**
  String get f011EditTitle;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Which step are you aiming for?'**
  String get f011TargetTitle;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Save plan'**
  String get f011Save;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Pick a goal, a time each day and days each week.'**
  String get f011NeedAll;

  /// F-011 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your plan was not saved. Try again.'**
  String get f011SaveFailed;

  /// minor.gate.title: heading of the locked state for a social surface.
  ///
  /// In en, this message translates to:
  /// **'This place is locked'**
  String get p3052GateTitle;

  /// minor.gate.minor_body: why a social surface is locked for an under-18 learner.
  ///
  /// In en, this message translates to:
  /// **'Places where you meet or share with other people are off for learners under 18. You can keep learning and play games on your own.'**
  String get p3052GateMinorBody;

  /// minor.gate.unknown_body: why a surface is locked when age is unknown or restricted.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm that this account can use this place. You can keep learning and play games on your own.'**
  String get p3052GateUnknownBody;

  /// minor.gate.back: leaves the locked state.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get p3052GateBack;

  /// minor.gate.family: opens the guardian and family tools.
  ///
  /// In en, this message translates to:
  /// **'Open Family hub'**
  String get p3052GateFamily;

  /// minor.gate.checking: shown while the age policy loads.
  ///
  /// In en, this message translates to:
  /// **'Checking your account'**
  String get p3052GateChecking;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your goal this week'**
  String get f045TipTitle;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'You get a new goal every Monday.'**
  String get f045TipNext;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Use this sentence in your next chat.'**
  String get f045TipFix;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your coach corrected it in a recent chat.'**
  String get f045TipFixWhy;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Make your replies longer. Add a reason or one more detail.'**
  String get f045TipLonger;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Average words per message in recent chats: {count}.'**
  String f045TipLongerWhy(int count);

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Stay in each chat for at least {count} messages.'**
  String f045TipStay(int count);

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your recent chats ended quickly.'**
  String get f045TipStayWhy;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Try a new topic: {topic}.'**
  String f045TipTopic(String topic);

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'This topic did not come up in your recent chats.'**
  String get f045TipTopicWhy;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'End each reply with a question for your coach.'**
  String get f045TipAsk;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your recent chats went well. Questions keep a talk going.'**
  String get f045TipAskWhy;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'No goal for this week yet'**
  String get f045NoTipTitle;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We need more recent messages to suggest one. Have a chat with your coach.'**
  String get f045NoTipBody;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Words per message: {count}'**
  String f045Average(String count);

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Corrections: {count}'**
  String f045Fixes(int count);

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Coach chats'**
  String get f045Section;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'No chats saved yet. Talk with your coach to see your progress here.'**
  String get f045Empty;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We could not load your chats.'**
  String get f045Error;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get f045Retry;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'See all chat insights'**
  String get f045Open;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Start a chat'**
  String get f045Start;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'See my progress'**
  String get f045MeTitle;

  /// F-045 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your week and your coach chats'**
  String get f045MeHint;

  /// Picture-Word banner explaining the say-it bonus.
  ///
  /// In en, this message translates to:
  /// **'Say each word after you answer to earn bonus points.'**
  String get f060SayItHint;

  /// Running total of say-it bonus points in this game.
  ///
  /// In en, this message translates to:
  /// **'Bonus points so far: {points}'**
  String f060SayItTotal(int points);

  /// Bonus points from one verified say-it attempt.
  ///
  /// In en, this message translates to:
  /// **'Bonus points earned: {points}'**
  String f060SayItEarned(int points);

  /// A verified say-it attempt earned no bonus points.
  ///
  /// In en, this message translates to:
  /// **'No bonus points this time. Keep practicing.'**
  String get f060SayItNone;

  /// The scorer was unsure about a say-it attempt.
  ///
  /// In en, this message translates to:
  /// **'Practice mode. We could not hear that clearly, so there is no score. Try again.'**
  String get f060SayItUnsure;

  /// Shown while a say-it recording is being scored.
  ///
  /// In en, this message translates to:
  /// **'Checking how you said it'**
  String get f060SayItChecking;

  /// Total say-it bonus points on the results screen.
  ///
  /// In en, this message translates to:
  /// **'Say-it bonus points in this game: {points}'**
  String f060SayItFinal(int points);

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'AI draft, not checked yet'**
  String get learnF026AiDraft;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'AI helped write this. A person has not checked it, so some facts may be wrong.'**
  String get learnF026AiDraftBody;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'AI draft, being checked'**
  String get learnF026AiInReview;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'AI helped write this. A reviewer is checking it now.'**
  String get learnF026AiInReviewBody;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'Written with AI, checked by a reviewer'**
  String get learnF026AiReviewed;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'Words from this article'**
  String get learnF026WordsTitle;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'This article has no word list yet.'**
  String get learnF026NoWords;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'Save word'**
  String get learnF026SaveWord;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'Saved to My Words'**
  String get learnF026Saved;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'We could not save this word. Try again in a moment.'**
  String get learnF026SaveFailed;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'Choose a language to learn before you save words.'**
  String get learnF026NoLanguage;

  /// Culture Magazine article.
  ///
  /// In en, this message translates to:
  /// **'Open My Words'**
  String get learnF026OpenMyWords;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'About this item'**
  String get learnF028About;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get learnF028Licence;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'No license recorded'**
  String get learnF028NoLicence;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'Shared by'**
  String get learnF028Contributor;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'No contributor recorded'**
  String get learnF028NoContributor;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'Shared without a name'**
  String get learnF028Anonymous;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get learnF028Consent;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'Permission given'**
  String get learnF028ConsentGiven;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'Waiting for permission'**
  String get learnF028ConsentPending;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'Permission withdrawn'**
  String get learnF028ConsentWithdrawn;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'Permission refused'**
  String get learnF028ConsentRefused;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'No permission recorded'**
  String get learnF028NoConsent;

  /// Heritage archive item details.
  ///
  /// In en, this message translates to:
  /// **'We hid this item because we do not have permission to share it.'**
  String get learnF028Hidden;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get f033Name;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'A speaking test that can earn you a credential'**
  String get f033MeHint;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Passport opens at {level}'**
  String f033LockedTitle(String level);

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Passport is a speaking test. If you pass, you get a credential that others can check.'**
  String get f033LockedBody;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'What you need'**
  String get f033NeedTitle;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Reach level {level} or higher in this language.'**
  String f033NeedLevel(String level);

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your level must come from a level check that our server confirms.'**
  String get f033NeedCheck;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your level now: {level}'**
  String f033YourLevel(String level);

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing. When you feel ready, take the level check again.'**
  String get f033BelowBody;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We do not know your level yet'**
  String get f033Unknown;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Take the level check to find out where you are.'**
  String get f033UnknownBody;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Take the level check'**
  String get f033Check;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Retake the level check'**
  String get f033Recheck;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get f033Back;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Checking your level'**
  String get f033Loading;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We could not read your level'**
  String get f033ErrorTitle;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Passport stays closed until we can check it.'**
  String get f033ErrorBody;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get f033Retry;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'The level check did not open. Try again.'**
  String get f033CheckFailed;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Choose a language first'**
  String get f033NoLanguageTitle;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We need to know which language you are learning before you can use Passport.'**
  String get f033NoLanguageBody;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get f033ReadyTitle;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Your level is {level}, so you can take the Passport speaking test.'**
  String f033ReadyBody(String level);

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We record your voice and send it to our server to score it.'**
  String get f033RuleVoice;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Stay in the app during the test. If you leave, a reviewer checks your test.'**
  String get f033RuleStay;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Find a quiet room and speak on your own.'**
  String get f033RuleQuiet;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'You get a credential only when our server can score your test.'**
  String get f033RuleResult;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Agree and start'**
  String get f033Agree;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Leave for now'**
  String get f033Decline;

  /// Opens tone, meaning and save for a LingAI reply.
  ///
  /// In en, this message translates to:
  /// **'Study this phrase'**
  String get f035OpenDetails;

  /// Heading for the meaning of a reply.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get f035MeaningTitle;

  /// The reply came without a translation.
  ///
  /// In en, this message translates to:
  /// **'LingAI did not send a meaning for this phrase.'**
  String get f035NoMeaning;

  /// Heading above the words of a reply.
  ///
  /// In en, this message translates to:
  /// **'Pick a word'**
  String get f035WordsTitle;

  /// Shown while a word is looked up.
  ///
  /// In en, this message translates to:
  /// **'Looking up this word'**
  String get f035LookingUp;

  /// Word lookup failed.
  ///
  /// In en, this message translates to:
  /// **'We could not reach the dictionary. Check your connection and pick the word again.'**
  String get f035LookupFailed;

  /// No meaning is known for the picked word.
  ///
  /// In en, this message translates to:
  /// **'We have no checked meaning for this word yet.'**
  String get f035NoWordMeaning;

  /// Source label for reviewed dictionary data.
  ///
  /// In en, this message translates to:
  /// **'From the checked dictionary'**
  String get f035FromDictionary;

  /// Source label for AI-written meanings.
  ///
  /// In en, this message translates to:
  /// **'From LingAI, not checked'**
  String get f035FromLingAi;

  /// Heading for the tone view of a word.
  ///
  /// In en, this message translates to:
  /// **'Tone Lens'**
  String get f035ToneTitle;

  /// Tones come from the written tone marks.
  ///
  /// In en, this message translates to:
  /// **'Read from the marks on this word'**
  String get f035WrittenTones;

  /// No tone data for the picked word.
  ///
  /// In en, this message translates to:
  /// **'We do not know the tones for this word yet.'**
  String get f035NoTones;

  /// High tone.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get f035ToneHigh;

  /// Mid tone.
  ///
  /// In en, this message translates to:
  /// **'Mid'**
  String get f035ToneMid;

  /// Low tone.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get f035ToneLow;

  /// Rising tone.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get f035ToneRising;

  /// Falling tone.
  ///
  /// In en, this message translates to:
  /// **'Falling'**
  String get f035ToneFalling;

  /// Downstep tone.
  ///
  /// In en, this message translates to:
  /// **'Downstep'**
  String get f035ToneDownstep;

  /// Unknown tone.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get f035ToneUnknown;

  /// Saves a reply for review.
  ///
  /// In en, this message translates to:
  /// **'Save phrase'**
  String get f035Save;

  /// Shown while a phrase is saved.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get f035Saving;

  /// The phrase reached the server.
  ///
  /// In en, this message translates to:
  /// **'Saved to Review in your Living Dictionary.'**
  String get f035Saved;

  /// The phrase waits in the offline queue.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It will reach Review once it syncs.'**
  String get f035Queued;

  /// Saving the phrase failed.
  ///
  /// In en, this message translates to:
  /// **'We could not save this phrase. Try again.'**
  String get f035SaveFailed;

  /// The server refused the phrase.
  ///
  /// In en, this message translates to:
  /// **'Review could not accept this phrase.'**
  String get f035Rejected;

  /// Closes the phrase sheet.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get f035Close;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Check my writing'**
  String get learnF018Check;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get learnF018CheckAgain;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Checking your writing'**
  String get learnF018Checking;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Ask the AI tutor'**
  String get learnF018AskTutor;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'When you ask for feedback, your text goes to our AI tutor. Leave out private details.'**
  String get learnF018SendNotice;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'AI feedback. It can be wrong. Your text stays as you wrote it.'**
  String get learnF018AiLabel;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Suggested version'**
  String get learnF018Suggested;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'You wrote'**
  String get learnF018YouWrote;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'The AI tutor has no changes to suggest.'**
  String get learnF018NoChanges;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'The tone is unclear here, so we will not guess.'**
  String get learnF018ToneUnclear;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'The AI tutor is not sure here, so we will not guess.'**
  String get learnF018Unsure;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Ask a fluent speaker to check it.'**
  String get learnF018AskSpeaker;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Listen to a native speaker'**
  String get learnF018Listen;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'The recording did not play.'**
  String get learnF018ListenFailed;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'AI feedback is not available right now. Your text is safe.'**
  String get learnF018Unavailable;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'You are offline. Connect to get AI feedback. Your text is safe.'**
  String get learnF018Offline;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'You have reached today\'s limit for AI feedback. Come back later.'**
  String get learnF018Limit;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Your text is too long to check. Keep it under {count} characters.'**
  String learnF018TooLong(int count);

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'The letters match. Check the marks on them.'**
  String get learnF018MarksDiffer;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Reviewed answer'**
  String get learnF018ReviewedAnswer;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get learnF018CatTone;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Letter marks'**
  String get learnF018CatDiacritic;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get learnF018CatGrammar;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Formal or casual style'**
  String get learnF018CatRegister;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'Special letters'**
  String get learnF018Keys;

  /// Writing Practice feedback
  ///
  /// In en, this message translates to:
  /// **'AI feedback for writing is not available yet. You can still practice writing here.'**
  String get learnF018NotReleased;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Passport is not available yet'**
  String get f033OffTitle;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We are still getting the test and its scoring ready. Until then, no one can take the test or get a credential.'**
  String get f033OffBody;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We could not check if Passport is ready, so the test stays closed. Check your connection and try again.'**
  String get f033OffUnknownBody;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get f033MeOff;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Not available right now'**
  String get f033MeUnknown;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Checking if Passport is ready'**
  String get f033Checking;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Scoring is not available'**
  String get f033NoScoreTitle;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'Our server could not score this test, so you did not get a credential. Try again later.'**
  String get f033NoScoreBody;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We need a clearer recording'**
  String get f033UnsureTitle;

  /// F-033 UI copy.
  ///
  /// In en, this message translates to:
  /// **'We recorded your voice, but we were not sure enough to give you a level. Try again in a quiet place.'**
  String get f033UnsureBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'am',
    'ar',
    'en',
    'es',
    'fr',
    'ha',
    'ig',
    'ln',
    'mg',
    'pcm',
    'pt',
    'rw',
    'sn',
    'st',
    'sw',
    'ti',
    'tn',
    'tw',
    'yo',
    'zu',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ha':
      return AppLocalizationsHa();
    case 'ig':
      return AppLocalizationsIg();
    case 'ln':
      return AppLocalizationsLn();
    case 'mg':
      return AppLocalizationsMg();
    case 'pcm':
      return AppLocalizationsPcm();
    case 'pt':
      return AppLocalizationsPt();
    case 'rw':
      return AppLocalizationsRw();
    case 'sn':
      return AppLocalizationsSn();
    case 'st':
      return AppLocalizationsSt();
    case 'sw':
      return AppLocalizationsSw();
    case 'ti':
      return AppLocalizationsTi();
    case 'tn':
      return AppLocalizationsTn();
    case 'tw':
      return AppLocalizationsTw();
    case 'yo':
      return AppLocalizationsYo();
    case 'zu':
      return AppLocalizationsZu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
