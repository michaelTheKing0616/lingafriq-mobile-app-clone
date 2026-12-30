import 'package:flutter/material.dart' hide Badge;
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/badge_model.dart';
import 'package:lingafriq/models/daily_goal_model.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/providers/daily_goals_provider.dart';
import 'package:lingafriq/providers/tts_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/chat/lingchat_ai_conversation_screen.dart';
import 'package:lingafriq/screens/games/games_screen_material3.dart';
import 'package:lingafriq/screens/language/search_languages_page.dart';
import 'package:lingafriq/screens/tabs_view/home/home_parts.dart';
import 'package:lingafriq/screens/tabs_view/home/home_v4_widgets.dart';
import 'package:lingafriq/providers/daily_challenges_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/hearts_provider.dart';
import 'package:lingafriq/providers/league_provider.dart';
import 'package:lingafriq/screens/gamification/badge_collection_screen_material3.dart';
import 'package:lingafriq/screens/gamification/leaderboard_screen.dart';
import 'package:lingafriq/screens/goals/daily_challenges_screen.dart';
import 'package:lingafriq/screens/goals/daily_goals_screen.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_screen.dart';
import 'package:lingafriq/screens/village/cowries_shop_screen.dart';
import 'package:lingafriq/screens/tabs_view/home/language_detail_screen.dart';
import 'package:lingafriq/screens/tabs_view/tabs_view.dart';
import 'package:lingafriq/screens/vocabulary/living_dictionary_screen.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:lingafriq/widgets/bidi_text.dart';
import 'package:lingafriq/widgets/griot/quiet_glass.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

/// No silent auto-retry: a failed fetch shows the offline/error state at
/// once, with a Retry button, instead of a skeleton that never ends.
final languagesProvider = FutureProvider.autoDispose(
  (ref) => ref.read(apiProvider.notifier).getLanguages(),
  retry: (_, __) => null,
);

/// Read-only check against the existing server-owned age-tier status (see
/// [AgeTierService]) so a minor account waiting on guardian approval sees an
/// honest banner here. Fails open (no banner) on error so this secondary check
/// never blocks Home.
final ageTierStatusProvider = FutureProvider.autoDispose<AgeTierStatus?>((
  ref,
) async {
  try {
    return await AgeTierService().fetchStatus();
  } catch (_) {
    return null;
  }
});

bool _isPendingGuardianMinor(AgeTierStatus? status) {
  return status?.status == 'pending_guardian';
}

bool _looksOffline(Object error) {
  final message = error.toString().toLowerCase();
  return message.contains('socketexception') ||
      message.contains(l10nEn().shellNoInternet) ||
      message.contains(l10nEn().shellNetworkIsUnreachable) ||
      message.contains(l10nEn().shellFailedHostLookup) ||
      message.contains(l10nEn().shellConnectionRefused) ||
      message.contains(l10nEn().shellConnectionTimedOut);
}

/// Reviewed Pan-African welcome words. Used as fallback when the learner has
/// no selected learning language stored.
typedef WelcomeWord = ({
  String word,
  String Function(AppLocalizations)? language,
});

final List<WelcomeWord> kWelcomeWords = <WelcomeWord>[
  (word: l10nEn().shellSannuDaZuwa, language: (l) => l.homeLangHausa),
  (word: l10nEn().shellWelcomeO, language: (l) => l.homeLangPidgin),
  (word: 'Karibu', language: (l) => l.homeLangSwahili),
  (word: l10nEn().shellKBf733, language: (l) => l.homeLangYoruba),
  (word: 'Wamukelekile', language: (l) => l.homeLangZulu),
  (word: 'Nnọọ', language: (l) => l.homeLangIgbo),
  (word: 'Welcome', language: null),
];

/// Fallback welcome word by calendar day. [now] is injectable for tests.
WelcomeWord welcomeWordFor(DateTime now) =>
    kWelcomeWords[now.day % kWelcomeWords.length];

/// Clock seam for tests and stable renders.
final homeClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Resolved greeting shown in Home's top bar, hero, and phrase card.
/// Always prefers the learner's selected [learningLanguage] over day rotation.
class HomeGreetingInfo {
  const HomeGreetingInfo({
    required this.word,
    required this.meaning,
    required this.languageKey,
    required this.languageDisplay,
    required this.fromSelectedLanguage,
    required this.fallbackWord,
  });

  final String word;
  final String meaning;
  final String? languageKey;
  final String? languageDisplay;
  final bool fromSelectedLanguage;
  final WelcomeWord fallbackWord;

  bool get hasTargetPhrase =>
      languageKey != null && languageDisplay != null && word.isNotEmpty;
}

String? _matchLanguageKey(String? raw) {
  final trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  final byCode = SupportedLanguages.getKeyFromCode(trimmed) ?? trimmed;
  final lower = byCode.toLowerCase();
  for (final key in kLanguageIdentities().keys) {
    if (lower == key || lower.contains(key)) return key;
  }
  return null;
}

String _prettyLanguageName(String key) {
  if (key.isEmpty) return key;
  return key[0].toUpperCase() + key.substring(1);
}

/// Resolves Home's greeting:
/// 1. When [selectedLanguage] matches a curated identity, uses THAT language's
///    reviewed greeting (never rotating by day of month).
/// 2. Otherwise falls back to [welcomeWordFor] so existing day-based behavior
///    remains honest when no learning language is stored.
HomeGreetingInfo resolveHomeGreeting({
  required String? selectedLanguage,
  required DateTime now,
}) {
  final fallback = welcomeWordFor(now);
  final selectedKey = _matchLanguageKey(selectedLanguage);
  if (selectedKey != null) {
    final id = kLanguageIdentities()[selectedKey];
    final greeting = id?.greeting?.trim();
    if (greeting != null && greeting.isNotEmpty) {
      return HomeGreetingInfo(
        word: greeting,
        meaning: 'Welcome',
        languageKey: selectedKey,
        languageDisplay: id?.native ?? _prettyLanguageName(selectedKey),
        fromSelectedLanguage: true,
        fallbackWord: fallback,
      );
    }
  }
  final fallbackKey = _matchLanguageKey(fallback.language?.call(l10nEn()));
  return HomeGreetingInfo(
    word: fallback.word,
    meaning: 'Welcome',
    languageKey: fallbackKey,
    languageDisplay: fallbackKey != null
        ? (kLanguageIdentities()[fallbackKey]?.native ??
              _prettyLanguageName(fallbackKey))
        : null,
    fromSelectedLanguage: false,
    fallbackWord: fallback,
  );
}

String? _displayName(ProfileModel? user) {
  if (user == null) return null;
  final username = user.username.trim();
  if (username.isNotEmpty) return username;
  final full = user.fullName.trim();
  if (full.isNotEmpty) return full;
  return null;
}

double _languageProgress(Language language) => language.total_score > 0
    ? (language.total_score / 100).clamp(0.0, 1.0)
    : 0.0;

/// The one language to resume: published, started, not finished, furthest
/// along. Null when there is nothing in progress (no fake "continue").
Language? pickContinueLanguage(List<Language> languages) {
  Language? best;
  for (final lang in languages) {
    final p = _languageProgress(lang);
    if (!lang.is_published || p <= 0 || p >= 1) continue;
    if (best == null || p > _languageProgress(best)) best = lang;
  }
  return best;
}

/// Checks whether [goals] contain real stored entries for days other than
/// today in the current calendar week (Mon–Sun). Never fabricates history.
({
  bool hasWeekHistory,
  List<({String label, bool done, bool isToday, bool stored})> days,
})
resolveWeeklyGoalState(List<DailyGoal> goals, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final monday = today.subtract(
    Duration(days: today.weekday - DateTime.monday),
  );
  const labels = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  var sawOtherDay = false;
  final days = <({String label, bool done, bool isToday, bool stored})>[];
  for (var i = 0; i < 7; i++) {
    final d = monday.add(Duration(days: i));
    final dayGoals = goals.where(
      (g) =>
          g.date.year == d.year &&
          g.date.month == d.month &&
          g.date.day == d.day,
    );
    final isToday = d == today;
    if (!isToday && dayGoals.isNotEmpty) sawOtherDay = true;
    final done = dayGoals.isNotEmpty && dayGoals.every((g) => g.completed);
    days.add((
      label: labels[i],
      done: done,
      isToday: isToday,
      stored: dayGoals.isNotEmpty,
    ));
  }
  return (hasWeekHistory: sawOtherDay, days: days);
}

void _openLanguage(BuildContext context, Language language) {
  HapticFeedback.lightImpact();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => LanguageDetailScreen(language: language),
    ),
  );
}

