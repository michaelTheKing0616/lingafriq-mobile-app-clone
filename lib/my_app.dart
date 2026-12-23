import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';
import 'providers/dio_provider.dart';
import 'providers/game_content_provider.dart';
import 'providers/navigation_provider.dart';
import 'services/offline/persisted_outbox_service.dart';
import 'utils/api_service.dart';
import 'providers/theme_mode_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'services/passkey_service.dart';
import 'services/device_identity.dart';
import 'screens/auth/sign_in_options.dart';
import 'screens/social/revived_social_screens.dart';
import 'services/social/revived_social.dart';

// Route screen imports
import 'navigation/hub_play.dart';
import 'screens/chat/lingchat_ai_conversation_screen.dart';
import 'screens/ai_chat/polie_workspace_screen.dart';
import 'screens/lessons/lessons_map_entry_screen.dart';
import 'screens/content/native_content_review_screen.dart';
import 'screens/curriculum/authentic_curriculum_entry_screen.dart';
import 'games/tone_forge/tone_forge_screen.dart';
import 'screens/games/game_mastery_results_screen.dart';
import 'screens/goals/daily_challenges_screen.dart';
import 'screens/goals/daily_goals_screen.dart';
import 'screens/help/feature_preloader_screen.dart';
import 'screens/help/games_preloader.dart';
import 'screens/help/gamification_preloader.dart';
import 'screens/help/polie_preloader.dart';
import 'screens/progress/progress_dashboard_screen.dart';
import 'screens/achievements/achievements_screen.dart';
import 'screens/gamification/leaderboard_screen.dart';
import 'screens/social/tribe_vs_tribe_screen.dart';
import 'screens/gamification/tribe_selection_screen.dart';
import 'screens/social/language_villages_screen.dart';
import 'screens/village/villages_hub_screen.dart';
import 'screens/social_audio/following_screen.dart';
import 'screens/social_audio/scheduled_sessions_screen.dart';
import 'screens/contribute/lesson_item_verification_screen.dart';
import 'screens/contribute/native_speaker_contribution_screen.dart';
import 'screens/gamification/classroom_dashboard_screen.dart';
import 'screens/village/swahili_village_map_screen.dart';
import 'screens/village/village_market_screen.dart';
import 'screens/village/village_cafe_screen.dart';
import 'screens/village/elder_hut_screen.dart';
import 'screens/village/language_village_place_screen.dart';
import 'screens/village/practice_room_setup_screen.dart';
import 'screens/village/practice_session_screen.dart';
import 'screens/village/practice_room_collaborative_screen.dart';
import 'screens/village/session_summary_screen.dart';
import 'screens/village/flashcard_focus_screen.dart';
import 'screens/village/matching_pairs_screen.dart';
import 'screens/village/tonal_lesson_screen.dart';
import 'screens/village/my_tribe_screen.dart';
import 'screens/village/tribal_duel_screen.dart';
import 'screens/village/inter_tribe_leaderboard_screen.dart';
import 'screens/chat/global_chat_screen_material3.dart';
import 'screens/social/user_connections_screen.dart';
import 'screens/gamification/quest_screen.dart';
import 'screens/gamification/seasonal_events_screen.dart';
import 'screens/gamification/magic_items_screen.dart';
import 'screens/social/ancestral_tree_screen.dart';
import 'screens/magazine/culture_magazine_screen_enhanced.dart';
import 'screens/heritage/flb_heritage_archive_screen.dart';
import 'screens/heritage/flb_heritage_detail_screen.dart';
import 'screens/learning/heritage_milestones_screen.dart';
import 'screens/learning/dialect_preference_screen.dart';
import 'screens/vocabulary/living_dictionary_screen.dart';
import 'screens/ugc/ugc_hub_screen.dart';
import 'screens/voice_contribution/voice_contribution_screen.dart';
import 'screens/media/import_media_screen.dart';
import 'screens/settings/settings_screen_material3.dart';
import 'screens/help/features_guide_screen.dart';
import 'screens/help/stitch_navigation_hub_screen.dart';
import 'screens/chat/chat_list_screen.dart';

import 'package:lingafriq/screens/home_screen.dart';

import 'screens/chat/call_history_screen.dart';
import 'screens/chat/live_classroom_screen_material3.dart';
import 'screens/classroom/live_classroom_screen.dart';
import 'screens/classroom/classroom_student_requests_screen.dart';
import 'screens/guardian/approvals_screen.dart';
import 'screens/guardian/child_messages_screen.dart';
import 'screens/guardian/guardian_link_screen.dart';
import 'screens/guardian/messaging_explainer_screen.dart';
import 'screens/village/circles_screen.dart';
import 'screens/classroom/classroom_notes_screen.dart';
import 'screens/classroom/classroom_roster_screen.dart';
import 'screens/classroom/classroom_assignments_screen.dart';
import 'screens/classroom/classroom_privacy_screen.dart';
import 'screens/classroom/classroom_v2_route_args.dart';
import 'screens/classroom/speaker_queue_screen.dart';
import 'screens/tabs_view/profile/app_policy_screen.dart';
import 'screens/tabs_view/profile/about_us_screen.dart';
import 'screens/profile/global_handle_edit_screen.dart';
import 'screens/ai_chat/review_dashboard_screen.dart';
import 'screens/ai_chat/vocabulary_dashboard_screen.dart';
import 'screens/learning/lesson_recap_screen.dart';
import 'screens/review/gamified_review_screen.dart';
import 'providers/offline_download_provider.dart';
import 'screens/lesson/lesson_flow_screen.dart';
import 'screens/grammar/grammar_hub_screen.dart'
    show GrammarHubScreen, GrammarTopic;
