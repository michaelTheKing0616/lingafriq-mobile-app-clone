import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/village/square_screen.dart';
import 'package:lingafriq/services/capability_gate.dart';

CapabilityGate _adultGate() {
  return CapabilityGate(
    get: (_) async => {
      'ok': true,
      'capabilities': {
        'is_minor': false,
        'public_snap_feed': true,
      },
    },
  );
}

Future<void> _pumpSquare(
  WidgetTester tester, {
  required CapabilityGate gate,
  Future<Map<String, dynamic>> Function()? feedLoader,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => SquareScreen(
              capabilityGate: gate,
              feedLoader: feedLoader,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
  await tester.pump();
}

void _expectNoInventedAuthor() {
  expect(find.text('Learner'), findsNothing);
  expect(find.text('User'), findsNothing);
  expect(find.text('Someone'), findsNothing);
  expect(find.text('Anonymous'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SquareScreen minor-blocked state', (tester) async {
    final gate = CapabilityGate(
      get: (_) async => {
        'ok': true,
        'capabilities': {
          'is_minor': true,
          'public_snap_feed': false,
          'snaps': false,
          'ads': false,
          'purchases': false,
        },
      },
    );

    await _pumpSquare(tester, gate: gate);

    expect(find.text('Language Square'), findsOneWidget);
    expect(find.textContaining('public Square'), findsOneWidget);
    expect(find.text('Share'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('SquareScreen shows feed with language tag', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => {
        'ok': true,
        'read_only': false,
        'posts': [
          {
            'id': 'p1',
            'author_display': 'Amara',
            'author_object_id': 'abc',
            'language_tag': 'yo',
            'body': 'Ẹ kú àárọ̀',
          },
        ],
      },
    );

    expect(find.text('YO'), findsOneWidget);
    expect(find.text('Amara'), findsOneWidget);
    expect(find.bySemanticsLabel('Open Tone Lens for Ẹ'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('missing or blank author stays unlabeled', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => {
        'ok': true,
        'read_only': false,
        'posts': [
          {
            'id': 'p-missing-author',
            'author_object_id': 'abc',
            'language_tag': 'ig',
            'body': 'Ndewo',
          },
          {
            'id': 'p-blank-author',
            'author_display': '   ',
            'author_object_id': 'def',
            'language_tag': 'ha',
            'body': 'Sannu',
          },
        ],
      },
    );

    expect(find.text('Ndewo'), findsOneWidget);
    expect(find.text('Sannu'), findsOneWidget);
    expect(find.text('IG'), findsOneWidget);
    expect(find.text('HA'), findsOneWidget);
    _expectNoInventedAuthor();

    await _unmount(tester);
  });

  testWidgets('stored author still shows', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => {
        'ok': true,
        'read_only': false,
        'posts': [
          {
            'id': 'p-named',
            'author_display': 'Amara',
            'author_object_id': 'abc',
            'language_tag': 'yo',
            'body': 'Ẹ kú àárọ̀',
          },
        ],
      },
    );

    expect(find.text('Amara'), findsOneWidget);
    _expectNoInventedAuthor();

    await _unmount(tester);
  });

  testWidgets('missing or blank language does not default to yo', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => {
        'ok': true,
        'read_only': false,
        'posts': [
          {
            'id': 'p-missing-lang',
            'author_display': 'Amara',
            'author_object_id': 'abc',
            'body': 'Ẹ kú àárọ̀',
          },
          {
            'id': 'p-blank-lang',
            'author_display': 'Kofi',
            'author_object_id': 'def',
            'language_tag': '  ',
            'body': 'Akwaaba',
          },
        ],
      },
    );

    expect(find.text('Amara'), findsOneWidget);
    expect(find.text('Kofi'), findsOneWidget);
    expect(find.text('Ẹ kú àárọ̀'), findsOneWidget);
    expect(find.text('Akwaaba'), findsOneWidget);
    expect(find.text('YO'), findsNothing);
    expect(find.textContaining('Yoruba'), findsNothing);
    expect(find.textContaining('Yorùbá'), findsNothing);
    expect(find.bySemanticsLabel('Open Tone Lens for Ẹ'), findsNothing);
    expect(find.bySemanticsLabel('Open Tone Lens for Akwaaba'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('stored yo still uses the stored language', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => {
        'ok': true,
        'read_only': false,
        'posts': [
          {
            'id': 'p-yo',
            'author_display': 'Amara',
            'author_object_id': 'abc',
            'language_tag': 'yo',
            'body': 'Ẹ kú àárọ̀',
          },
        ],
      },
    );

    expect(find.text('YO'), findsOneWidget);
    expect(find.bySemanticsLabel('Open Tone Lens for Ẹ'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('failed load shows Retry, not Try again', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => {
        'ok': false,
        'posts': <Map<String, dynamic>>[],
      },
    );

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Amara'), findsNothing);
    _expectNoInventedAuthor();

    await _unmount(tester);
  });
}
