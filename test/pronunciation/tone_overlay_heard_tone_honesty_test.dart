import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/pronunciation/tone_overlay_view.dart';

SyllableToneOverlayRow _incorrectRow({
  String? toneLabel,
  String expectedToneLabel = 'M',
  String label = 'a',
}) {
  return SyllableToneOverlayRow(
    label: label,
    expectedToneLabel: expectedToneLabel,
    toneLabel: toneLabel,
    correct: false,
    nativeContour: const [2, 3],
    learnerContour: const [1, 2],
  );
}

void _expectHeardToneUnlabeled(String summary) {
  expect(summary.toLowerCase(), isNot(contains('unknown')));
  expect(summary, isNot(contains('heard')));
}

void main() {
  test('missing heard tone stays unlabeled in the accessibility summary', () {
    final summary = buildToneOverlayAccessibilitySummary([
      _incorrectRow(),
    ]);

    expect(summary, 'a: incorrect, expected M');
    _expectHeardToneUnlabeled(summary);
  });

  test('null heard tone stays unlabeled in the accessibility summary', () {
    final summary = buildToneOverlayAccessibilitySummary([
      _incorrectRow(toneLabel: null),
    ]);

    expect(summary, 'a: incorrect, expected M');
    _expectHeardToneUnlabeled(summary);
  });

  test('blank heard tone stays unlabeled in the accessibility summary', () {
    for (final blank in <String>['', '   ', '\t']) {
      final summary = buildToneOverlayAccessibilitySummary([
        _incorrectRow(toneLabel: blank),
      ]);

      expect(summary, 'a: incorrect, expected M');
      _expectHeardToneUnlabeled(summary);
    }
  });

  test('stored heard tone label still appears in the accessibility summary', () {
    final summary = buildToneOverlayAccessibilitySummary([
      _incorrectRow(toneLabel: 'L'),
    ]);

    expect(summary, 'a: incorrect, expected M, heard L');
  });

  test('correct and unsure rows keep their existing honest copy', () {
    final summary = buildToneOverlayAccessibilitySummary([
      const SyllableToneOverlayRow(
        label: 'ọ',
        expectedToneLabel: 'H',
        toneLabel: 'H',
        correct: true,
        nativeContour: [1],
        learnerContour: [1.1],
      ),
      const SyllableToneOverlayRow(
        label: 'kọ',
        expectedToneLabel: 'L',
        correct: null,
        reason: 'unsure',
        nativeContour: [0],
        learnerContour: [0],
      ),
    ]);

    expect(summary, contains('ọ: correct, expected H'));
    expect(summary, contains('kọ: Tone unclear for this syllable.'));
    expect(summary.toLowerCase(), isNot(contains('unknown')));
  });

  testWidgets(
    'ToneOverlayView does not speak a missing heard tone as unknown',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ToneOverlayView(
              status: ToneOverlayStatus.scored,
              syllables: [_incorrectRow()],
            ),
          ),
        ),
      );

      expect(
        find.bySemanticsLabel('a: incorrect, expected M'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('unknown', caseSensitive: false)),
          findsNothing);
    },
  );

  testWidgets(
    'ToneOverlayView still speaks a stored heard tone label',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ToneOverlayView(
              status: ToneOverlayStatus.scored,
              syllables: [_incorrectRow(toneLabel: 'L')],
            ),
          ),
        ),
      );

      expect(
        find.bySemanticsLabel('a: incorrect, expected M, heard L'),
        findsOneWidget,
      );
    },
  );
}
