import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/gamification_services_provider.dart';
import 'package:lingafriq/screens/classroom/classroom_notes_screen.dart';
import 'package:lingafriq/screens/classroom/classroom_privacy_screen.dart';
import 'package:lingafriq/screens/classroom/classroom_roster_screen.dart';
import 'package:lingafriq/screens/classroom/speaker_queue_screen.dart';
import 'package:lingafriq/services/classroom/classroom_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

class _FakeClassroom extends ClassroomService {
  _FakeClassroom({
    this.roster = const <Map<String, dynamic>>[],
    this.classroom,
    this.queue,
    this.notesMeta,
    this.failRoster = false,
    this.failQueue = false,
  }) : super(Dio());

  List<Map<String, dynamic>> roster;
  Map<String, dynamic>? classroom;
  Map<String, dynamic>? queue;
  Map<String, dynamic>? notesMeta;
  bool failRoster;
  bool failQueue;
  int rosterLoads = 0;
  int queueLoads = 0;
  int notesLoads = 0;
  int privacyLoads = 0;

  @override
  Future<Map<String, dynamic>> getRosterV2(String tribeId) async {
    rosterLoads += 1;
    if (failRoster && rosterLoads == 1) {
      throw Exception('down');
    }
    return <String, dynamic>{
      'classroom': classroom ??
          <String, dynamic>{
            'privacy': <String, dynamic>{'share_roster_emails': false},
          },
      'roster': roster,
    };
  }

  @override
  Future<({Map<String, dynamic>? meta, List<Map<String, dynamic>> notes})>
      listNotes(String tribeId) async {
    notesLoads += 1;
    return (meta: notesMeta, notes: const <Map<String, dynamic>>[]);
  }

  @override
  Future<Map<String, dynamic>> getSpeakerQueue(String tribeId) async {
    queueLoads += 1;
    if (failQueue && queueLoads == 1) {
      throw Exception('down');
    }
    return queue ??
        <String, dynamic>{
          'is_host': false,
          'waiting': const <Map<String, dynamic>>[],
          'queue_total': 0,
        };
  }

  @override
  Future<Map<String, dynamic>> getPrivacyV2(String tribeId) async {
    privacyLoads += 1;
    return <String, dynamic>{
      'privacy': <String, dynamic>{
        'share_roster_names': true,
        'share_roster_emails': false,
      },
    };
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  required ClassroomService classroom,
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
    classroomServiceProvider.overrideWithValue(classroom),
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

  testWidgets('roster title keeps a stored tribe name', (tester) async {
    await _pump(
      tester,
      const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
      classroom: _FakeClassroom(),
    );
    await _flush(tester);

    expect(find.text('Roster: Igbo Circle'), findsOneWidget);
    expect(find.text('Classroom'), findsNothing);
  });

  testWidgets('roster title leaves a missing or blank tribe name unlabeled', (
    tester,
  ) async {
    await _pump(
      tester,
      const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: ''),
      classroom: _FakeClassroom(),
    );
    await _flush(tester);

    expect(find.text('Roster'), findsOneWidget);
    expect(find.text('Roster: Classroom'), findsNothing);
    expect(find.text('Classroom'), findsNothing);
  });

