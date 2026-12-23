import 'package:dio/dio.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/screens/village/heritage_tree_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TreeGamification extends GamificationProvider {
  @override
  GamificationState build() => GamificationState();

  @override
  HeritageTreeSnapshot? get heritageTree => const HeritageTreeSnapshot(
    canDoCount: 12,
    stage: 'sapling',
    members: [CircleQuestMemberLabel(slot: 'Circle learner 1', isViewer: true)],
  );

  @override
  Future<void> refreshHeritageTree(String groupId) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('heritage_tree_title golden sapling stage', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamificationProvider.overrideWith(() => _TreeGamification()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MaterialApp(
            home: HeritageTreeScreen(groupId: 'demo-circle'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Heritage Tree'), findsWidgets);
    expect(find.textContaining('12 verified can-dos'), findsOneWidget);
  });

  testWidgets('missing member slot, stage, and can-do count stay unlabeled', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamificationProvider.overrideWith(() => _MissingTreeGamification()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MaterialApp(
            home: HeritageTreeScreen(groupId: 'demo-circle'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Heritage Tree'), findsWidgets);
    expect(find.text('Learner', skipOffstage: false), findsNothing);
    expect(find.text('User', skipOffstage: false), findsNothing);
    expect(
      find.textContaining('verified can-dos', skipOffstage: false),
      findsNothing,
    );
    expect(
      find.text('0 verified can-dos across your circle', skipOffstage: false),
      findsNothing,
    );
    expect(find.byIcon(Icons.grain, skipOffstage: false), findsNothing);
    expect(find.text('Circle learner 1', skipOffstage: false), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(find.text('Growing with you', skipOffstage: false), findsOneWidget);
    expect(find.text('Learner', skipOffstage: false), findsNothing);
  });

  testWidgets('stored slot and stored can-do count of 0 still show', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamificationProvider.overrideWith(
            () => _StoredZeroTreeGamification(),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MaterialApp(
            home: HeritageTreeScreen(groupId: 'demo-circle'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 verified can-dos across your circle'), findsOneWidget);
    expect(find.byIcon(Icons.grain), findsOneWidget);
    expect(find.text('Learner', skipOffstage: false), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(find.text('Kwame', skipOffstage: false), findsOneWidget);
    expect(find.text('Learner', skipOffstage: false), findsNothing);
  });

  testWidgets(
    'failed Heritage Tree load shows Retry and does not stay on Loading',
    (tester) async {
      final adapter = _HeritageTreeAdapter(failLoads: true);
      await _pumpLiveHeritageTree(tester, adapter);

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Growing your tree…'), findsNothing);
      expect(find.textContaining('verified can-dos'), findsNothing);
      expect(find.text('Learner', skipOffstage: false), findsNothing);
      expect(find.text('User', skipOffstage: false), findsNothing);
    },
  );

  testWidgets('Retry reruns the Heritage Tree load', (tester) async {
    final adapter = _HeritageTreeAdapter(failLoads: true);
    await _pumpLiveHeritageTree(tester, adapter);

    expect(find.text('Retry'), findsOneWidget);
    final loadsBeforeRetry = adapter.heritageTreeLoads;
    expect(loadsBeforeRetry, greaterThan(0));

    adapter.failLoads = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(adapter.heritageTreeLoads, greaterThan(loadsBeforeRetry));
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Growing your tree…'), findsNothing);
    expect(find.text('Heritage Tree'), findsWidgets);
    expect(find.text('0 verified can-dos across your circle'), findsOneWidget);
  });
}

Future<void> _pumpLiveHeritageTree(
  WidgetTester tester,
  _HeritageTreeAdapter adapter,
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
            const MaterialApp(home: HeritageTreeScreen(groupId: 'demo-circle')),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _HeritageTreeAdapter implements HttpClientAdapter {
  _HeritageTreeAdapter({required this.failLoads});

  bool failLoads;
  int heritageTreeLoads = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/api/gamification/advanced/quests/heritage-tree')) {
      heritageTreeLoads += 1;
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
        '{"canDoCount":0,"stage":"seed","members":[]}',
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

class _MissingTreeGamification extends GamificationProvider {
  @override
  GamificationState build() => GamificationState();

  @override
  HeritageTreeSnapshot? get heritageTree => HeritageTreeSnapshot.fromJson({
    'members': [
      {'isViewer': true},
    ],
  });

  @override
  Future<void> refreshHeritageTree(String groupId) async {}
}

class _StoredZeroTreeGamification extends GamificationProvider {
  @override
  GamificationState build() => GamificationState();

  @override
  HeritageTreeSnapshot? get heritageTree => HeritageTreeSnapshot.fromJson({
    'canDoCount': 0,
    'stage': 'seed',
    'members': [
      {'slot': 'Kwame', 'isViewer': true},
    ],
  });

  @override
  Future<void> refreshHeritageTree(String groupId) async {}
}
