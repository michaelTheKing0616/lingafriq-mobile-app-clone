import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/history_quiz/screens/history_quiz_sections_screen.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/widgets/african_loading_overlay.dart';

import '../../../detail_types/correction_screen.dart';
import '../../../detail_types/quiz_screen.dart';
import '../../../language_quiz/screens/language_quiz_sections_screen.dart';
import '../../../models/quiz_model.dart';
import '../../../models/word_correction_model.dart';
import '../../../providers/dialog_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../../random_quiz/models/random_quiz_lesson_model.dart';
import '../../../utils/api.dart';
import '../../../utils/constants.dart';
import '../../../widgets/greegins_builder.dart';
import '../../../widgets/responsive_safe_area.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

class TakeQuizScreen extends ConsumerWidget {
  final Language language;
  const TakeQuizScreen({
    super.key,
    required this.language,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Removed LoadingOverlayPro - using AfricanLoadingOverlay instead
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: LqColors.canvas,
              border: Border(bottom: BorderSide(color: LqColors.border)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BackButton(color: LqColors.ink),
                // PointsAndProfileImageBuilder(size: Size(0.1.sh, 0.1.sh)),
                GreetingsBuilder(
                  greetingTitle: '',
                  pageTitle: l10nOf(context).shellTakeQuiz,
                )
              ],
              ),
            ),
          ),
          Stack(
            children: [
              IgnorePointer(
                ignoring: true,
                child: Image.asset(
                  Images.languaeDetailBackground,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              ResponsiveSafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Padding(
                            padding: EdgeInsets.all(16.0.sp),
                            child: Stack(
                              children: [
                                IgnorePointer(
                                  ignoring: true,
                                  child: Image.asset(Images.map)
                                      .offset(offset: Offset(0, -12.sp)),
                                ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 0,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.sp,
                                      vertical: 8.sp,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.35),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                                    ),
                                    child: Text(
                                      l10nOf(context).shellChooseAQuizType,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: constraints.maxWidth * 0.12,
                                  top: constraints.maxHeight * 0.075,
                                  child: _RandomTextBuilder(
                                    onTap: () => _loadRandomQuiz(context, ref),
                                  ).animate(effects: kGradientTextEffects),
                                ),
                                Positioned(
                                  left: constraints.maxWidth * 0.365,
                                  top:
                                      constraints.maxHeight * (context.isSmall ? 0.315 : 0.265),
                                  child: _LanguageTextBuilder(
                                    onTap: () {
                                      ref.read(navigationProvider).navigateTo(
                                            LanguageQuizSectionsListScreen(language: language),
                                          );
                                    },
                                  ).animate(effects: kGradientTextEffects),
                                ),
                                Positioned(
                                  left: constraints.maxWidth * (context.isSmall ? 0.45 : 0.425),
                                  top:
                                      constraints.maxHeight * (context.isSmall ? 0.6 : 0.475),
                                  child: _HistoryTextBuilder(
                                    size: Size(18.sp, 18.sp),
                                    onTap: () {
                                      ref.read(navigationProvider).navigateTo(
                                            HistoryQuizSectionsListScreen(language: language),
                                          );
                                    },
                                  ).animate(effects: kGradientTextEffects),
                                ),
                              ],
                            ),
                          );
                        },
                      ).px16(),
                    ),
                    20.heightBox,
                  ],
                ),
              ),
            ],
          ).expand(),
        ],
      ),
    );
  }

  /// Load random quizzes with beautiful African loading overlay
  Future<void> _loadRandomQuiz(BuildContext context, WidgetRef ref) async {
    HapticFeedback.lightImpact();
    
    try {
      // Use African loading overlay for a beautiful, cultural experience
      final randomQuizes = await showAfricanLoading<List<RandomQuizLessonModel>>(
        context: context,
        ref: ref,
        message: l10nOf(context).shellLoadingQuizzesForValue(language.name),
        operation: () async {
          // Add timeout to prevent endless loading
          return await ref
              .read(apiProvider.notifier)
              .getRandomQuizLessons(language.id)
              .timeout(
                const Duration(seconds: 30),
                onTimeout: () {
                  throw TimeoutException(
                    'Quiz loading timed out. Please check your connection.',
                  );
                },
              );
        },
      );

      if (!context.mounted) return;

      if (randomQuizes == null || randomQuizes.isEmpty) {
        ref.read(dialogProvider(l10nOf(context).shellWeReWorkingToAddRandom(language.name)))
            .showSuccessSnackBar();
        return;
      }

      // Open one random quiz per tap. This avoids the perceived "restart loop"
      // where the user keeps getting thrown into another quiz automatically.
      final random = Random();
      final quiz = randomQuizes[random.nextInt(randomQuizes.length)];
      await openQuizDetail(quiz, ref);
      
    } on TimeoutException catch (e) {
      if (!context.mounted) return;
      _showErrorSnackbar(context, ref, e.message ?? l10nOf(context).shellConnectionTimedOut52c8);
    } catch (e) {
      if (!context.mounted) return;
      _showErrorSnackbar(context, ref, l10nOf(context).shellFailedToLoadQuizzesPleaseTry);
      if (kDebugMode) debugPrint('Quiz loading error: $e');
    }
  }

  void _showErrorSnackbar(BuildContext context, WidgetRef ref, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Theme.of(context).colorScheme.onError),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: l10nOf(context).shellRetry,
          textColor: Theme.of(context).colorScheme.onError,
          onPressed: () => _loadRandomQuiz(context, ref),
        ),
      ),
    );
  }

  Future<bool?> openQuizDetail(RandomQuizLessonModel randomQuiz, WidgetRef ref) async {
    if (randomQuiz.isQuiz) {
      return openChoiceQuizScreen(randomQuiz, ref);
    } else if (randomQuiz.isWordQuiz) {
      return openWordQuizScreen(randomQuiz, ref);
    } else {
      await ref.read(dialogProvider("")).showPlatformDialogue(
            title: "Unhandled",
            content: Text(randomQuiz.toString()),
          );
      return false;
    }
  }

  Future<bool?> openChoiceQuizScreen(RandomQuizLessonModel randomQuiz, WidgetRef ref) async {
    try {
      final questions = [randomQuiz.otherData['question']];
      final quiz = questions.map((e) {
        final question = e['question'] as String;
        final choices = randomQuiz.otherData["choices"] as List;
        return QuizModel.fromChoice(
          system: 'random_quiz',
          id: '${randomQuiz.id}',
          prompt: question,
          score: randomQuiz.score / questions.length,
          choices: choices,
          hint: e is Map ? e['add_hint'] as String? : null,
          funFact: e is Map ? e['fun_fact'] as String? : null,
        );
      }).whereType<QuizModel>().toList();
      if (quiz.isEmpty) return false;
      final result = await ref.read(navigationProvider).navigateTo(QuizScreen(
            title: randomQuiz.title,
            quiz: quiz,
            isTakeQuiz: true,
            endpointToHit: Api.completeRandomInstantQuiz(language.id, randomQuiz.id),
          ));
      "$result".log("openChoiceQuizScreen");
      return result;
    } catch (e) {
      ref.read(dialogProvider(e)).showExceptionDialog();
      if (kDebugMode) rethrow;
      return false;
    }
  }

  Future<bool?> openWordQuizScreen(RandomQuizLessonModel randomQuiz, WidgetRef ref) async {
    try {
      // final questions = randomQuiz.otherData['word_question'] as List;
      final question = randomQuiz.otherData; // (questions.first as List).first;
      final bank = QuizModel.sentenceItem(
        system: 'random_quiz',
        id: '${randomQuiz.id}',
        prompt: question['text'] as String,
      );
      if (bank == null) return false;
      final text = bank.stimulusText!;
      final brackets = <String>[];
      // final bracketsIncluded = <String>[];
      final regex = RegExp(r'\[(.*?)\]');
      text.splitMapJoin(regex, onMatch: (match) {
        brackets.add(match[1].toString());
        // bracketsIncluded.add(match[0].toString());
        return '';
      });
      final splittedTextOnBrackets = text.split(regex);
      final englishChoices = brackets.map((e) => e.split("/").last.trim()).toList();
      final choiceQuestions = brackets.map((e) => e.split("/").first.trim()).toList();
      final wordCorrections = choiceQuestions.asMap().entries.map((e) {
        final index = e.key;
        final value = e.value;
        final shuffleableChoicesList = List<String>.from(englishChoices);
        shuffleableChoicesList.shuffle();
        return WordCorrectionModel(
          choices: shuffleableChoicesList,
          answer: englishChoices.elementAt(index),
          question: value,
          description: l10nEn().shellValuea1d1(splittedTextOnBrackets[index]),
        );
      }).toList();

      final result = await ref.read(navigationProvider).navigateTo(
            CorrectionScreen(
              title: randomQuiz.title,
              score: randomQuiz.score,
              wordCorrections: wordCorrections,
              isTakeQuiz: true,
              endpointToHit: Api.completeRandomWordQuiz(language.id, randomQuiz.id),
            ),
          );
      "$result".log("openWordQuizScreen");
      return result;
    } catch (e) {
      ref.read(dialogProvider(e)).showExceptionDialog();
      if (kDebugMode) rethrow;
      return false;
    }
  }
}

class _RandomTextBuilder extends StatelessWidget {
  final VoidCallback onTap;
  const _RandomTextBuilder({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _QuizTypeChip(
      label: 'Random',
      icon: Icons.shuffle_rounded,
      onTap: onTap,
    );
  }
}

class _LanguageTextBuilder extends StatelessWidget {
  final VoidCallback onTap;

  const _LanguageTextBuilder({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _QuizTypeChip(
      label: 'Language',
      icon: Icons.translate_rounded,
      onTap: onTap,
    );
  }
}

class _HistoryTextBuilder extends StatelessWidget {
  final VoidCallback onTap;

  final Size? size;
  const _HistoryTextBuilder({
    this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _QuizTypeChip(
      label: 'History',
      icon: Icons.history_edu_rounded,
      onTap: onTap,
      fontSize: size?.width != null ? (size!.width * 0.65) : null,
    );
  }
}

class _QuizTypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final double? fontSize;

  const _QuizTypeChip({
    required this.label,
    required this.icon,
    required this.onTap,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 7.sp),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14.sp, color: Colors.white),
              SizedBox(width: 5.sp),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                  fontSize: fontSize ?? 12.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
