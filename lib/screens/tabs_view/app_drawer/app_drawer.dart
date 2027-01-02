import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/features/global_chat/global_chat_policy.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/providers/auth_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/providers/theme_mode_provider.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/pan_african_components.dart'
    hide PanAfricanIcons;
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/widgets/lingafriq_ui_helpers.dart';
import 'package:lingafriq/screens/dashboard/dashboard_screen_material3.dart';
import 'package:lingafriq/screens/profile/profile_screen_material3.dart';
import 'package:lingafriq/screens/settings/settings_screen_material3.dart';
import 'package:lingafriq/screens/lessons/lessons_map_entry_screen.dart';
import 'package:lingafriq/screens/content/native_content_review_screen.dart';
import 'package:lingafriq/screens/curriculum/authentic_curriculum_entry_screen.dart';
import 'package:lingafriq/navigation/hub_play.dart';
import 'package:lingafriq/screens/gamification/badge_collection_screen_material3.dart';
import 'package:lingafriq/screens/tutor/tutor_dashboard_screen.dart';
import 'package:lingafriq/screens/chat/lingchat_ai_conversation_screen.dart';
import 'package:lingafriq/screens/magazine/culture_magazine_screen_enhanced.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/heritage/flb_heritage_archive_screen.dart';
import 'package:lingafriq/screens/media/import_media_screen_enhanced.dart';
import 'package:lingafriq/screens/ar/point_and_say_screen.dart';
import 'package:lingafriq/screens/live_translate/live_translate_screen.dart';
import 'package:lingafriq/screens/chat/global_chat_screen_material3.dart';
import 'package:lingafriq/screens/chat/private_chat_list_screen.dart';
import 'package:lingafriq/screens/feed/x_feed_home_screen.dart';
import 'package:lingafriq/navigation/minor_gates.dart';
import 'package:lingafriq/screens/community/micro_mentor_hub_screen.dart';
import 'package:lingafriq/screens/staff/micro_mentor_reports_screen.dart';
import 'package:lingafriq/screens/village/villages_hub_screen.dart';
import 'package:lingafriq/screens/ugc/create_lesson_screen_enhanced.dart';
import 'package:lingafriq/screens/gamification/tribe_selection_screen.dart';
import 'package:lingafriq/screens/gamification/leaderboard_screen.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';
import 'package:lingafriq/screens/grammar/grammar_hub_screen.dart';
import 'package:lingafriq/screens/content/vocabulary_builder_screen.dart';
import 'package:lingafriq/screens/content/conversation_scenarios_screen.dart';
import 'package:lingafriq/screens/content/listening_practice_screen.dart';
import 'package:lingafriq/screens/content/writing_practice_screen.dart';
import 'package:lingafriq/screens/content/cultural_hub_screen.dart';
import 'package:lingafriq/screens/social/social_hub_screen.dart';
import 'package:lingafriq/screens/social/friend_quests_screen.dart';
import 'package:lingafriq/screens/personalities/personality_selection_screen.dart';
import 'package:lingafriq/screens/persona_missions/persona_missions_hub_screen.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

String _storedDrawerUsername(String? username) => username?.trim() ?? '';

String _drawerAvatarInitial(String storedUsername) {
  if (storedUsername.isEmpty) return '';
  return storedUsername[0].toUpperCase();
}

String? _storedDrawerLanguage(String? language) {
  final stored = language?.trim();
  if (stored == null || stored.isEmpty) return null;
  return stored;
}