void _pushHome(BuildContext context, Widget screen) {
  HapticFeedback.selectionClick();
  Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
}

void _openSearch(BuildContext context) {
  HapticFeedback.lightImpact();
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const SearchLanguagesPage()),
  );
}

void _openLivingDictionary(BuildContext context, String? languageCode) {
  HapticFeedback.lightImpact();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => LivingDictionaryScreen(languageCode: languageCode),
    ),
  );
}

void _openLingAi(BuildContext context) {
  HapticFeedback.lightImpact();
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const LearnerPolieScreen()),
  );
}

void _openGames(BuildContext context) {
  HapticFeedback.lightImpact();
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const GamesScreenMaterial3()),
  );
}

Future<void> _speakPhrase(
  BuildContext context,
  WidgetRef ref, {
  required String text,
  required String? languageKey,
}) async {
  HapticFeedback.selectionClick();
  try {
    final ok = await ref
        .read(ttsProvider.notifier)
        .speak(text, languageName: languageKey ?? 'english');
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio unavailable for "$text" right now.')),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio unavailable for "$text" right now.')),
      );
    }
  }
}

Future<void> _showLessonDetailSheet(
  BuildContext context, {
  required Language language,
  required bool isDark,
  required VoidCallback onStart,
  required VoidCallback onPractice,
}) {
  final percent = (_languageProgress(language) * 100).toInt();
  final hasCounts = language.total_count > 0;
  final nextLesson = hasCounts
      ? (language.completed + 1).clamp(1, language.total_count)
      : null;
  final intro = language.Inrtoduction.trim();
  final pal = homeLanguageCardPalette(language.name);
  final ink = isDark
      ? Theme.of(context).colorScheme.onSurface
      : LingAiPalette.ink;
  final muted = LingAiPalette.secondaryInk(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetCtx) => SafeArea(
      top: false,
      child: QuietGlass(
        key: const Key('home-lesson-sheet'),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: LingAiPalette.hairline(sheetCtx),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _ContinueArtTile(
                  name: language.name,
                  imageUrl: language.background,
                  width: 56,
                  height: 56,
                  radius: 14,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: pal.bg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              language.level_language.trim().isNotEmpty
                                  ? language.level_language.trim()
                                  : 'Course',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: pal.fg,
                              ),
                            ),
                          ),
                          Text(
                            hasCounts
                                ? '${language.completed}/${language.total_count} lessons'
                                : '$percent% complete',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nextLesson != null
                            ? '${language.name} · Lesson $nextLesson'
                            : language.name,
                        style: TextStyle(
                          fontFamily: LingAfriqFonts.display,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (intro.isNotEmpty) ...[
              Text(
                intro,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, height: 1.4, color: muted),
              ),
              const SizedBox(height: 14),
            ],
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LingAiPalette.tintWarm(sheetCtx),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SheetStepRow(
                    icon: Icons.play_arrow_rounded,
                    title: nextLesson != null
                        ? 'Resume Lesson $nextLesson'
                        : 'Continue your course',
                    subtitle: 'Guided practice in ${language.name}',
                    ink: ink,
                    muted: muted,
                  ),
                  const SizedBox(height: 10),
                  _SheetStepRow(
                    icon: Icons.forum_rounded,
                    title: 'Practice speaking',
                    subtitle: 'Short session with LingAI',
                    ink: ink,
                    muted: muted,
                  ),
                  const SizedBox(height: 10),
                  _SheetStepRow(
                    icon: Icons.style_rounded,
                    title: 'Review saved words',
                    subtitle: 'Living Dictionary deck',
                    ink: ink,
                    muted: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(sheetCtx);
                  onStart();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: LingAiPalette.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 22),
                label: const Text(
                  'Start',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 46,
              child: TextButton.icon(
                onPressed: () {
                  Navigator.pop(sheetCtx);
                  onPractice();
                },
                style: TextButton.styleFrom(
                  backgroundColor: LingAiPalette.tintWarm(sheetCtx),
                  foregroundColor: ink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.forum_rounded, size: 18),
                label: const Text(
                  'Practice with LingAI',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SheetStepRow extends StatelessWidget {
  const _SheetStepRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ink,
    required this.muted,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color ink;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: LingAiPalette.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: LingAiPalette.red),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              Text(subtitle, style: TextStyle(fontSize: 12, color: muted)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Redesigned LingAfriq Home implementing all 12 real-app-inspired upgrades:
/// selected-language greeting hero, stats strip, honest weekly/today goal
/// view, borderless mascot, quick actions row, solid unit header band,
/// dominant Continue card, mini progress-step path, lesson detail sheet,
/// word/phrase card saving to Living Dictionary, 2-column art cards, and
/// branded states (loading, error, offline, empty, kids mode).
class HomeTabMaterial3 extends HookConsumerWidget {
  const HomeTabMaterial3({super.key, this.dictionaryService});

  /// Optional override for Living Dictionary saves (used in widget tests).
  final LivingDictionaryService? dictionaryService;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = l10nOf(context);
    final languagesAsync = ref.watch(languagesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(userProvider);
    ref.watch(dailyGoalsProvider);
    final dailyGoals = ref.read(dailyGoalsProvider.notifier).goals;
    final now = ref.watch(homeClockProvider)();
    final greeting = resolveHomeGreeting(
      selectedLanguage: user?.learningLanguage,
      now: now,
    );
    final displayName = _displayName(user);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final ageTierStatusAsync = ref.watch(ageTierStatusProvider);
    final isPendingGuardianMinor = ageTierStatusAsync.maybeWhen(
      data: _isPendingGuardianMinor,
      orElse: () => false,
    );
    final isKidsMode =
        !isPendingGuardianMinor &&
        ageTierStatusAsync.maybeWhen(
          data: (s) => s?.tier?.toLowerCase() == 'child',
          orElse: () => false,
        );
    final side = PanAfricanSpacing.md;
    final canvasBg = isDark
        ? const Color(0xFF1C1917)
        : const Color(0xFFFFFFFF);
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : const Color(0xFF1C1917);
    final weekState = resolveWeeklyGoalState(dailyGoals, now);
    final streak = user?.streak;
    final points = user?.completed_point;
    final heartsState = ref.watch(heartsProvider);
    final hearts = heartsState.isUnlimited ? null : heartsState.currentHearts;
    final gamificationState = ref.watch(gamificationProvider);
    final gamification = gamificationState.gamification;
    final cowries = user == null ? null : gamification.cowries;

    Widget pad(Widget child, {double top = 0, double bottom = 0}) =>
        SliverPadding(
          padding: EdgeInsetsDirectional.fromSTEB(side, top, side, bottom),
          sliver: SliverToBoxAdapter(child: child),
        );

    // v4 gamification data (stored/loaded only; nothing invented).
    final tierName =
        ageTierStatusAsync.maybeWhen(
          data: (s) => s?.tier?.toLowerCase(),
          orElse: () => null,
        ) ??
        '';
    final isMinor =
        isPendingGuardianMinor ||
        tierName == 'child' ||
        tierName == 'teen' ||
        tierName == 'minor';
    final challengeState = ref.watch(dailyChallengesProvider);
    final quests = challengeState.challenges;
    final league = ref.watch(leagueProvider);
    final showLeague =
        !isMinor && (league.userRank > 0 || league.leaderboard.isNotEmpty);
    final gamificationNotifier = ref.read(gamificationProvider.notifier);
    final allBadges = gamificationNotifier.allBadges;
    final unlockedIds = gamification.unlockedBadges.toSet();
    final unlockedBadges = allBadges
        .where((b) => unlockedIds.contains(b.id))
        .toList();
    final recentBadges =
        ([...unlockedBadges]..sort((a, b) {
              final at = a.unlockedAt;
              final bt = b.unlockedAt;
              if (at == null || bt == null) return 0;
              return bt.compareTo(at);
            }))
            .take(3)
            .toList();
    final lockedBadges = allBadges
        .where((b) => !unlockedIds.contains(b.id))
        .toList();
    final Badge? nextLockedBadge = lockedBadges.isEmpty
        ? null
        : lockedBadges.first;
    // Shelf row: recent earned plus the next locked badges, up to 4 tiles.
    final upcomingBadges = lockedBadges
        .take((4 - recentBadges.length).clamp(1, 3))
        .toList();
    final todayGoalsAll = dailyGoals.where((g) => g.isToday).toList();
    final goalDoneToday =
        todayGoalsAll.isNotEmpty && todayGoalsAll.every((g) => g.completed);
    final streakAtRisk =
        streak != null && streak > 0 && !goalDoneToday && now.hour >= 17;
    const milestones = <int>{3, 7, 14, 30, 50, 100, 365};
    Widget? streakCard;
    if (streak != null && milestones.contains(streak) && goalDoneToday) {
      streakCard = HomeV4StreakCard(
        title: '$streak-day streak milestone!',
        body: 'You reached a $streak-day streak. Well done.',
        celebration: true,
        onTap: () => _pushHome(context, const DailyGoalsScreen()),
      );
    } else if (streakAtRisk) {
      final freezes = gamification.freezeLeft;
      streakCard = HomeV4StreakCard(
        title: 'Keep your streak tonight',
        body: freezes > 0
            ? "Today's goal isn't done yet · $freezes streak ${freezes == 1 ? 'freeze' : 'freezes'} left"
            : "Today's goal isn't done yet. Finish a lesson today.",
        celebration: false,
        onTap: () => _pushHome(context, const DailyGoalsScreen()),
      );
    }

    final listSlivers = languagesAsync.when<List<Widget>>(
      data: (languages) {
        if (languages.results.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: HomeStatePanel(
                key: const Key('home-state-empty'),
                icon: Icons.travel_explore_rounded,
                tint: LingAiPalette.red,
                surfaceColor: isDark
                    ? Theme.of(context).colorScheme.surfaceContainerLow
                    : LingAiPalette.goldTint,
                mascotPose: LingAiMascotPose.pointRight,
                title: l.homeNoLanguagesTitle,
                body: l.homeNoLanguagesBody,
                actionLabel: l.homeSearchLanguagesAction,
                actionIcon: Icons.search_rounded,
                onAction: () => _openSearch(context),
              ),
            ),
            pad(
              _QuickActionsRow(
                isDark: isDark,
                isKidsMode: isKidsMode,
                onReview: () => _openLivingDictionary(
                  context,
                  user?.learningLanguage ?? greeting.languageKey,
                ),
                onLingAi: () => _openLingAi(context),
                onGames: () => _openGames(context),
                onSearch: () => _openSearch(context),
              ),
              top: 16,
            ),
          ];
        }
        final resume = pickContinueLanguage(languages.results);
        return [
          if (resume != null) ...[
            pad(
              _UnitHeaderBand(
                language: resume,
                onOverviewTap: () => _showLessonDetailSheet(
                  context,
                  language: resume,
                  isDark: isDark,
                  onStart: () => _openLanguage(context, resume),
                  onPractice: () => _openLingAi(context),
                ),
              ),
              top: 16,
            ),
            pad(
              _ContinueCard(
                language: resume,
                isDark: isDark,
                isKidsMode: isKidsMode,
                onTap: () => _openLanguage(context, resume),
                onCardTap: () => _showLessonDetailSheet(
                  context,
                  language: resume,
                  isDark: isDark,
                  onStart: () => _openLanguage(context, resume),
                  onPractice: () => _openLingAi(context),
                ),
                onPractice: () => _openLingAi(context),
              ),
              top: 6,
            ),
            pad(
              _MiniLessonPath(
                language: resume,
                isDark: isDark,
                onCurrentTap: () => _showLessonDetailSheet(
                  context,
                  language: resume,
                  isDark: isDark,
                  onStart: () => _openLanguage(context, resume),
                  onPractice: () => _openLingAi(context),
                ),
              ),
              top: 0,
            ),
          ],
          pad(
            HomeV4QuestsCard(
              challenges: quests,
              isDark: isDark,
              onTap: () => _pushHome(context, const DailyChallengesScreen()),
            ),
            top: 16,
          ),
          if (showLeague)
            pad(
              HomeV4LeagueCard(
                tierName: league.tierConfig.name,
                rank: league.userRank,
                promoteCount: league.tierConfig.promoteCount,
                daysLeft: league.timeRemaining.inDays,
                isDark: isDark,
                onTap: () => _pushHome(context, const LeaderboardScreen()),
              ),
              top: 12,
            ),
          if (allBadges.isNotEmpty)
            pad(
              HomeV4BadgesShelf(
                earned: recentBadges,
                nextLocked: nextLockedBadge,
                upcomingLocked: upcomingBadges,
                earnedCount: unlockedBadges.length,
                totalCount: allBadges.length,
                isDark: isDark,
                onTap: () =>
                    _pushHome(context, const BadgeCollectionScreenMaterial3()),
              ),
              top: 12,
            ),
          if (greeting.hasTargetPhrase)
            pad(
              _PhraseOfTheDayCard(
                greeting: greeting,
                isDark: isDark,
                dictionaryService: dictionaryService,
                onListen: () => _speakPhrase(
                  context,
                  ref,
                  text: greeting.word,
                  languageKey: greeting.languageKey,
                ),
              ),
              top: 8,
            ),
          pad(
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l.homeFeaturedLanguages,
                      style: TextStyle(
                        fontFamily: LingAfriqFonts.display,
                        fontSize: isKidsMode ? 24 : 21,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _openSearch(context),
                  style: TextButton.styleFrom(
                    foregroundColor: LingAiPalette.red,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 36),
                  ),
                  child: const Text(
                    'See all',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            top: 10,
          ),
          pad(
            _FeaturedLanguagesGrid(
              languages: languages.results,
              isDark: isDark,
              isKidsMode: isKidsMode,
              reduceMotion: reduceMotion,
              onLanguageTap: (language) {
                if (!language.is_published) {
                  HapticFeedback.selectionClick();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l.homeComingSoonSnack(language.name)),
                    ),
                  );
                  return;
                }
                _openLanguage(context, language);
              },
            ),
            top: PanAfricanSpacing.xs,
            bottom: PanAfricanSpacing.xl,
          ),
          pad(
            _QuickActionsRow(
              isDark: isDark,
              isKidsMode: isKidsMode,
              onReview: () => _openLivingDictionary(
                context,
                user?.learningLanguage ?? greeting.languageKey,
              ),
              onLingAi: () => _openLingAi(context),
              onGames: () => _openGames(context),
              onSearch: () => _openSearch(context),
            ),
            top: 12,
          ),
        ];
      },
      error: (e, s) {
        if (_looksOffline(e)) {
          return [
            SliverToBoxAdapter(
              child: HomeStatePanel(
                key: const Key('home-state-offline'),
                icon: Icons.wifi_off_rounded,
                tint: LingAiPalette.orange,
                surfaceColor: isDark
                    ? Theme.of(context).colorScheme.surfaceContainerLow
                    : LingAiPalette.warmTint,
                mascotPose: LingAiMascotPose.idle,
                buttonColor: LingAiPalette.orange,
                buttonForegroundColor: LingAiPalette.ink,
                title: l.homeOfflineTitle,
                body: l.homeOfflineBody,
                actionLabel: l.shellRetry,
                onAction: () => ref.invalidate(languagesProvider),
              ),
            ),
            pad(
              _QuickActionsRow(
                isDark: isDark,
                isKidsMode: isKidsMode,
                onReview: () => _openLivingDictionary(
                  context,
                  user?.learningLanguage ?? greeting.languageKey,
                ),
                onLingAi: () => _openLingAi(context),
                onGames: () => _openGames(context),
                onSearch: () => _openSearch(context),
              ),
              top: 16,
            ),
          ];
        }
        return [
          SliverToBoxAdapter(
            child: HomeStatePanel(
              key: const Key('home-state-error'),
              icon: Icons.error_outline_rounded,
              tint: isDark
                  ? Theme.of(context).colorScheme.error
                  : const Color(0xFF8E1428),
              surfaceColor: isDark
                  ? Theme.of(context).colorScheme.surfaceContainerLow
                  : const Color(0xFFF9E3E7),
              showErrorIcon: true,
              title: l.homeErrorTitle,
              body: l.homeErrorBody,
              actionLabel: l.shellRetry,
              onAction: () => ref.invalidate(languagesProvider),
            ),
          ),
        ];
      },
      loading: () => [
        SliverToBoxAdapter(
          child: HomeSkeleton(caption: l.homeLoadingLanguages),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: canvasBg,
      body: SafeArea(
        child: _HomeFloatingTopBar(
          bar: _HomeTopBar(
              title: greeting.word,
              languageLabel: greeting.fromSelectedLanguage
                  ? greeting.languageDisplay
                  : null,
              streak: streak,
              points: points,
              hearts: hearts,
              cowries: cowries,
              isDark: isDark,
              onStreak: () => _pushHome(context, const DailyGoalsScreen()),
              onPoints: () =>
                  _pushHome(context, const ProgressDashboardScreen()),
              onHearts: () => _pushHome(context, const CowriesShopScreen()),
              onCowries: () => _pushHome(context, const CowriesShopScreen()),
              onSearch: () => _openSearch(context),
              onMenu: () {
                HapticFeedback.lightImpact();
                ref.read(scaffoldKeyProvider).currentState?.openDrawer();
              },
            ),
          builder: (topInset) => CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: SizedBox(height: topInset)),
                  if (isPendingGuardianMinor)
                    pad(
                      _NoticeBanner(
                        key: const Key('home-guardian-banner'),
                        icon: Icons.family_restroom_rounded,
                        title: l.homeGuardianTitle,
                        body: l.homeGuardianBody,
                        label: l.homeGuardianLabel,
                        reduceMotion: reduceMotion,
                        background: LingAiPalette.tintWarm(context),
                        foreground: isDark
                            ? Theme.of(context).colorScheme.onSurface
                            : LingAiPalette.ink,
                        chipColor: LingAiPalette.orange,
                        chipIconColor: LingAiPalette.ink,
                      ),
                      top: PanAfricanSpacing.sm,
                    )
                  else if (isKidsMode)
                    pad(
                      _NoticeBanner(
                        key: const Key('home-kids-banner'),
                        icon: Icons.child_care_rounded,
                        title: l.homeKidsTitle,
                        body: l.homeKidsBody,
                        label: l.homeKidsLabel,
                        reduceMotion: reduceMotion,
                        background: LingAiPalette.tintGold(context),
                        foreground: isDark
                            ? Theme.of(context).colorScheme.onSurface
                            : LingAiPalette.ink,
                        chipColor: LingAiPalette.gold,
                        chipIconColor: LingAiPalette.ink,
                        mascotPose: LingAiMascotPose.thumbsUp,
                      ),
                      top: PanAfricanSpacing.sm,
                    ),
                  pad(
                    _HeroCard(
                      userName: displayName,
                      dailyGoals: dailyGoals,
                      weekState: weekState,
                      isDark: isDark,
                      isKidsMode: isKidsMode,
                      streak: user?.streak,
                      reduceMotion: reduceMotion,
                      greeting: greeting,
                      onListenGreeting: greeting.hasTargetPhrase
                          ? () => _speakPhrase(
                              context,
                              ref,
                              text: greeting.word,
                              languageKey: greeting.languageKey,
                            )
                          : null,
                      atRisk: streakAtRisk,
                      onDailyGoals: () =>
                          _pushHome(context, const DailyGoalsScreen()),
                    ),
                    top: 4,
                  ),
                  if (streakCard != null) pad(streakCard, top: 4),
                  ...listSlivers,
                ],
              ),
          ),
      ),
    );
  }
}

/// Home's floating top stats bar in the approved quiet-glass finish.
/// The scroll body runs underneath it, so content is blurred through the
/// glass once the page scrolls; [builder] receives the bar's measured
/// height so the first screen keeps the v7 layout.
class _HomeFloatingTopBar extends StatefulWidget {
  const _HomeFloatingTopBar({required this.bar, required this.builder});

  final Widget bar;
  final Widget Function(double topInset) builder;

  @override
  State<_HomeFloatingTopBar> createState() => _HomeFloatingTopBarState();
}

class _HomeFloatingTopBarState extends State<_HomeFloatingTopBar> {
  final GlobalKey _barKey = GlobalKey();
  double _barHeight = 50;

  void _measure() {
    if (!mounted) return;
    final box = _barKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    if ((box.size.height - _barHeight).abs() > 0.5) {
      setState(() => _barHeight = box.size.height);
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    return Stack(
      children: [
        Positioned.fill(child: widget.builder(_barHeight)),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: QuietGlass(
            key: _barKey,
            hairline: QuietGlassHairline.bottomOnly,
            child: widget.bar,
          ),
        ),
      ],
    );
  }
}

/// Top bar with flat brand styling, selected-language greeting word,
/// compact stats chips (only when data is stored — never coerced to 0),
/// search and menu actions.
class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({
    required this.title,
    required this.languageLabel,
    required this.streak,
    required this.points,
    required this.hearts,
    required this.cowries,
    required this.isDark,
    required this.onSearch,
    required this.onMenu,
    required this.onStreak,
    required this.onPoints,
    required this.onHearts,
    required this.onCowries,
  });

  final String title;
  final String? languageLabel;
  final int? streak;
  final int? points;
  final int? hearts;
  final int? cowries;
  final bool isDark;
  final VoidCallback onSearch;
  final VoidCallback onMenu;
  final VoidCallback onStreak;
  final VoidCallback onPoints;
  final VoidCallback onHearts;
  final VoidCallback onCowries;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : LingAiPalette.ink;
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(1) >= 1.4;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 4),
      child: Row(
        children: [
          Text(
            title,
            maxLines: 1,
            style: TextStyle(
              fontFamily: LingAfriqFonts.display,
              fontFamilyFallback: LingAfriqFonts.fallback,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: ink,
              height: 1.15,
            ),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!compact && streak != null)
                      Semantics(
                        label: l.homeStreakSemantics(streak!),
                        button: true,
                        excludeSemantics: true,
                        child: InkWell(
                          key: const Key('home-top-streak-chip'),
                          onTap: onStreak,
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 20,
                                  color: LingAiPalette.orange,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  l.homeStreakBadge(streak!),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (!compact && points != null)
                      HomeV4Stat(
                        key: const Key('home-top-points-chip'),
                        icon: Icons.bolt_rounded,
                        iconColor: LingAiPalette.orange,
                        value: '${points!}',
                        ink: ink,
                        semantics: '${points!} points',
                        onTap: onPoints,
                      ),
                    if (!compact && hearts != null)
                      HomeV4Stat(
                        key: const Key('home-top-hearts'),
                        icon: Icons.favorite_rounded,
                        iconColor: LingAiPalette.red,
                        value: '${hearts!}',
                        ink: ink,
                        semantics: '${hearts!} hearts',
                        onTap: onHearts,
                      ),
                    if (!compact && cowries != null)
                      HomeV4Stat(
                        key: const Key('home-top-cowries'),
                        icon: Icons.savings_rounded,
                        iconColor: LingAiPalette.orange,
                        value: '${cowries!}',
                        ink: ink,
                        semantics: '${cowries!} cowries',
                        onTap: onCowries,
                      ),
                  ],
                ),
              ),
            ),
          ),
          Semantics(
            label: l.homeSearchLanguagesLabel,
            button: true,
            excludeSemantics: true,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 38, height: 40),
              icon: Icon(Icons.search_rounded, color: ink),
              onPressed: onSearch,
              tooltip: l.homeSearchLanguagesAction,
            ),
          ),
          Semantics(
            label: l.homeOpenMenu,
            button: true,
            excludeSemantics: true,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 38, height: 40),
              icon: Icon(Icons.menu_rounded, color: ink),
              onPressed: onMenu,
              tooltip: l.homeMenu,
            ),
          ),
        ],
      ),
    );
  }
}

