import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/social/revived_social_screens.dart';
import 'package:lingafriq/services/social/revived_social.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({
    required this.statusCode,
    required this.body,
  });

  int statusCode;
  String body;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _host(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _pumpModeration(
  WidgetTester tester,
  RevivedSocialClient client, {
  Finder? until,
}) async {
  await tester.pumpWidget(_host(RevivedModerationScreen(client: client)));
  await tester.pump();
  if (until != null) {
    await _pumpUntil(tester, until);
    return;
  }
  await tester.pumpAndSettle();
}

RevivedSocialClient _clientFor(Map<String, dynamic> payload) {
  return RevivedSocialClient(
    get: (String path) async => payload,
    post: (String path, Map<String, dynamic> body) async =>
        const <String, dynamic>{'ok': false},
  );
}

bool _requestedPath(_RecordingAdapter adapter, String fragment) {
  return adapter.requests.any((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains(fragment);
  });
}

void _expectNoQueueLeak() {
  expect(find.text('SECRET QUEUE TEXT'), findsNothing);
  expect(find.text('Adaeze'), findsNothing);
  expect(find.text('Approve'), findsNothing);
  expect(find.text('Delete'), findsNothing);
  expect(find.byKey(RevivedModerationScreen.queueKey), findsNothing);
}

void _expectFailedLoad() {
  expect(find.byKey(RevivedModerationScreen.errorKey), findsOneWidget);
  expect(find.text('Try again'), findsOneWidget);
  expect(find.byKey(RevivedModerationScreen.emptyKey), findsNothing);
  expect(find.text('No messages'), findsNothing);
  expect(find.byKey(RevivedModerationScreen.queueKey), findsNothing);
  _expectNoQueueLeak();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('non-moderator parse drops stored queue rows', () {
    final ModerationAccess denied = moderationFromJson(
      const <String, dynamic>{
        'ok': true,
        'moderator': false,
        'queue': <Object>[
          <String, String>{
            'id': 'm1',
            'text': 'SECRET QUEUE TEXT',
            'sender_name': 'Adaeze',
          },
        ],
      },
      denial: 'You are not a moderator.',
    );
    expect(denied.isModerator, isFalse);
    expect(denied.queue, isNull);
  });

  test('queue parse keeps stored text and omits nameless Unknown labels', () {
    final List<ModerationQueueItem>? rows = moderationQueueFromJson(
      const <String, dynamic>{
        'queue': <Object>[
          <String, String>{
            'id': 'm1',
            'text': 'Stored flagged line',
          },
          <String, String>{
            'id': 'm2',
            'text': '',
          },
          <String, String>{
            'text': 'No stored id',
          },
        ],
      },
    );
    expect(rows, isNotNull);
    expect(rows, hasLength(1));
    expect(rows!.single.id, 'm1');
    expect(rows.single.text, 'Stored flagged line');
    expect(rows.single.senderName, isNull);
  });

  test('malformed stored queue is not treated as empty', () {
    expect(
      () => moderationFromJson(
        const <String, dynamic>{
          'ok': true,
          'moderator': true,
          'queue': 'not-a-list',
        },
        denial: 'no',
      ),
      throwsA(isA<SocialRequestException>()),
    );
  });

  testWidgets('non-moderator sees denial and no queue content', (tester) async {
    await _pumpModeration(
      tester,
      _clientFor(const <String, dynamic>{
        'ok': true,
        'moderator': false,
        'queue': <Object>[
          <String, String>{
            'id': 'm1',
            'text': 'SECRET QUEUE TEXT',
            'sender_name': 'Adaeze',
          },
        ],
      }),
    );
    expect(find.byKey(RevivedModerationScreen.deniedKey), findsOneWidget);
    expect(find.text('You are not a moderator.'), findsOneWidget);
    _expectNoQueueLeak();
    expect(find.byKey(RevivedModerationScreen.errorKey), findsNothing);
  });

  testWidgets(
    'failed moderation load shows Retry and does not look empty-success',
    (tester) async {
      final RevivedSocialClient client = RevivedSocialClient(
        get: (String path) async {
          throw const SocialRequestException(
            'The server did not return a result.',
          );
        },
        post: (String path, Map<String, dynamic> body) async =>
            const <String, dynamic>{'ok': false},
      );
      await _pumpModeration(tester, client);
      _expectFailedLoad();
    },
  );

  testWidgets(
    'malformed moderation load shows Retry and does not look empty-success',
    (tester) async {
      await _pumpModeration(
        tester,
        _clientFor(const <String, dynamic>{
          'ok': true,
          'moderator': true,
          'queue': 'not-a-list',
        }),
      );
      _expectFailedLoad();
    },
  );

  testWidgets('stored queue rows render only stored text', (tester) async {
    await _pumpModeration(
      tester,
      _clientFor(const <String, dynamic>{
        'ok': true,
        'moderator': true,
        'queue': <Object>[
          <String, String>{
            'id': 'm1',
            'text': 'Stored flagged line',
            'sender_name': 'Kwame',
          },
          <String, String>{
            'id': 'm2',
          },
        ],
      }),
    );
    expect(find.byKey(RevivedModerationScreen.queueKey), findsOneWidget);
    expect(find.text('Stored flagged line'), findsOneWidget);
    expect(find.text('Kwame'), findsOneWidget);
    expect(find.text('Toxic content'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('Unknown User'), findsNothing);
    expect(find.byKey(const ValueKey<String>('moderation-row-m2')), findsNothing);
  });

  testWidgets('nameless senders are not labeled Unknown', (tester) async {
    await _pumpModeration(
      tester,
      _clientFor(const <String, dynamic>{
        'ok': true,
        'moderator': true,
        'queue': <Object>[
          <String, String>{
            'id': 'm9',
            'text': 'Nameless stored line',
          },
        ],
      }),
    );
    expect(find.text('Nameless stored line'), findsOneWidget);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('Unknown User'), findsNothing);
    expect(find.text('Learner'), findsNothing);
    expect(find.text('Member'), findsNothing);
  });

  testWidgets(
    'live screen has no age gate and does not invent a new age API',
    (tester) async {
      final List<String> paths = <String>[];
      final RevivedSocialClient client = RevivedSocialClient(
        get: (String path) async {
          paths.add(path);
          return const <String, dynamic>{'ok': true, 'moderator': false};
        },
        post: (String path, Map<String, dynamic> body) async =>
            const <String, dynamic>{'ok': false},
      );
      await _pumpModeration(tester, client);
      expect(paths, <String>['/chat/moderation/access']);
      expect(paths.any((String path) => path.contains('age-gate')), isFalse);
      expect(find.byKey(RevivedModerationScreen.deniedKey), findsOneWidget);
    },
  );

  testWidgets(
    'live moderation client does not call village voice-messages',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final _RecordingAdapter adapter = _RecordingAdapter(
        statusCode: 200,
        body:
            '{"ok":true,"moderator":true,"queue":[{"id":"m1","text":"Stored flagged line"}]}',
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
      dio.httpClientAdapter = adapter;
      ApiService.bindSharedDio(dio);

      await _pumpModeration(tester, liveRevivedSocialClient());
      expect(find.text('Stored flagged line'), findsOneWidget);
      expect(_requestedPath(adapter, '/chat/moderation/access'), isTrue);
      expect(_requestedPath(adapter, '/voice-messages'), isFalse);
      expect(_requestedPath(adapter, 'voice-messages'), isFalse);
    },
  );

  testWidgets(
    'non-2xx live moderation load shows Retry and does not look empty-success',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final _RecordingAdapter adapter = _RecordingAdapter(
        statusCode: 500,
        body: '{"ok":false}',
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
      dio.httpClientAdapter = adapter;
      ApiService.bindSharedDio(dio);

      await _pumpModeration(
        tester,
        liveRevivedSocialClient(),
        until: find.byKey(RevivedModerationScreen.errorKey),
      );
      _expectFailedLoad();
      expect(_requestedPath(adapter, '/voice-messages'), isFalse);
    },
  );
}
