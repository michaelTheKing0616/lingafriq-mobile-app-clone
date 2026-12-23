import 'package:dio/dio.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/screens/village/circle_quest_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _QuestGamification extends GamificationProvider {
  @override
  GamificationState build() => GamificationState();

  @override
  CircleQuestSnapshot? get circleQuest => const CircleQuestSnapshot(
    empty: true,
    goalXp: 0,
    progressXp: 0,
    members: [],
  );

  @override
  FamilyPhraseSnapshot? get familyPhrase =>
      const FamilyPhraseSnapshot(empty: true);

  @override
  Future<void> refreshCircleQuest(String groupId) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('quest_progress_golden empty circle quest', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamificationProvider.overrideWith(() => _QuestGamification()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MaterialApp(
            home: CircleQuestScreen(groupId: 'demo-circle'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Circle quest'), findsOneWidget);
    expect(find.textContaining('learning goal'), findsOneWidget);
  });

  testWidgets('missing member slot and missing XP stay unlabeled', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamificationProvider.overrideWith(() => _MissingQuestGamification()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MaterialApp(
            home: CircleQuestScreen(groupId: 'demo-circle'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Circle learners'), findsOneWidget);
    expect(find.text('Learner', skipOffstage: false), findsNothing);
    expect(find.text('User', skipOffstage: false), findsNothing);
    expect(find.text('0 / 0 learning XP', skipOffstage: false), findsNothing);
    expect(
      find.textContaining('learning XP', skipOffstage: false),
      findsNothing,
    );
    expect(find.text('Amina', skipOffstage: false), findsNothing);
  });

  testWidgets('stored slot and stored XP of 0 still show', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamificationProvider.overrideWith(
            () => _StoredZeroQuestGamification(),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MaterialApp(
            home: CircleQuestScreen(groupId: 'demo-circle'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Amina', skipOffstage: false), findsOneWidget);
    expect(find.text('0 / 0 learning XP', skipOffstage: false), findsOneWidget);
    expect(find.text('Learner', skipOffstage: false), findsNothing);
  });

  testWidgets(
    'failed circle quest load shows Retry and does not stay on Loading',
    (tester) async {
      final adapter = _CircleQuestAdapter(failLoads: true);
      await _pumpLiveCircleQuest(tester, adapter);

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Loading your circle quest…'), findsNothing);
      expect(find.text('Loading family phrase…'), findsNothing);
      expect(find.textContaining('learning goal'), findsNothing);
      expect(find.text('Learner', skipOffstage: false), findsNothing);
      expect(find.text('User', skipOffstage: false), findsNothing);
    },
  );

  testWidgets('Retry reruns the circle quest load', (tester) async {
    final adapter = _CircleQuestAdapter(failLoads: true);
    await _pumpLiveCircleQuest(tester, adapter);

    expect(find.text('Retry'), findsOneWidget);
    final loadsBeforeRetry = adapter.circleQuestLoads;
    expect(loadsBeforeRetry, greaterThan(0));

    adapter.failLoads = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(adapter.circleQuestLoads, greaterThan(loadsBeforeRetry));
    expect(find.text('Retry'), findsNothing);
    expect(find.textContaining('learning goal'), findsOneWidget);
    expect(find.text('Loading your circle quest…'), findsNothing);
  });
}

Future<void> _pumpLiveCircleQuest(
  WidgetTester tester,
  _CircleQuestAdapter adapter,
) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
  final dio = Dio()..httpClientAdapter = adapter;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [client.overrideWithValue(dio)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) =>
            const MaterialApp(home: CircleQuestScreen(groupId: 'demo-circle')),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _CircleQuestAdapter implements HttpClientAdapter {
  _CircleQuestAdapter({required this.failLoads});

  bool failLoads;
  int circleQuestLoads = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/api/gamification/advanced/quests/circle')) {
      circleQuestLoads += 1;
      if (failLoads) {
        return ResponseBody.fromString(
          '{"error":"unavailable"}',
          503,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        '{"empty":true,"members":[]}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (path.contains('/api/gamification/advanced/quests/family-phrase')) {
      if (failLoads) {
        return ResponseBody.fromString(
          '{"error":"unavailable"}',
          503,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        '{"empty":true}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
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

class _MissingQuestGamification extends GamificationProvider {
  @override
  GamificationState build() => GamificationState();

  @override
  CircleQuestSnapshot? get circleQuest => CircleQuestSnapshot.fromJson({
    'empty': false,
    'members': [
      {'isViewer': true},
    ],
  });

  @override
  FamilyPhraseSnapshot? get familyPhrase =>
      const FamilyPhraseSnapshot(empty: true);

  @override
  Future<void> refreshCircleQuest(String groupId) async {}
}

class _StoredZeroQuestGamification extends GamificationProvider {
  @override
  GamificationState build() => GamificationState();

  @override
  CircleQuestSnapshot? get circleQuest => CircleQuestSnapshot.fromJson({
    'empty': false,
    'goalXp': 0,
    'progressXp': 0,
    'members': [
      {'slot': 'Amina', 'isViewer': true},
    ],
  });

  @override
  FamilyPhraseSnapshot? get familyPhrase =>
      const FamilyPhraseSnapshot(empty: true);

  @override
  Future<void> refreshCircleQuest(String groupId) async {}
}