import 'screens/grammar/grammar_lesson_screen.dart';
import 'screens/grammar/grammar_exercise_screen.dart';
import 'screens/social/social_hub_screen.dart';
import 'screens/social/friend_profile_screen.dart';
import 'screens/social/challenge_friend_screen.dart';
import 'screens/social/share_progress_screen.dart';
import 'screens/content/conversation_scenarios_screen.dart';
import 'screens/content/cultural_hub_screen.dart';
import 'screens/content/vocabulary_builder_screen.dart';
import 'screens/content/listening_practice_screen.dart';
import 'screens/content/writing_practice_screen.dart';
import 'screens/learning/learning_path_screen.dart';
import 'screens/learning/tone_rhythm/tone_rhythm_trainer_screen.dart';
import 'screens/onboarding/placement_quiz_screen.dart';
import 'screens/practice/practice_lesson.dart';
import 'screens/practice/pronunciation_practice_screen.dart';
import 'screens/practice/tone_drill_screen.dart';
import 'screens/learning/phrase_dna/phrase_dna_templates_screen.dart';
import 'screens/learning/speak_engine_lab_screen.dart';
import 'screens/ai_chat/conversation_analytics_screen.dart';
import 'screens/ai_chat/roleplay_completion_summary_screen.dart';
import 'screens/ai_chat/roleplay_progress_dashboard_screen.dart';
import 'screens/tutor/shadowing_exercise_screen.dart';
import 'screens/settings/synthetic_voice_styles_screen.dart';
import 'screens/ar/point_and_say_screen.dart';
import 'screens/quality_report_screen.dart';
import 'screens/suggest_fix_sheet.dart';
import 'screens/social/friend_quests_screen.dart';
import 'screens/social/create_friend_quest_screen.dart';
import 'screens/auth/email_verification_screen.dart';
import 'screens/vocabulary/flashcard_review_screen.dart';
import 'screens/vocabulary/vocabulary_screen.dart';
import 'screens/wa/wa_status_list_screen.dart';
import 'screens/wa/wa_status_create_screen.dart';
import 'screens/wa/wa_status_view_screen.dart';
import 'screens/wa/wa_starred_messages_screen.dart';
import 'screens/wa/wa_media_gallery_screen.dart';
import 'screens/snap/snap_inbox_screen.dart';
import 'screens/snap/snap_story_feed_screen.dart';
import 'screens/snap/snap_camera_screen.dart';
import 'screens/snap/snap_streaks_screen.dart';
import 'screens/snap/snap_viewer_screen.dart';

import 'package:lingafriq/screens/feed/community_profile_screen.dart';
import 'package:lingafriq/screens/feed/explore_community_screen.dart';
import 'package:lingafriq/screens/feed/search_community_screen.dart';
import 'package:lingafriq/screens/feed/x_compose_screen.dart';
import 'package:lingafriq/screens/feed/x_explore_screen.dart';
import 'package:lingafriq/screens/feed/x_feed_home_screen.dart';
import 'package:lingafriq/screens/feed/x_lists_screen.dart';
import 'package:lingafriq/screens/feed/x_post_detail_screen.dart';
import 'package:lingafriq/screens/feed/x_profile_screen.dart';

import 'screens/personalities/personality_selection_screen.dart';

import 'package:lingafriq/screens/staff/micro_mentor_reports_screen.dart';
import 'package:lingafriq/screens/passport/passport_route_args.dart';
import 'package:lingafriq/screens/passport/passport_proctored_session_screen.dart';
import 'package:lingafriq/screens/passport/passport_credential_screen.dart';
import 'package:lingafriq/screens/community/micro_mentor_hub_screen.dart';

import 'lessons/handwriting_practice.dart';
import 'lessons/script_track.dart';
import 'lessons/models/section_lesson_model.dart';
import 'lessons/stroke_order_view.dart';
import 'models/language_response.dart';
import 'models/offline/local_vocabulary.dart';
import 'navigation/app_shell.dart';
import 'navigation/tab_routes.dart';
import 'screens/tabs_view/tabs_view.dart';

/// Union of ARB-backed locales and [DynamicLocalizationService] codes so
/// `locale` and `AppLocalizations` stay consistent.
List<Locale> _mergedAppLocales() {
  final byCode = <String, Locale>{};
  for (final l in AppLocalizations.supportedLocales) {
    byCode[l.languageCode] = l;
  }
  for (final lang in DynamicLocalizationService.getSupportedLanguages()) {
    byCode.putIfAbsent(lang.code, () => Locale(lang.code));
  }
  return byCode.values.toList();
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => MyAppState();
}

class MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Bind immediately so [ApiService] uses the same Dio as [apiProvider]/[client]
    // (auth refresh, 401 handling, DNS retry) before any child widget runs HTTP.
    ApiService.bindSharedDio(ref.read(client));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(PersistedOutboxService.instance.ensureOpen());
      unawaited(PersistedOutboxService.instance.flushPending());
      // Warm bundled game content so cultural games can render scenarios
      // synchronously on first launch (eliminates the empty-state race).
      unawaited(ref.read(gameContentProvider.future));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(PersistedOutboxService.instance.flushPending());
    }
  }

  @override
  Widget build(BuildContext context) {
    final navigatorKey = ref.watch(navigationProvider).navigatorKey;
    final themeMode = ref.watch(themeModeProvider);
    // Listen to locale changes to trigger UI rebuild
    final localeNotifier = DynamicLocalizationService.localeNotifier;

    return ScreenUtilInit(
      designSize: const Size(428, 926),
      minTextAdapt: true,
      child: const SplashScreen(),
      builder: (context, child) {
        // Watch locale changes to rebuild when language changes
        return ValueListenableBuilder<Locale>(
          valueListenable: localeNotifier,
          builder: (context, currentLocale, _) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              navigatorKey: navigatorKey,
              theme: lightTheme,
              darkTheme: darkTheme,
              themeMode: themeMode,
              locale: currentLocale,
              // AppLocalizations bundles intl + Material/Cupertino/Widgets delegates.
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: _mergedAppLocales(),
              localeResolutionCallback: (locale, supportedLocales) {
                // Use DynamicLocalizationService to resolve locale
                if (locale != null) {
                  final languageCode = locale.languageCode.toLowerCase();
                  final supported =
                      DynamicLocalizationService.getSupportedLanguages()
                          .firstWhere(
                            (lang) => lang.code == languageCode,
                            orElse: () =>
                                DynamicLocalizationService.currentLanguage,
                          );
                  return Locale(supported.code);
                }
                return DynamicLocalizationService.currentLocale;
              },
              builder: (context, child) {
                ScreenUtil.init(context, designSize: const Size(428, 926));
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(1.0),
                    // Never zero [MediaQuery.padding]: it wipes real safe-area insets and
                    // breaks Scaffold/AppBar/[SafeArea]/bottom navigation on iOS.
                    // Transparent system bars are handled by [AnnotatedRegion] above.
                  ),
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle(
                      statusBarColor: Colors.transparent,
                      statusBarIconBrightness: context.isDarkMode
                          ? Brightness.light
                          : Brightness.dark,
                      systemNavigationBarColor: Colors.transparent,
                      systemNavigationBarIconBrightness: context.isDarkMode
                          ? Brightness.light
                          : Brightness.dark,
                    ),
                    child: _Unfocus(child: child),
                  ),
                );
              },
              onGenerateRoute: generateAppRoute,
              home: child,
            );
          },
        );
      },
    );
  }
}

/// Missing/invalid named-route arguments: [AppBar] + scrollable detail so users can pop.
Widget _namedRouteArgumentIssueScaffold(
  BuildContext context,
  String detailMessage,
) {
  final l10n = AppLocalizations.of(context)!;
  return Scaffold(
    appBar: AppBar(title: Text(l10n.errorOccurred)),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Text(detailMessage, textAlign: TextAlign.center),
        ),
      ),
    ),
  );
}