/// Summary-first greeting hero with selected learning language greeting,
/// borderless pose-aware mascot, daily goal ring, and honest weekly/today view.
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.userName,
    required this.dailyGoals,
    required this.weekState,
    required this.isDark,
    required this.isKidsMode,
    required this.streak,
    required this.reduceMotion,
    required this.greeting,
    required this.onListenGreeting,
    this.atRisk = false,
    this.onDailyGoals,
  });

  final VoidCallback? onDailyGoals;

  final bool atRisk;
  final String? userName;
  final List<DailyGoal> dailyGoals;
  final ({
    bool hasWeekHistory,
    List<({String label, bool done, bool isToday, bool stored})> days,
  })
  weekState;
  final bool isDark;
  final bool isKidsMode;
  final int? streak;
  final bool reduceMotion;
  final HomeGreetingInfo greeting;
  final VoidCallback? onListenGreeting;

  double _progress() {
    final todayGoals = dailyGoals.where((goal) => goal.isToday).toList();
    if (todayGoals.isEmpty) return 0;
    final total = todayGoals.fold<double>(0, (sum, g) => sum + g.progress);
    return (total / todayGoals.length).clamp(0.0, 1.0);
  }

  LingAiMascotPose _mascotPose(double progress) {
    if (progress >= 1.0) return LingAiMascotPose.celebrate;
    if (atRisk) return LingAiMascotPose.idle;
    if (streak != null && streak! > 0) return LingAiMascotPose.thumbsUp;
    return LingAiMascotPose.wave;
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final progress = _progress();
    final fallbackLang = greeting.fallbackWord.language?.call(l);
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : const Color(0xFF1C1917);
    final muted = isDark
        ? LingAiPalette.secondaryInk(context)
        : const Color(0xFF4F433D);
    final todayGoals = dailyGoals.where((g) => g.isToday).toList();
    final completedToday = todayGoals.where((g) => g.completed).length;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final stackGreeting = textScale >= 1.35;

    final greetingBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (greeting.fromSelectedLanguage && greeting.languageDisplay != null)
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark
                      ? Theme.of(context).colorScheme.primaryContainer
                      : const Color(0xFFFCECE9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  greeting.languageDisplay!.toUpperCase(),
                  key: const Key('home-selected-language-chip'),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: LingAiPalette.red,
                  ),
                ),
              ),
              if (onListenGreeting != null)
                InkWell(
                  key: const Key('home-hero-listen'),
                  onTap: onListenGreeting,
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.volume_up_rounded,
                      size: 18,
                      color: LingAiPalette.red,
                    ),
                  ),
                ),
            ],
          )
        else if (fallbackLang != null)
          Text(
            l.homeWordOfDay(greeting.fallbackWord.word, fallbackLang),
            key: const Key('home-word-of-day'),
            softWrap: true,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFFF0A097) : LingAiPalette.red,
            ),
          ),
        const SizedBox(height: 8),
        if (greeting.fromSelectedLanguage) ...[
          Text(
            userName != null ? '${greeting.word}, $userName' : greeting.word,
            key: const Key('home-hero-greeting'),
            softWrap: true,
            maxLines: stackGreeting ? 5 : 2,
            overflow: stackGreeting
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: LingAfriqFonts.display,
              fontFamilyFallback: LingAfriqFonts.fallback,
              fontSize: isKidsMode ? 28 : (stackGreeting ? 24 : 26),
              fontWeight: FontWeight.w700,
              height: 1.15,
              color: ink,
            ),
          ),
          if (userName == null) ...[
            const SizedBox(height: 2),
            Text(
              greeting.meaning,
              softWrap: true,
              maxLines: stackGreeting ? 4 : 2,
              overflow: stackGreeting
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: muted,
              ),
            ),
          ],
        ] else if (userName != null) ...[
          Text(
            l.homeWelcomeBack(userName!),
            softWrap: true,
            maxLines: stackGreeting ? 5 : 3,
            overflow: stackGreeting
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: LingAfriqFonts.display,
              fontSize: isKidsMode ? 26 : (stackGreeting ? 21 : 24),
              fontWeight: FontWeight.w700,
              height: 1.15,
              color: ink,
            ),
          ),
        ],
      ],
    );

    final goalDetails = _TodayGoalStrip(
      key: weekState.hasWeekHistory ? null : const Key('home-today-goal-only'),
      goals: todayGoals,
      completed: completedToday,
      progress: progress,
      ink: ink,
      muted: muted,
      onTap: onDailyGoals,
    );

    final card = Container(
      key: const Key('home-hero-card'),
      padding: EdgeInsets.symmetric(vertical: isKidsMode ? 6 : 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stackGreeting) ...[
            greetingBlock,
            const SizedBox(height: 10),
            LingAiMascot(
              pose: _mascotPose(progress),
              size: isKidsMode ? 58 : 50,
              decorative: true,
            ),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: greetingBlock),
                const SizedBox(width: 10),
                LingAiMascot(
                  pose: _mascotPose(progress),
                  size: isKidsMode ? 72 : 62,
                  decorative: true,
                ),
              ],
            ),
          const SizedBox(height: 4),
          // Daily goal as a clear target with a flat red bar (v4 item 3).
          Semantics(
            label: onDailyGoals == null ? null : 'Daily goals',
            button: onDailyGoals == null ? null : true,
            explicitChildNodes: true,
            child: Semantics(
              key: const Key('home-goal-ring'),
              label: l.homeGoalRing((progress * 100).toInt()),
              excludeSemantics: true,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? Theme.of(context).colorScheme.surfaceContainerHigh
                      : kHomeV4Fill,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: goalDetails,
              ),
            ),
          ),
          const SizedBox(height: 4),
          // Week streak strip, always shown; days without stored entries stay
          // neutral (never invented).
          _WeeklyDotsStrip(
            key: weekState.hasWeekHistory
                ? const Key('home-weekly-dots')
                : const Key('home-week-strip'),
            days: weekState.days,
            ink: ink,
            muted: muted,
          ),
        ],
      ),
    );

    if (reduceMotion) return card;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: card.animate().fadeIn(duration: 280.ms),
    );
  }
}

