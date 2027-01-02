import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lingafriq/design/journey/journey.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/screens/ai_chat/conversation_analytics_screen.dart';
import 'package:lingafriq/screens/ai_chat/weekly_suggestion.dart';

/// Counts shared by coach insights and Progress, so both always agree.
class CoachMetrics extends StatelessWidget {
  const CoachMetrics({super.key, required this.story});
  final CoachInsightStory story;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final average = story.averageUtteranceWords;
    final locale = Localizations.maybeLocaleOf(context)?.toLanguageTag();
    final facts = [
      if (story.sessions > 0) l.revRvSpeakSessionCount(story.sessions),
      if (story.messages > 0) l.revRvSpeakMessageCount(story.messages),
      if (story.words > 0) l.revRvSpeakWordCount(story.words),
      if (average != null)
        l.f045Average(
          NumberFormat(
            '0.#',
            Intl.verifiedLocale(
              locale,
              NumberFormat.localeExists,
              onFailure: (_) => 'en',
            ),
          ).format(average),
        ),
      if (story.corrections.isNotEmpty) l.f045Fixes(story.corrections.length),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();
    return JourneyTheme(
      child: Builder(
        builder: (context) => Wrap(
          key: const Key('coach-metrics'),
          spacing: JSpace.sm,
          runSpacing: JSpace.sm,
          children: [
            for (final f in facts)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: JSpace.md,
                  vertical: JSpace.sm,
                ),
                decoration: BoxDecoration(
                  color: context.jc.surface,
                  borderRadius: JSpace.rMd,
                  border: Border.all(color: context.jc.line),
                ),
                child: Text(f, style: context.jt.label),
              ),
          ],
        ),
      ),
    );
  }
}

String _topic(AppLocalizations l, String key) => switch (key) {
  'greeting' => l.polieTopicGreetings,
  'family' => l.hubHMeFamily,
  'food' => l.polieTopicFood,
  'travel' => l.onboardingTravel,
  'shopping' => l.polieTopicShopping,
  'weather' => l.polieTopicWeather,
  'work' => l.polieTopicWork,
  _ => l.polieTopicHealth,
};

/// The single weekly suggestion, or an honest note when there is none.
class CoachWeeklyTip extends StatelessWidget {
  const CoachWeeklyTip({super.key, required this.tip, this.action});
  final WeeklySuggestion? tip;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final tip = this.tip;
    return JourneyTheme(
      child: Builder(
        builder: (context) {
          final t = context.jt;
          if (tip == null) {
            return JourneyNotice(
              key: const Key('coach-suggestion-empty'),
              title: l.f045NoTipTitle,
              body: l.f045NoTipBody,
              glyph: JourneyGlyph.chat,
              live: false,
              action: action,
            );
          }
          final (what, why) = switch (tip.kind) {
            SuggestionKind.reuseFix => (l.f045TipFix, l.f045TipFixWhy),
            SuggestionKind.longerReplies => (
              l.f045TipLonger,
              l.f045TipLongerWhy(tip.count),
            ),
            SuggestionKind.longerChats => (
              l.f045TipStay(tip.count),
              l.f045TipStayWhy,
            ),
            SuggestionKind.newTopic => (
              l.f045TipTopic(_topic(l, tip.detail)),
              l.f045TipTopicWhy,
            ),
            SuggestionKind.askBack => (l.f045TipAsk, l.f045TipAskWhy),
          };
          return JourneyPanel(
            key: const Key('coach-suggestion'),
            color: context.jc.brandSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          JourneyIcon(
                            JourneyGlyph.target,
                            color: context.jc.brand,
                          ),
                          const JGap(JSpace.sm),
                          Expanded(
                            child: Text(
                              l.f045TipTitle.toUpperCase(),
                              style: t.overline,
                            ),
                          ),
                        ],
                      ),
                      const JGap(JSpace.md),
                      Text(what, style: t.h3),
                      if (tip.kind == SuggestionKind.reuseFix) ...[
                        const JGap(JSpace.sm),
                        Text(tip.detail, style: t.target),
                      ],
                      const JGap(JSpace.sm),
                      Text(why, style: t.small),
                      const JGap(JSpace.xs),
                      Text(l.f045TipNext, style: t.caption),
                    ],
                  ),
                ),
                if (action != null) ...[const JGap(JSpace.lg), action!],
              ],
            ),
          );
        },
      ),
    );
  }
}
