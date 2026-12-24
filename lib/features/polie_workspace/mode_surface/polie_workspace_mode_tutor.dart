import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_tutor_practice.dart';
import 'package:lingafriq/features/polie_workspace/polie_tutor_difficulty.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

Widget buildPolieTutorModeSurface(PolieModeSurfaceArgs a) {
  final layout = a.layout();
  final cs = Theme.of(a.context).colorScheme;
  const lessonTopics = ['Greetings', 'Pronouns', 'Tones', 'Family Terms'];
  const difficulties = ['beginner', 'intermediate', 'advanced'];
  final lesson = a.tutorLesson;
  final currentTitle = lesson?.concept.trim().isNotEmpty == true
      ? lesson!.concept
      : 'Ready for a short lesson?';

  Widget levelPicker() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: LingAiPalette.canvasBg(a.context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LingAiPalette.hairline(a.context)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: polieTutorDifficultyDropdownValue(a.tutorDifficulty.value),
            hint: Text(
              'Level',
              style: LingAfriqFonts.roleStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: LingAiPalette.secondaryInk(a.context),
              ),
            ),
            isDense: true,
            style: LingAfriqFonts.roleStyle(
              fontSize: 12.5,
              color: cs.onSurface,
              fontWeight: FontWeight.w700,
            ),
            items: [
              for (final d in difficulties)
                DropdownMenuItem(
                  value: d,
                  child: Text(d),
                ),
            ],
            onChanged: (v) {
              if (v != null) a.tutorDifficulty.value = v;
            },
          ),
        ),
      );

  return SingleChildScrollView(
    key: a.key,
    padding: EdgeInsets.fromLTRB(layout.basePad, 12, layout.basePad, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        layout.errorBanner(a.modeError),
        if (a.modeError != null)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinedButton.icon(
                onPressed: a.isBusy ? null : a.onLoadTutorLesson,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Retry'),
              ),
            ),
          ),
        if (a.modeError != null) const SizedBox(height: 8),
        // Topic rail
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final topic in lessonTopics) ...[
                ActionChip(
                  avatar: Icon(
                    Icons.menu_book_outlined,
                    size: 16,
                    color: cs.primary,
                  ),
                  label: Text(
                    topic,
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  backgroundColor: LingAiPalette.cardBg(a.context),
                  side: BorderSide(color: LingAiPalette.hairline(a.context)),
                  onPressed: a.isBusy ? null : a.onLoadTutorLesson,
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (lesson == null)
          // Single cohesive empty-state hero card (no duplicate stacked cards)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: LingAiPalette.cardBg(a.context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: LingAiPalette.hairline(a.context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const LingAiPillBadge(
                      label: 'AI draft · not yet reviewed',
                      icon: Icons.info_outline_rounded,
                    ),
                    const Spacer(),
                    levelPicker(),
                  ],
                ),
                const SizedBox(height: 18),
                LingAiGreetingHeading(
                  language: a.translationTargetLang.value,
                  fallback: 'Ready for a short lesson?',
                  pose: LingAiMascotPose.determined,
                  mascotSize: 108,
                  subtitle:
                      'Pick a topic above or load a 5-minute guided lesson to practice with instant feedback.',
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: a.isBusy ? null : a.onLoadTutorLesson,
                  icon: const Icon(Icons.play_arrow_rounded, size: 20),
                  label: Text(
                    a.isBusy ? 'Loading…' : 'Load lesson',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    side: BorderSide(color: LingAiPalette.hairline(a.context)),
                    foregroundColor: cs.onSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  onPressed: a.onOpenTutorSavedCards,
                  icon: Icon(Icons.bookmarks_outlined, size: 17, color: cs.primary),
                  label: const Text(
                    'Saved cards',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )
        else ...[
          // Active lesson header card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LingAiPalette.cardBg(a.context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: LingAiPalette.hairline(a.context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const LingAiPillBadge(
                      label: 'AI draft · not yet reviewed',
                      icon: Icons.info_outline_rounded,
                    ),
                    const Spacer(),
                    levelPicker(),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  currentTitle,
                  style: TextStyle(
                    fontFamily: LingAfriqFonts.display,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                    height: 1.2,
                  ),
                ),
                if (a.tutorStreakBannerText.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    a.tutorStreakBannerText,
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 13,
                      color: LingAiPalette.secondaryInk(a.context),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: a.isBusy ? null : a.onLoadTutorLesson,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('New lesson'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        side: BorderSide(color: LingAiPalette.hairline(a.context)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () async {
                        await a.onSaveTutorCard();
                        try {
                          final ex = lesson.example.targetLang.trim();
                          if (ex.isNotEmpty) {
                            await LivingDictionaryService().addEntry(
                              language: a.translationTargetLang.value,
                              lemma: ex,
                              translation: lesson.example.english.trim(),
                              context: lesson.concept.trim(),
                              entrySource: 'tutor',
                              reviewStatus: 'unreviewed',
                            );
                          }
                        } catch (_) {}
                      },
                      icon: Icon(
                        a.tutorIsCurrentSaved.value
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_add_outlined,
                        size: 18,
                      ),
                      label: Text(
                        a.tutorIsCurrentSaved.value ? 'Saved' : 'Save',
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: a.onOpenTutorSavedCards,
                      icon: const Icon(Icons.bookmarks_outlined, size: 16),
                      label: const Text('Saved cards'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (a.tutorFlipped.value)
            buildPolieTutorPracticePanel(a, layout)
          else
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: LingAiPalette.cardBg(a.context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: LingAiPalette.hairline(a.context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LingAiMicroLabel('Lesson note'),
                  const SizedBox(height: 8),
                  Text(
                    lesson.explanation,
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 15,
                      color: cs.onSurface,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: LingAiPalette.tintWarm(a.context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: LingAiPalette.warmBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                lesson.example.targetLang,
                                style: lingAiTargetStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                  height: 1.25,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Listen',
                              constraints: const BoxConstraints(
                                minWidth: 42,
                                minHeight: 42,
                              ),
                              onPressed: () => a.onSpeakText(
                                lesson.example.targetLang,
                                languageName: a.translationTargetLang.value,
                              ),
                              icon: Icon(Icons.volume_up_outlined, color: cs.primary),
                            ),
                          ],
                        ),
                        if (lesson.example.transliteration.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            lesson.example.transliteration,
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 13.5,
                              color: LingAiPalette.secondaryInk(a.context),
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          lesson.example.english,
                          style: LingAfriqFonts.roleStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: () => a.tutorFlipped.value = true,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text(
                      'Practice now',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    ),
  );
}