class _WeeklyDotsStrip extends StatelessWidget {
  const _WeeklyDotsStrip({
    super.key,
    required this.days,
    required this.ink,
    required this.muted,
  });

  final List<({String label, bool done, bool isToday, bool stored})> days;
  final Color ink;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'This week',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final d in days)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: d.done
                          ? LingAiPalette.gold
                          : (d.isToday
                                ? (Theme.of(context).brightness == Brightness.dark
                                      ? const Color(0xFF4A302B)
                                      : LingAiPalette.redTint)
                                : (d.stored
                                      ? (Theme.of(context).brightness == Brightness.dark
                                            ? const Color(0xFF4A403B)
                                            : const Color(0xFFE4E1DF))
                                      : (Theme.of(context).brightness == Brightness.dark
                                            ? const Color(0xFF2F2926)
                                            : const Color(0xFFF3F2F1)))),
                      border: d.isToday
                          ? Border.all(color: LingAiPalette.red, width: 2)
                          : Border.all(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? const Color(0xFFD8CCC3)
                                  : LingAiPalette.mutedInk,
                              width: 1.5,
                            ),
                    ),
                    child: d.done
                        ? const Icon(
                            Icons.check_rounded,
                            size: 17,
                            color: LingAiPalette.ink,
                          )
                        : null,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    d.label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: d.isToday ? FontWeight.w800 : FontWeight.w600,
                      color: d.isToday
                          ? (Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFFF0A097)
                                : LingAiPalette.red)
                          : muted,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Daily goal as a clear target: "Today's goal: 1 of 3 lessons" with a flat
