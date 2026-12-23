import 'package:lingafriq/providers/gamification_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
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

  testWidgets('missing member slot, stage, and can-do count stay unlabeled',
      (tester) async {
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
    expect(find.textContaining('verified can-dos', skipOffstage: false), findsNothing);
    expect(find.text('0 verified can-dos across your circle', skipOffstage: false), findsNothing);
    expect(find.byIcon(Icons.grain, skipOffstage: false), findsNothing);
    expect(find.text('Circle learner 1', skipOffstage: false), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(find.text('Growing with you', skipOffstage: false), findsOneWidget);
    expect(find.text('Learner', skipOffstage: false), findsNothing);
  });

  testWidgets('stored slot and stored can-do count of 0 still show',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gamificationProvider.overrideWith(() => _StoredZeroTreeGamification()),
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
