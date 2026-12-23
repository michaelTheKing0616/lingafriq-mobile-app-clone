import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _screenPath = 'lib/screens/tutor/tutor_pronunciation_mode_screen.dart';

void main() {
  test('shadowing coach retry button says Retry, not Try again', () {
    final String source = File(_screenPath).readAsStringSync();

    expect(
      source,
      contains(_ShadowingCoachPanel.retryNoiseCopy),
      reason: 'noise explanation copy stays unchanged',
    );
    expect(
      source,
      contains(_ShadowingCoachPanel.unsureCopy),
      reason: 'unsure explanation copy stays unchanged',
    );
    expect(source, contains('static const retryLabel = \'Retry\';'));
    expect(
      RegExp(
        r'class _ShadowingCoachPanel[\s\S]*?retryLabel[\s\S]*?key: const ValueKey\(retryNoiseKey\)',
      ).hasMatch(source),
      isTrue,
      reason: 'retry prompt button must use Retry label',
    );
    expect(
      RegExp(
        "class _ShadowingCoachPanel[\\s\\S]*?child: Text\\(\\s*'Try again'",
      ).hasMatch(source),
      isFalse,
      reason: 'retry prompt button must not say Try again',
    );
  });
}

/// Mirrors [_ShadowingCoachPanel] copy constants for source-contract checks.
abstract final class _ShadowingCoachPanel {
  static const retryNoiseCopy =
      'Background noise may have affected scoring. Try again in a quieter place.';
  static const unsureCopy =
      'We could not score this clearly. No score is shown — please try again.';
}