/// red progress bar, and a gold "Goal done" pill when every goal is complete.
class _TodayGoalStrip extends StatelessWidget {
  const _TodayGoalStrip({
    super.key,
    this.onTap,
    required this.goals,
    required this.completed,
    required this.progress,
    required this.ink,
    required this.muted,
  });

  final VoidCallback? onTap;
  final List<DailyGoal> goals;
  final int completed;
  final double progress;
  final Color ink;
  final Color muted;

  static String _unit(String type) => switch (type) {
    'lessons' => 'lessons',
    'quizzes' => 'quizzes',
    'games' => 'games',
    'chat_minutes' => 'chat minutes',
    'words_learned' => 'words',
    _ => type.replaceAll('_', ' '),
  };

  @override
  Widget build(BuildContext context) {
    final total = goals.length;
    final done = total > 0 && completed == total;
    String target;
    if (total == 0) {
      // No goal stored yet today: show the app's own default lesson target.
      target = '0 of 3 lessons';
    } else if (total == 1) {
      final g = goals.first;
      target =
          '${g.current.clamp(0, g.target)} of ${g.target} ${_unit(g.type)}';
    } else {
      target = '$completed of $total daily goals done';
    }
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Today's goal",
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    TextSpan(
                      text: '  ·  $target',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: muted,
                      ),
                    ),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // No XP pill: daily goals store no XP amount (v6).
            if (done) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: LingAiPalette.gold,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: LingAiPalette.ink,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'Goal done',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: LingAiPalette.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF4A403B)
                : const Color(0xFFEDE7E1),
            valueColor: AlwaysStoppedAnimation<Color>(
              done ? LingAiPalette.gold : LingAiPalette.red,
            ),
          ),
        ),
      ],
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: content,
    );
  }
}