/// Enhanced Modern Pan-African App Drawer with Future-Forward Styling
class AppDrawer extends HookConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatVisible = ref.watch(globalChatEntryVisibleProvider);
    final socialBlocked = !ref.watch(minorGateSocialOpenProvider);
    final l10n = AppLocalizations.of(context)!;
    final isDark = useState(Theme.of(context).brightness == Brightness.dark);
    final currentUser = ref.watch(userProvider);
    final storedUsername = _storedDrawerUsername(currentUser?.username);

    Future<void> toggleDarkMode() async {
      await ref.read(themeModeProvider.notifier).toggleDarkMode();
      isDark.value = !isDark.value;
      HapticFeedback.mediumImpact();

      if (context.mounted) {
        showLingAfriqInfo(
          context,
          l10nOf(context).shellDarkModeValue(isDark.value ? 'enabled' : 'disabled'),
        );
      }
    }

    return Drawer(
      backgroundColor: isDark.value
          ? PanAfricanColors.surfaceDark
          : PanAfricanColors.surfaceLight,
      child: ResponsiveSafeArea(
        child: Column(
          children: [
            // Header with User Info and Gradient
            Container(
              padding: EdgeInsets.all(PanAfricanSpacing.lg),
              decoration: BoxDecoration(
                gradient: isDark.value
                    ? PanAfricanGradients.appBarDark
                    : PanAfricanGradients.forest,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      // Dark Mode Toggle in Header
                      IconButton(
                        icon: Icon(
                          isDark.value ? Icons.light_mode : Icons.dark_mode,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                        onPressed: toggleDarkMode,
                        tooltip: l10nOf(context).shellToggleDarkMode,
                      ),
                    ],
                  ),
                  SizedBox(height: PanAfricanSpacing.md),
                  Row(
                    children: [
                      Container(
                        width: 60.w,
                        height: 60.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: PanAfricanGradients.savannaGold,
                          boxShadow: PanAfricanShadows.glowGold(0.3),
                        ),
                        child: Center(
                          child: Text(
                            _drawerAvatarInitial(storedUsername),
                            style: PanAfricanTypography.headlineSmall(
                              context,
                            ).copyWith(color: PanAfricanColors.neutralDarkest),
                          ),
                        ),
                      ),
                      SizedBox(width: PanAfricanSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              storedUsername,
                              style: PanAfricanTypography.titleLarge(context)
                                  .copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                  ),
                            ),
                            SizedBox(height: PanAfricanSpacing.xxs),
                            Text(
                              currentUser?.email ?? '',
                              style: PanAfricanTypography.bodySmall(context)
                                  .copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary.withValues(alpha: 0.7),
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.2),

            // Navigation Items with Sections
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.md),
                children: [
                  // Main Navigation
                  _DrawerSection(
                    title: 'Main',
                    children: [
                      _DrawerItem(
                        icon: PanAfricanIcons.home,
                        label: 'Dashboard',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushReplacement(
                            context,
                            SmoothPageRoute.platform(
                              child: const DashboardScreenMaterial3(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: PanAfricanIcons.book,
                        label: 'Lessons',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const LessonsMapEntryScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: PanAfricanIcons.ai,
                        label: l10nOf(context).shellAuthenticPathA1C1,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const AuthenticCurriculumEntryScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.verified_user_outlined,
                        label: l10nOf(context).shellNativeContentReview,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const NativeContentReviewScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: PanAfricanIcons.lesson,
                        label: l10nOf(context).shellTutorMode,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const TutorDashboardScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: PanAfricanIcons.chat,
                        label: l10nOf(context).shellAiChat,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const LingChatAiConversationScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                    ],
                  ),

                  // Learn Section
                  _DrawerSection(
                    title: 'Learn',
                    children: [
                      _DrawerItem(
                        icon: Icons.school,
                        label: l10nOf(context).shellGrammarHub,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const GrammarHubScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.route,
                        label: l10nOf(context).shellLearningPath,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const LessonsMapEntryScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.book,
                        label: l10nOf(context).shellVocabularyBuilder,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const VocabularyBuilderScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                    ],
                  ),

                  // Practice Section
                  _DrawerSection(
                    title: 'Practice',
                    children: [
                      _DrawerItem(
                        icon: Icons.chat_bubble_outline,
                        label: l10nOf(context).shellConversationScenarios,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const ConversationScenariosScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.headphones,
                        label: l10nOf(context).shellListeningPractice,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const ListeningPracticeScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.edit,
                        label: l10nOf(context).shellWritingPractice,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const WritingPracticeScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.style,
                        label: l10nOf(context).shellFlashcardReview,
                        onTap: () {
                          Navigator.pop(context);
                          final user = ref.read(userProvider);
                          final lang = user?.learningLanguage;
                          if (lang == null || lang.isEmpty) {
                            showLingAfriqInfo(
                              context,
                              l10nOf(context).shellPleaseSelectALanguageFirst,
                            );
                            return;
                          }
                          final store = VocabularyStore();
                          final due = store.getWordsDueForReview(lang);
                          if (due.isEmpty) {
                            final total = store.getMasteryStats(lang)['total'];
                            if (total == 0) {
                              Navigator.push(
                                context,
                                SmoothPageRoute.platform(
                                  child: const VocabularyBuilderScreen(),
                                ),
                              );
                              showLingAfriqInfo(
                                context,
                                l10nOf(context).shellAddWordsInVocabularyBuilderTo,
                              );
                              return;
                            }
                          }
                          Navigator.pushNamed(
                            context,
                            '/flashcard-review',
                            arguments: {'words': due, 'language': lang},
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: PanAfricanIcons.magazine,
                        label: l10nOf(context).shellCulturalHub,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const CulturalHubScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                    ],
                  ),

                  // Learning & Content (existing)
                  _DrawerSection(
                    title: 'Learning',
                    children: [
                      _DrawerItem(
                        icon: PanAfricanIcons.quiz,
                        label: 'Games',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const PlayHub(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: PanAfricanIcons.magazine,
                        label: l10nOf(context).shellCulturalMagazine,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const CultureMagazineScreenEnhanced(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.account_balance_rounded,
                        label: l10n.drawerFlbHeritageArchive,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const FlbHeritageArchiveScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.upload,
                        label: l10nOf(context).shellImportMedia,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const ImportMediaScreenEnhanced(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.center_focus_strong_rounded,
                        label: l10nOf(context).shellPointSay,
                        onTap: () {
                          Navigator.pop(context);
                          final lang = _storedDrawerLanguage(
                            ref.read(userProvider)?.learningLanguage,
                          );
                          if (lang == null) {
                            showLingAfriqInfo(
                              context,
                              l10nOf(context).shellPleaseSelectALanguageFirst,
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: PointAndSayScreen(
                                language: lang,
                              ),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.mic_none_rounded,
                        label: l10nOf(context).shellLiveTranslate,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(context, liveTranslateRoute());
                        },
                        isDark: isDark.value,
                      ),
                      if (!socialBlocked) _DrawerItem(
                        icon: Icons.create,
                        label: l10nOf(context).shellCreateContent,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const MinorGate(surface: MinorGateSurface.userContent, child: CreateLessonScreenEnhanced()),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                    ],
                  ),

                  // Social & Community
                  _DrawerSection(
                    title: 'Community',
                    children: [
                      if (chatVisible) _DrawerItem(
                        icon: PanAfricanIcons.chat,
                        label: l10nOf(context).shellGlobalChat,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const GlobalChatScreenMaterial3(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      if (!socialBlocked) _DrawerItem(
                        icon: Icons.dynamic_feed_rounded,
                        label: l10nOf(context).shellCommunityFeed,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const MinorGate(surface: MinorGateSurface.publicFeed, child: XFeedHomeScreen()),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      if (!socialBlocked) _DrawerItem(
                        icon: Icons.volunteer_activism_rounded,
                        label: 'Micro‑Mentors',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const MinorGate(surface: MinorGateSurface.mentors, child: MicroMentorHubScreen()),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      if (!socialBlocked) _DrawerItem(
                        icon: Icons.chat_bubble_outline,
                        label: l10nOf(context).shellPrivateChat,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const MinorGate(surface: MinorGateSurface.chat, child: PrivateChatListScreen()),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: PanAfricanIcons.community,
                        label: l10nOf(context).shellLanguageVillages,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const VillagesHubScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      if (!socialBlocked) _DrawerItem(
                        icon: PanAfricanIcons.tribe,
                        label: l10nOf(context).shellMyTribes,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const MinorGate(surface: MinorGateSurface.circles, child: TribeSelectionScreen()),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.history_edu,
                        label: l10nOf(context).shellHistoricalPersonas,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const PersonalitySelectionScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.theater_comedy_outlined,
                        label: l10nOf(context).shellPersonaMissions,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const PersonaMissionsHubScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                    ],
                  ),

                  if (currentUser?.isStaffOrAdmin == true)
                    _DrawerSection(
                      title: 'Staff',
                      children: [
                        _DrawerItem(
                          icon: Icons.shield_outlined,
                          label: l10nOf(context).shellMicroMentorReports,
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              SmoothPageRoute.platform(
                                child: const StaffMicroMentorReportsScreen(),
                              ),
                            );
                          },
                          isDark: isDark.value,
                        ),
                      ],
                    ),

                  // Social Section
                  if (!socialBlocked) _DrawerSection(
                    title: 'Social',
                    children: [
                      _DrawerItem(
                        icon: Icons.people,
                        label: l10nOf(context).shellSocialHub,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const MinorGate(surface: MinorGateSurface.contacts, child: SocialHubScreen()),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: Icons.emoji_events,
                        label: l10nOf(context).shellFriendQuests,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const MinorGate(surface: MinorGateSurface.friendChallenge, child: FriendQuestsScreen()),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                    ],
                  ),

                  // Gamification
                  _DrawerSection(
                    title: 'Achievements',
                    children: [
                      _DrawerItem(
                        icon: PanAfricanIcons.badge,
                        label: 'Badges',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const BadgeCollectionScreenMaterial3(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: PanAfricanIcons.trophy,
                        label: 'Leaderboards',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const LeaderboardScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                    ],
                  ),

                  // Settings & Profile
                  _DrawerSection(
                    title: 'Account',
                    children: [
                      _DrawerItem(
                        icon: PanAfricanIcons.profile,
                        label: 'Profile',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const ProfileScreenMaterial3(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      _DrawerItem(
                        icon: PanAfricanIcons.settings,
                        label: 'Settings',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            SmoothPageRoute.platform(
                              child: const SettingsScreenMaterial3(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                      // Dark Mode Toggle
                      SwitchListTile(
                        value: isDark.value,
                        onChanged: (_) => toggleDarkMode(),
                        title: Text(
                          l10nOf(context).shellDarkMode,
                          style: PanAfricanTypography.bodyLarge(context),
                        ),
                        subtitle: Text(
                          l10nOf(context).shellSwitchBetweenLightAndDarkTheme,
                          style: PanAfricanTypography.bodySmall(context),
                        ),
                        secondary: Icon(
                          isDark.value ? Icons.dark_mode : Icons.light_mode,
                          color: ModernGriotColors.primary,
                        ),
                        activeThumbColor: ModernGriotColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Footer with Logout
            Container(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              decoration: BoxDecoration(
                color: isDark.value
                    ? PanAfricanColors.surfaceContainerDark
                    : PanAfricanColors.surfaceContainerLight,
                border: Border(
                  top: BorderSide(
                    color: isDark.value
                        ? PanAfricanColors.borderDark
                        : PanAfricanColors.borderLight,
                  ),
                ),
              ),
              child: PanAfricanButton(
                label: l10nOf(context).shellLogout,
                icon: Icons.logout,
                onPressed: () async {
                  final shouldLogout = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(
                        l10nOf(context).shellLogout,
                        style: PanAfricanTypography.titleLarge(context),
                      ),
                      content: Text(
                        l10nOf(context).shellAreYouSureYouWantTo,
                        style: PanAfricanTypography.bodyMedium(context),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(l10nOf(context).shellCancel),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.panError,
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                          ),
                          child: Text(l10nOf(context).shellLogout),
                        ),
                      ],
                    ),
                  );

                  if (shouldLogout == true) {
                    Navigator.pop(context);
                    ref.read(authProvider.notifier).signOut();
                  }
                },
                backgroundColor: context.panError,
              ),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2),
          ],
        ),
      ),
    );
  }
}

class _DrawerSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DrawerSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: PanAfricanSpacing.lg,
            vertical: PanAfricanSpacing.sm,
          ),
          child: Text(
            title.toUpperCase(),
            style: PanAfricanTypography.labelSmall(context).copyWith(
              color: isDark
                  ? PanAfricanColors.textSecondaryDark
                  : PanAfricanColors.textSecondaryLight,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ...children,
        SizedBox(height: PanAfricanSpacing.sm),
      ],
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(PanAfricanSpacing.sm),
        decoration: BoxDecoration(
          color: ModernGriotColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(PanAfricanRadius.sm),
        ),
        child: Icon(icon, color: ModernGriotColors.primary, size: 20.sp),
      ),
      title: Text(label, style: PanAfricanTypography.bodyLarge(context)),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PanAfricanRadius.sm),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: PanAfricanSpacing.lg,
        vertical: PanAfricanSpacing.xs,
      ),
    ).animate().fadeIn(duration: 200.ms).slideX(begin: -0.1);
  }
}
