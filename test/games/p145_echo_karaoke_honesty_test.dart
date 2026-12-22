import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/echo_karaoke/echo_karaoke_game.dart';
import 'package:lingafriq/games/echo_karaoke/echo_karaoke_screen.dart';
import 'package:lingafriq/games/echo_karaoke/song_catalog.dart';

Widget _wrap(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(home: child),
    ),
  );
}

void main() {
  test('Play slug yoruba maps to catalog code yo', () {
    expect(echoKaraokeCatalogCodeForPlayLanguage('yoruba'), 'yo');
    expect(echoKaraokeCatalogCodeForPlayLanguage('Yoruba'), 'yo');
    expect(licensedPiecesForLanguage('yoruba'), isNotEmpty);
    expect(
      licensedPiecesForLanguage('yoruba').every((p) => p.languageCode == 'yo'),
      isTrue,
    );
  });

  test('other Play slugs do not inherit Yoruba pieces', () {
    expect(echoKaraokeCatalogCodeForPlayLanguage('hausa'), 'ha');
    expect(echoKaraokeCatalogCodeForPlayLanguage('swahili'), 'sw');
    expect(licensedPiecesForLanguage('hausa'), isEmpty);
    expect(licensedPiecesForLanguage('swahili'), isEmpty);
    expect(licensedPiecesForLanguage('igbo'), isEmpty);
    expect(playablePiecesForLanguage('hausa'), isEmpty);
    expect(
      licensedPiecesForLanguage('hausa').any((p) => p.languageCode == 'yo'),
      isFalse,
    );
  });

  test('seed pieces without a real recording are not playable', () {
    expect(licensedPiecesForLanguage('yo'), isNotEmpty);
    expect(
      licensedPiecesForLanguage('yo').every(
        (p) => !echoKaraokeHasRealRecording(p.audioUri),
      ),
      isTrue,
    );
    expect(playablePiecesForLanguage('yo'), isEmpty);
    expect(playablePiecesForLanguage('yoruba'), isEmpty);
  });

  test('missing learner contour values are not filled with 0.5', () {
    expect(resampleContour(const [], 4), isEmpty);
    expect(
      honestLearnerHeightsFromSyllableContours(const [
        [0.2, 0.4],
        <double>[],
      ]),
      isNull,
    );
    final heights = honestLearnerHeightsFromSyllableContours(const [
      [0.2, 0.4],
      [0.8],
    ]);
    expect(heights, isNotNull);
    expect(heights![0], closeTo(0.3, 1e-9));
    expect(heights[1], 0.8);
    expect(
      appendLivePitchSample(
        samples: const [],
        normalisedAmplitude: 0.9,
        targetAtPlayhead: const [0.5],
      ),
      isEmpty,
    );
  });

  test('numeric scores stay hidden for practice, unsure, or unverified results', () {
    expect(
      echoKaraokeMayShowNumericScores(
        practiceNotScored: true,
        practiceOnly: true,
        unsure: false,
        verifiedScorerResult: false,
      ),
      isFalse,
    );
    expect(
      echoKaraokeMayShowNumericScores(
        practiceNotScored: false,
        practiceOnly: false,
        unsure: true,
        verifiedScorerResult: true,
      ),
      isFalse,
    );
    expect(
      echoKaraokeMayShowNumericScores(
        practiceNotScored: false,
        practiceOnly: false,
        unsure: false,
        verifiedScorerResult: false,
      ),
      isFalse,
    );
  });

  testWidgets('practice results show no numeric Tone Rhythm or Fluency score', (
    tester,
  ) async {
    final piece = kEchoKaraokeSeedCatalog.first;
    await tester.pumpWidget(
      _wrap(
        EchoKaraokeScreen(
          language: 'yoruba',
          initialPhase: EchoKaraokePhase.results,
          previewPiece: piece,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Phrase complete'), findsOneWidget);
    expect(find.text('Tone'), findsNothing);
    expect(find.text('Rhythm'), findsNothing);
    expect(find.text('Fluency'), findsNothing);
    expect(find.textContaining('%'), findsNothing);
    expect(find.text(EchoKaraokeScreen.practiceLabel), findsOneWidget);
  });

  testWidgets('missing recording shows content under review and Retry', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      _wrap(
        const EchoKaraokeScreen(
          language: 'yoruba',
          initialPhase: EchoKaraokePhase.underReview,
        ),
      ),
    );
    await tester.pump();
    expect(find.text(EchoKaraokeScreen.underReviewCopy), findsOneWidget);
    expect(find.text(EchoKaraokeScreen.retryLabel), findsOneWidget);
    expect(find.text('Mo ń kọ́ èdè Yorùbá'), findsNothing);
    expect(find.textContaining('%'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('Hausa empty catalog does not show Yoruba songs', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      _wrap(
        const EchoKaraokeScreen(
          language: 'hausa',
          initialPhase: EchoKaraokePhase.songsPending,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Mo ń kọ́ èdè Yorùbá'), findsNothing);
    expect(find.text('ọkọ̀'), findsNothing);
    expect(find.text(EchoKaraokeScreen.retryLabel), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });
}