/// Four flat shortcut tiles below the hero (Review, LingAI, Games, Search).
/// Wraps gracefully to 2x2 on narrow or high text-scale screens.
class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.isDark,
    required this.isKidsMode,
    required this.onReview,
    required this.onLingAi,
    required this.onGames,
    required this.onSearch,
  });

  final bool isDark;
  final bool isKidsMode;
  final VoidCallback onReview;
  final VoidCallback onLingAi;
  final VoidCallback onGames;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final items =
        <
          ({
            Key key,
            String label,
            IconData icon,
            Color bg,
            Color fg,
            VoidCallback onTap,
          })
        >[
          (
            key: const Key('home-quick-review'),
            label: 'Review',
            icon: Icons.style_outlined,
            bg: isDark
                ? Theme.of(context).colorScheme.surfaceContainerHigh
                : const Color(0xFFFEF8E1),
            fg: isDark
                ? Theme.of(context).colorScheme.onSurface
                : const Color(0xFF7A5A00),
            onTap: onReview,
          ),
          (
            key: const Key('home-quick-lingai'),
            label: 'LingAI',
            icon: Icons.forum_outlined,
            bg: isDark
                ? Theme.of(context).colorScheme.primaryContainer
                : const Color(0xFFFCECE9),
            fg: LingAiPalette.red,
            onTap: onLingAi,
          ),
          (
            key: const Key('home-quick-games'),
            label: 'Games',
            icon: Icons.sports_esports_outlined,
            bg: isDark
                ? Theme.of(context).colorScheme.surfaceContainerHigh
                : const Color(0xFFFDF1E6),
            fg: isDark
                ? Theme.of(context).colorScheme.onSurface
                : const Color(0xFF8A4208),
            onTap: onGames,
          ),
          (
            key: const Key('home-quick-search'),
            label: 'Search',
            icon: Icons.search_rounded,
            bg: isDark
                ? Theme.of(context).colorScheme.surfaceContainerHigh
                : const Color(0xFFF3F4F6),
            fg: isDark
                ? Theme.of(context).colorScheme.onSurface
                : const Color(0xFF374151),
            onTap: onSearch,
          ),
        ];

    final useGrid =
        MediaQuery.sizeOf(context).width < 340 ||
        MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : LingAiPalette.ink;

    Widget tile(
      ({
        Key key,
        String label,
        IconData icon,
        Color bg,
        Color fg,
        VoidCallback onTap,
      })
      item,
    ) => Material(
      color: Colors.transparent,
      child: InkWell(
        key: item.key,
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: isDark
                ? Theme.of(context).colorScheme.surfaceContainerLow
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Theme.of(context).colorScheme.outlineVariant
                  : const Color(0xFFE5E7EB),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: isKidsMode ? 42 : 36,
                height: isKidsMode ? 42 : 36,
                decoration: BoxDecoration(
                  color: item.bg,
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, color: item.fg, size: 19),
              ),
              const SizedBox(height: 6),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (useGrid) {
      return Column(
        key: const Key('home-quick-actions'),
        children: [
          Row(
            children: [
              Expanded(child: tile(items[0])),
              const SizedBox(width: 8),
              Expanded(child: tile(items[1])),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: tile(items[2])),
              const SizedBox(width: 8),
              Expanded(child: tile(items[3])),
            ],
          ),
        ],
      );
    }

    return Row(
      key: const Key('home-quick-actions'),
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(child: tile(items[i])),
          if (i < items.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

/// Solid #C7463A unit header band (flat fill, no gradient).
class _UnitHeaderBand extends StatelessWidget {
  const _UnitHeaderBand({required this.language, required this.onOverviewTap});

  final Language language;
  final VoidCallback onOverviewTap;

  @override
  Widget build(BuildContext context) {
    final percent = (_languageProgress(language) * 100).toInt();
    final level = language.level_language.trim();
    final hasCounts = language.total_count > 0;
    final nextLesson = hasCounts
        ? (language.completed + 1).clamp(1, language.total_count)
        : null;
    final eyebrow = [
      if (level.isNotEmpty) level,
      language.name,
    ].join(' · ').toUpperCase();
    // One progress measure everywhere: lessons done of total.
    final title = hasCounts
        ? 'Lesson $nextLesson of ${language.total_count}'
        : '$percent% complete';
    final doneLabel = hasCounts
        ? '${language.completed.clamp(0, language.total_count)}/${language.total_count} done'
        : null;
    return Container(
      key: const Key('home-unit-header'),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 7, 10, 7),
      decoration: BoxDecoration(
        color: LingAiPalette.red,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: Color(0xFFFFE3DF),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: MediaQuery.textScalerOf(context).scale(1) >= 1.35 ? 3 : 1,
                  overflow: MediaQuery.textScalerOf(context).scale(1) >= 1.35
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: LingAfriqFonts.display,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (doneLabel != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value:
                                language.completed.clamp(
                                  0,
                                  language.total_count,
                                ) /
                                language.total_count,
                            minHeight: 6,
                            backgroundColor: const Color(0x55FFFFFF),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              LingAiPalette.gold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        doneLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            label: 'Unit guidebook',
            button: true,
            child: Material(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onOverviewTap,
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 22,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Separate flat art tile for the Continue card & sheet (does not emit
/// LanguageArt so LanguageArt count matches Featured Languages 1:1).
class _ContinueArtTile extends StatelessWidget {
  const _ContinueArtTile({
    required this.name,
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.radius,
  });

  final String name;
  final String? imageUrl;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final asset = languageArtAsset(name);
    final pal = homeLanguageCardPalette(name);
    final url = imageUrl?.trim() ?? '';
    Widget inner;
    if (url.isNotEmpty) {
      inner = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(asset, pal),
      );
    } else {
      inner = _fallback(asset, pal);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: width, height: height, child: inner),
    );
  }

  Widget _fallback(String? asset, HomeCardPalette pal) {
    if (asset != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: const Alignment(0, 0.30),
          ),
        ],
      );
    }
    return ColoredBox(
      color: pal.bg,
      child: Center(
        child: Text(
          languageMonogram(name),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: LingAfriqFonts.display,
            fontSize: (width < height ? width : height) * 0.44,
            fontWeight: FontWeight.w900,
            color: pal.fg,
          ),
        ),
      ),
    );
  }
}

/// Dominant "up next" Continue card inspired by Memrise 2026 / Headspace / Pimsleur.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.language,
    required this.isDark,
    required this.isKidsMode,
    required this.onTap,
    required this.onCardTap,
    required this.onPractice,
  });

  final Language language;
  final bool isDark;
  final bool isKidsMode;
  final VoidCallback onTap;
  final VoidCallback onCardTap;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final progress = _languageProgress(language);
    final percent = (progress * 100).toInt();
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : const Color(0xFF1C1917);
    final cardBg = isDark
        ? Theme.of(context).colorScheme.surfaceContainerLow
        : const Color(0xFFFFFFFF);
    final borderCol = isDark
        ? Theme.of(context).colorScheme.outlineVariant
        : const Color(0xFFE5E7EB);
    return Semantics(
      container: true,
      label: l.homeContinueLabel(language.name, percent),
      child: Material(
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: borderCol),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('home-continue-card'),
          onTap: onCardTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: isKidsMode ? 160 : 148,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ContinueArtTile(
                      name: language.name,
                      imageUrl: language.background,
                      width: double.infinity,
                      height: isKidsMode ? 160 : 148,
                      radius: 0,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isKidsMode ? 16 : 14,
                  6,
                  isKidsMode ? 16 : 14,
                  isKidsMode ? 12 : 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ExcludeSemantics(
                                child: Text(
                                  l.homeContinueTitle(language.name),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: LingAfriqFonts.display,
                                    fontSize: isKidsMode ? 21 : 19,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: 44,
                            child: FilledButton.icon(
                              key: const Key('home-continue-button'),
                              onPressed: onTap,
                              style: FilledButton.styleFrom(
                                backgroundColor: LingAiPalette.red,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 21,
                              ),
                              label: Text(
                                l.continueButton,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 44,
                            child: OutlinedButton.icon(
                              key: const Key('home-continue-practice-button'),
                              onPressed: onPractice,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: isDark
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.surfaceContainerHigh
                                    : Colors.white,
                                foregroundColor: ink,
                                side: BorderSide(color: borderCol),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(
                                Icons.mic_none_rounded,
                                size: 18,
                              ),
                              label: const Text(
                                'Practice',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Honest mini progress-step path directly below Continue: derives up to 5
/// numbered lesson steps strictly from [language.total_count]/[completed],
/// or 4 milestone steps (25/50/75/100%) when lesson counts are not populated.
/// Duolingo-style lesson path directly below Continue: derives up to 5
/// lesson steps strictly from [language.total_count]/[completed], or 4
/// milestone steps (25/50/75/100%) when lesson counts are not populated.
/// Large nodes wind gently left and right, joined by thick connectors;
/// done = gold check, current = red with START, locked = grey; the mascot
/// stands beside the current node. Tapping the current node opens the lesson.
class _MiniLessonPath extends StatelessWidget {
  const _MiniLessonPath({
    required this.language,
    required this.isDark,
    required this.onCurrentTap,
  });

  final Language language;
  final bool isDark;
  final VoidCallback onCurrentTap;

  static const double _node = 64;
  static const double _currentNode = 68;
  static const double _rowH = 90;
  static const double _topPad = 0;
  static const List<double> _wave = [0, 0.62, 0.95, 0.62, 0, -0.62, -0.95];

  @override
  Widget build(BuildContext context) {
    final hasCounts = language.total_count > 0;
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : LingAiPalette.ink;
    final muted = LingAiPalette.secondaryInk(context);

    final nodes = <({String label, bool done, bool current})>[];
    if (hasCounts) {
      final total = language.total_count;
      final completed = language.completed.clamp(0, total);
      final count = total < 5 ? total : 5;
      final start = (completed - 1).clamp(0, (total - count).clamp(0, total));
      for (var i = 0; i < count; i++) {
        final idx = start + i;
        nodes.add((
          label: '${idx + 1}',
          done: idx < completed,
          current: idx == completed,
        ));
      }
      if (nodes.every((n) => !n.current) && nodes.isNotEmpty) {
        final last = nodes.last;
        nodes[nodes.length - 1] = (
          label: last.label,
          done: last.done,
          current: true,
        );
      }
    } else {
      final pct = (_languageProgress(language) * 100).toInt();
      const milestones = <int>[25, 50, 75, 100];
      var foundCurrent = false;
      for (final m in milestones) {
        final done = pct >= m;
        final current = !done && !foundCurrent;
        if (current) foundCurrent = true;
        nodes.add((label: '$m%', done: done, current: current));
      }
    }

    return Container(
      key: const Key('home-mini-path'),
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final cx = w / 2;
          final amp = (w * 0.2).clamp(40.0, 84.0);
          final centers = <Offset>[
            for (var i = 0; i < nodes.length; i++)
              Offset(
                cx + _wave[i % _wave.length] * amp,
                _topPad + _rowH * i + _rowH / 2,
              ),
          ];
          final rtl = Directionality.of(context) == TextDirection.rtl;
          double dx(double x) => rtl ? w - x : x;
          final children = <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _PathConnectorsPainter(
                  points: [for (final c in centers) Offset(dx(c.dx), c.dy)],
                  doneFlags: [for (final n in nodes) n.done],
                  track: isDark
                      ? Theme.of(context).colorScheme.surfaceContainerHigh
                      : const Color(0xFFE9E6E3),
                ),
              ),
            ),
          ];
          var currentIndex = nodes.indexWhere((n) => n.current);
          final onRightSide =
              currentIndex < 0 || centers[currentIndex].dx <= cx;
          for (var i = 0; i < nodes.length; i++) {
            final n = nodes[i];
            final size = n.current ? _currentNode : _node;
            children.add(
              Positioned(
                left: dx(centers[i].dx) - _currentNode / 2 - 8,
                top: centers[i].dy - size / 2,
                width: _currentNode + 16,
                child: Center(
                  child: _PathNodeChip(
                    label: n.label,
                    done: n.done,
                    current: n.current,
                    ink: ink,
                    muted: muted,
                    onTap: n.current ? onCurrentTap : null,
                    startOnLeft: rtl ? !onRightSide : onRightSide,
                  ),
                ),
              ),
            );
          }
          if (currentIndex >= 0) {
            final c = centers[currentIndex];
            final onRight = c.dx <= cx;
            const mascot = 84.0;
            final left = onRight
                ? c.dx + _currentNode / 2 + 18
                : c.dx - _currentNode / 2 - 18 - mascot;
            children.add(
              Positioned(
                left: rtl ? w - left - mascot : left,
                top: c.dy - mascot / 2 + 6,
                child: LingAiMascot(
                  pose: onRight
                      ? LingAiMascotPose.pointLeft
                      : LingAiMascotPose.pointRight,
                  size: mascot,
                  decorative: true,
                ),
              ),
            );
          }
          return SizedBox(
            height: _topPad + _rowH * nodes.length,
            child: Stack(clipBehavior: Clip.none, children: children),
          );
        },
      ),
    );
  }
}

class _PathConnectorsPainter extends CustomPainter {
  const _PathConnectorsPainter({
    required this.points,
    required this.doneFlags,
    required this.track,
  });

  final List<Offset> points;
  final List<bool> doneFlags;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < points.length - 1; i++) {
      final paint = Paint()
        ..color = doneFlags[i] ? LingAiPalette.gold : track
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(points[i], points[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(_PathConnectorsPainter old) =>
      old.points != points || old.doneFlags != doneFlags || old.track != track;
}

class _PathNodeChip extends StatelessWidget {
  const _PathNodeChip({
    required this.label,
    required this.done,
    required this.current,
    required this.ink,
    required this.muted,
    required this.onTap,
    this.startOnLeft = false,
  });

  final String label;
  final bool done;
  final bool current;
  final Color ink;
  final Color muted;
  final VoidCallback? onTap;

  /// START sits beside the current node, opposite the LingAI mascot.
  final bool startOnLeft;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fill = current
        ? const Color(0xFFF8DCD6)
        : (done ? LingAiPalette.gold : (dark ? const Color(0xFF4A403B) : const Color(0xFFE4E1DF)));
    final fg = current
        ? const Color(0xFF2B2320)
        : (done ? LingAiPalette.ink : (dark ? const Color(0xFFE4DCD6) : const Color(0xFF6F6964)));
    final size = current ? _MiniLessonPath._currentNode : _MiniLessonPath._node;
    // Flat "3D" lip under each node, Duolingo-style, no gradient or glow.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Current node: slim 3D lip so it sits close to the locked nodes.
    final lipDepth = current ? 3.0 : 6.0;
    final lip = current
        ? LingAiPalette.red
        : (done ? const Color(0xFFD9A927) : (isDark ? const Color(0xFF352D29) : const Color(0xFFCFCBC7)));
    final locked = !done && !current;
    final circle = Container(
      width: size,
      height: size + lipDepth,
      decoration: BoxDecoration(
        color: lip,
        borderRadius: BorderRadius.circular(size),
      ),
      padding: EdgeInsets.only(bottom: lipDepth),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          // Soft, thin accent halo instead of the old heavy white ring.
          border: current ? Border.all(color: LingAiPalette.red, width: 2) : null,
        ),
        child: Center(
          child: done
              ? Icon(Icons.check_rounded, size: 34, color: fg)
              : (locked && label.length <= 2
                    ? Icon(Icons.lock_rounded, size: 26, color: fg)
                    : Text(
                        label,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: label.length > 2 ? 15 : 24,
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      )),
        ),
      ),
    );

    // START sits centred above the current node.
    final wrapped = !current
        ? circle
        : SizedBox(
            width: size,
            height: size + lipDepth,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                circle,
                // START sits beside the current node, opposite the LingAI
                // mascot, so the two never overlap.
                Positioned(
                  left: startOnLeft ? null : size + 10,
                  right: startOnLeft ? size + 10 : null,
                  top: (size + lipDepth) / 2 - 15,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: LingAiPalette.red, width: 2),
                      ),
                      child: const Text(
                        'START',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: LingAiPalette.red,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );

    if (onTap == null) {
      return Semantics(
        label: done ? 'Lesson $label, done' : 'Lesson $label, locked',
        excludeSemantics: true,
        child: wrapped,
      );
    }
    return Semantics(
      label: 'Lesson $label, start',
      button: true,
      excludeSemantics: true,
      child: InkWell(
        key: const Key('home-path-current-node'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: wrapped,
      ),
    );
  }
}

class _PhraseOfTheDayCard extends StatefulWidget {
  const _PhraseOfTheDayCard({
    required this.greeting,
    required this.isDark,
    required this.onListen,
    this.dictionaryService,
  });

  final HomeGreetingInfo greeting;
  final bool isDark;
  final VoidCallback onListen;
  final LivingDictionaryService? dictionaryService;

  @override
  State<_PhraseOfTheDayCard> createState() => _PhraseOfTheDayCardState();
}

class _PhraseOfTheDayCardState extends State<_PhraseOfTheDayCard> {
  bool _saving = false;

  Future<void> _saveToDictionary() async {
    final langKey = widget.greeting.languageKey;
    if (langKey == null || _saving) return;
    final word = widget.greeting.word;
    if (LingAiSavedWords.isSaved(langKey, word)) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await (widget.dictionaryService ?? LivingDictionaryService()).addEntry(
        language: langKey,
        lemma: word,
        translation: widget.greeting.meaning,
        entrySource: 'home_phrase',
      );
      LingAiSavedWords.mark(langKey, word);
      messenger?.showSnackBar(
        SnackBar(content: Text('Saved "$word" to Living Dictionary')),
      );
    } catch (_) {
      messenger?.showSnackBar(
        SnackBar(content: Text('Could not save "$word" right now')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final langKey = widget.greeting.languageKey ?? '';
    final langDisplay = widget.greeting.languageDisplay ?? '';
    final ink = widget.isDark
        ? Theme.of(context).colorScheme.onSurface
        : LingAiPalette.ink;
    final muted = LingAiPalette.secondaryInk(context);
    final cardBg = widget.isDark
        ? Theme.of(context).colorScheme.surfaceContainerLow
        : const Color(0xFFFFFFFF);
    final borderCol = widget.isDark
        ? Theme.of(context).colorScheme.outlineVariant
        : const Color(0xFFE5E7EB);

    return Container(
      key: const Key('home-phrase-card'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: widget.isDark ? cardBg : kHomeV4Fill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PHRASE · ${langDisplay.toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: LingAiPalette.red,
                  ),
                ),
                const SizedBox(height: 4),
                BidiText(
                  widget.greeting.word,
                  style: TextStyle(
                    fontFamily: LingAfriqFonts.text,
                    fontFamilyFallback: LingAfriqFonts.textFallback,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: ink,
                    height: LingAfriqFonts.bodyMinHeight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.greeting.meaning,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            key: const Key('home-phrase-listen'),
            onPressed: widget.onListen,
            tooltip: 'Listen',
            style: IconButton.styleFrom(
              backgroundColor: widget.isDark
                  ? Theme.of(context).colorScheme.surfaceContainerHigh
                  : const Color(0xFFF7F8FA),
              foregroundColor: ink,
              side: BorderSide(color: borderCol),
            ),
            icon: const Icon(Icons.volume_up_rounded, size: 20),
          ),
          const SizedBox(width: 6),
          ValueListenableBuilder<Set<String>>(
            valueListenable: LingAiSavedWords.saved,
            builder: (context, _, __) {
              final saved = LingAiSavedWords.isSaved(
                langKey,
                widget.greeting.word,
              );
              return OutlinedButton.icon(
                key: const Key('home-phrase-save'),
                onPressed: (saved || _saving) ? null : _saveToDictionary,
                style: OutlinedButton.styleFrom(
                  backgroundColor: saved
                      ? const Color(0xFFFCECE9)
                      : (widget.isDark
                            ? Theme.of(context).colorScheme.surfaceContainerHigh
                            : Colors.white),
                  foregroundColor: saved ? LingAiPalette.red : ink,
                  disabledBackgroundColor: const Color(0xFFFCECE9),
                  disabledForegroundColor: LingAiPalette.red,
                  side: BorderSide(
                    color: saved
                        ? LingAiPalette.red.withValues(alpha: 0.35)
                        : borderCol,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  minimumSize: const Size(0, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(
                  saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 17,
                ),
                label: Text(
                  saved ? 'Saved' : (_saving ? '...' : 'Save'),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 2-column grid of Featured Languages as flat editorial art cards
/// (falls back to 1 column on narrow phones or large text scale).
/// Uses a single outer [LayoutBuilder] (no [IntrinsicHeight] / nested
/// [LayoutBuilder]) so layout and semantics stay clean at every size/scale.
class _FeaturedLanguagesGrid extends StatelessWidget {
  const _FeaturedLanguagesGrid({
    required this.languages,
    required this.isDark,
    required this.isKidsMode,
    required this.reduceMotion,
    required this.onLanguageTap,
  });

  final List<Language> languages;
  final bool isDark;
  final bool isKidsMode;
  final bool reduceMotion;
  final ValueChanged<Language> onLanguageTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final singleCol = screenWidth < 350 || scale >= 1.5;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : screenWidth - 32;
        final cardW = singleCol ? totalW : (totalW - 12) / 2;

        Widget buildCard(int index) {
          final lang = languages[index];
          Widget card = _LanguageArtCard(
            language: lang,
            artWidth: cardW,
            isDark: isDark,
            isKidsMode: isKidsMode,
            onTap: () => onLanguageTap(lang),
          );
          if (!reduceMotion) {
            card = card
                .animate(delay: (index * 35).ms)
                .fadeIn(duration: 260.ms)
                .slideY(begin: 0.06, duration: 260.ms);
          }
          return card;
        }

        if (singleCol) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < languages.length; i++) ...[
                buildCard(i),
                if (i < languages.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < languages.length; i += 2) {
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: buildCard(i)),
                const SizedBox(width: 12),
                if (i + 1 < languages.length)
                  Expanded(child: buildCard(i + 1))
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          );
          if (i + 2 < languages.length) rows.add(const SizedBox(height: 12));
        }
        return Column(children: rows);
      },
    );
  }
}

class _LanguageArtCard extends StatelessWidget {
  const _LanguageArtCard({
    required this.language,
    required this.artWidth,
    required this.isDark,
    required this.isKidsMode,
    required this.onTap,
  });

  final Language language;
  final double artWidth;
  final bool isDark;
  final bool isKidsMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final progress = _languageProgress(language);
    final percent = (progress * 100).toInt();
    final isLocked = !language.is_published;
    final semanticsLabel = isLocked
        ? l.homeCardLocked(language.name)
        : progress > 0
        ? l.homeCardProgress(language.name, percent)
        : l.homeCardStart(language.name);
    final cardBg = isDark
        ? Theme.of(context).colorScheme.surfaceContainerLow
        : const Color(0xFFFFFFFF);
    final borderCol = isDark
        ? Theme.of(context).colorScheme.outlineVariant
        : const Color(0xFFE5E7EB);
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : const Color(0xFF1C1917);
    final muted = isDark
        ? LingAiPalette.secondaryInk(context)
        : const Color(0xFF4F433D);
    final artHeight = isKidsMode ? 132.0 : 122.0;

    return Opacity(
      opacity: isLocked ? 0.65 : 1.0,
      child: Semantics(
        button: !isLocked,
        label: semanticsLabel,
        excludeSemantics: true,
        child: Material(
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: borderCol),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  label: l.homeFlag(language.name),
                  excludeSemantics: true,
                  child: Stack(
                    children: [
                      LanguageArt(
                        name: language.name,
                        imageUrl: language.background,
                        width: artWidth,
                        height: artHeight,
                        borderRadius: BorderRadius.zero,
                        flat: true,
                        showMotif: true,
                        monogramFontSize: 38,
                      ),
                      if (isLocked)
                        PositionedDirectional(
                          top: 8,
                          end: 8,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: LingAiPalette.ink.withValues(alpha: 0.72),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.lock_outline_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(isKidsMode ? 14 : 12),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: isKidsMode ? 90 : 82,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              language.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: LingAfriqFonts.display,
                                fontSize: isKidsMode ? 17 : 16,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            if (_nativeLine(language.name)
                                case final line?) ...[
                              const SizedBox(height: 2),
                              BidiText(
                                line,
                                key: const ValueKey('lang-native'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: LingAfriqFonts.text,
                                  fontFamilyFallback:
                                      LingAfriqFonts.textFallback,
                                  fontSize: 12,
                                  color: muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (isLocked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.surfaceContainerHigh
                                  : const Color(0xFFF1F2F4),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              l.homeComingSoon,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: muted,
                              ),
                            ),
                          )
                        else if (progress > 0) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 5,
                              backgroundColor: const Color(0xFFF1F2F4),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                LingAiPalette.red,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  l.homePercentComplete(percent),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: muted,
                                  ),
                                ),
                              ),
                              const Text(
                                'Continue',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: LingAiPalette.red,
                                ),
                              ),
                            ],
                          ),
                        ] else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  l.homeStartLearning,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: muted,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Theme.of(
                                          context,
                                        ).colorScheme.surfaceContainerHigh
                                      : const Color(0xFFF7F8FA),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: borderCol),
                                ),
                                child: Text(
                                  'Start',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Restyled Kids mode / pending guardian banner as a friendly flat labelled card.
class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.label,
    required this.reduceMotion,
    required this.background,
    required this.foreground,
    required this.chipColor,
    required this.chipIconColor,
    this.mascotPose,
  });

  final IconData icon;
  final String title;
  final String body;
  final String label;
  final bool reduceMotion;
  final Color background;
  final Color foreground;
  final Color chipColor;
  final Color chipIconColor;
  final LingAiMascotPose? mascotPose;

  @override
  Widget build(BuildContext context) {
    final banner = Semantics(
      container: true,
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: chipColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: chipIconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: TextStyle(
                      fontSize: 12,
                      color: foreground,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            if (mascotPose != null) ...[
              const SizedBox(width: 8),
              LingAiMascot(pose: mascotPose!, size: 46, decorative: true),
            ],
          ],
        ),
      ),
    );

    if (reduceMotion) return banner;
    return banner.animate().fadeIn(duration: 260.ms).slideY(begin: -0.06);
  }
}

/// "Kiswahili · Habari": the language's own name and a greeting in it.
String? _nativeLine(String name) {
  final id = languageIdentity(name);
  final parts = [
    if (id.native != null && id.native!.toLowerCase() != name.toLowerCase())
      id.native!,
    if (id.greeting != null) '“${id.greeting}”',
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
