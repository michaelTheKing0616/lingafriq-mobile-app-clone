import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/passport/passport_service.dart';
import 'package:lingafriq/services/voice/audio_recording_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// Hard stop H2: no Passport credentials before real content and scoring.
/// Off unless the build sets ENABLE_PASSPORT=true.
const passportEnabledByDefault = bool.fromEnvironment('ENABLE_PASSPORT');

const _checkLimit = Duration(seconds: 15);

final passportEnabledProvider = Provider<bool>(
  (ref) => passportEnabledByDefault,
);

final passportServiceProvider = Provider<PassportService>(
  (ref) => PassportService(),
);

enum PassportAvailability { open, closed, unknown }

/// Open only when the client flag is on and the server confirms that
/// Passport's prerequisites are met.
final passportAvailabilityProvider =
    FutureProvider.autoDispose<PassportAvailability>(retry: (_, _) => null, (
      ref,
    ) async {
      if (!ref.watch(passportEnabledProvider)) {
        return PassportAvailability.closed;
      }
      ref.watch(userProvider.select((u) => u?.id));
      try {
        final portfolio = await ref
            .watch(passportServiceProvider)
            .fetchPortfolio()
            .timeout(_checkLimit);
        return portfolio.prereqBlocked
            ? PassportAvailability.closed
            : PassportAvailability.open;
      } catch (e) {
        logger.warn('availability unknown', tag: 'passport', error: e);
        return PassportAvailability.unknown;
      }
    });

/// The settled answer in [load], or null while it is being checked.
PassportAvailability? settledAvailability(
  AsyncValue<PassportAvailability> load,
) {
  if (load.isLoading) return null;
  return load.hasError ? PassportAvailability.unknown : load.value;
}

/// Microphone and clock used by the speaking test.
class PassportRecorder {
  PassportRecorder();

  late final _audio = AudioRecordingService();

  bool get isRecording => _audio.isRecording;
  Future<String?> start() => _audio.startRecording();
  Future<String?> stop() => _audio.stopRecording();
  DateTime now() => DateTime.now();
}

final passportRecorderProvider = Provider<PassportRecorder>(
  (ref) => PassportRecorder(),
);

/// True when the server explicitly says it was not sure of a score.
bool passportUnsure(Map<String, dynamic> reply) =>
    reply['unsure'] == true ||
    reply['status'] == 'unsure' ||
    reply['level'] == 'unsure';

/// A full page that ends the Passport flow without a credential.
class PassportStop extends StatelessWidget {
  const PassportStop({
    super.key,
    required this.glyph,
    required this.title,
    required this.body,
    this.onRetry,
  });

  final JourneyGlyph glyph;
  final String title;
  final String body;
  final VoidCallback? onRetry;

  /// Passport cannot be offered.
  static Widget unavailable(
    BuildContext context, {
    Key? key,
    VoidCallback? onRetry,
  }) {
    final l = l10nOf(context);
    return PassportStop(
      key: key,
      glyph: JourneyGlyph.clock,
      title: l.f033OffTitle,
      body: onRetry == null ? l.f033OffBody : l.f033OffUnknownBody,
      onRetry: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    void leave() => Navigator.of(context).maybePop();
    return JourneyFrame(
      child: JourneyPage(
        topBar: JourneyTopBar(backLabel: l.journeyBack, onBack: leave),
        actions: [
          if (onRetry != null)
            JourneyButton(
              key: const Key('passport-retry'),
              label: l.f033Retry,
              onPressed: onRetry,
            ),
          JourneyButton(
            key: const Key('passport-back'),
            label: l.f033Back,
            kind: onRetry == null ? JButtonKind.primary : JButtonKind.quiet,
            onPressed: leave,
          ),
        ],
        children: [JourneyEmpty(glyph: glyph, title: title, body: body)],
      ),
    );
  }
}

/// Builds [child], a credential, only while Passport is open.
class PassportCredentialGate extends ConsumerWidget {
  const PassportCredentialGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = l10nOf(context);
    return switch (settledAvailability(
      ref.watch(passportAvailabilityProvider),
    )) {
      PassportAvailability.open => child,
      PassportAvailability.closed => PassportStop.unavailable(
        context,
        key: const Key('passport-unavailable'),
      ),
      PassportAvailability.unknown => PassportStop.unavailable(
        context,
        key: const Key('passport-unavailable'),
        onRetry: () => ref.invalidate(passportAvailabilityProvider),
      ),
      null => JourneyFrame(
        child: JourneyPage(
          key: const Key('passport-loading'),
          topBar: JourneyTopBar(
            backLabel: l.journeyBack,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          children: [JourneySkeleton(semanticLabel: l.f033Checking)],
        ),
      ),
    };
  }
}
