import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/pronunciation/tone_overlay_view.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/journey_voice_service.dart';
import 'package:lingafriq/services/lens/lens_scoring_client.dart';
import 'package:lingafriq/utils/structured_logger.dart';

enum FeedbackKind {
  /// The named syllable matched.
  clear,

  /// The named syllable needs another try.
  practice,
  unsure,
  unavailable,

  /// Said aloud without a recording.
  selfReported,
}

/// Honest feedback on one syllable. It never carries a number.
class FirstWordFeedback {
  const FirstWordFeedback(this.kind, {this.syllable, this.expectedTone});
  final FeedbackKind kind;
  final String? syllable;
  final String? expectedTone;

  bool get canRetry => kind != FeedbackKind.selfReported;
}

class FirstWordFeedbackService {
  const FirstWordFeedbackService(
    this._scorer,
    this._recorder, {
    this.timeout = const Duration(seconds: 8),
  });

  /// P2-053: below this the result is treated as unsure.
  static const minCertainty = 0.6;

  final JourneyScorer _scorer;
  final JourneyRecorder _recorder;
  final Duration timeout;

  /// Audio leaves the device only for a known teen or adult.
  static bool mayUpload(AgeBand? band) =>
      band == AgeBand.teen || band == AgeBand.adult;

  /// Scores one attempt and always deletes the recording.
  Future<FirstWordFeedback> evaluate({
    required String audioPath,
    required String expectedText,
    required String language,
    required AgeBand? band,
  }) async {
    try {
      if (!mayUpload(band)) {
        return const FirstWordFeedback(FeedbackKind.unavailable);
      }
      final outcome = await _scorer
          .score(
            audioPath: audioPath,
            expectedText: expectedText,
            language: language,
          )
          .timeout(timeout);
      return interpret(outcome);
    } on TimeoutException {
      return const FirstWordFeedback(FeedbackKind.unavailable);
    } on Exception {
      return const FirstWordFeedback(FeedbackKind.unavailable);
    } finally {
      await _discard(audioPath);
    }
  }

  Future<void> _discard(String path) async {
    try {
      await _recorder.discard(path);
    } on Exception catch (error) {
      logger.warn('recording not deleted', tag: 'onboarding_v2', error: error);
    }
  }

  static FirstWordFeedback interpret(LensScoreOutcome outcome) {
    switch (outcome.phase) {
      case ToneOverlayStatus.error:
      case ToneOverlayStatus.loading:
        return const FirstWordFeedback(FeedbackKind.unavailable);
      case ToneOverlayStatus.unsure:
        return const FirstWordFeedback(FeedbackKind.unsure);
      case ToneOverlayStatus.scored:
        break;
    }
    final sure = outcome.syllables
        .where(
          (s) =>
              !s.isUnsure &&
              s.label.trim().isNotEmpty &&
              (s.confidence == null || s.confidence! >= minCertainty),
        )
        .toList();
    if (sure.isEmpty) return const FirstWordFeedback(FeedbackKind.unsure);
    final miss = sure.where((s) => s.correct == false).firstOrNull;
    final pick = miss ?? sure.first;
    final tone = pick.expectedToneLabel.trim();
    return FirstWordFeedback(
      miss == null ? FeedbackKind.clear : FeedbackKind.practice,
      syllable: pick.label.trim(),
      expectedTone: tone.isEmpty ? null : tone,
    );
  }
}

final firstWordFeedbackServiceProvider = Provider<FirstWordFeedbackService>(
  (ref) => FirstWordFeedbackService(
    ref.watch(journeyScorerProvider),
    ref.watch(journeyRecorderProvider),
  ),
);