/// Route name -> Screen widget mapping for drawer navigation.
Route<dynamic>? generateAppRoute(RouteSettings settings) {
  final normalizedRoute = _normalizeRouteName(settings.name);
  final routes = <String, WidgetBuilder>{
    'ai_chat_select': (_) => polieWorkspaceForLegacyChatRoute(),
    'passkey-sign-in': (_) => PasskeyAccountScreen(
      mode: PasskeyMode.signIn,
      email: settings.arguments is String ? settings.arguments as String : null,
    ),
    'passkey-manage': (_) =>
        const PasskeyAccountScreen(mode: PasskeyMode.manage),
    'sign-in-options': (_) => const SignInOptionsScreen(
      googleIdToken: DeviceIdentity.googleIdToken,
      appleIdToken: DeviceIdentity.appleIdToken,
    ),
    'polie_mode_selection': (_) => const LearnerPolieScreen(),
    'curriculum': (_) => const LessonsMapEntryScreen(),
    'authentic-path': (_) => const AuthenticCurriculumEntryScreen(),
    'native-content-review': (_) => const NativeContentReviewScreen(),
    'games': (_) => const PlayHub(),

    /// Legacy catalogue aliases. Play has one Arcade.
    'games_api_languages': (_) => const PlayHub(),
    'games_enhanced_catalog': (_) => const PlayHub(),
    'daily_goals': (_) => const DailyGoalsScreen(),
    DailyChallengesScreen.routeKey: (_) => const DailyChallengesScreen.saved(),
    GamesPreloader.routeKey: (_) => const GamesPreloader(),
    GamificationPreloader.routeKey: (_) => const GamificationPreloader(),
    PoliePreloader.routeKey: (_) => const PoliePreloader(),
    FeaturesHelpPreloader.routeKey: (_) => const FeaturesHelpPreloader(),
    'progress': (_) => const ProgressDashboardScreen(),
    'achievements': (_) => const AchievementsScreen(),
    'badges': (_) =>
        const AchievementsScreen(), // Badges tab within Achievements
    'leaderboard': (_) => const LeaderboardScreen(),
    'tribe': (_) =>
        const TribeVsTribeScreen(), // No separate TribeScreen; reuse
    'tribe_vs_tribe': (_) => const TribeVsTribeScreen(),
    'tribe-selection': (_) => const TribeSelectionScreen(),
    'tribe_selection': (_) => const TribeSelectionScreen(),
    'villages': (_) => const VillagesHubScreen(),
    'villages-hub': (_) => const VillagesHubScreen(),
    'language-village': (_) => const LanguageVillagesScreen(),
    'language-village-place': (_) => const LanguageVillagePlaceScreen(),
    'swahili-village-map': (_) => const SwahiliVillageMapScreen(),
    'village-market': (_) => const VillageMarketScreen(),
    'village-cafe': (_) => const VillageCafeScreen(),
    'elder-hut': (_) => const ElderHutScreen(),
    'practice-room-setup': (_) => const PracticeRoomSetupScreen(),
    'practice-session': (_) => const PracticeSessionScreen(),
    'practice-room-collaborative': (_) {
      final args = settings.arguments as Map<String, dynamic>?;
      return PracticeRoomCollaborativeScreen(
        roomId: args?['roomId']?.toString(),
        roomName: args?['roomName']?.toString(),
        livekitToken: args?['livekitToken']?.toString(),
        livekitUrl: args?['livekitUrl']?.toString(),
        languageTag:
            args?['language']?.toString() ?? args?['languageTag']?.toString(),
      );
    },
    'session-summary': (_) => const SessionSummaryScreen(),
    'flashcard-focus': (_) => const FlashcardFocusScreen(),
    'matching-pairs': (_) => const MatchingPairsScreen(),
    'tonal-lesson': (_) => const TonalLessonScreen(),
    // Use production tribe APIs (avoid dummy tribe screens).
    'tribe-hub': (_) => const TribeSelectionScreen(),
    'tribe-discovery': (_) => const TribeSelectionScreen(),
    'my-tribe': (_) => const MyTribeScreen(),
    'tribal-duel': (_) => const TribalDuelScreen(),
    'inter-tribe-leaderboard': (_) => const InterTribeLeaderboardScreen(),
    'global_chat': (_) => const GlobalChatScreenMaterial3(),
    'lingchat_ai': (_) => const LingChatAiConversationScreen(),
    'connections': (_) => const UserConnectionsScreen(),
    'quest': (_) => const QuestScreen(),
    'events': (_) => const SeasonalEventsScreen(),
    'magic_items': (_) => const MagicItemsScreen(),
    'ancestral_tree': (_) => const AncestralTreeScreen(),
    'magazine': (_) => const CultureMagazineScreenEnhanced(),
    'heritage-milestones': (_) => const HeritageMilestonesScreen(),
    'living-dictionary': (_) => const LivingDictionaryScreen(),
    'dialect-preference': (ctx) => const DialectPreferenceScreen(),
    'flb-heritage-archive': (_) => const FlbHeritageArchiveScreen(),
    'flb-heritage-detail': (ctx) {
      final content = heritageDetailFromArguments(settings.arguments);
      if (content == null) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          AppLocalizations.of(ctx)!.flbHeritageMissingContent,
        );
      }
      return FlbHeritageDetailScreen(content: content);
    },
    'ugc': (_) => const UGCHubScreen(),
    'contribute_voice': (_) => const VoiceContributionScreen(),
    'import_media': (_) => const ImportMediaScreen(),
    'settings': (_) => const SettingsScreenMaterial3(),
    'stitch-hub': (_) => const StitchNavigationHubScreen(),
    'private-chat-inbox': (_) => const ChatListScreen(),
    'call-history': (_) =>
        const AgePolicyRouteShell(child: CallHistoryScreen()),
    'live-classroom': (_) {
      final args = settings.arguments as Map<String, dynamic>?;
      return LiveClassroomScreenMaterial3(
        roomId: args?['roomId']?.toString(),
        roomName: args?['roomName']?.toString(),
        livekitToken: args?['livekitToken']?.toString(),
        livekitUrl: args?['livekitUrl']?.toString(),
      );
    },
    'classroom-lobby': (_) =>
        LiveClassroomScreen.fromRouteArguments(settings.arguments),
    'family-hub': (_) => const GuardianLinkScreen(),
    'guardian-approvals': (_) => const GuardianApprovalsScreen(),
    'guardian-messaging-guide': (_) => const GuardianMessagingExplainerScreen(),
    'village-circles': (_) => const CirclesScreen(),
    'guardian-child-messages': (_) {
      final args = settings.arguments;
      final id = args is Map ? int.tryParse('${args['childUserId']}') : null;
      if (id == null) return const GuardianLinkScreen();
      final name = args is Map ? args['childName']?.toString() : null;
      return GuardianChildMessagesScreen(childUserId: id, childName: name);
    },
    'classroom-student-requests-v2': (ctx) {
      final p = ClassroomV2RouteArgs.parse(settings.arguments);
      if (p.tribeId == null) {
        return ClassroomV2RouteArgs.missingTribeIdScaffold(
          ctx,
          '/classroom-student-requests-v2',
        );
      }
      return ClassroomStudentRequestsScreen(
        tribeId: p.tribeId!,
        tribeName: p.tribeName.isEmpty ? null : p.tribeName,
      );
    },
    'classroom-notes': (_) {
      final args = settings.arguments as Map<String, dynamic>?;
      return ClassroomNotesScreen(
        initialTribeId: args?['tribeId']?.toString(),
        initialRoomName: args?['roomName']?.toString(),
      );
    },
    'speaker-queue': (_) {
      final args = settings.arguments as Map<String, dynamic>?;
      return SpeakerQueueScreen(
        initialTribeId: args?['tribeId']?.toString(),
        initialRoomName: args?['roomName']?.toString(),
      );
    },
    'classroom-roster-v2': (ctx) {
      final p = ClassroomV2RouteArgs.parse(settings.arguments);
      if (p.tribeId == null) {
        return ClassroomV2RouteArgs.missingTribeIdScaffold(
          ctx,
          '/classroom-roster-v2',
        );
      }
      return ClassroomRosterScreen(tribeId: p.tribeId!, tribeName: p.tribeName);
    },
    'classroom-assignments-v2': (ctx) {
      final p = ClassroomV2RouteArgs.parse(settings.arguments);
      if (p.tribeId == null) {
        return ClassroomV2RouteArgs.missingTribeIdScaffold(
          ctx,
          '/classroom-assignments-v2',
        );
      }
      return ClassroomAssignmentsScreen(
        tribeId: p.tribeId!,
        tribeName: p.tribeName,
      );
    },
    'classroom-privacy-v2': (ctx) {
      final p = ClassroomV2RouteArgs.parse(settings.arguments);
      if (p.tribeId == null) {
        return ClassroomV2RouteArgs.missingTribeIdScaffold(
          ctx,
          '/classroom-privacy-v2',
        );
      }
      return ClassroomPrivacyScreen(
        tribeId: p.tribeId!,
        tribeName: p.tribeName,
      );
    },
    'features_guide': (_) {
      final args = settings.arguments;
      var tab = 0;
      if (args is Map) {
        final t = args['tab'];
        if (t is int) tab = t;
        if (t is String) tab = int.tryParse(t) ?? 0;
      }
      return FeaturesGuideScreen(initialTab: tab.clamp(0, 5));
    },
    'policy': (_) => const AppPolicyScreen(),
    // /me/handle
    GlobalHandleEditScreen.routeKey: (_) => const GlobalHandleEditScreen(),
    // /me/about
    AboutUsScreen.routeKey: (_) => const AboutUsScreen(),
    VillageChatToolsScreen.searchPath: (_) => RevivedChatSearchScreen(
      client: liveRevivedSocialClient(),
    ),
    'village/contact-info': (_) => RevivedContactInfoScreen(
      client: liveRevivedSocialClient(),
      userId: 'route',
    ),
    'village/moderation': (_) =>
        RevivedModerationScreen(client: liveRevivedSocialClient()),
    'village/chat-welcome': (_) => RevivedChatWelcomeScreen(
      store: ChatWelcomeStore.shared,
    ),
    RevivedFamilyDashboardScreen.routeKey: (_) => RevivedFamilyDashboardScreen(
      client: liveRevivedSocialClient(),
    ),
    RevivedPlusScreen.routeKey: (_) => PlusEntryScreen(
      client: liveRevivedSocialClient(),
    ),
    // /learn/review-dashboard
    ReviewDashboardScreen.routeKey: (_) => const ReviewDashboardScreen(),
    // /learn/vocab-dashboard
    VocabularyDashboardScreen.routeKey: (_) =>
        const VocabularyDashboardScreen(),
    // /learn/recap
    LessonRecapScreen.routeKey: (_) =>
        const LessonRecapScreen(useLastFinishedLesson: true),
    // /learn/review-rush
    'learn/review-rush': (_) => const GamifiedReviewScreen(wordReview: true),
    // /learn/downloads
    OfflineDownloadsScreen.routeKey: (_) => const OfflineDownloadsScreen(),
    // /village/radio/following
    FollowingScreen.routeKey: (_) => const FollowingScreen.live(),
    // /village/radio/scheduled
    ScheduledSessionsScreen.routeKey: (_) =>
        const ScheduledSessionsScreen.live(),
    // /village/verify
    LessonItemVerificationScreen.routeKey: (_) =>
        LessonItemVerificationScreen.live(
          verifiedNativeSpeaker: _passedFlag(
            settings.arguments,
            'verifiedNativeSpeaker',
          ),
        ),
    // /village/contribute
    NativeSpeakerContributionScreen.routeKey: (_) =>
        const NativeSpeakerContributionScreen.live(),
    // /village/school/teacher
    ClassroomDashboardScreen.routeKey: (_) => ClassroomDashboardScreen(
      tribeId: _passedString(settings.arguments, 'tribeId'),
      tribeName: _passedString(settings.arguments, 'tribeName'),
      languageTag: _passedString(settings.arguments, 'languageTag'),
      classroomCode: _passedStringOrNull(settings.arguments, 'classroomCode'),
      isTeacher: _passedFlag(settings.arguments, 'teacher'),
    ),
    // Lesson Flow
    'lesson-flow': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args == null ||
          args['lessonId'] == null ||
          args['sectionLessons'] == null ||
          args['lessonTitle'] == null) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for LessonFlowScreen',
        );
      }
      return LessonFlowScreen(
        lessonId: args['lessonId'] as int,
        sectionLessons: args['sectionLessons'] as List<SectionLessonModel>,
        lessonTitle: args['lessonTitle'] as String,
        audioLanguage: args['audioLanguage'] as String?,
      );
    },
    // Grammar
    'grammar-hub': (_) => const GrammarHubScreen(),
    'grammar-lesson': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args == null || args['topic'] == null) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for GrammarLessonScreen',
        );
      }
      return GrammarLessonScreen(topic: args['topic'] as GrammarTopic);
    },
    'grammar-exercise': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args == null ||
          args['topicId'] == null ||
          args['topicName'] == null) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for GrammarExerciseScreen',
        );
      }
      return GrammarExerciseScreen(
        topicId: args['topicId'] as String,
        topicName: args['topicName'] as String,
      );
    },
    // Social
    'social-hub': (_) => const SocialHubScreen(),
    'friend-profile': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args == null || args['friendId'] == null) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for FriendProfileScreen',
        );
      }
      return FriendProfileScreen(friendId: args['friendId'] as String);
    },
    'challenge-friend': (_) {
      final args = settings.arguments as Map<String, dynamic>?;
      return ChallengeFriendScreen(friendId: args?['friendId'] as String?);
    },
    'share-progress': (_) {
      final args = settings.arguments as Map<String, dynamic>?;
      return ShareProgressScreen(
        cardType: args?['cardType'] as String? ?? 'daily_streak',
      );
    },
    // Content
    'conversation-scenarios': (_) {
      final raw = settings.arguments;
      if (raw is! Map) return const ConversationScenariosScreen();
      final args = Map<String, dynamic>.from(raw);
      final language = args['language']?.toString().trim();
      final languageName = args['languageName']?.toString().trim();
      final hasLang = language != null && language.isNotEmpty;
      final hasName = languageName != null && languageName.isNotEmpty;
      if (!hasLang && !hasName) return const ConversationScenariosScreen();
      return ConversationScenariosScreen(
        language: hasLang ? language : null,
        languageName: hasName ? languageName : null,
      );
    },
    'speak-engine-lab': (_) => const SpeakEngineLabScreen(),
    // /speak/shadowing
    ShadowingExerciseScreen.routeKey: (_) => const ShadowingExerciseScreen(),
    // /play/tone-forge
    ToneForgeScreen.routeKey: (_) => const ToneForgeScreen.play(),
    // /play/mastery-results
    GameMasteryResultsScreen.routeKey: (_) =>
        const GameMasteryResultsScreen.play(),
    // /speak/coach-insights
    ConversationAnalyticsScreen.routeKey: (_) =>
        const ConversationAnalyticsScreen(),
    // /speak/roleplay-summary
    RoleplayCompletionSummaryScreen.routeKey: (_) =>
        const RoleplayCompletionSummaryScreen(),
    // /speak/roleplay-progress
    RoleplayProgressDashboardScreen.routeKey: (_) =>
        const RoleplayProgressDashboardScreen(),
    'pronunciation-practice': (_) => PronunciationPracticeScreen(
      lessonItem: practiceLessonFromRoute(settings.arguments),
    ),
    'tone-drill': (_) => ToneDrillScreen(
      lessonItem: practiceLessonFromRoute(settings.arguments),
    ),
    'placement-quiz': (ctx) => PlacementQuizScreen(
      onComplete: () {
        Navigator.of(ctx).maybePop();
      },
    ),
    'tone-rhythm-trainer': (_) {
      final raw = settings.arguments;
      final map = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      final et = map['expectedText']?.toString().trim();
      return _namedRouteWithHonestLanguage(
        routeLanguage: namedRouteLanguageArg(map),
        builder: (language) => ToneRhythmTrainerScreen(
          language: language,
          expectedText: (et == null || et.isEmpty) ? null : et,
        ),
      );
    },
    'phrase-dna-templates': (_) {
      final raw = settings.arguments;
      final map = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      final lang = map['language']?.toString().trim();
      return PhraseDnaTemplatesScreen(
        language: (lang == null || lang.isEmpty) ? null : lang,
      );
    },
    'synthetic-voice-styles': (_) {
      final raw = settings.arguments;
      final map = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      return _namedRouteWithHonestLanguage(
        routeLanguage: namedRouteLanguageArg(map),
        builder: (language) => SyntheticVoiceStylesScreen(language: language),
      );
    },
    'point-and-say': (_) {
      final raw = settings.arguments;
      final Map<String, dynamic> map = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      return _namedRouteWithHonestLanguage(
        routeLanguage: namedRouteLanguageArg(map),
        builder: (language) => PointAndSayScreen(language: language),
      );
    },
    'passport-proctored': (_) {
      final p = PassportRouteArgs.parseProctored(settings.arguments);
      return PassportProctoredSessionScreen(
        language: p.language,
        proctorMode: p.proctorMode,
      );
    },
    'passport-credential': (ctx) {
      final p = PassportRouteArgs.parseCredential(settings.arguments);
      if (p == null) return PassportRouteArgs.missingCredentialScaffold(ctx);
      return PassportCredentialScreen(
        verifyToken: p.verifyToken,
        level: p.level,
        score: p.score,
      );
    },
    'micro-mentor-hub': (_) => const MicroMentorHubScreen(),
    'quality-report': (_) => const QualityReportScreen(),
    'script-track': (_) {
      final args = settings.arguments as Map<String, dynamic>?;
      return _ScriptTrackRouteScreen(
        languageCode: args?['languageCode']?.toString() ?? 'am',
      );
    },
    'stroke-order-practice': (_) {
      final args = settings.arguments as Map<String, dynamic>?;
      final character = args?['character']?.toString().trim();
      return _StrokePracticeRouteScreen(
        character: (character == null || character.isEmpty)
            ? '\u1200'
            : character,
        romanization: args?['romanization']?.toString().trim() ?? '',
      );
    },
    'suggest-fix': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      final itemId = args?['itemId']?.toString().trim();
      final packVersion = args?['packVersion']?.toString().trim();
      if (itemId == null ||
          itemId.isEmpty ||
          packVersion == null ||
          packVersion.isEmpty) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for SuggestFixSheet',
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Suggest a fix')),
        body: SafeArea(
          child: SuggestFixSheet(
            itemId: itemId,
            packVersion: packVersion,
            submitter: SuggestFixSubmitter(),
          ),
        ),
      );
    },
    'cultural-hub': (_) => const CulturalHubScreen(),
    'vocabulary-builder': (_) => const VocabularyBuilderScreen(),
    'listening-practice': (_) => const ListeningPracticeScreen(),
    'writing-practice': (_) => const WritingPracticeScreen(),
    // Learning Path
    'learning-path': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args == null || args['language'] == null) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for LearningPathScreen',
        );
      }
      return LearningPathScreen(language: args['language'] as Language);
    },
    // Friend Quests
    'friend-quests': (_) => const FriendQuestsScreen(),
    'create-friend-quest': (_) => const CreateFriendQuestScreen(),
    // Auth
    'email-verification': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args == null || args['email'] == null) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for EmailVerificationScreen',
        );
      }
      return EmailVerificationScreen(
        email: args['email'] as String,
        firstName: args['firstName'] as String?,
      );
    },
    // Vocabulary
    'my-vocabulary': (_) => const VocabularyScreen(),
    'flashcard-review': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args == null || args['words'] == null || args['language'] == null) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for FlashcardReviewScreen',
        );
      }
      return FlashcardReviewScreen(
        words: args['words'] as List<LocalVocabulary>,
        language: args['language'] as String,
      );
    },
    // WhatsApp upgrade screens
    'wa-status': (_) => const WaStatusListScreen(),
    'wa-status-create': (_) => const WaStatusCreateScreen(),
    'wa-status-view': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      final statusId = args?['statusId']?.toString();
      if (statusId == null || statusId.isEmpty) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for WaStatusViewScreen',
        );
      }
      return WaStatusViewScreen(statusId: statusId);
    },
    'wa-starred': (_) => const WaStarredMessagesScreen(),
    'wa-media-gallery': (_) => const WaMediaGalleryScreen(),
    // Snapchat upgrade screens
    'snap-inbox': (_) => const AgePolicyRouteShell(child: SnapInboxScreen()),
    'snap-story-feed': (_) =>
        const AgePolicyRouteShell(child: SnapStoryFeedScreen()),
    'snap-camera': (_) => const AgePolicyRouteShell(child: SnapCameraScreen()),
    'snap-streaks': (_) =>
        const AgePolicyRouteShell(child: SnapStreaksScreen()),
    'snap-viewer': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      final snapId = args?['snapId']?.toString();
      final storyId = args?['storyId']?.toString();
      if ((snapId == null || snapId.isEmpty) &&
          (storyId == null || storyId.isEmpty)) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for SnapViewerScreen',
        );
      }
      return AgePolicyRouteShell(
        child: SnapViewerScreen(
          snapId: (snapId != null && snapId.isNotEmpty) ? snapId : null,
          storyId: (storyId != null && storyId.isNotEmpty) ? storyId : null,
        ),
      );
    },
    // X feed upgrade screens
    'x-feed-home': (_) => const AgePolicyRouteShell(child: XFeedHomeScreen()),
    'x-compose': (_) => const XComposeScreen(),
    'x-post-detail': (ctx) {
      final args = settings.arguments as Map<String, dynamic>?;
      final postId = args?['postId']?.toString();
      if (postId == null || postId.isEmpty) {
        return _namedRouteArgumentIssueScaffold(
          ctx,
          'Missing required arguments for XPostDetailScreen',
        );
      }
      return XPostDetailScreen(postId: postId);
    },
    'x-notifications': (_) => const XNotificationsScreen(),
    'x-explore': (_) => const XExploreScreen(),
    'x-lists': (_) => const XListsScreen(),
    'x-profile': (_) => const XProfileScreen(),
    'explore-community': (_) => const ExploreCommunityScreen(),
    'search-community': (_) => const SearchCommunityScreen(),
    'community-profile': (_) => const CommunityProfileScreen(),
    'historical-personas': (_) => const PersonalitySelectionScreen(),
    'staff-micro-mentor-reports': (_) => const StaffMicroMentorReportsScreen(),
  };

  final builder = routes[normalizedRoute];
  if (builder != null) {
    return MaterialPageRoute(builder: builder, settings: settings);
  }

  final TabLink link = TabRoutes.resolve(settings.name ?? '');
  if (link.tab != null) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => TabsView(initialLink: settings.name),
    );
  }

  return MaterialPageRoute<void>(
    settings: settings,
    builder: (BuildContext context) {
      return ShellLinkIssuePage(
        link: link,
        onToday: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const TabsView()),
          );
        },
      );
    },
  );
}

