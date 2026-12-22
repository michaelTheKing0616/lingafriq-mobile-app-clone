import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/progress_metrics_model.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_data.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_screen.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart';
import 'package:riverpod/misc.dart' show Override;

import '../../compliance/golden_kit.dart';

final _today = DateTime(2026, 10, 29, 18);

ProgressMetrics _metrics(
  double minutes,
  DateTime at, {
  Map<String, double> activities = const {
    'lessons': 4.0,
    'games': 1.5,
    'chat': 0.75,
    'quizzes': 1.0,
  },
}) => ProgressMetrics(
  wordsLearned: 214,
  listeningHours: 3.5,
  speakingHours: 1.25,
  readingWords: 0,
  writtenWords: 0,
  knownWords: 156,
  timeSpentMinutes: minutes,
  lastUpdated: at,
  timeByActivity: activities,
);

/// Cumulative daily rows: day offset -> minutes that day.
ProgressSnapshot _snap({Map<int, int>? perDay}) {
  final days =
      perDay ?? {13: 10, 11: 20, 9: 15, 6: 12, 5: 25, 3: 8, 1: 30, 0: 18};
  final rows = <ProgressMetrics>[];
  var total = 0.0;
  for (final off in days.keys.toList()..sort((a, b) => b.compareTo(a))) {
    total += days[off]!;
    rows.add(_metrics(total, _today.subtract(Duration(days: off))));
  }
  return ProgressSnapshot(
    metrics: _metrics(total, _today),
    history: rows,
    today: _today,
  );
}

List<Override> _overrides({FutureOr<ProgressSnapshot> Function()? snap}) => [
  progressSnapshotProvider.overrideWith((ref) async => (snap ?? _snap).call()),
  progressOnlineProvider.overrideWith((ref) async => true),
  ageTierStatusProvider.overrideWith((ref) async => null),
];

Future<void> _pump(
  WidgetTester tester,
  List<Override> overrides, {
  bool settle = true,
  Widget? home,
}) async {
  tester.view.devicePixelRatio = 1;
  await pumpVariant(
    tester,
    goldenVariants.first,
    home ?? const ProgressDashboardScreen(),
    overrides: overrides,
    settle: settle,
  );
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(ProgressDashboardScreen)))!;

void main() {
  setUpAll(
    () => loadComplianceFonts(
      'test/screens/progress/progress_dashboard_widget_test.dart',
    ),
  );

  testWidgets('P-048 streak hero uses the local snapshot streak, not a stub', (
    tester,
  ) async {
    final snap = _snap();
    expect(snap.streak, 2, reason: 'fixture days 1 and 0 are consecutive');
    await _pump(tester, _overrides(snap: () => snap));
    final l = _l10n(tester);
    expect(find.byKey(const Key('pg-streak')), findsOneWidget);
    expect(find.byKey(const Key('pg-streak-count')), findsOneWidget);
    expect(find.text(l.pgStreakDays(snap.streak)), findsOneWidget);
    expect(
      find.text(
        l.pgNextGoal(snap.nextMilestone - snap.streak, snap.nextMilestone),
      ),
      findsOneWidget,
    );
    expect(find.text(l.pgMinutes(snap.thisWeekTotal)), findsOneWidget);
  });

  testWidgets('P-048 a longer local streak is shown from snapshot data', (
    tester,
  ) async {
    final snap = _snap(perDay: {4: 10, 3: 12, 2: 8, 1: 15, 0: 20});
    expect(snap.streak, 5);
    await _pump(tester, _overrides(snap: () => snap));
    final l = _l10n(tester);
    expect(find.text(l.pgStreakDays(snap.streak)), findsOneWidget);
    expect(find.text(l.pgStreakDays(2)), findsNothing);
  });

  testWidgets('P-048 error state keeps close/back and Retry', (tester) async {
    await _pump(tester, _overrides(snap: () => throw Exception('disk')));
    final l = _l10n(tester);
    expect(find.byKey(const Key('pg-error')), findsOneWidget);
    expect(find.byKey(const Key('pg-close')), findsOneWidget);
    expect(find.byKey(const Key('pg-retry')), findsOneWidget);
    expect(find.text(l.pgRetry), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('P-048 error close pops a pushed dashboard', (tester) async {
    await _pump(
      tester,
      _overrides(snap: () => throw Exception('disk')),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProgressDashboardScreen(),
                ),
              );
            },
            child: const Text('open-progress'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open-progress'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pg-error')), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    await tester.tap(find.byKey(const Key('pg-close')));
    await tester.pumpAndSettle();
    expect(find.text('open-progress'), findsOneWidget);
    expect(find.byType(ProgressDashboardScreen), findsNothing);
  });

  testWidgets('P-048 loading uses a layout-matched skeleton, not a spinner', (
    tester,
  ) async {
    await _pump(
      tester,
      _overrides(snap: () => Completer<ProgressSnapshot>().future),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('pg-loading')), findsOneWidget);
    expect(find.byKey(const Key('pg-skel-hero')), findsOneWidget);
    expect(find.byKey(const Key('pg-skel-bars')), findsOneWidget);
    expect(find.byKey(const Key('pg-skel-grid')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byKey(const Key('pg-streak')), findsNothing);
  });

  testWidgets('P-048 week bars and activity tracks are labeled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final snap = _snap();
    await _pump(tester, _overrides(snap: () => snap));
    final l = _l10n(tester);

    expect(find.bySemanticsLabel(l.pgDaily), findsOneWidget);
    // Day a11y uses the locale weekday name plus that day's snapshot minutes.
    expect(
      find.bySemanticsLabel(l.pgDayA11y('Thu', snap.thisWeek.last)),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('pg-activities')),
      120,
    );
    expect(find.text(l.pgActivities), findsOneWidget);
    expect(find.text(l.pgActLessons), findsOneWidget);
    expect(find.text(l.pgHours('4')), findsOneWidget);
    expect(find.text(l.pgActGames), findsOneWidget);
    expect(find.text(l.pgHours('1.5')), findsOneWidget);

    final activityCard = find.byKey(const Key('pg-activities'));
    final activityBars = find.descendant(
      of: activityCard,
      matching: find.byType(LinearProgressIndicator),
    );
    expect(activityBars, findsNWidgets(snap.activities.length));
    for (final entry in snap.activities) {
      final name = switch (entry.key) {
        'lessons' => l.pgActLessons,
        'games' => l.pgActGames,
        'quizzes' => l.pgActQuizzes,
        'chat' => l.pgActChat,
        _ => l.pgActOther,
      };
      expect(
        find.descendant(of: activityCard, matching: find.text(name)),
        findsOneWidget,
        reason: 'activity track for $name must keep a visible label',
      );
    }
    handle.dispose();
  });
}
