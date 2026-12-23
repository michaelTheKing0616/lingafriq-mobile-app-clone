import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/widgets/cefr_progress_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Size _kSurface = Size(1200, 2400);

void _expectUnlabeledLevel(String? level) {
  expect(level, anyOf(isNull, isEmpty));
  expect(level, isNot('A1'));
  expect(level, isNot('A2'));
  expect(level, isNot('B1'));
  expect(level, isNot('beginner'));
  expect(level, isNot('Beginner'));
  expect(level, isNot('Unknown'));
  expect(level, isNot('Yoruba'));
  expect(level, isNot('English'));
}

void _expectUnlabeledScore(double? score) {
  expect(score, isNull);
  expect(score, isNot(0));
  expect(score, isNot(0.0));
}

bool _levelLooksCurrent(WidgetTester tester, String level) {
  return tester.widgetList<Text>(find.text(level)).any(
        (Text text) => text.style?.fontWeight == FontWeight.bold,
      );
}

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: _kSurface,
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(home: Scaffold(body: child));
      },
    ),
  );
}

Future<GroqChatProvider> _readyGroq(ProviderContainer container) async {
  final GroqChatProvider groq = container.read(groqChatProvider.notifier);
  await groq.sessionReady;
  return groq;
}

Future<void> _disposeAfterReady(ProviderContainer container) async {
  final GroqChatProvider groq = container.read(groqChatProvider.notifier);
  await groq.sessionReady;
  container.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('CEFRInfo defaults stay unlabeled and are not A1 or 0', () {
    final CEFRInfo info = CEFRInfo();
    _expectUnlabeledLevel(info.level);
    _expectUnlabeledScore(info.score);
    expect(info.toJson()['level'], isNot('A1'));
    expect(info.toJson().containsKey('score'), isFalse);
  });

  test('fromJson keeps stored A1 and stored 0', () {
    final CEFRInfo stored = CEFRInfo.fromJson(<String, dynamic>{
      'level': 'A1',
      'score': 0,
      'lastUpdated': '2026-01-01T00:00:00.000Z',
    });
    expect(stored.level, 'A1');
    expect(stored.score, 0);
    expect(stored.toJson()['level'], 'A1');
    expect(stored.toJson()['score'], 0);
  });

  test('fromJson does not invent A1 or 0 for missing fields', () {
    final CEFRInfo missingLevel = CEFRInfo.fromJson(<String, dynamic>{
      'score': 12,
      'lastUpdated': '2026-01-01T00:00:00.000Z',
    });
    _expectUnlabeledLevel(missingLevel.level);
    expect(missingLevel.score, 12);

    final CEFRInfo missingScore = CEFRInfo.fromJson(<String, dynamic>{
      'level': 'B1',
      'lastUpdated': '2026-01-01T00:00:00.000Z',
    });
    expect(missingScore.level, 'B1');
    _expectUnlabeledScore(missingScore.score);

    final CEFRInfo missingBoth = CEFRInfo.fromJson(<String, dynamic>{
      'lastUpdated': '2026-01-01T00:00:00.000Z',
    });
    _expectUnlabeledLevel(missingBoth.level);
    _expectUnlabeledScore(missingBoth.score);
  });

  test('storedGroqCefrLevel omits a missing level from send payloads', () {
    expect(storedGroqCefrLevel(null), isNull);
    expect(storedGroqCefrLevel(''), isNull);
    expect(storedGroqCefrLevel('   '), isNull);
    expect(storedGroqCefrLevel('A1'), 'A1');
    expect(storedGroqCefrScore(null), isNull);
    expect(storedGroqCefrScore(0), 0);
  });

  group('GroqChatProvider CEFR honesty', () {
    test('no stored cefr_info leaves level and score unlabeled', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final ProviderContainer container = ProviderContainer();
      addTearDown(() => _disposeAfterReady(container));

      final GroqChatProvider groq = await _readyGroq(container);
      _expectUnlabeledLevel(groq.cefrInfo.level);
      _expectUnlabeledScore(groq.cefrInfo.score);
    });

    test('stored A1 and 0 still load as A1 and 0', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'cefr_info': jsonEncode(<String, dynamic>{
          'level': 'A1',
          'score': 0,
          'lastUpdated': '2026-01-01T00:00:00.000Z',
        }),
      });
      final ProviderContainer container = ProviderContainer();
      addTearDown(() => _disposeAfterReady(container));

      final GroqChatProvider groq = await _readyGroq(container);
      expect(groq.cefrInfo.level, 'A1');
      expect(groq.cefrInfo.score, 0);
    });

    test('stored record missing level or score does not invent A1 or 0',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'cefr_info': jsonEncode(<String, dynamic>{
          'score': 18,
          'lastUpdated': '2026-01-01T00:00:00.000Z',
        }),
      });
      final ProviderContainer missingLevelContainer = ProviderContainer();
      final GroqChatProvider missingLevel =
          await _readyGroq(missingLevelContainer);
      _expectUnlabeledLevel(missingLevel.cefrInfo.level);
      expect(missingLevel.cefrInfo.score, 18);
      await _disposeAfterReady(missingLevelContainer);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'cefr_info': jsonEncode(<String, dynamic>{
          'level': 'B1',
          'lastUpdated': '2026-01-01T00:00:00.000Z',
        }),
      });
      final ProviderContainer missingScoreContainer = ProviderContainer();
      final GroqChatProvider missingScore =
          await _readyGroq(missingScoreContainer);
      expect(missingScore.cefrInfo.level, 'B1');
      _expectUnlabeledScore(missingScore.cefrInfo.score);
      await _disposeAfterReady(missingScoreContainer);
    });

    test('updateCEFR skips when no numeric scores are stored', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final ProviderContainer container = ProviderContainer();
      addTearDown(() => _disposeAfterReady(container));

      final GroqChatProvider groq = await _readyGroq(container);
      await groq.updateCEFR();
      _expectUnlabeledLevel(groq.cefrInfo.level);
      _expectUnlabeledScore(groq.cefrInfo.score);
      expect(groq.mapScoreToCEFR(0), 'A1');
    });
  });

  testWidgets('progress card does not display or highlight invented A1 or 0',
      (WidgetTester tester) async {
    tester.view.physicalSize = _kSurface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(CEFRProgressCard(cefr: CEFRInfo())));
    await tester.pumpAndSettle();

    expect(find.text('Your Level'), findsOneWidget);
    expect(_levelLooksCurrent(tester, 'A1'), isFalse);
    expect(_levelLooksCurrent(tester, 'A2'), isFalse);
    expect(find.text('Progress: 0.0 / 100'), findsNothing);
    expect(find.textContaining('Progress:'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('progress card still shows stored A1 and stored 0',
      (WidgetTester tester) async {
    tester.view.physicalSize = _kSurface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(CEFRProgressCard(cefr: CEFRInfo(level: 'A1', score: 0))),
    );
    await tester.pumpAndSettle();

    expect(find.text('A1'), findsWidgets);
    expect(_levelLooksCurrent(tester, 'A1'), isTrue);
    expect(find.text('Progress: 0.0 / 100'), findsOneWidget);
  });

  test('source files do not invent A1 or 0 for missing CEFR', () {
    const List<String> paths = <String>[
      'lib/features/ai_chat/providers/groq_chat_fields.dart',
      'lib/features/ai_chat/providers/groq_chat_models.dart',
      'lib/features/ai_chat/providers/groq_chat_persistence.dart',
      'lib/features/ai_chat/providers/groq_chat_provider_mixin_2.dart',
      'lib/features/ai_chat/providers/groq_chat_provider_mixin_3.dart',
      'lib/widgets/cefr_progress_card.dart',
    ];
    for (final String path in paths) {
      final String source = File(path).readAsStringSync();
      expect(source, isNot(contains("?? 'A1'")), reason: path);
      expect(source, isNot(contains('?? "A1"')), reason: path);
      expect(source, isNot(contains("level: 'A1'")), reason: path);
      expect(source, isNot(contains('score: 0.0')), reason: path);
      expect(source, isNot(contains("'Try again'")), reason: path);
      expect(source, isNot(contains("'Try Again'")), reason: path);
    }

    final String sendPath = File(
      'lib/features/ai_chat/providers/groq_chat_provider_mixin_2.dart',
    ).readAsStringSync();
    expect(sendPath, contains('storedGroqCefrLevel(_cefrInfo.level)'));
    expect(sendPath, isNot(contains("cefr: _cefrInfo.level")));
  });
}