String _normalizeRouteName(String? routeName) {
  if (routeName == null || routeName.isEmpty) return '';
  return routeName.startsWith('/') ? routeName.substring(1) : routeName;
}

/// True only when the caller, or an account record the caller passed, sets
/// [key] to true. A missing key is false.
bool _passedFlag(Object? arguments, String key) {
  if (arguments is! Map) return false;
  if (arguments[key] == true) return true;
  final Object? account = arguments['account'];
  if (account is Map && account[key] == true) return true;
  return false;
}

String _passedString(Object? arguments, String key) {
  if (arguments is! Map) return '';
  final Object? value = arguments[key];
  if (value is String) return value;
  final Object? account = arguments['account'];
  if (account is Map) {
    final Object? nested = account[key];
    if (nested is String) return nested;
  }
  return '';
}

String? _passedStringOrNull(Object? arguments, String key) {
  final String value = _passedString(arguments, key);
  if (value.isEmpty) return null;
  return value;
}

class _Unfocus extends StatelessWidget {
  const _Unfocus({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: child,
    );
  }
}

class _ScriptTrackRouteScreen extends StatefulWidget {
  const _ScriptTrackRouteScreen({required this.languageCode});

  final String languageCode;

  @override
  State<_ScriptTrackRouteScreen> createState() =>
      _ScriptTrackRouteScreenState();
}

