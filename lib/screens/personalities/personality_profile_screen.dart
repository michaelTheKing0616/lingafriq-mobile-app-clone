// Historical Persona profile: scenic portrait, era, bio, a "Lesson from
// history" card, sources, and the way into the persona conversation.

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../providers/user_provider.dart';
import '../../services/ai/historical_personality_service.dart';
import '../lesson/widgets/lq_kit.dart';
import 'persona_gallery_data.dart';
import 'personality_chat_screen.dart';
import 'personality_selection_screen.dart' show PersonaPortrait;

class PersonalityProfileScreen extends ConsumerWidget {
  const PersonalityProfileScreen({super.key, required this.personality});

  final HistoricalPersonality personality;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personality;
    final learner = ref.watch(userProvider)?.learningLanguage;
    final era = personaEraLabel(p);
    final dates = personaLifeDates(p);
    final lesson = personaLesson(p);
    final phrases = personaPhrasesFor(p, learnerLanguage: learner);
    final practiceLanguage =
        personaPracticeLanguageName(p, learnerLanguage: learner);

    return Scaffold(
      backgroundColor: LqColors.canvas,
      appBar: AppBar(
        backgroundColor: LqColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(p.name, style: lqText(18, weight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 200,
              child: PersonaPortrait(personality: p, medallionSize: 96),
            ),
          ),
          const SizedBox(height: 16),
          Text(p.name, style: lqText(26, weight: FontWeight.w800, height: 1.15)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (era.isNotEmpty)
                LqPill(text: era, color: LqColors.goldTint, icon: Icons.schedule_rounded),
              if (dates.isNotEmpty) LqPill(text: dates, color: LqColors.surface),
              if (p.country.trim().isNotEmpty)
                LqPill(
                    text: p.country.trim(),
                    color: LqColors.accentTint,
                    icon: Icons.place_outlined),
              if (p.language.trim().isNotEmpty)
                LqPill(
                    text: p.language.trim(),
                    color: LqColors.warmTint,
                    icon: Icons.translate_rounded),
            ],
          ),
          if (p.biography.trim().isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('About', style: lqText(16, weight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(p.biography.trim(), style: lqText(15, height: 1.45)),
          ],
          if (lesson.isNotEmpty) ...[
            const SizedBox(height: 18),
            PersonaLessonCard(lesson: lesson),
          ],
          if (p.achievements.length > 1) ...[
            const SizedBox(height: 18),
            Text('Key achievements', style: lqText(16, weight: FontWeight.w800)),
            const SizedBox(height: 6),
            for (final a in p.achievements.skip(1))
              if (a.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Icon(Icons.circle, size: 6, color: LqColors.warm),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(a.trim(), style: lqText(15, height: 1.35))),
                    ],
                  ),
                ),
          ],
          if (phrases.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('Practise in $practiceLanguage',
                style: lqText(16, weight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final ph in phrases)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: LqColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: LqColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(ph.text,
                          style: lqText(16, weight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(ph.meaning,
                          textAlign: TextAlign.end,
                          style: lqText(14, color: LqColors.muted)),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 18),
          Text('Sources', style: lqText(16, weight: FontWeight.w800)),
          const SizedBox(height: 6),
          if (p.hasSources)
            for (final s in p.sources)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(s, style: lqText(14, color: LqColors.muted)),
              )
          else
            Text('Sources for this persona are not listed yet.',
                style: lqText(14, color: LqColors.muted)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: LqColors.canvas,
            border: Border(top: BorderSide(color: LqColors.border)),
          ),
          child: LqButton(
            label: 'Start conversation',
            icon: Icons.forum_outlined,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PersonalityChatScreen(personality: p),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Lesson from history" card: a factual summary, labelled as a paraphrase.
class PersonaLessonCard extends StatelessWidget {
  const PersonaLessonCard({super.key, required this.lesson});
  final String lesson;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LqColors.goldTint,
        borderRadius: BorderRadius.circular(16),
        border: const BorderDirectional(
          start: BorderSide(color: LqColors.gold, width: 5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_stories_outlined,
                  size: 20, color: LqColors.ink),
              const SizedBox(width: 8),
              Text('Lesson from history',
                  style: lqText(15, weight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          Text(lesson, style: lqText(15, height: 1.4)),
          const SizedBox(height: 8),
          Text(
            'Summary in our words, based on the historical record. Not a quotation.',
            style: lqText(12, color: LqColors.muted),
          ),
        ],
      ),
    );
  }
}
