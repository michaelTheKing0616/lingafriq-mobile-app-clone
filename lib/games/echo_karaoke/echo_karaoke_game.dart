/// Echo Karaoke round logic (P8-929).
library;

import 'dart:math';

import '../../learning/pronunciation/tone_models.dart';
import '../talking_drum/talking_drum_game.dart';
import 'song_catalog.dart';

class EchoRoundScores {
  const EchoRoundScores({
    required this.rhythm,
    required this.tone,
    required this.fluency,
    required this.practiceOnly,
  });

  final double rhythm;
  final double tone;
  final double fluency;
  final bool practiceOnly;
}

/// Target pitch contour (0–1) for the piece.
List<double> targetContourForPiece(
  EchoKaraokePiece piece,
  ToneLanguageModel model,
) {
  return drumContourFromTonePattern(piece.tonePattern, model);
}

/// Mean absolute error between two equal-length normalised contours.
double pitchAlignmentScore({
  required List<double> target,
  required List<double> learner,
}) {
  if (target.isEmpty || learner.isEmpty) return 0;
  final n = min(target.length, learner.length);
  if (n == 0) return 0;
  var sum = 0.0;
  for (var i = 0; i < n; i++) {
    sum += (target[i] - learner[i]).abs();
  }
  final mae = sum / n;
  return (1.0 - mae).clamp(0.0, 1.0);
}

/// Resample [learner] to [targetLength] by linear interpolation.
///
/// An empty learner trace stays empty. Missing points are not filled.
List<double> resampleContour(List<double> learner, int targetLength) {
  if (targetLength <= 0) return const [];
  if (learner.isEmpty) {
    return const [];
  }
  if (learner.length == targetLength) {
    return learner.map((v) => v.clamp(0.0, 1.0)).toList(growable: false);
  }
  final out = <double>[];
  for (var i = 0; i < targetLength; i++) {
    final t = targetLength == 1 ? 0.0 : i / (targetLength - 1);
    final src = t * (learner.length - 1);
    final lo = src.floor().clamp(0, learner.length - 1);
    final hi = src.ceil().clamp(0, learner.length - 1);
    final frac = src - lo;
    final v = learner[lo] * (1 - frac) + learner[hi] * frac;
    out.add(v.clamp(0.0, 1.0));
  }
  return out;
}

/// Mean learner height per syllable. Returns null when any contour is missing.
List<double>? honestLearnerHeightsFromSyllableContours(
  Iterable<List<double>> syllableContours,
) {
  final heights = <double>[];
  for (final contour in syllableContours) {
    if (contour.isEmpty) return null;
    final sum = contour.fold<double>(0, (a, b) => a + b);
    heights.add(sum / contour.length);
  }
  if (heights.isEmpty) return null;
  return heights;
}

/// Numeric Tone / Rhythm / Fluency rows are shown only for a verified scorer
/// result. Practice, unsure, and unavailable scoring stay unnumbered.
bool echoKaraokeMayShowNumericScores({
  required bool practiceNotScored,
  required bool practiceOnly,
  required bool unsure,
  required bool verifiedScorerResult,
}) {
  return verifiedScorerResult &&
      !practiceNotScored &&
      !practiceOnly &&
      !unsure;
}

/// Maps gateway scorer accuracy into rhythm / tone / fluency display buckets (AC3).
EchoRoundScores scoresFromScorerAccuracy({
  required double accuracy,
  required bool practiceOnly,
}) {
  final a = accuracy.clamp(0.0, 1.0);
  final tone = a;
  final rhythm = (a * 0.92 + 0.04).clamp(0.0, 1.0);
  final fluency = (a * 0.88 + 0.06).clamp(0.0, 1.0);
  return EchoRoundScores(
    rhythm: rhythm,
    tone: tone,
    fluency: fluency,
    practiceOnly: practiceOnly,
  );
}

/// Live amplitude is not a pitch trace. Karaoke does not invent F0 samples.
List<double> appendLivePitchSample({
  required List<double> samples,
  required double normalisedAmplitude,
  required List<double> targetAtPlayhead,
  int maxSamples = 120,
}) {
  return samples;
}

int playheadIndexForProgress({
  required double progress,
  required int syllableCount,
}) {
  if (syllableCount <= 1) return 0;
  final p = progress.clamp(0.0, 1.0);
  return (p * (syllableCount - 1)).round().clamp(0, syllableCount - 1);
}
