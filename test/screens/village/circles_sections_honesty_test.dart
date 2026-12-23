import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/circles_screen.dart';

Widget _host(Widget home) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _pumpLoaded(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _pumpCircles(
  WidgetTester tester,
  Future<Object?> Function() fetchCircles,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(_host(CirclesScreen(fetchCircles: fetchCircles)));
  await _pumpLoaded(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('missing circle name is not shown as Circle', (tester) async {
    await _pumpCircles(
      tester,
      () async => {
        'ok': true,
        'circles': [
          {'id': 'c-missing-name', 'status': 'open', 'member_count': 4},
        ],
      },
    );

    expect(find.text('Circle'), findsNothing);
    expect(find.text('4 members'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('missing circle status is not shown as Starting soon', (
    tester,
  ) async {
    await _pumpCircles(
      tester,
      () async => {
        'ok': true,
        'circles': [
          {'id': 'c-missing-status', 'name': 'Study circle', 'member_count': 4},
        ],
      },
    );

    expect(find.text('Study circle'), findsOneWidget);
    expect(find.text('Starting soon'), findsNothing);
    expect(find.text('Open'), findsNothing);
    expect(find.text('4 members'), findsOneWidget);
  });

  testWidgets('missing member_count is not shown as 0', (tester) async {
    await _pumpCircles(
      tester,
      () async => {
        'ok': true,
        'circles': [
          {
            'id': 'c-missing-count',
            'name': 'Study circle',
            'status': 'open',
            'max_members': 12,
          },
        ],
      },
    );

    expect(find.text('Study circle'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(find.textContaining('0 of'), findsNothing);
    expect(find.textContaining('0 members'), findsNothing);
    expect(find.text('50'), findsNothing);
    expect(find.text('5'), findsNothing);
  });

  testWidgets('stored member_count of 0 still shows 0', (tester) async {
    await _pumpCircles(
      tester,
      () async => {
        'ok': true,
        'circles': [
          {
            'id': 'c-zero',
            'name': 'Study circle',
            'status': 'open',
            'member_count': 0,
            'max_members': 12,
          },
        ],
      },
    );

    expect(find.text('0 of 12 members · Open'), findsOneWidget);
  });

  testWidgets(
    'joined and suggested sections appear only when those lists exist',
    (tester) async {
      await _pumpCircles(
        tester,
        () async => {
          'ok': true,
          'circles': [
            {'id': 'c1', 'name': 'Joined circle'},
            {'id': 'c2', 'name': 'Suggested circle'},
          ],
          'joined': [
            {'id': 'c1', 'name': 'Joined circle', 'section': 'joined'},
          ],
          'suggested': [
            {'id': 'c2', 'name': 'Suggested circle', 'section': 'suggested'},
          ],
        },
      );

      expect(find.byKey(const ValueKey('gcir-section-joined')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('gcir-section-suggested')),
        findsOneWidget,
      );
      expect(find.text('Joined'), findsOneWidget);
      expect(find.text('Suggested'), findsOneWidget);
      expect(find.text('Joined circle'), findsOneWidget);
      expect(find.text('Suggested circle'), findsOneWidget);
    },
  );

  testWidgets('empty suggested list hides the Suggested section', (
    tester,
  ) async {
    await _pumpCircles(
      tester,
      () async => {
        'ok': true,
        'circles': [
          {'id': 'c1', 'name': 'Joined circle'},
        ],
        'joined': [
          {'id': 'c1', 'name': 'Joined circle'},
        ],
        'suggested': <Object>[],
      },
    );

    expect(find.byKey(const ValueKey('gcir-section-joined')), findsOneWidget);
    expect(find.byKey(const ValueKey('gcir-section-suggested')), findsNothing);
    expect(find.text('Suggested'), findsNothing);
    expect(find.text('Joined circle'), findsOneWidget);
  });

  testWidgets(
    'older circles-only payload lists stored circles without section headers',
    (tester) async {
      await _pumpCircles(
        tester,
        () async => {
          'ok': true,
          'circles': [
            {'id': 'c1', 'name': 'Yoruba beginners'},
            {'id': 'c2', 'name': 'Swahili stories'},
          ],
        },
      );

      expect(find.text('Yoruba beginners'), findsOneWidget);
      expect(find.text('Swahili stories'), findsOneWidget);
      expect(find.text('Joined'), findsNothing);
      expect(find.text('Suggested'), findsNothing);
      expect(find.byKey(const ValueKey('gcir-section-joined')), findsNothing);
      expect(
        find.byKey(const ValueKey('gcir-section-suggested')),
        findsNothing,
      );
    },
  );

  testWidgets('failed load shows Retry, not Try again', (tester) async {
    await _pumpCircles(tester, () async => {'ok': false});

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.byKey(const ValueKey('gcir-error')), findsOneWidget);
  });

  testWidgets('empty state keeps join and explore actions', (tester) async {
    await _pumpCircles(
      tester,
      () async => {
        'ok': true,
        'circles': <Object>[],
        'joined': <Object>[],
        'suggested': <Object>[],
      },
    );

    expect(find.text('Join with a class code'), findsOneWidget);
    expect(find.text('Explore villages'), findsOneWidget);
    expect(find.byKey(const ValueKey('gcir-join-code')), findsOneWidget);
    expect(find.byKey(const ValueKey('gcir-explore')), findsOneWidget);
  });
}
