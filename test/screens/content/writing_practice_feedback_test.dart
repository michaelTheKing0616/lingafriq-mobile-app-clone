import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/gamekit/game_scoring.dart'
    show gameKitRealSpeakingScorerFlagKey;
import 'package:lingafriq/screens/content/writing_practice_screen.dart';
import 'package:lingafriq/services/ai_gateway_client.dart';
import 'package:lingafriq/services/feature_flag_service.dart';
import 'package:lingafriq/services/writing_feedback_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/content_test_host.dart';
import '../../support/fake_api_adapter.dart';
import '../../support/fake_content_http.dart';

const String _translate = 'Translate: "house"';
const String _free = 'Describe Your Day';
const String _unclear = 'The tone is unclear here, so we will not guess.';

const String _notReleased =
    'AI feedback for writing is not available yet. '
    'You can still practice writing here.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides? previous;
  late FakeApiAdapter api;
  late FeatureFlagService flags;

  WritingFeedbackService service({bool released = true}) =>
      WritingFeedbackService(
        AiGatewayClient(
          Dio(BaseOptions(baseUrl: 'https://api.test/'))
            ..httpClientAdapter = api,
        ),
        gate: released ? WritingFeedbackGate(flags: flags) : null,
      );

  void reply(Map<String, Object?> body) {
    api.respond = (_) => <String, Object>{'content': jsonEncode(body)};
  }

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    previous = HttpOverrides.current;
    HttpOverrides.global = FakeContentHttp()
      ..respond = (Uri uri) => <String, Object>{
        'cards': <Object>[
          <String, Object>{
            'card_id': 'c1',
            'text': 'ilé',
            'gloss': 'house',
            'audio_native_url': 'https://cdn.test/ile.mp3',
          },
        ],
      };
    api = FakeApiAdapter();
    flags = FeatureFlagService(ttl: const Duration(hours: 1))
      ..apply(<String, bool>{
        gameKitRealSpeakingScorerFlagKey: true,
      }, DateTime.now());
    reply(<String, Object?>{
      'corrected_text': 'Mo lọ sí ọjà.',
      'explanation': 'Use lọ for going somewhere.',
      'category': 'grammar',
    });
  });

  tearDown(() => HttpOverrides.global = previous);

  Future<void> open(
    WidgetTester tester,
    String title, {
    Widget screen = const WritingPracticeScreen(language: 'yoruba'),
    Brightness brightness = Brightness.light,
    double textScale = 1,
    bool released = true,
  }) async {
    await tester.pumpWidget(
      contentTestHost(
        screen,
        brightness: brightness,
        textScale: textScale,
        overrides: <Override>[
          writingFeedbackServiceProvider.overrideWithValue(
            service(released: released),
          ),
        ],
      ),
    );
    await waitForContent(tester, find.text(_translate));
    if (title == _free) {
      await tester.ensureVisible(find.text('Free Writing'));
      await tester.tap(find.text('Free Writing'));
      await flushContent(tester, rounds: 2);
    }
    await tester.ensureVisible(find.text(title));
    await tester.tap(find.text(title));
    await flushContent(tester);
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pump();
    await tester.tap(find.text(label));
    await flushContent(tester, rounds: 2);
  }

  Future<void> check(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await press(tester, 'Check my writing');
  }

  String typed(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Map<String, dynamic> sent() => Map<String, dynamic>.from(
    api.requests.single.data as Map<dynamic, dynamic>,
  );

  WritingReview parse(Map<String, Object?> body) => parseWritingReview(
    <String, dynamic>{'content': jsonEncode(body)},
    'Mo ri oko.',
  );

  Map<String, dynamic> sentText() {
    final List<dynamic> messages = sent()['messages'] as List<dynamic>;
    final Map<dynamic, dynamic> first =
        messages.single as Map<dynamic, dynamic>;
    return jsonDecode(first['content'] as String) as Map<String, dynamic>;
  }

  testWidgets('free writing is checked by the tutor_correct gateway mode', (
    WidgetTester tester,
  ) async {
    setContentTestSurface(tester);
    await open(tester, _free);
    await check(tester, 'Mo lo si oja.');

    expect(api.requests.single.path, '/api/ai/chat/completion');
    expect(sent()['mode'], 'tutor_correct');
    expect(sent()['languageCode'], 'yo');
    expect(sentText()['learner_text'], 'Mo lo si oja.');
    expect(sentText()['target_language'], 'yo');
    expect(find.text('Mo lọ sí ọjà.'), findsOneWidget);
    expect(find.text('Use lọ for going somewhere.'), findsOneWidget);
    expect(find.text('Grammar'), findsOneWidget);
    expect(find.textContaining('/100'), findsNothing);
    expect(typed(tester), 'Mo lo si oja.');
    await closeContent(tester);
  });

  testWidgets('an unclear tone span shows uncertainty and hides the guess', (
    WidgetTester tester,
  ) async {
    reply(<String, Object?>{
      'corrected_text': 'Mo rí ọkọ̀.',
      'score': 72,
      'corrections': <Object>[
        <String, Object>{
          'original': 'oko',
          'suggestion': 'ọkọ̀',
          'category': 'tone',
          'uncertain': true,
          'explanation': 'It must mean vehicle.',
        },
        <String, Object>{
          'original': 'ri',
          'suggestion': 'rí',
          'category': 'grammar',
          'explanation': 'Check this verb.',
        },
      ],
    });
    setContentTestSurface(tester);
    await open(tester, _free);
    await check(tester, 'Mo ri oko.');

    expect(find.text(_unclear), findsOneWidget);
    expect(find.text('oko'), findsOneWidget);
    expect(find.textContaining('ọkọ̀'), findsNothing);
    expect(find.text('It must mean vehicle.'), findsNothing);
    expect(find.textContaining('72'), findsNothing);
    expect(find.text('Check this verb.'), findsOneWidget);
    await closeContent(tester);
  });

  testWidgets('a failed gateway call keeps the text and offers a retry', (
    WidgetTester tester,
  ) async {
    api.statusCode = 503;
    setContentTestSurface(tester);
    await open(tester, _free);
    await check(tester, 'Mo lo si oja.');

    expect(
      find.text('AI feedback is not available right now. Your text is safe.'),
      findsOneWidget,
    );
    expect(find.textContaining('/100'), findsNothing);
    expect(typed(tester), 'Mo lo si oja.');

    api.statusCode = 200;
    await press(tester, 'Check again');
    expect(find.text('Mo lọ sí ọjà.'), findsOneWidget);
    await closeContent(tester);
  });

  testWidgets('letters from the diacritic bar are sent as entered', (
    WidgetTester tester,
  ) async {
    setContentTestSurface(tester);
    await open(tester, _free);
    await tester.enterText(find.byType(TextField), 'E kaar');
    await tester.pump();
    await tester.tap(find.text('ọ̀'));
    await tester.pump();
    await press(tester, 'Check my writing');
    expect(sentText()['learner_text'], 'E kaarọ̀');
    expect(typed(tester), 'E kaarọ̀');
    await closeContent(tester);
  });

  testWidgets('a wrong translation shows the reviewed answer with no score', (
    WidgetTester tester,
  ) async {
    setContentTestSurface(tester);
    await open(tester, _translate);
    await check(tester, 'ile');
    expect(
      find.text('The letters match. Check the marks on them.'),
      findsOneWidget,
    );
    expect(find.text('ilé'), findsOneWidget);
    expect(find.textContaining('/100'), findsNothing);
    expect(api.requests, isEmpty);

    await press(tester, 'Ask the AI tutor');
    expect(sentText()['learner_text'], 'ile');
    expect(find.text('Use lọ for going somewhere.'), findsOneWidget);
    await closeContent(tester);
  });

  testWidgets('a correct translation is confirmed with no score', (
    WidgetTester tester,
  ) async {
    setContentTestSurface(tester);
    await open(tester, _translate);
    await check(tester, 'ilé');
    expect(find.text('Correct! Well done.'), findsOneWidget);
    expect(find.textContaining('/100'), findsNothing);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    await closeContent(tester);
  });

  testWidgets('feedback fits in dark mode at 200% text', (
    WidgetTester tester,
  ) async {
    reply(<String, Object?>{
      'uncertain_spans': <Object>['oko'],
      'corrections': <Object>[
        <String, Object>{
          'original': 'ri',
          'suggestion': 'rí',
          'category': 'diacritic',
          'explanation': 'This verb takes a mark.',
        },
      ],
    });
    setContentTestSurface(tester, const Size(390, 844));
    await open(tester, _free, brightness: Brightness.dark, textScale: 2);
    await check(tester, 'Mo ri oko.');
    await tester.ensureVisible(find.text(_unclear));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await closeContent(tester);
  });

  testWidgets('native audio plays for a reviewed answer', (
    WidgetTester tester,
  ) async {
    final List<String> played = <String>[];
    setContentTestSurface(tester);
    await open(
      tester,
      _translate,
      screen: WritingPracticeScreen(
        language: 'yo',
        playAudio: (String url) async => played.add(url),
      ),
    );
    await check(tester, 'ile');
    await press(tester, 'Listen to a native speaker');
    expect(played, <String>['https://cdn.test/ile.mp3']);
    await closeContent(tester);
  });

  testWidgets('with the release flag off no text is sent for AI feedback', (
    WidgetTester tester,
  ) async {
    setContentTestSurface(tester);
    await open(tester, _free, released: false);
    await tester.enterText(find.byType(TextField), 'Mo lo si oja.');
    await tester.pump();
    expect(find.text(_notReleased), findsOneWidget);
    expect(find.text('Check my writing'), findsNothing);
    expect(find.text('Mo lọ sí ọjà.'), findsNothing);
    expect(typed(tester), 'Mo lo si oja.');

    final WritingReview review = await service(
      released: false,
    ).review(text: 'Mo lo si oja.', language: 'yo');
    expect(review.failure, WritingFailure.notReleased);
    expect(api.requests, isEmpty);
    await closeContent(tester);
  });

  testWidgets('with the release flag off a mismatch offers no AI tutor', (
    WidgetTester tester,
  ) async {
    setContentTestSurface(tester);
    await open(tester, _translate, released: false);
    await check(tester, 'ile');
    expect(find.text('ilé'), findsOneWidget);
    expect(find.text('Ask the AI tutor'), findsNothing);
    expect(api.requests, isEmpty);
    await closeContent(tester);
  });

  testWidgets('feedback is dropped when the flag lapses during a check', (
    WidgetTester tester,
  ) async {
    api.respond = (_) {
      flags.apply(<String, bool>{
        gameKitRealSpeakingScorerFlagKey: false,
      }, DateTime.now());
      return <String, Object>{
        'content': jsonEncode(<String, Object>{'corrected_text': 'Mo lọ.'}),
      };
    };
    setContentTestSurface(tester);
    await open(tester, _free);
    await check(tester, 'Mo lo.');
    expect(find.text(_notReleased), findsOneWidget);
    expect(find.text('Mo lọ.'), findsNothing);
    await closeContent(tester);
  });

  test('a stale release flag counts as off', () {
    flags.apply(<String, bool>{
      gameKitRealSpeakingScorerFlagKey: true,
    }, DateTime.now().subtract(const Duration(hours: 2)));
    expect(WritingFeedbackGate(flags: flags).isLive, isFalse);
    expect(WritingFeedbackGate().isLive, isFalse);
  });

  testWidgets('editing the text clears old feedback', (
    WidgetTester tester,
  ) async {
    setContentTestSurface(tester);
    await open(tester, _free);
    await check(tester, 'Mo lo si oja.');
    await tester.enterText(find.byType(TextField), 'Mo lo.');
    await tester.pump();
    expect(find.byKey(const Key('writing-feedback')), findsNothing);
    await closeContent(tester);
  });

  test('a reply with no usable feedback is unavailable', () {
    expect(
      parseWritingReview(<String, dynamic>{'content': 'sorry'}, 'a').failure,
      WritingFailure.unavailable,
    );
    expect(parse(<String, Object?>{'score': 80}).failure, isNotNull);
  });

  test('whole-reply uncertainty drops the suggested fix', () {
    for (final Map<String, Object?> signal in <Map<String, Object?>>[
      <String, Object?>{'uncertain': true},
      <String, Object?>{'status': 'uncertain'},
      <String, Object?>{'confidence': 0.2},
      <String, Object?>{'low_confidence': true},
    ]) {
      final WritingReview review = parse(<String, Object?>{
        ...signal,
        'corrected_text': 'Mo rí ọkọ̀.',
        'explanation': 'Guess.',
      });
      expect(review.suggestion, isNull, reason: '$signal');
      expect(review.explanation, isNull, reason: '$signal');
      expect(review.notes.single.isUncertain, isTrue, reason: '$signal');
    }
  });

  test('a tone flag and offset spans are read as unclear tone', () {
    final WritingNote whole = parse(<String, Object?>{
      'tone_uncertain': true,
      'corrected_text': 'Mo rí ọkọ̀.',
    }).notes.single;
    expect(whole.isAboutTone, isTrue);

    final WritingNote span = parse(<String, Object?>{
      'uncertain_spans': <Object>[
        <String, Object>{
          'start': 6,
          'end': 9,
          'audio_native_url': 'https://cdn.test/oko.mp3',
        },
      ],
      'corrections': <Object>[
        <String, Object>{'original': 'oko', 'suggestion': 'ọkọ̀'},
      ],
    }).notes.single;
    expect(span.original, 'oko');
    expect(span.isAboutTone, isTrue);
    expect(span.audioUrl, 'https://cdn.test/oko.mp3');
  });

  test('unchanged text is reported as no changes', () {
    expect(
      parse(<String, Object?>{'corrected_text': 'Mo ri oko.'}).hasNoChanges,
      isTrue,
    );
  });

  test('text over the limit is not sent', () async {
    final WritingReview review = await service().review(
      text: 'a' * (writingFeedbackMaxLength + 1),
      language: 'yo',
    );
    expect(review.failure, WritingFailure.tooLong);
    expect(api.requests, isEmpty);
  });
}