class _ScriptTrackRouteScreenState extends State<_ScriptTrackRouteScreen> {
  ScriptTrackView? _view;
  String? _selectedLessonId;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final catalog = await loadScriptTracksCatalogFromAsset();
      final lessonsJson = await rootBundle.loadString(
        'assets/data/scripts/fidel_geez_lessons.json',
      );
      final lessons = loadScriptLessonsFromJson(lessonsJson);
      final view = resolveScriptTrack(
        catalog: catalog,
        languageCode: widget.languageCode,
        geezLessons: lessons,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _view = view;
        _error = null;
      });
    } catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = err.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = _view;
    if (_error != null) {
      return _namedRouteArgumentIssueScaffold(context, _error!);
    }
    if (view == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Script track')),
      body: SafeArea(
        child: ScriptTrackPanel(
          view: view,
          selectedLessonId: _selectedLessonId,
          onOpenLesson: (lesson) =>
              setState(() => _selectedLessonId = lesson.lessonId),
        ),
      ),
    );
  }
}

/// Trimmed route `language`, or null when the argument is missing or blank.
/// Does not invent Yoruba or `yo`.
String? namedRouteLanguageArg(Object? arguments) {
  if (arguments is! Map) return null;
  final String lang = arguments['language']?.toString().trim() ?? '';
  if (lang.isEmpty) return null;
  return lang;
}

