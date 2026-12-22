import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/progress_metrics_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/social/share_progress_screen.dart';
import 'package:lingafriq/services/share_progress_gallery_save.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{"ok":false}',
      404,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late Dio _dio;
late _RecordingAdapter _adapter;

Widget _host(Widget child) {
  return ProviderScope(
    overrides: [
      client.overrideWithValue(_dio),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(home: child),
    ),
  );
}

Future<void> _pumpShareScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(screen));
  await tester.pump();
  await tester.pump();
}

void _expectNoInventedShareValues() {
  expect(find.text('🔥 30 Day Streak! 🔥'), findsNothing);
  expect(find.text('Lessons'), findsNothing);
  expect(find.text('15'), findsNothing);
  expect(find.text('2,450'), findsNothing);
  expect(find.text('2450'), findsNothing);
  expect(find.text('120'), findsNothing);
  expect(find.text('Polyglot Master'), findsNothing);
  expect(find.text('Learned 5 languages!'), findsNothing);
  expect(find.text('Achievement Unlocked!'), findsNothing);
}

void _expectNoVoiceMessages() {
  expect(
    _adapter.requests.where((request) {
      final path = '${request.path} ${request.uri.path}';
      return path.contains('/voice-messages') ||
          (path.contains('/api/villages/') && path.contains('voice-messages'));
    }),
    isEmpty,
  );
}

String _historyRow({
  required DateTime at,
  required int wordsLearned,
}) {
  return ProgressMetrics(
    wordsLearned: wordsLearned,
    listeningHours: 0,
    speakingHours: 0,
    readingWords: 0,
    writtenWords: 0,
    knownWords: wordsLearned,
    timeSpentMinutes: 10,
    lastUpdated: at,
  ).toJson();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    _adapter = _RecordingAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
  });

  testWidgets('stored streak renders on the live no-argument screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'user_gamification': jsonEncode({'dailyStreak': 12}),
    });

    await _pumpShareScreen(tester, const ShareProgressScreen());

    expect(find.text('🔥 12 Day Streak! 🔥'), findsOneWidget);
    expect(find.text('🔥 30 Day Streak! 🔥'), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets('stored weekly stats render without invented totals', (
    tester,
  ) async {
    final now = DateTime.now();
    final weekStart = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - 1),
    );
    SharedPreferences.setMockInitialValues({
      'league_state': jsonEncode({
        'currentTier': 'bronze',
        'userWeeklyXP': 80,
        'userRank': 3,
        'weekEnds': weekStart.add(const Duration(days: 7)).toIso8601String(),
      }),
      'progress_history': <String>[
        _historyRow(
          at: weekStart.subtract(const Duration(days: 1)),
          wordsLearned: 10,
        ),
        _historyRow(at: now, wordsLearned: 22),
      ],
    });

    await _pumpShareScreen(
      tester,
      const ShareProgressScreen(cardType: 'weekly_stats'),
    );

    expect(find.text('This Week'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('15'), findsNothing);
    expect(find.text('2,450'), findsNothing);
    expect(find.text('120'), findsNothing);
    expect(find.text('Lessons'), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets('stored achievement renders without invented names', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'achievements': <String>[
        jsonEncode({
          'id': 'streak_7',
          'name': 'Week Warrior',
          'description': 'Maintain a 7-day learning streak',
          'type': 'streak',
          'rarity': 'uncommon',
          'icon': '🔥',
          'xpReward': 100,
          'isUnlocked': true,
          'unlockedAt': DateTime(2026, 12, 1).toIso8601String(),
        }),
      ],
    });

    await _pumpShareScreen(
      tester,
      const ShareProgressScreen(cardType: 'achievement'),
    );

    expect(find.text('Week Warrior'), findsOneWidget);
    expect(find.text('Maintain a 7-day learning streak'), findsOneWidget);
    expect(find.text('Polyglot Master'), findsNothing);
    expect(find.text('Learned 5 languages!'), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets('missing stored values are not invented', (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_gamification': jsonEncode({
        'dailyStreak': 4,
        'lessonsCompleted': 9,
        'xp': 40,
        'wordsLearned': 11,
      }),
    });

    await _pumpShareScreen(
      tester,
      const ShareProgressScreen(cardType: 'weekly_stats'),
    );
    expect(find.text('This progress card is unavailable.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    _expectNoInventedShareValues();

    await _pumpShareScreen(
      tester,
      const ShareProgressScreen(cardType: 'achievement'),
    );
    expect(find.text('This progress card is unavailable.'), findsOneWidget);
    expect(find.text('Polyglot Master'), findsNothing);
    expect(find.text('Learned 5 languages!'), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets(
    'live no-argument open does not show the hardcoded 30 Day Streak',
    (tester) async {
      SharedPreferences.setMockInitialValues({});

      await _pumpShareScreen(tester, const ShareProgressScreen());

      expect(find.text('🔥 30 Day Streak! 🔥'), findsNothing);
      expect(find.text('This progress card is unavailable.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Share'), findsNothing);
      expect(find.text('Save'), findsNothing);
      _expectNoVoiceMessages();
    },
  );

  testWidgets('failed save does not look successful', (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_gamification': jsonEncode({'dailyStreak': 12}),
    });

    await _pumpShareScreen(
      tester,
      ShareProgressScreen(
        gallerySaveSupported: true,
        gallerySave: ShareProgressGallerySave(
          putImageBytes: (bytes, {album, name = 'image'}) async {
            throw Exception('gallery write failed');
          },
        ),
      ),
    );

    expect(find.text('Save'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 3));
      while (find
              .text('Could not save this image to your gallery.')
              .evaluate()
              .isEmpty &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Saved to your photos.'), findsNothing);
    expect(
      find.text('Could not save this image to your gallery.'),
      findsOneWidget,
    );
    _expectNoVoiceMessages();
  });

  testWidgets('failed share does not look successful', (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_gamification': jsonEncode({'dailyStreak': 12}),
    });

    await _pumpShareScreen(
      tester,
      const ShareProgressScreen(gallerySaveSupported: true),
    );

    expect(find.text('Share'), findsOneWidget);
    await tester.tap(find.text('Share'));
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 3));
      while (find.text('Could not share this progress card.').evaluate().isEmpty &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Could not share this progress card.'), findsOneWidget);
    expect(find.text('Saved to your photos.'), findsNothing);
    _expectNoVoiceMessages();
  });
}
