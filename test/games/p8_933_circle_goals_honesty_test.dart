import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/circles/circle_goal_screen.dart';
import 'package:lingafriq/games/circles/circle_goal_service.dart';

class _FakeCircleGoalService extends CircleGoalService {
  _FakeCircleGoalService({
    this.snapshot,
    this.failLoads = false,
  });

  CircleWordGoalSnapshot? snapshot;
  bool failLoads;
  int loads = 0;

  @override
  Future<CircleWordGoalSnapshot> fetchGoal(String groupId) async {
    loads += 1;
    if (failLoads) {
      throw Exception('circle goal load failed');
    }
    return snapshot ??
        const CircleWordGoalSnapshot(
          empty: true,
          members: [],
        );
  }
}

Future<void> _pumpGoalScreen(
  WidgetTester tester, {
  CircleWordGoalSnapshot? snapshot,
  CircleGoalService? service,
}) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        home: CircleGoalScreen(
          groupId: 'g1',
          initialSnapshot: snapshot,
          service: service,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void _expectNoInventedMemberLabels() {
  expect(find.text('Circle learner', skipOffstage: false), findsNothing);
  expect(find.text('Learner', skipOffstage: false), findsNothing);
  expect(find.text('User', skipOffstage: false), findsNothing);
  expect(find.text('Friend', skipOffstage: false), findsNothing);
}

void main() {
  test('missing or blank member slot stays unlabeled', () {
    final missing = CircleWordGoalMemberLabel.fromJson({'isViewer': true});
    final blank = CircleWordGoalMemberLabel.fromJson({
      'slot': '   ',
      'isViewer': false,
    });
    final empty = CircleWordGoalMemberLabel.fromJson({
      'slot': '',
      'isViewer': false,
    });

    expect(missing.slot, isNull);
    expect(blank.slot, isNull);
    expect(empty.slot, isNull);
  });

  test('stored member slot is kept', () {
    final member = CircleWordGoalMemberLabel.fromJson({
      'slot': 'Amina',
      'isViewer': true,
    });
    expect(member.slot, 'Amina');
  });

  test('missing goalWords and progressWords stay unlabeled', () {
    final snap = CircleWordGoalSnapshot.fromJson({
      'empty': false,
      'members': [
        {'isViewer': true},
      ],
    });

    expect(snap.goalWords, isNull);
    expect(snap.progressWords, isNull);
  });

  test('stored 0 goalWords and progressWords are kept', () {
    final snap = CircleWordGoalSnapshot.fromJson({
      'empty': false,
      'goalWords': 0,
      'progressWords': 0,
      'members': const [],
    });

    expect(snap.goalWords, 0);
    expect(snap.progressWords, 0);
  });

  testWidgets('missing or blank slot is not labeled Circle learner', (
    tester,
  ) async {
    await _pumpGoalScreen(
      tester,
      snapshot: CircleWordGoalSnapshot.fromJson({
        'empty': false,
        'goalWords': 20,
        'progressWords': 8,
        'members': [
          {'isViewer': true},
          {'slot': '', 'isViewer': false},
          {'slot': '   ', 'isViewer': false},
        ],
      }),
    );

    expect(find.text('Circle learners'), findsOneWidget);
    _expectNoInventedMemberLabels();
    expect(find.text('Amina', skipOffstage: false), findsNothing);
  });

  testWidgets('stored slot still shows', (tester) async {
    await _pumpGoalScreen(
      tester,
      snapshot: CircleWordGoalSnapshot.fromJson({
        'empty': false,
        'goalWords': 20,
        'progressWords': 8,
        'members': [
          {'slot': 'Amina', 'isViewer': true},
        ],
      }),
    );

    expect(find.text('Amina'), findsOneWidget);
    _expectNoInventedMemberLabels();
  });

  testWidgets('missing goalWords and progressWords are not shown as 0', (
    tester,
  ) async {
    await _pumpGoalScreen(
      tester,
      snapshot: CircleWordGoalSnapshot.fromJson({
        'empty': false,
        'members': [
          {'slot': 'Amina', 'isViewer': true},
        ],
      }),
    );

    expect(find.text('Amina'), findsOneWidget);
    expect(find.textContaining('0 / 0', skipOffstage: false), findsNothing);
    expect(find.textContaining('words learned', skipOffstage: false), findsNothing);
    expect(find.textContaining('Goal:', skipOffstage: false), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('stored 0 still shows 0', (tester) async {
    await _pumpGoalScreen(
      tester,
      snapshot: CircleWordGoalSnapshot.fromJson({
        'empty': false,
        'goalWords': 0,
        'progressWords': 0,
        'members': [
          {'slot': 'Amina', 'isViewer': true},
        ],
      }),
    );

    expect(find.text('0 / 0 words learned'), findsOneWidget);
    expect(find.text('Amina'), findsOneWidget);
  });

  testWidgets('failed load shows Retry and Retry reruns the load', (
    tester,
  ) async {
    final service = _FakeCircleGoalService(
      failLoads: true,
      snapshot: const CircleWordGoalSnapshot(
        empty: false,
        goalWords: 12,
        progressWords: 3,
        members: [
          CircleWordGoalMemberLabel(slot: 'Amina', isViewer: true),
        ],
      ),
    );

    await _pumpGoalScreen(tester, service: service);

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.textContaining('Could not load goal'), findsOneWidget);
    expect(service.loads, 1);
    _expectNoInventedMemberLabels();

    service.failLoads = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(service.loads, 2);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('3 / 12 words learned'), findsOneWidget);
    expect(find.text('Amina'), findsOneWidget);
  });
}
