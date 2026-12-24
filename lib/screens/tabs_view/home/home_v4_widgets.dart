import 'package:flutter/material.dart' hide Badge;
import 'package:lingafriq/models/badge_model.dart';
import 'package:lingafriq/models/daily_challenge_model.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

/// Home v4 gamification widgets (quests, league, badges, streak nudge,
/// top-bar stats and compact quick actions). Flat fills only: white,
/// #C7463A, #EB8937 (dark ink on orange) and #F7CB46.

const Color kHomeV4Fill = Color(0xFFF6F5F4);
const Color kHomeV4Hairline = Color(0xFFECEAE8);
const Color kHomeV4Muted = Color(0xFF6B6560);

/// One tappable stat in the Duolingo-style top bar (no outline chip).
class HomeV4Stat extends StatelessWidget {
  const HomeV4Stat({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.ink,
    required this.semantics,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final Color ink;
  final String semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semantics,
      button: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 3),
              Text(
                value,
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
    );
  }
}

class HomeV4SectionTitle extends StatelessWidget {
  const HomeV4SectionTitle({
    super.key,
    required this.title,
    required this.ink,
    this.trailing,
  });

  final String title;
  final Color ink;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: kHomeV4Muted,
            ),
          ),
      ],
    );
  }
}

BoxDecoration homeV4CardDecoration(bool isDark, BuildContext context) =>
    BoxDecoration(
      color: isDark
          ? Theme.of(context).colorScheme.surfaceContainerLow
          : kHomeV4Fill,
      borderRadius: BorderRadius.circular(18),
    );

/// Daily quests (Duolingo Daily Quests): up to three saved challenges.
class HomeV4QuestsCard extends StatelessWidget {
  const HomeV4QuestsCard({
    super.key,
    required this.challenges,
    required this.isDark,
    required this.onTap,
  });

  final List<DailyChallenge> challenges;
  final bool isDark;
  final VoidCallback onTap;