String? _normalizedStoredLearnerLanguage(String? raw) {
  final String trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  return trimmed.toLowerCase();
}

String? _storedLearnerLanguageFromOnboardingJson(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final Map<String, dynamic> map = Map<String, dynamic>.from(decoded);
    return _normalizedStoredLearnerLanguage(
      map['learning_language']?.toString() ??
          map['selectedLanguage']?.toString(),
    );
  } catch (_) {
    return null;
  }
}

/// Stored learner language for named routes that omit `language`.
///
/// Reads SharedPreferences `learning_language`, then onboarding
/// `learning_language` / `selectedLanguage`. Returns null when none is stored.
/// Does not invent Yoruba.
Future<String?> resolveNamedRouteStoredLearnerLanguage({
  SharedPreferences? prefs,
}) async {
  final SharedPreferences store =
      prefs ?? await SharedPreferences.getInstance();
  final String? fromPrefs = _normalizedStoredLearnerLanguage(
    store.getString('learning_language'),
  );
  if (fromPrefs != null) return fromPrefs;
  return _storedLearnerLanguageFromOnboardingJson(
        store.getString('onboarding_data'),
      ) ??
      _storedLearnerLanguageFromOnboardingJson(
        store.getString('onboarding_answers'),
      );
}

Widget _namedRouteWithHonestLanguage({
  required String? routeLanguage,
  required Widget Function(String language) builder,
}) {
  if (routeLanguage != null) return builder(routeLanguage);
  return _NamedRouteStoredLanguageGate(builder: builder);
}

