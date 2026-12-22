import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/user_gamification_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:lingafriq/screens/achievements/achievements_screen.dart';
import 'package:lingafriq/screens/gamification/badge_collection_screen.dart';
import 'package:lingafriq/screens/gamification/badge_collection_screen_material3.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

class _StoredGamification extends GamificationProvider {
  _StoredGamification({
    this.model,
    this.balanceError,
  });

  final UserGamificationModel? model;
  final String? balanceError;

  @override
  GamificationState build() => GamificationState(
        gamification: model ?? UserGamificationModel(),
        serverBalanceError: balanceError,
      );

  @override
  UserGamificationModel get gamification => model ?? UserGamificationModel();

  @override
  String? get serverBalanceError => balanceError;

  @override
  Future<void> refreshGamification() async {}
}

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

Widget _host(Widget home, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        home: home,
        routes: <String, WidgetBuilder>{
          'achievements': (_) => const AchievementsScreen(),
          'badges': (_) => const AchievementsScreen(),
        },
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  List<Override> overrides = const [],
}) async {
  await _setSurface(tester);
  await tester.pumpWidget(_host(home, overrides: overrides));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 400));
  tester.takeException();
}

Finder _retryFinder() {
  return find.byWidgetPredicate((Widget widget) {
    if (widget is Text) {
      final String value = widget.data ?? '';
      return value == 'Retry' || value == 'Try again' || value == 'Try Again';
    }
    return false;
  });
}

void _expectNoInventedHonor() {
  expect(find.text('12,450 XP'), findsNothing);
  expect(find.text('12450 XP'), findsNothing);
  expect(find.text('Today +150'), findsNothing);
  expect(find.text('Top 5%'), findsNothing);
  expect(find.text('Griot'), findsNothing);
  expect(find.text('Rank 3'), findsNothing);
  expect(find.text('2,800 XP to Elder'), findsNothing);
  expect(find.text('4 / 8 unlocked'), findsNothing);
  expect(find.text('Yoruba Griot — Level 3'), findsNothing);
  expect(find.text('Awarded for mastering 4 totem collections'), findsNothing);
  expect(find.text('April 3, 2026'), findsNothing);
  expect(find.text('Greetings'), findsNothing);
}

void _expectNoVoiceMessages() {
  expect(
    _adapter.requests.where((RequestOptions request) {
      final String path = '${request.path} ${request.uri.path}';
      return path.contains('/voice-messages') ||
          (path.contains('/api/villages/') && path.contains('voice-messages'));
    }),
    isEmpty,
  );
}

List<Override> _gamificationOverrides({
  UserGamificationModel? model,
  String? balanceError,
}) {
  return <Override>[
    gamificationProvider.overrideWith(
      () => _StoredGamification(model: model, balanceError: balanceError),
    ),
    client.overrideWithValue(_dio),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _RecordingAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
  });

  testWidgets('stored XP and stored unlocked badges show when present', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'user_gamification': jsonEncode(<String, dynamic>{
        'xp': 40,
        'level': 4,
        'levelTitle': 'Market Apprentice',
        'unlockedBadges': <String>['first_lesson'],
      }),
    });

    await _pump(
      tester,
      const AchievementsScreen(),
      overrides: _gamificationOverrides(
        model: UserGamificationModel(
          xp: 40,
          level: 4,
          levelTitle: 'Market Apprentice',
          unlockedBadges: const <String>['first_lesson'],
        ),
      ),
    );

    expect(find.text('40 XP'), findsOneWidget);
    expect(find.text('First Lesson'), findsOneWidget);
    expect(find.text('Market Apprentice'), findsOneWidget);
    expect(find.text('Rank 4'), findsOneWidget);
    _expectNoInventedHonor();
  });

  testWidgets(
    'invented 12,450 XP, Top 5%, Rank 3, Yoruba Griot, and April 3, 2026 are gone',
    (tester) async {
      await _pump(
        tester,
        const AchievementsScreen(),
        overrides: _gamificationOverrides(),
      );
      _expectNoInventedHonor();
      expect(find.text('Download PDF'), findsNothing);
      expect(find.text('Share Path'), findsNothing);
    },
  );

  testWidgets('missing XP and rank stay unlabeled', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'user_gamification': jsonEncode(<String, dynamic>{}),
    });

    await _pump(
      tester,
      const AchievementsScreen(),
      overrides: _gamificationOverrides(),
    );

    expect(find.text('0 XP'), findsNothing);
    expect(find.text('Rank 1'), findsNothing);
    expect(find.text('Stranger at the Village Gate'), findsNothing);
    _expectNoInventedHonor();
  });

  testWidgets('failed load shows Retry', (tester) async {
    await _pump(
      tester,
      const AchievementsScreen(),
      overrides: _gamificationOverrides(balanceError: 'balance_unavailable'),
    );
    expect(_retryFinder(), findsWidgets);
    _expectNoInventedHonor();
  });

  testWidgets(
    'download and share do not look successful when no real action happened',
    (tester) async {
      await _pump(
        tester,
        const AchievementsScreen(),
        overrides: _gamificationOverrides(
          model: UserGamificationModel(xp: 40, unlockedBadges: const <String>[]),
        ),
      );

      if (find.text('Download PDF').evaluate().isNotEmpty) {
        await tester.tap(find.text('Download PDF'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }
      if (find.text('Share Path').evaluate().isNotEmpty) {
        await tester.tap(find.text('Share Path'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }
      if (find.byIcon(Icons.share_rounded).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.share_rounded).first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      expect(find.text('Download PDF'), findsNothing);
      expect(find.text('Share Path'), findsNothing);
      expect(find.textContaining('success'), findsNothing);
      expect(find.textContaining('Success'), findsNothing);
      expect(find.textContaining('shared'), findsNothing);
      expect(find.textContaining('downloaded'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets(
    'live achievements route does not request village voice-messages',
    (tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            client.overrideWithValue(_dio),
            gamificationProvider.overrideWith(() => _StoredGamification()),
          ],
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => MaterialApp(
              initialRoute: 'achievements',
              routes: <String, WidgetBuilder>{
                'achievements': (_) => const AchievementsScreen(),
                'badges': (_) => const AchievementsScreen(),
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();

      expect(find.byType(AchievementsScreen), findsOneWidget);
      _expectNoVoiceMessages();
    },
  );

  testWidgets('stored unlocked badges show on live badge collection screens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'user_gamification': jsonEncode(<String, dynamic>{
        'unlockedBadges': <String>['first_lesson'],
      }),
    });
    final List<Override> overrides = _gamificationOverrides(
      model: UserGamificationModel(
        unlockedBadges: const <String>['first_lesson'],
      ),
    );

    await _pump(
      tester,
      const BadgeCollectionScreenMaterial3(),
      overrides: overrides,
    );
    expect(find.text('First Lesson'), findsWidgets);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);

    await _pump(
      tester,
      const BadgeCollectionScreen(),
      overrides: overrides,
    );
    expect(find.text('First Lesson'), findsWidgets);
  });

  testWidgets(
    'failed badge load with nothing stored shows Retry',
    (tester) async {
      await _pump(
        tester,
        const BadgeCollectionScreenMaterial3(),
        overrides: _gamificationOverrides(balanceError: 'balance_unavailable'),
      );
      expect(_retryFinder(), findsWidgets);
      expect(find.text('First Lesson'), findsNothing);

      await _pump(
        tester,
        const BadgeCollectionScreen(),
        overrides: _gamificationOverrides(balanceError: 'balance_unavailable'),
      );
      expect(_retryFinder(), findsWidgets);
      expect(find.text('First Lesson'), findsNothing);
    },
  );
}
