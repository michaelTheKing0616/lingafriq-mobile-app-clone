import 'package:flutter/widgets.dart';
import 'package:lingafriq/screens/onboarding/unified_onboarding_screen.dart';
import 'package:lingafriq/screens/onboarding/v2/onboarding_journey.dart';
import 'package:lingafriq/services/journey_progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _forceV1Build = bool.fromEnvironment('ONBOARDING_V1');

/// Rollback switch for onboarding v2.
const onboardingForceV1Key = 'onboarding_force_v1';

bool useOnboardingV1(SharedPreferences prefs) =>
    _forceV1Build || prefs.get(onboardingForceV1Key) == true;

/// The first-run flow this build uses.
Widget onboardingEntry(SharedPreferences prefs) => useOnboardingV1(prefs)
    ? const UnifiedOnboardingScreen()
    : const OnboardingJourney();

/// True for a v2 learner who finished onboarding without an account.
bool hasGuestJourney(SharedPreferences prefs) =>
    !useOnboardingV1(prefs) && JourneyProgressStore(prefs).read().guest;

/// Where to go after sign-in. A guest passes through v2 so progress merges.
Widget afterSignIn(
  SharedPreferences prefs, {
  required bool seen,
  required Widget home,
}) => seen && !hasGuestJourney(prefs) ? home : onboardingEntry(prefs);
