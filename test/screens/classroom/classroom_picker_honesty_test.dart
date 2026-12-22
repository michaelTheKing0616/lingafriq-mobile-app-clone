import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/gamification_services_provider.dart';
import 'package:lingafriq/screens/classroom/classroom_notes_screen.dart';
import 'package:lingafriq/screens/classroom/speaker_queue_screen.dart';
import 'package:lingafriq/services/classroom/classroom_service.dart';
import 'package:lingafriq/services/gamification/tribes_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

const List<String> _fakeSpeakers = <String>[
  'Adeola K.',
  'Chidi O.',
  'Amina N.',
];

const List<String> _fakeListeners = <String>[
  'Fatima B.',
  'Sipho M.',
  'Selam T.',
  'Kofi A.',
  'Ngozi E.',
  'Yaw M.',
  'Zainab K.',
  'Thabo R.',
];

const List<String> _fakeVocab = <String>[
  'Bawo ni',
  'Ẹ kú àárọ̀',
  'Ẹ ṣé',
  'Ọdún ló',
  'Ẹ kú ilé',
  'How are you',
  'Good morning',
];

void _expectNoFakeClassroomSurface() {
  for (final name in _fakeSpeakers) {
    expect(find.text(name), findsNothing);
  }
  for (final name in _fakeListeners) {
    expect(find.text(name), findsNothing);
    expect(find.text(name.split(' ').first), findsNothing);
  }
  for (final word in _fakeVocab) {
    expect(find.text(word), findsNothing);
  }
  expect(find.text('Yoruba Conversations'), findsNothing);
  expect(find.text('Try again'), findsNothing);
}

class _FakeTribes extends TribesService {
  _FakeTribes({
    this.tribes = const <Map<String, dynamic>>[],
    this.failFirst = false,
  }) : super(Dio());

  List<Map<String, dynamic>> tribes;
  bool failFirst;
  int loads = 0;

  @override
  Future<List<Map<String, dynamic>>> getAllTribes({
    String? languageTag,
    bool includeClassrooms = false,
  }) async {
    loads += 1;
    if (failFirst && loads == 1) {
      throw Exception('down');
    }
    return tribes;
  }
}

class _FakeClassroom extends ClassroomService {
  _FakeClassroom() : super(Dio());

  @override
  Future<({Map<String, dynamic>? meta, List<Map<String, dynamic>> notes})>
      listNotes(String tribeId) async {
    return (meta: null, notes: const <Map<String, dynamic>>[]);
  }

