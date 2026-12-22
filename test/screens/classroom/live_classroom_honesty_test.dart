import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/classroom/live_classroom_screen.dart';
import 'package:lingafriq/screens/home_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('voice-messages')) {
      return ResponseBody.fromString(
        '{"error":"voice-messages must not be requested"}',
        500,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (path.contains('/api/tribes')) {
      return ResponseBody.fromString(
        '{"success":true,"data":['
        '{"id":"tribe-1","name":"Igbo Circle","language_tag":"ig",'
        '"members_count":7,"is_classroom":true}'
        ']}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{"success":true,"data":[]}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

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
  expect(find.text('11'), findsNothing);
}

bool _requestedVoiceMessages(_RecordingAdapter adapter) {
  return adapter.requests.any((request) {
    final path = request.path;
    final uriPath = request.uri.path;
    return path.contains('/voice-messages') ||
        uriPath.contains('/voice-messages') ||
        path.contains('voice-messages') ||
        uriPath.contains('voice-messages') ||
        (path.contains('/api/villages/') && path.contains('voice-messages')) ||
        (uriPath.contains('/api/villages/') && uriPath.contains('voice-messages'));
  });
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  List<Override> overrides = const [],
  String? ageBand = 'adult',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 1400);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  SharedPreferences.setMockInitialValues(
    ageBand == null
        ? <String, Object>{}
        : <String, Object>{'registration_age_band': ageBand},
  );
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

  late _RecordingAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = _RecordingAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('missing room title is not labeled Yoruba Conversations', () {
    expect(
      liveClassroomRoomTitle(
        roomName: null,
        tribeName: null,
        fallback: 'Live Classroom',
      ),
      'Live Classroom',
    );
    expect(
      liveClassroomRoomTitle(
        roomName: '  ',
        tribeName: '',
        fallback: 'Live Classroom',
      ),
      isNot('Yoruba Conversations'),
    );
    expect(
      liveClassroomRoomTitle(
        roomName: 'Igbo Circle',
        tribeName: 'Other',
        fallback: 'Live Classroom',
      ),
      'Igbo Circle',
    );
    expect(
      liveClassroomRoomTitle(
        roomName: null,
        tribeName: null,
        fallback: 'Live Classroom',
      ),
      isNot('Classroom'),
    );
  });

  test('catalog keeps stored name, count, and instructor and drops invented labels', () {
    final stored = ClassroomRoomSummary.fromTribe({
      'id': 'tribe-1',
      'name': 'Igbo Circle',
      'language_tag': 'ig',
      'members_count': 7,
      'instructor': 'Ngozi A.',
    });
    expect(stored.title, 'Igbo Circle');
    expect(stored.participants, 7);
    expect(stored.instructor, 'Ngozi A.');
    expect(stored.isTrending, isFalse);

    final storedZero = ClassroomRoomSummary.fromTribe({
      'id': 'tribe-0',
      'name': 'Empty Circle',
      'members_count': 0,
    });
    expect(storedZero.participants, 0);
    expect(storedZero.isTrending, isFalse);

    final missing = ClassroomRoomSummary.fromTribe({
      'id': 'tribe-missing',
      'language_tag': 'yo',
    });
    expect(missing.title, isNull);
    expect(missing.title, isNot('Classroom'));
    expect(missing.participants, isNull);
    expect(missing.participants, isNot(0));
    expect(missing.instructor, isNull);
    expect(missing.instructor, isNot('Community classroom'));
    expect(missing.isTrending, isFalse);

    final blankName = ClassroomRoomSummary.fromTribe({
      'id': 'tribe-blank',
      'name': '  ',
      'members_count': 21,
      'host_name': 'Tunde B.',
    });
    expect(blankName.title, isNull);
    expect(blankName.participants, 21);
    expect(blankName.instructor, 'Tunde B.');
    expect(blankName.isTrending, isTrue);

    final unreadableCount = ClassroomRoomSummary.fromTribe({
      'id': 'tribe-bad-count',
      'name': 'Hausa Circle',
      'members_count': 'many',
    });
    expect(unreadableCount.participants, isNull);
    expect(unreadableCount.isTrending, isFalse);
  });

  test('route tribe name stays stored and does not default to Classroom', () {
    final missingName = liveClassroomRouteConfig({
      'tribeId': 'tribe-1',
    });
    expect(missingName.tribeId, 'tribe-1');
    expect(missingName.tribeName, isNull);
    expect(missingName.tribeName, isNot('Classroom'));

    final storedName = liveClassroomRouteConfig({
      'tribeId': 'tribe-1',
      'tribeName': 'Igbo Circle',
    });
    expect(storedName.tribeName, 'Igbo Circle');
  });

  test('blank participant rows are dropped and unnamed counts stay empty', () {
    expect(liveClassroomPeopleFromRows(const []), isEmpty);
    expect(
      liveClassroomPeopleFromRows(const [
        {'name': '  '},
        {'role': 'speaker'},
      ]),
      isEmpty,
    );
    final people = liveClassroomPeopleFromRows(const [
      {'name': 'Ngozi A.', 'role': 'host'},
      {'displayName': 'Tunde B.', 'role': 'listener', 'online': true},
    ]);
    expect(people, hasLength(2));
    expect(people.first.name, 'Ngozi A.');
    expect(people.first.isHost, isTrue);
    expect(people.last.isListener, isTrue);
  });

  testWidgets(
    'no-argument live Village School catalog hides fake roster and vocab',
    (tester) async {
      await _pump(
        tester,
        LiveClassroomScreen(
          loaders: LiveClassroomLoaders(
            loadTribes: () async => [
              {
                'id': 'tribe-1',
                'name': 'Igbo Circle',
                'language_tag': 'ig',
                'members_count': 7,
                'is_classroom': true,
              },
            ],
          ),
        ),
      );
      await _flush(tester);

      expect(find.text('Practice Rooms'), findsOneWidget);
      expect(find.text('Igbo Circle'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('Classroom'), findsNothing);
      expect(find.text('Community classroom'), findsNothing);
      _expectNoFakeClassroomSurface();
      expect(_requestedVoiceMessages(adapter), isFalse);
    },
  );

  testWidgets(
    'catalog shows stored name, stored count, and stored instructor',
    (tester) async {
      await _pump(
        tester,
        LiveClassroomScreen(
          loaders: LiveClassroomLoaders(
            loadTribes: () async => [
              {
                'id': 'tribe-1',
                'name': 'Igbo Circle',
                'language_tag': 'ig',
                'members_count': 7,
                'instructor': 'Ngozi A.',
                'is_classroom': true,
              },
            ],
          ),
        ),
      );
      await _flush(tester);

      expect(find.text('Igbo Circle'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('Ngozi A.'), findsOneWidget);
      expect(find.text('Classroom'), findsNothing);
      expect(find.text('Community classroom'), findsNothing);
      expect(
        find.byKey(const ValueKey('catalog-room-member-count')),
        findsOneWidget,
      );
      _expectNoFakeClassroomSurface();
    },
  );

  testWidgets(
    'catalog leaves a missing name, count, and instructor unlabeled',
    (tester) async {
      await _pump(
        tester,
        LiveClassroomScreen(
          loaders: LiveClassroomLoaders(
            loadTribes: () async => [
              {
                'id': 'tribe-missing',
                'language_tag': 'yo',
                'is_classroom': true,
              },
            ],
          ),
        ),
      );
      await _flush(tester);

      expect(find.text('yo'), findsOneWidget);
      expect(find.text('Classroom'), findsNothing);
      expect(find.text('0'), findsNothing);
      expect(find.text('Community classroom'), findsNothing);
      expect(find.byKey(const ValueKey('catalog-room-title')), findsNothing);
      expect(find.byKey(const ValueKey('catalog-room-instructor')), findsNothing);
      expect(
        find.byKey(const ValueKey('catalog-room-member-count')),
        findsNothing,
      );
      expect(find.text('HOT'), findsNothing);
      _expectNoFakeClassroomSurface();
    },
  );

  testWidgets('catalog still shows a stored member count of 0', (tester) async {
    await _pump(
      tester,
      LiveClassroomScreen(
        loaders: LiveClassroomLoaders(
          loadTribes: () async => [
            {
              'id': 'tribe-0',
              'name': 'Empty Circle',
              'language_tag': 'ig',
              'members_count': 0,
              'is_classroom': true,
            },
          ],
        ),
      ),
    );
    await _flush(tester);

    expect(find.text('Empty Circle'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('catalog-room-member-count')),
      findsOneWidget,
    );
    expect(find.text('HOT'), findsNothing);
    _expectNoFakeClassroomSurface();
  });

  testWidgets(
    'host room and missing title stay unlabeled as Yoruba Conversations',
    (tester) async {
      await _pump(
        tester,
        LiveClassroomScreen(
          loaders: LiveClassroomLoaders(loadTribes: () async => const []),
        ),
      );
      await _flush(tester);

      await tester.tap(find.byIcon(Icons.mic_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Yoruba Conversations'), findsNothing);
      expect(find.text('Classroom'), findsNothing);
      expect(find.text('Live Classroom'), findsWidgets);
      _expectNoFakeClassroomSurface();
      expect(
        find.byKey(const ValueKey('live-classroom-participant-count')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('live-classroom-participant-count-missing')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'room view hides fake speakers, listeners, vocab, and fake roster size',
    (tester) async {
      await _pump(
        tester,
        const LiveClassroomScreen(entry: LiveClassroomEntry.room),
      );
      await tester.pump();

      _expectNoFakeClassroomSurface();
      expect(find.text('Live Classroom'), findsOneWidget);
      expect(find.text('Classroom'), findsNothing);
      expect(find.text('Host · Speaking'), findsNothing);
      expect(find.text('Listeners'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('live-classroom-participant-count-missing')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('listener-online-Fatima B.')), findsNothing);
    },
  );

  testWidgets('stored participants set the live count and names', (tester) async {
    await _pump(
      tester,
      LiveClassroomScreen(
        entry: LiveClassroomEntry.room,
        roomName: 'Igbo Circle',
        loaders: LiveClassroomLoaders(
          loadParticipants: () async => [
            {'name': 'Ngozi A.', 'role': 'host'},
            {'name': 'Tunde B.', 'role': 'listener', 'online': true},
          ],
        ),
      ),
    );
    await _flush(tester);

    expect(find.text('Igbo Circle'), findsOneWidget);
    expect(find.text('Ngozi A.'), findsWidgets);
    expect(find.text('Tunde'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(
      find.byKey(const ValueKey('live-classroom-participant-count')),
      findsOneWidget,
    );
    _expectNoFakeClassroomSurface();
  });

  testWidgets('failed catalog load still offers retry', (tester) async {
    var loads = 0;
    await _pump(
      tester,
      LiveClassroomScreen(
        loaders: LiveClassroomLoaders(
          loadTribes: () async {
            loads += 1;
            if (loads == 1) throw Exception('down');
            return [
              {
                'id': 'tribe-2',
                'name': 'Hausa Circle',
                'language_tag': 'ha',
                'members_count': 3,
                'is_classroom': true,
              },
            ];
          },
        ),
      ),
    );
    await _flush(tester);

    expect(
      find.text('Could not load classrooms. Pull to retry.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('catalog-retry')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('catalog-retry')));
    await _flush(tester);

    expect(find.text('Hausa Circle'), findsOneWidget);
    expect(loads, 2);
    _expectNoFakeClassroomSurface();
  });

  testWidgets('unknown age stays blocked on Live Classroom', (tester) async {
    await _pump(
      tester,
      const LiveClassroomScreen(),
      ageBand: null,
    );
    await _flush(tester);

    expect(find.byType(AgeRestrictedSurfaceScreen), findsOneWidget);
    expect(find.text('Practice Rooms'), findsNothing);
    _expectNoFakeClassroomSurface();
  });

  testWidgets(
    'production catalog reads stored tribes and does not request voice-messages',
    (tester) async {
      await _pump(
        tester,
        const LiveClassroomScreen(),
        overrides: [client.overrideWithValue(dio)],
      );
      await _flush(tester);

      expect(find.text('Igbo Circle'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(
        adapter.requests.any(
          (request) =>
              request.path.contains('/api/tribes') ||
              request.uri.path.contains('/api/tribes'),
        ),
        isTrue,
      );
      expect(_requestedVoiceMessages(adapter), isFalse);
      _expectNoFakeClassroomSurface();
    },
  );
}