  static IconData iconFor(ChallengeType type) => switch (type) {
    ChallengeType.lessonsComplete => Icons.menu_book_rounded,
    ChallengeType.xpEarned => Icons.bolt_rounded,
    ChallengeType.perfectQuiz => Icons.star_rounded,
    ChallengeType.streakMaintain => Icons.flag_rounded,
    ChallengeType.wordsLearned => Icons.translate_rounded,
    ChallengeType.gamesPlayed => Icons.sports_esports_rounded,
    ChallengeType.timeSpent => Icons.timer_outlined,
    ChallengeType.chatMessages => Icons.forum_rounded,
    ChallengeType.storyChapters => Icons.auto_stories_rounded,
    ChallengeType.culturalContent => Icons.public_rounded,
    ChallengeType.voiceRecordings => Icons.mic_rounded,
    ChallengeType.socialInteraction => Icons.groups_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : LingAiPalette.ink;
    final rows = challenges.take(3).toList();
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('home-quests-card'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: homeV4CardDecoration(isDark, context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeV4SectionTitle(
                title: 'Daily quests',
                ink: ink,
                trailing: 'Resets at midnight',
              ),
              if (rows.isEmpty) ...[
                const SizedBox(height: 6),
                const Text(
                  'Open Daily challenges to see today\'s quests.',
                  style: TextStyle(fontSize: 12.5, color: kHomeV4Muted),
                ),
              ],
              for (final c in rows) ...[
                const SizedBox(height: 10),
                _QuestRow(challenge: c, ink: ink),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestRow extends StatelessWidget {
  const _QuestRow({required this.challenge, required this.ink});

  final DailyChallenge challenge;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final c = challenge;
    final target = c.target <= 0 ? 1 : c.target;
    final progress = (c.progress / target).clamp(0.0, 1.0);
    final done = c.isCompleted || progress >= 1.0;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: done ? LingAiPalette.gold : Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            done ? Icons.check_rounded : HomeV4QuestsCard.iconFor(c.type),
            size: 20,
            color: done ? LingAiPalette.ink : LingAiPalette.red,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE4E1DF),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          done ? LingAiPalette.gold : LingAiPalette.red,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${c.progress.clamp(0, target)}/$target',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: kHomeV4Muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: c.isClaimed ? const Color(0xFFE4E1DF) : LingAiPalette.gold,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                c.isClaimed ? Icons.check_rounded : Icons.bolt_rounded,
                size: 14,
                color: LingAiPalette.ink,
              ),
              Text(
                c.isClaimed ? 'Claimed' : '+${c.xpReward} XP',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: LingAiPalette.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// League card: tier, weekly rank and days left. Caller hides it for minors
/// and when no rank or leaderboard is stored/loaded.
class HomeV4LeagueCard extends StatelessWidget {
  const HomeV4LeagueCard({
    super.key,
    required this.tierName,
    required this.rank,
    required this.promoteCount,
    required this.daysLeft,
    required this.isDark,
    required this.onTap,
  });

  final String tierName;
  final int rank;
  final int promoteCount;
  final int daysLeft;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : LingAiPalette.ink;
    final details = <String>[
      if (rank > 0) 'You are #$rank this week',
      if (promoteCount > 0) 'Top $promoteCount move up',
      daysLeft <= 0
          ? 'Ends today'
          : (daysLeft == 1 ? '1 day left' : '$daysLeft days left'),
    ];
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('home-league-card'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: homeV4CardDecoration(isDark, context),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: LingAiPalette.gold,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: LingAiPalette.ink,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$tierName League',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      details.join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: kHomeV4Muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: kHomeV4Muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Badges shelf: latest earned badges plus the next locked badge.
class HomeV4BadgesShelf extends StatelessWidget {
  const HomeV4BadgesShelf({
    super.key,
    required this.earned,
    required this.nextLocked,
    this.upcomingLocked = const [],
    required this.earnedCount,
    required this.totalCount,
    required this.isDark,
    required this.onTap,
  });

  final List<Badge> earned;
  final Badge? nextLocked;
  final List<Badge> upcomingLocked;
  final int earnedCount;
  final int totalCount;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = isDark
        ? Theme.of(context).colorScheme.onSurface
        : LingAiPalette.ink;
    Widget tile(Badge b, {required bool locked}) => SizedBox(
      width: 72,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: locked ? const Color(0xFFE4E1DF) : LingAiPalette.gold,
              shape: BoxShape.circle,
            ),
            child: Icon(
              locked ? Icons.lock_rounded : Icons.workspace_premium_rounded,
              size: 26,
              color: locked ? kHomeV4Muted : LingAiPalette.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            b.name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: locked ? kHomeV4Muted : ink,
            ),
          ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('home-badges-shelf'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: homeV4CardDecoration(isDark, context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeV4SectionTitle(
                title: 'Badges',
                ink: ink,
                trailing: '$earnedCount of $totalCount earned',
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final b in earned) ...[
                      tile(b, locked: false),
                      const SizedBox(width: 6),
                    ],
                    for (final b
                        in (upcomingLocked.isNotEmpty
                            ? upcomingLocked
                            : [if (nextLocked != null) nextLocked!])) ...[
                      tile(b, locked: true),
                      const SizedBox(width: 6),
                    ],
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

/// Evening streak-at-risk nudge, or a calm milestone celebration card.
class HomeV4StreakCard extends StatelessWidget {
  const HomeV4StreakCard({
    super.key,
    required this.title,
    required this.body,
    required this.celebration,
    required this.onTap,
  });

  final String title;
  final String body;
  final bool celebration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key(celebration ? 'home-streak-milestone' : 'home-streak-risk'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 9, 12, 9),
          decoration: BoxDecoration(
            color: celebration
                ? LingAiPalette.goldTint
                : LingAiPalette.warmTint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: celebration
                      ? LingAiPalette.gold
                      : LingAiPalette.orange,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  celebration
                      ? Icons.workspace_premium_rounded
                      : Icons.local_fire_department_rounded,
                  color: LingAiPalette.ink,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: LingAiPalette.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: const TextStyle(
                        fontSize: 12,
                        color: LingAiPalette.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: LingAiPalette.ink),
            ],
          ),
        ),
      ),
    );
  }
}