  @override
  Future<Map<String, dynamic>> getSpeakerQueue(String tribeId) async {
    return <String, dynamic>{
      'is_host': false,
      'waiting': const <Map<String, dynamic>>[],
      'queue_total': 0,
    };
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  required TribesService tribes,
  ClassroomService? classroom,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 1400);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  SharedPreferences.setMockInitialValues(<String, Object>{
    'registration_age_band': 'adult',
  });
  final overrides = <Override>[
    tribesServiceProvider.overrideWithValue(tribes),
    if (classroom != null) classroomServiceProvider.overrideWithValue(classroom),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: ScreenUtilInit(
        designSize: const Size(390, 1400),
        builder: (_, __) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    ),
  );
}

Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('notes picker shows a stored classroom name only', (tester) async {
    await _pump(
      tester,
      const ClassroomNotesScreen(),
      tribes: _FakeTribes(
        tribes: [
          {
            'id': 'tribe-1',
            'name': 'Igbo Circle',
            'language_tag': 'ig',
            'is_classroom': true,
          },
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('Choose a classroom'), findsOneWidget);
    expect(find.text('Igbo Circle'), findsOneWidget);
    expect(find.byKey(const ValueKey('notes-picker-room-title')), findsOneWidget);
    expect(find.text('Classroom'), findsNothing);
    _expectNoFakeClassroomSurface();
  });

  testWidgets('notes picker leaves a missing or blank name unlabeled', (
    tester,
  ) async {
    await _pump(
      tester,
      const ClassroomNotesScreen(),
      tribes: _FakeTribes(
        tribes: [
          {
            'id': 'tribe-missing',
            'language_tag': 'yo',
            'is_classroom': true,
          },
          {
            'id': 'tribe-blank',
            'name': '  ',
            'language_tag': 'ha',
            'is_classroom': true,
          },
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('YO'), findsOneWidget);
    expect(find.text('HA'), findsOneWidget);
    expect(find.text('Classroom'), findsNothing);
    expect(find.byKey(const ValueKey('notes-picker-room-title')), findsNothing);
    _expectNoFakeClassroomSurface();
  });

  testWidgets('failed notes picker load shows Retry, not Try again', (
    tester,
  ) async {
    final tribes = _FakeTribes(
      failFirst: true,
      tribes: [
        {
          'id': 'tribe-2',
          'name': 'Hausa Circle',
          'language_tag': 'ha',
          'is_classroom': true,
        },
      ],
    );
    await _pump(tester, const ClassroomNotesScreen(), tribes: tribes);
    await _flush(tester);

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Classroom'), findsNothing);

    await tester.tap(find.text('Retry'));
    await _flush(tester);

    expect(find.text('Hausa Circle'), findsOneWidget);
    expect(tribes.loads, 2);
    _expectNoFakeClassroomSurface();
  });

  testWidgets('selecting a nameless notes row does not invent Classroom', (
    tester,
  ) async {
    await _pump(
      tester,
      const ClassroomNotesScreen(),
      tribes: _FakeTribes(
        tribes: [
          {
            'id': 'tribe-missing',
            'language_tag': 'yo',
            'is_classroom': true,
          },
        ],
      ),
      classroom: _FakeClassroom(),
    );
    await _flush(tester);

    await tester.tap(find.text('YO'));
    await _flush(tester);

    expect(find.text('Classroom notes'), findsOneWidget);
    expect(find.text('Classroom'), findsNothing);
    _expectNoFakeClassroomSurface();
  });

  testWidgets('speaker-queue picker shows a stored classroom name only', (
    tester,
  ) async {
    await _pump(
      tester,
      const SpeakerQueueScreen(),
      tribes: _FakeTribes(
        tribes: [
          {
            'id': 'tribe-1',
            'name': 'Igbo Circle',
            'language_tag': 'ig',
            'is_classroom': true,
          },
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('Choose a classroom'), findsOneWidget);
    expect(find.text('Igbo Circle'), findsOneWidget);
    expect(find.byKey(const ValueKey('queue-picker-room-title')), findsOneWidget);
    expect(find.text('Classroom'), findsNothing);
    _expectNoFakeClassroomSurface();
  });

  testWidgets('speaker-queue picker leaves a missing or blank name unlabeled', (
    tester,
  ) async {
    await _pump(
      tester,
      const SpeakerQueueScreen(),
      tribes: _FakeTribes(
        tribes: [
          {
            'id': 'tribe-missing',
            'language_tag': 'yo',
            'is_classroom': true,
          },
          {
            'id': 'tribe-blank',
            'name': '  ',
            'language_tag': 'ha',
            'is_classroom': true,
          },
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('YO'), findsOneWidget);
    expect(find.text('HA'), findsOneWidget);
    expect(find.text('Classroom'), findsNothing);
    expect(find.byKey(const ValueKey('queue-picker-room-title')), findsNothing);
    _expectNoFakeClassroomSurface();
  });

  testWidgets('failed speaker-queue picker load shows Retry, not Try again', (
    tester,
  ) async {
    final tribes = _FakeTribes(
      failFirst: true,
      tribes: [
        {
          'id': 'tribe-2',
          'name': 'Hausa Circle',
          'language_tag': 'ha',
          'is_classroom': true,
        },
      ],
    );
    await _pump(tester, const SpeakerQueueScreen(), tribes: tribes);
    await _flush(tester);

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Classroom'), findsNothing);

    await tester.tap(find.text('Retry'));
    await _flush(tester);

    expect(find.text('Hausa Circle'), findsOneWidget);
    expect(tribes.loads, 2);
    _expectNoFakeClassroomSurface();
  });

  testWidgets('selecting a nameless queue row does not invent Classroom', (
    tester,
  ) async {
    await _pump(
      tester,
      const SpeakerQueueScreen(),
      tribes: _FakeTribes(
        tribes: [
          {
            'id': 'tribe-missing',
            'language_tag': 'yo',
            'is_classroom': true,
          },
        ],
      ),
      classroom: _FakeClassroom(),
    );
    await _flush(tester);

    await tester.tap(find.text('YO'));
    await _flush(tester);

    expect(find.text('Speaker queue'), findsWidgets);
    expect(find.text('Classroom'), findsNothing);
    _expectNoFakeClassroomSurface();
  });
}