/// Loads the stored learner language when a named route has none.
///
/// A stored language opens [builder]. A missing language stays unlabeled.
/// A failed load shows Retry.
class _NamedRouteStoredLanguageGate extends StatefulWidget {
  const _NamedRouteStoredLanguageGate({required this.builder});

  final Widget Function(String language) builder;

  @override
  State<_NamedRouteStoredLanguageGate> createState() =>
      _NamedRouteStoredLanguageGateState();
}

class _NamedRouteStoredLanguageGateState
    extends State<_NamedRouteStoredLanguageGate> {
  late Future<String?> _languageFuture;

  @override
  void initState() {
    super.initState();
    _languageFuture = resolveNamedRouteStoredLearnerLanguage();
  }

  void _retryLanguage() {
    setState(() {
      _languageFuture = resolveNamedRouteStoredLearnerLanguage();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    return FutureBuilder<String?>(
      future: _languageFuture,
      builder: (BuildContext context, AsyncSnapshot<String?> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.loading),
                ],
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.errorOccurred, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: _retryLanguage,
                      child: Text(l10n.lessonRetry),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final String? language = snapshot.data?.trim();
        if (language == null || language.isEmpty) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.commonStateUnavailable,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return widget.builder(language);
      },
    );
  }
}

class _StrokePracticeRouteScreen extends StatelessWidget {
  const _StrokePracticeRouteScreen({
    required this.character,
    required this.romanization,
  });

  final String character;
  final String romanization;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stroke practice')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            StrokeOrderView(character: character, romanization: romanization),
            const SizedBox(height: 16),
            HandwritingPracticePanel(character: character),
          ],
        ),
      ),
    );
  }
}
