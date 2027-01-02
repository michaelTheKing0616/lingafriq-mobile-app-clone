import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/screens/onboarding/placement_test_screen.dart';
import 'package:lingafriq/services/journey_progress_store.dart';

/// Trimmed onboarding language for placement retake, or null when missing or blank.
/// Does not invent swahili.
String? placementQuizOnboardingLanguage(String? raw) {
  final String? honest = honestLearnerLanguage(raw);
  if (honest == null) return null;
  return honest.toLowerCase();
}

/// Learn retake entry. Uses the same honest placement flow as onboarding.
/// Does not invent a score or claim Path moved without a server result.
/// A missing onboarding language stays unlabeled unless a stored learner
/// language exists. Does not invent swahili.
class PlacementQuizScreen extends HookConsumerWidget {
  final VoidCallback onComplete;
  final PlacementItemLoader? loadItems;
  final PlacementConnectivityCheck? hasInternet;
  final PlacementResultSubmit? submitResults;

  /// Test seam. Production uses [resolveNamedRouteStoredLearnerLanguage].
  final Future<String?> Function()? loadStoredLanguage;

  /// Language of the path the retake was opened from.
  final String? language;

  const PlacementQuizScreen({
    super.key,
    required this.onComplete,
    this.loadItems,
    this.hasInternet,
    this.submitResults,
    this.loadStoredLanguage,
    this.language,
  });

  Widget _retakeForLanguage(WidgetRef ref, String languageCode) {
    return PlacementTestScreen(
      language: languageCode,
      isRetake: true,
      loadItems: loadItems,
      hasInternet: hasInternet,
      submitResults: submitResults,
      onContinue: onComplete,
      onFinished: (outcome) {
        if (outcome.beginnerSkip) return;
        if (outcome.serverValidated &&
            outcome.level != null &&
            outcome.level != 'unsure') {
          unawaited(
            JourneyProgressStore.noteValidatedLevel(
              outcome.level!,
              languageCode,
            ),
          );
          final notifier = ref.read(onboardingProvider.notifier);
          notifier.updatePlacementTest({
            'completed': true,
            'level': outcome.level,
            'server_validated': true,
            'beginner_skip': false,
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final String? onboardingLanguage = placementQuizOnboardingLanguage(
      language ?? onboarding.selectedLanguage,
    );
    if (onboardingLanguage != null) {
      return _retakeForLanguage(ref, onboardingLanguage);
    }

    return NamedRouteStoredLanguageGate(
      loadLanguage: loadStoredLanguage,
      builder: (String language) {
        final String? storedLanguage = placementQuizOnboardingLanguage(language);
        if (storedLanguage == null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10nOf(context).commonStateUnavailable,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return _retakeForLanguage(ref, storedLanguage);
      },
    );
  }
}