  testWidgets('roster rows leave a missing or blank username unlabeled', (
    tester,
  ) async {
    await _pump(
      tester,
      const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
      classroom: _FakeClassroom(
        roster: <Map<String, dynamic>>[
          <String, dynamic>{'role': 'member'},
          <String, dynamic>{'username': '  ', 'role': 'member'},
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('Learner'), findsNothing);
    expect(find.text('Classroom'), findsNothing);
    expect(find.text('?'), findsNothing);
  });

  testWidgets('nameless roster avatar is not ? or Learner', (tester) async {
    await _pump(
      tester,
      const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
      classroom: _FakeClassroom(
        roster: <Map<String, dynamic>>[
          <String, dynamic>{},
          <String, dynamic>{'username': '  '},
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('?'), findsNothing);
    expect(find.text('Learner'), findsNothing);
    expect(find.text('Classroom'), findsNothing);
  });

  testWidgets('missing roster role is not labeled member', (tester) async {
    await _pump(
      tester,
      const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
      classroom: _FakeClassroom(
        roster: <Map<String, dynamic>>[
          <String, dynamic>{'username': 'ngozi.a'},
          <String, dynamic>{'username': 'tunde.b', 'role': '  '},
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('ngozi.a'), findsOneWidget);
    expect(find.text('tunde.b'), findsOneWidget);
    expect(find.text('member'), findsNothing);
    expect(find.text('Learner'), findsNothing);
  });

  testWidgets('stored roster role still shows', (tester) async {
    await _pump(
      tester,
      const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
      classroom: _FakeClassroom(
        roster: <Map<String, dynamic>>[
          <String, dynamic>{'username': 'ngozi.a', 'role': 'teacher'},
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('ngozi.a'), findsOneWidget);
    expect(find.text('teacher'), findsOneWidget);
    expect(find.text('member'), findsNothing);
  });

  testWidgets(
    'missing stored roster member count stays unlabeled',
    (tester) async {
      await _pump(
        tester,
        const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
        classroom: _FakeClassroom(
          roster: <Map<String, dynamic>>[
            <String, dynamic>{'username': 'ngozi.a', 'role': 'member'},
            <String, dynamic>{'username': 'tunde.b', 'role': 'member'},
          ],
        ),
      );
      await _flush(tester);

      expect(find.text('Learners: 2'), findsNothing);
      expect(find.text('Learners: 0'), findsNothing);
      expect(find.textContaining('Learners:'), findsNothing);
    },
  );

  testWidgets('stored roster member count still shows, including 0', (
    tester,
  ) async {
    await _pump(
      tester,
      const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
      classroom: _FakeClassroom(
        classroom: <String, dynamic>{
          'privacy': <String, dynamic>{'share_roster_emails': false},
          'members_count': 0,
        },
        roster: <Map<String, dynamic>>[
          <String, dynamic>{'username': 'ngozi.a', 'role': 'member'},
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('Learners: 0'), findsOneWidget);
    expect(find.text('Learners: 1'), findsNothing);
  });

  testWidgets('roster rows still show a stored username', (tester) async {
    await _pump(
      tester,
      const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
      classroom: _FakeClassroom(
        roster: <Map<String, dynamic>>[
          <String, dynamic>{'username': 'ngozi.a', 'role': 'member'},
        ],
      ),
    );
    await _flush(tester);

    expect(find.text('ngozi.a'), findsOneWidget);
    expect(find.text('Learner'), findsNothing);
  });

  testWidgets('failed roster load shows Retry, not Try again', (tester) async {
    final classroom = _FakeClassroom(
      failRoster: true,
      roster: <Map<String, dynamic>>[
        <String, dynamic>{'username': 'tunde.b', 'role': 'member'},
      ],
    );
    await _pump(
      tester,
      const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
      classroom: classroom,
    );
    await _flush(tester);

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);

    await tester.tap(find.text('Retry'));
    await _flush(tester);

    expect(find.text('tunde.b'), findsOneWidget);
    expect(classroom.rosterLoads, 2);
  });

  testWidgets('privacy title keeps a stored tribe name', (tester) async {
    await _pump(
      tester,
      const ClassroomPrivacyScreen(tribeId: 'tribe-1', tribeName: 'Igbo Circle'),
      classroom: _FakeClassroom(),
    );
    await _flush(tester);

    expect(find.text('Privacy: Igbo Circle'), findsOneWidget);
    expect(find.text('Classroom'), findsNothing);
  });

  testWidgets('privacy title leaves a missing or blank tribe name unlabeled', (
    tester,
  ) async {
    await _pump(
      tester,
      const ClassroomPrivacyScreen(tribeId: 'tribe-1', tribeName: '  '),
      classroom: _FakeClassroom(),
    );
    await _flush(tester);

    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('Privacy: Classroom'), findsNothing);
    expect(find.text('Classroom'), findsNothing);
  });

  testWidgets(
    'speaker-queue rows leave a missing or blank display name unlabeled',
    (tester) async {
      await _pump(
        tester,
        const SpeakerQueueScreen(
          initialTribeId: 'tribe-1',
          initialRoomName: 'Igbo Circle',
        ),
        classroom: _FakeClassroom(
          queue: <String, dynamic>{
            'is_host': false,
            'speaking': <String, dynamic>{'id': 's1'},
            'waiting': <Map<String, dynamic>>[
              <String, dynamic>{'id': 'w1'},
              <String, dynamic>{'id': 'w2', 'display_name': '  '},
            ],
            'queue_total': 2,
          },
        ),
      );
      await _flush(tester);

      expect(find.text('Igbo Circle'), findsOneWidget);
      expect(find.text('Learner'), findsNothing);
      expect(find.text('Classroom'), findsNothing);
    },
  );

  testWidgets('speaker-queue rows still show a stored display name', (
    tester,
  ) async {
    await _pump(
      tester,
      const SpeakerQueueScreen(
        initialTribeId: 'tribe-1',
        initialRoomName: 'Igbo Circle',
      ),
      classroom: _FakeClassroom(
        queue: <String, dynamic>{
          'is_host': false,
          'speaking': <String, dynamic>{
            'id': 's1',
            'display_name': 'Ngozi A.',
          },
          'waiting': <Map<String, dynamic>>[
            <String, dynamic>{'id': 'w1', 'display_name': 'Tunde B.'},
          ],
          'queue_total': 1,
        },
      ),
    );
    await _flush(tester);

    expect(find.text('Ngozi A.'), findsOneWidget);
    expect(find.text('Tunde B.'), findsOneWidget);
    expect(find.text('Learner'), findsNothing);
  });

  testWidgets('failed speaker-queue load shows Retry, not Try again', (
    tester,
  ) async {
    final classroom = _FakeClassroom(
      failQueue: true,
      queue: <String, dynamic>{
        'is_host': false,
        'waiting': const <Map<String, dynamic>>[],
        'queue_total': 0,
      },
    );
    await _pump(
      tester,
      const SpeakerQueueScreen(
        initialTribeId: 'tribe-1',
        initialRoomName: 'Igbo Circle',
      ),
      classroom: classroom,
    );
    await _flush(tester);

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);

    await tester.tap(find.text('Retry'));
    await _flush(tester);

    expect(find.text('Now speaking'), findsOneWidget);
    expect(classroom.queueLoads, greaterThanOrEqualTo(2));
  });

  testWidgets(
    'speaker-queue missing or blank tribe_name does not become Classroom',
    (tester) async {
      await _pump(
        tester,
        const SpeakerQueueScreen(
          initialTribeId: 'tribe-1',
          initialRoomName: 'Igbo Circle',
        ),
        classroom: _FakeClassroom(
          queue: <String, dynamic>{
            'is_host': false,
            'tribe_name': '  ',
            'waiting': const <Map<String, dynamic>>[],
            'queue_total': 0,
          },
        ),
      );
      await _flush(tester);

      expect(find.text('Igbo Circle'), findsOneWidget);
      expect(find.text('Classroom'), findsNothing);
    },
  );

  testWidgets(
    'missing stored queue_total stays unlabeled and does not use waiting length',
    (tester) async {
      await _pump(
        tester,
        const SpeakerQueueScreen(
          initialTribeId: 'tribe-1',
          initialRoomName: 'Igbo Circle',
        ),
        classroom: _FakeClassroom(
          queue: <String, dynamic>{
            'is_host': false,
            'waiting': <Map<String, dynamic>>[
              <String, dynamic>{'id': 'w1', 'display_name': 'Tunde B.'},
              <String, dynamic>{'id': 'w2', 'display_name': 'Ngozi A.'},
            ],
          },
        ),
      );
      await _flush(tester);

      expect(find.text('2 in queue'), findsNothing);
      expect(find.text('0 in queue'), findsNothing);
      expect(find.textContaining('in queue'), findsNothing);
      expect(find.text('2 waiting'), findsOneWidget);
      expect(find.text('Tunde B.'), findsOneWidget);
      expect(find.text('Ngozi A.'), findsOneWidget);
    },
  );

  testWidgets('stored queue_total still shows, including 0', (tester) async {
    await _pump(
      tester,
      const SpeakerQueueScreen(
        initialTribeId: 'tribe-1',
        initialRoomName: 'Igbo Circle',
      ),
      classroom: _FakeClassroom(
        queue: <String, dynamic>{
          'is_host': false,
          'waiting': <Map<String, dynamic>>[
            <String, dynamic>{'id': 'w1', 'display_name': 'Tunde B.'},
          ],
          'queue_total': 0,
        },
      ),
    );
    await _flush(tester);

    expect(find.text('0 in queue'), findsOneWidget);
    expect(find.text('1 in queue'), findsNothing);
    expect(find.text('1 waiting'), findsOneWidget);
  });

  testWidgets('speaker-queue stored tribe_name still shows', (tester) async {
    await _pump(
      tester,
      const SpeakerQueueScreen(initialTribeId: 'tribe-1'),
      classroom: _FakeClassroom(
        queue: <String, dynamic>{
          'is_host': false,
          'tribe_name': 'Hausa Circle',
          'waiting': const <Map<String, dynamic>>[],
          'queue_total': 0,
        },
      ),
    );
    await _flush(tester);

    expect(find.text('Hausa Circle'), findsOneWidget);
    expect(find.text('Classroom'), findsNothing);
  });

  testWidgets(
    'notes missing or blank tribe_name does not become Classroom',
    (tester) async {
      await _pump(
        tester,
        const ClassroomNotesScreen(
          initialTribeId: 'tribe-1',
          initialRoomName: 'Igbo Circle',
        ),
        classroom: _FakeClassroom(
          notesMeta: <String, dynamic>{'tribe_name': ''},
        ),
      );
      await _flush(tester);

      expect(find.text('Igbo Circle'), findsOneWidget);
      expect(find.text('Classroom'), findsNothing);
    },
  );

  testWidgets('notes stored tribe_name still shows', (tester) async {
    await _pump(
      tester,
      const ClassroomNotesScreen(initialTribeId: 'tribe-1'),
      classroom: _FakeClassroom(
        notesMeta: <String, dynamic>{'tribe_name': 'Hausa Circle'},
      ),
    );
    await _flush(tester);

    expect(find.text('Hausa Circle'), findsOneWidget);
    expect(find.text('Classroom'), findsNothing);
  });
}
