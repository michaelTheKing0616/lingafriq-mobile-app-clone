import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/auth_provider.dart';
import 'package:lingafriq/providers/navigation_provider.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/auth/world_class_login_screen.dart';
import 'package:lingafriq/screens/home_screen.dart';
import 'package:lingafriq/screens/onboarding/placement_quiz_screen.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/screens/profile/handle_setup_offer.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';

/// Opens the server-validated level check and waits until it closes.
Future<void> openPlacementRetake(BuildContext context, {String? language}) {
  final nav = Navigator.of(context);
  return nav.push<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/placement-quiz'),
      builder: (_) =>
          PlacementQuizScreen(language: language, onComplete: nav.maybePop),
    ),
  );
}

/// Connects onboarding v2 to the app's own screens.
JourneyExits appJourneyExits(Ref ref) => JourneyExits(
  signIn: (context) => unawaited(
    Navigator.of(context).push(
      SmoothPageRoute.platform<void>(
        child: const JourneySignInHost(child: WorldClassLoginScreen()),
      ),
    ),
  ),
  enterApp: (context) => unawaited(_enter(ref, context)),
  retake: openPlacementRetake,
  afterSignUp: (context) => offerHandleAfterSignUp(ref, context),
);

Future<void> _enter(Ref ref, BuildContext context) async {
  final nav = ref.read(navigationProvider);
  final fallback = Navigator.of(context);
  try {
    // Let the reloaded answers land before the app reads them.
    ref.read(onboardingProvider);
    await Future<void>.delayed(Duration.zero);
    final user = ref.read(userProvider);
    if (user == null || !user.emailVerified) {
      // A session restored mid-flow still has to load its user.
      await ref.read(authProvider.notifier).navigateBasedOnCondition();
      return;
    }
    unawaited(nav.navigateOffAll(const HomeScreen()));
  } catch (e) {
    logger.error('hand-off failed', tag: 'onboarding_v2', error: e);
    unawaited(
      fallback.pushAndRemoveUntil(
        SmoothPageRoute.platform<void>(child: const HomeScreen()),
        (_) => false,
      ),
    );
  }
}

/// Gives the login screen a way back to onboarding.
class JourneySignInHost extends StatelessWidget {
  const JourneySignInHost({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = JourneyTheme.of(context).colors;
    return ColoredBox(
      color: c.canvas,
      child: Column(
        children: [
          JourneyTheme(
            child: Material(
              color: c.canvas,
              child: SafeArea(
                bottom: false,
                child: JourneyTopBar(
                  backLabel: context.l.journeyBack,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
