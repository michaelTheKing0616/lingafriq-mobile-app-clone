import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/screens/onboarding/placement_test_screen.dart';

/// Learn retake entry. Uses the same honest placement flow as onboarding.
/// Does not invent a score or claim Path moved without a server result.
class PlacementQuizScreen extends HookConsumerWidget {
  final VoidCallback onComplete;
  final PlacementItemLoader? loadItems;
  final PlacementConnectivityCheck? hasInternet;
  final PlacementResultSubmit? submitResults;

  const PlacementQuizScreen({
    super.key,
    required this.onComplete,
    this.loadItems,
    this.hasInternet,
    this.submitResults,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final languageCode =
        (onboarding.selectedLanguage ?? 'swahili').toLowerCase();

    return PlacementTestScreen(
      language: languageCode,
      isRetake: true,
      loadItems: loadItems,
      hasInternet: hasInternet,
      submitResults: submitResults,
      onFinished: (outcome) {
        if (outcome.beginnerSkip) {
          onComplete();
          return;
        }
        if (outcome.serverValidated &&
            outcome.level != null &&
            outcome.level != 'unsure') {
          final notifier = ref.read(onboardingProvider.notifier);
          notifier.updatePlacementTest({
            'completed': true,
            'level': outcome.level,
            'server_validated': true,
            'beginner_skip': false,
          });
        }
        onComplete();
      },
    );
  }
}
