import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/features/polie_workspace/polie_tutor_difficulty.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_screen_widget.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HonestyAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  String lessonConcept = 'Stored tutor concept';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    if (statusCode != 200) {
      return ResponseBody.fromString(
        '{"error":"tutor load failed"}',
        statusCode,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    final String lessonJson = jsonEncode(<String, dynamic>{
      'concept': lessonConcept,
      'explanation': 'A stored explanation for the tutor card.',
      'example': <String, String>{
        'target_lang': 'Ẹ káàrọ̀',
        'transliteration': 'eh-kah-roh',
        'english': 'Good morning',
      },
      'memory_tip': 'Say it at sunrise.',
      'watch_out': null,
      'practice_question': 'How do you greet in the morning?',
      'practice_hint': 'Start with Ẹ.',
    });
    return ResponseBody.fromString(
      jsonEncode(<String, dynamic>{'content': lessonJson}),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late _HonestyAdapter _adapter;

Widget _host() {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://example.test/',
      validateStatus: (int? status) => true,
    ),
  );
  dio.httpClientAdapter = _adapter;
  return ProviderScope(
    overrides: [
      client.overrideWithValue(dio),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PolieWorkspaceScreen(
            sourceLanguage: 'Hausa',
            targetLanguage: 'Hausa',
            initialMode: PolieMode.tutor,
          ),
        );
      },
    ),
  );
}

Future<void> _pumpTutor(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  tester.takeException();
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void _expectUnlabeled(String difficulty) {
  expect(difficulty, isEmpty);
  expect(difficulty, isNot('beginner'));
  expect(difficulty, isNot('Beginner'));
  expect(difficulty, isNot('pending'));
  expect(difficulty, isNot('Unknown'));
}

List<String> _tutorPromptBodies() {
  return _adapter.requests
      .where(
        (RequestOptions request) =>
            request.uri.path.contains('/api/ai/chat/completion'),
      )
      .map((RequestOptions request) {
        final Object? data = request.data;
        if (data is Map) {
          final Object? messages = data['messages'];
          if (messages is List && messages.isNotEmpty) {
            final Object? first = messages.first;
            if (first is Map) {
              return first['content']?.toString() ?? '';
            }
          }
        }
        return data?.toString() ?? '';
      })
      .toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _HonestyAdapter();
  });

  test('missing, null, or blank tutor difficulty stays unlabeled', () {
    _expectUnlabeled(storedPolieTutorDifficulty(null));
    _expectUnlabeled(storedPolieTutorDifficulty(''));
    _expectUnlabeled(storedPolieTutorDifficulty('   '));
    expect(polieTutorDifficultyDropdownValue(null), isNull);
    expect(polieTutorDifficultyDropdownValue(''), isNull);
    expect(polieTutorDifficultyDropdownValue('   '), isNull);
    expect(polieTutorDifficultyLevelPhrase(null), isEmpty);
    expect(polieTutorDifficultyLevelPhrase(''), isEmpty);
    expect(polieTutorDifficultyLevelPhrase('   '), isNot(contains('beginner')));
  });

  test('stored beginner, intermediate, or advanced still loads', () {
    expect(storedPolieTutorDifficulty('beginner'), 'beginner');
    expect(storedPolieTutorDifficulty('intermediate'), 'intermediate');
    expect(storedPolieTutorDifficulty('advanced'), 'advanced');
    expect(polieTutorDifficultyDropdownValue('beginner'), 'beginner');
    expect(polieTutorDifficultyDropdownValue('intermediate'), 'intermediate');
    expect(polieTutorDifficultyDropdownValue('advanced'), 'advanced');
    expect(
      polieTutorDifficultyLevelPhrase('beginner'),
      ' at beginner level',
    );
    expect(
      polieTutorDifficultyLevelPhrase('intermediate'),
      ' at intermediate level',
    );
    expect(
      polieTutorDifficultyLevelPhrase('advanced'),
      ' at advanced level',
    );
  });

  test('tutor difficulty source does not invent beginner', () {
    final String host = File(
      'lib/features/polie_workspace/build_host/polie_workspace_build_host_impl.dart',
    ).readAsStringSync();
    final String tutor = File(
      'lib/features/polie_workspace/mode_surface/polie_workspace_mode_tutor.dart',
    ).readAsStringSync();
    final String handlers = File(
      'lib/features/polie_workspace/build_host/polie_workspace_host_handlers_2.dart',
    ).readAsStringSync();

    expect(host, isNot(contains("useState<String>('beginner')")));
    expect(host, isNot(contains('useState<String>("beginner")')));
    expect(tutor, isNot(contains("v ?? 'beginner'")));
    expect(tutor, isNot(contains('v ?? "beginner"')));
    expect(handlers, isNot(contains(r'at ${tutorDifficulty.value} level')));
    expect(handlers, contains('polieTutorDifficultyLevelPhrase'));
    expect(tutor, contains("'Retry'"));
    expect(tutor, isNot(contains("'Try again'")));
    expect(tutor, isNot(contains("'Try Again'")));
  });

  testWidgets(
    'missing stored tutor difficulty stays unlabeled and is not sent as beginner',
    (WidgetTester tester) async {
      await _pumpTutor(tester);
      await _pumpUntil(tester, find.text('Stored tutor concept'));

      expect(find.text('Stored tutor concept'), findsWidgets);
      expect(find.text('beginner'), findsNothing);
      expect(find.text('Beginner'), findsNothing);
      expect(find.text('Try again'), findsNothing);

      final List<String> prompts = _tutorPromptBodies();
      expect(prompts, isNotEmpty);
      for (final String prompt in prompts) {
        expect(prompt, isNot(contains('at beginner level')));
        expect(prompt, isNot(contains('beginner level')));
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(polieTutorDifficultyPrefsKey), isNull);
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored beginner still loads and still selects beginner',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        polieTutorDifficultyPrefsKey: 'beginner',
      });

      await _pumpTutor(tester);
      await _pumpUntil(tester, find.text('beginner'));

      expect(find.text('beginner'), findsWidgets);
      await _pumpUntil(tester, find.text('Stored tutor concept'));
      expect(find.text('Stored tutor concept'), findsWidgets);

      final List<String> prompts = _tutorPromptBodies();
      expect(prompts, isNotEmpty);
      expect(
        prompts.any((String prompt) => prompt.contains('at beginner level')),
        isTrue,
      );
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored intermediate still loads and still selects intermediate',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        polieTutorDifficultyPrefsKey: 'intermediate',
      });

      await _pumpTutor(tester);
      await _pumpUntil(tester, find.text('intermediate'));

      expect(find.text('intermediate'), findsWidgets);
      expect(find.text('beginner'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets('failed tutor load shows Retry and reruns the load', (
    WidgetTester tester,
  ) async {
    _adapter.statusCode = 500;

    await _pumpTutor(tester);
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsWidgets);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('beginner'), findsNothing);
    final int firstCount = _adapter.requests.length;
    expect(firstCount, greaterThan(0));

    _adapter.statusCode = 200;
    await tester.tap(find.text('Retry').last);
    await _pumpUntil(tester, find.text('Stored tutor concept'));

    expect(_adapter.requests.length, greaterThan(firstCount));
    expect(find.text('Stored tutor concept'), findsWidgets);
    expect(find.text('Try again'), findsNothing);
    await _unmount(tester);
  });
}
