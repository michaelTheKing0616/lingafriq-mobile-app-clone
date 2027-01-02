import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/journey/journey.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart' show PolieMode;
import 'package:lingafriq/screens/ai_chat/coach_insights_parts.dart';
import 'package:lingafriq/screens/ai_chat/conversation_analytics_screen.dart';
import 'package:lingafriq/screens/chat/lingchat_ai_conversation_screen.dart'
    show LearnerPolieScreen;
import 'package:lingafriq/screens/onboarding/steps/home_step.dart' show MenuRow;
import 'package:lingafriq/screens/progress/progress_dashboard_screen.dart';
import 'package:lingafriq/services/conversation_analytics_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// The latest saved chats, read the same way coach insights reads them.
final progressCoachProvider = FutureProvider.autoDispose<CoachInsightStory?>(
  retry: (_, _) => null,
  (ref) async {
    try {
      final stored = await ref
          .watch(conversationAnalyticsServiceProvider)
          .readAnyStored();
      return stored == null ? null : storyFromAnalytics(stored);
    } catch (e) {
      logger.warn('chats unreadable', tag: 'progress', error: e);
      rethrow;
    }
  },
);

/// F-045 AC3: the coach insights numbers inside Progress.
class ProgressCoachSection extends ConsumerWidget {
  const ProgressCoachSection({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, Widget page) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    if (context.mounted) ref.invalidate(progressCoachProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = l10nOf(context);
    final load = ref.watch(progressCoachProvider);
    return JourneyTheme(
      child: Builder(
        builder: (context) {
          final story = load.value;
          final List<Widget> body;
          // A reload means another account, so the old value must not show.
          if (load.isLoading && (!load.hasValue || load.isReloading)) {
            return const SizedBox.shrink();
          } else if (load.hasError) {
            body = [
              JourneyNotice(
                key: const Key('progress-coach-error'),
                body: l.f045Error,
                tone: JTone.danger,
                action: JourneyButton(
                  key: const Key('progress-coach-retry'),
                  label: l.f045Retry,
                  kind: JButtonKind.secondary,
                  onPressed: () => ref.invalidate(progressCoachProvider),
                ),
              ),
            ];
          } else if (story == null) {
            body = [
              JourneyNotice(
                key: const Key('progress-coach-empty'),
                body: l.f045Empty,
                glyph: JourneyGlyph.chat,
                live: false,
              ),
            ];
          } else {
            body = [
              if (story.languageName.trim().isNotEmpty) ...[
                Text(story.languageName, style: context.jt.small),
                const JGap(JSpace.sm),
              ],
              CoachMetrics(story: story),
              const JGap(JSpace.md),
              CoachWeeklyTip(
                tip: story.suggestion,
                action: JourneyButton(
                  key: const Key('progress-coach-chat'),
                  label: l.f045Start,
                  kind: JButtonKind.secondary,
                  onPressed: () => _open(
                    context,
                    ref,
                    const LearnerPolieScreen(
                      initialMode: PolieMode.conversation,
                    ),
                  ),
                ),
              ),
              const JGap(JSpace.sm),
              JourneyButton(
                key: const Key('progress-coach-open'),
                label: l.f045Open,
                kind: JButtonKind.quiet,
                onPressed: () => _open(
                  context,
                  ref,
                  ConversationAnalyticsScreen(language: story.languageName),
                ),
              ),
            ];
          }
          return Padding(
            padding: const EdgeInsets.only(top: JSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(l.f045Section, style: context.jt.h3),
                ),
                const JGap(JSpace.md),
                ...body,
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Way into Progress from the Me tab.
class ProgressEntry extends StatelessWidget {
  const ProgressEntry({super.key});

  @override
  Widget build(BuildContext context) => JourneyTheme(
    child: Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: JSpace.sm),
        child: MenuRow(
          key: const Key('me-progress'),
          leading: const JourneyBadge(JourneyGlyph.flag, size: JSpace.x3),
          title: l10nOf(context).f045MeTitle,
          subtitle: l10nOf(context).f045MeHint,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ProgressDashboardScreen(),
            ),
          ),
        ),
      ),
    ),
  );
}
