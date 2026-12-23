import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/polie_tutor_difficulty.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_tutor_practice.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

Widget buildPolieTutorModeSurface(PolieModeSurfaceArgs a) {
  final layout = a.layout();
  final cs = Theme.of(a.context).colorScheme;
  const lessonTopics = ['Greetings', 'Pronouns', 'Tones', 'Family Terms'];
  const difficulties = ['beginner', 'intermediate', 'advanced'];
  final lesson = a.tutorLesson;
  final currentTitle = lesson?.concept.trim().isNotEmpty == true
      ? lesson!.concept
      : 'Start a lesson';

  return SingleChildScrollView(
    key: a.key,
    padding: EdgeInsets.all(layout.basePad),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        layout.errorBanner(a.modeError),
        if (a.modeError != null)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinedButton(
                onPressed: a.isBusy ? null : a.onLoadTutorLesson,
                child: const Text('Retry'),
              ),
            ),
          ),
        // Compact horizontal topic strip (replaces dark desktop sidebar on phones)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final topic in lessonTopics) ...[
                ActionChip(
                  avatar: Icon(
                    Icons.menu_book_outlined,
                    size: 16,
                    color: cs.onSurfaceVariant,
                  ),
                  label: Text(topic),
                  backgroundColor: cs.surfaceContainerLowest,
                  side: BorderSide(color: cs.outlineVariant),
                  onPressed: a.isBusy ? null : a.onLoadTutorLesson,
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Header block: title on its OWN line so it never breaks mid-word
        layout.card(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 13,
                          color: cs.onSurfaceVariant.withValues(alpha: 0.78),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'AI draft · not yet reviewed',
                          style: LingAfriqFonts.roleStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: polieTutorDifficultyDropdownValue(a.tutorDifficulty.value),
                        hint: Text('Level', style: LingAfriqFonts.roleStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                        isDense: true,
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 13,
                          color: cs.onSurface,
                          fontWeight: FontWeight.w600,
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
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  currentTitle,
                  style: TextStyle(
                    fontFamily: LingAfriqFonts.display,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                    height: 1.25,
                  ),
                ),
                if (a.tutorStreakBannerText.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    a.tutorStreakBannerText,
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 13,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        textStyle: LingAfriqFonts.roleStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      onPressed: a.isBusy ? null : a.onLoadTutorLesson,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(lesson == null ? 'Load lesson' : 'New lesson'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        textStyle: LingAfriqFonts.roleStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      onPressed: lesson == null
                          ? null
                          : () async {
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
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        textStyle: LingAfriqFonts.roleStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
        ),
        const SizedBox(height: 12),
        if (lesson == null)
          layout.card(
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const LingAiMascot(pose: LingAiMascotPose.wave, size: 88),
                  const SizedBox(height: 12),
                  Text(
                    'Ready for a short lesson?',
                    style: TextStyle(
                      fontFamily: LingAfriqFonts.display,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pick a topic above or tap New lesson to learn a phrase and practise it.',
                    textAlign: TextAlign.center,
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 14,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (a.tutorFlipped.value)
          buildPolieTutorPracticePanel(a, layout)
        else
          layout.card(
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                lesson.example.targetLang,
                                style: LingAfriqFonts.roleStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Listen',
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              onPressed: () => a.onSpeakText(
                                lesson.example.targetLang,
                                languageName: a.translationTargetLang.value,
                              ),
                              icon: Icon(
                                Icons.volume_up_outlined,
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ),
                        if (lesson.example.transliteration.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            lesson.example.transliteration,
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 13.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          lesson.example.english,
                          style: LingAfriqFonts.roleStyle(
                            fontSize: 14.5,
                            color: cs.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (lesson.memoryTip.trim().isNotEmpty &&
                      lesson.memoryTip.trim() != '-') ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 18,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              lesson.memoryTip,
                              style: LingAfriqFonts.roleStyle(
                                fontSize: 13.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      minimumSize: const Size.fromHeight(46),
                    ),
                    onPressed: () => a.tutorFlipped.value = true,
                    child: const Text('Try practice'),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
