import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/social/ancestral_tree_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AncestryAdapter implements HttpClientAdapter {
  _AncestryAdapter({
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
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/api/ancestry/me')) {
      return ResponseBody.fromString(
        body,
        statusCode,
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

late SharedPreferences _prefs;
late Dio _dio;

Widget _host(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      client.overrideWithValue(_dio),
    ],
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

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

bool _requestedPath(_AncestryAdapter adapter, String fragment) {
  return adapter.requests.any((request) {
    final path = '${request.path} ${request.uri.path}';
    return path.contains(fragment);
  });
}

void _expectNoInventedPeople() {
  expect(find.text('Unknown'), findsNothing);
  expect(find.textContaining('Unknown'), findsNothing);
  expect(find.text('Elder Otieno'), findsNothing);
  expect(find.text('ìyá àgbà'), findsNothing);
  expect(find.text('nne nne'), findsNothing);
  expect(find.text('ugogo'), findsNothing);
}

void _expectExistingLoadError() {
  expect(find.text('Failed to load ancestry graph'), findsOneWidget);
  expect(find.text('Try Again'), findsOneWidget);
  expect(find.text('No ancestry links yet'), findsNothing);
  expect(find.byType(ListTile), findsNothing);
  _expectNoInventedPeople();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _AncestryAdapter adapter;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    adapter = _AncestryAdapter(
      statusCode: 200,
      body: '{"mentors":[],"mentees":[]}',
    );
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = adapter;
  });

  testWidgets(
    'successful payload shows only stored usernames or global ids',
    (tester) async {
      adapter.body = '''
{
  "mentors": [
    {
      "mentor_id": {
        "username": "adaeze",
        "global_id": "ada.ng"
      }
    },
    {
      "mentor_id": {
        "global_id": "kofi.gh"
      }
    }
  ],
  "mentees": [
    {
      "mentee_id": {
        "username": "zola"
      }
    }
  ]
}
''';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const AncestralTreeScreen()));
      await _pumpUntil(tester, find.text('adaeze'));

      expect(_requestedPath(adapter, '/api/ancestry/me'), isTrue);
      expect(_requestedPath(adapter, '/voice-messages'), isFalse);
      expect(find.text('adaeze'), findsOneWidget);
      expect(find.text('kofi.gh'), findsOneWidget);
      expect(find.text('zola'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('No ancestry links yet'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      expect(find.byType(CircleAvatar), findsNothing);
      _expectNoInventedPeople();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'a row without username and global_id is not shown as Unknown',
    (tester) async {
      adapter.body = '''
{
  "mentors": [
    {
      "mentor_id": {
        "username": "named.mentor",
        "global_id": "named.mentor"
      }
    },
    {
      "mentor_id": {
        "avatar": "https://example.test/ghost.png"
      }
    },
    {
      "mentor_id": {
        "username": "   ",
        "global_id": ""
      }
    }
  ],
  "mentees": [
    {
      "mentee_id": {
        "role": "helper"
      }
    }
  ]
}
''';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const AncestralTreeScreen()));
      await _pumpUntil(tester, find.text('named.mentor'));

      expect(find.text('named.mentor'), findsWidgets);
      expect(find.text('Unknown'), findsNothing);
      expect(find.text('Mentor'), findsWidgets);
      expect(find.byType(ListTile), findsOneWidget);
      expect(find.text('1'), findsWidgets);
      expect(find.text('2'), findsNothing);
      expect(find.text('3'), findsNothing);
      expect(find.byType(CircleAvatar), findsNothing);
      _expectNoInventedPeople();
      expect(_requestedPath(adapter, '/voice-messages'), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'an empty payload shows the empty state and no invented people',
    (tester) async {
      adapter.body = '{"mentors":[],"mentees":[]}';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const AncestralTreeScreen()));
      await _pumpUntil(tester, find.text('No ancestry links yet'));

      expect(find.text('No ancestry links yet'), findsOneWidget);
      expect(
        find.text(
          'As you connect with mentors or help other learners, your tree will grow here.',
        ),
        findsOneWidget,
      );
      expect(find.text('Try Again'), findsNothing);
      expect(find.byType(ListTile), findsNothing);
      expect(find.text('0'), findsNWidgets(3));
      _expectNoInventedPeople();
      expect(_requestedPath(adapter, '/api/ancestry/me'), isTrue);
      expect(_requestedPath(adapter, '/voice-messages'), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'a failed load shows Retry and does not invent people',
    (tester) async {
      adapter.statusCode = 500;
      adapter.body = '{"error":"unavailable"}';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const AncestralTreeScreen()));
      await _pumpUntil(tester, find.text('Try Again'));

      _expectExistingLoadError();
      expect(_requestedPath(adapter, '/api/ancestry/me'), isTrue);
      expect(_requestedPath(adapter, '/voice-messages'), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'a malformed load shows Retry and does not invent people',
    (tester) async {
      adapter.statusCode = 200;
      adapter.body = '[]';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const AncestralTreeScreen()));
      await _pumpUntil(tester, find.text('Try Again'));

      _expectExistingLoadError();
      expect(find.text('0'), findsNothing);
      expect(_requestedPath(adapter, '/api/ancestry/me'), isTrue);
      expect(_requestedPath(adapter, '/voice-messages'), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'an empty-map malformed payload is not treated as an empty tree',
    (tester) async {
      adapter.statusCode = 200;
      adapter.body = '{}';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const AncestralTreeScreen()));
      await _pumpUntil(tester, find.text('Try Again'));

      _expectExistingLoadError();
      expect(_requestedPath(adapter, '/voice-messages'), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'the screen does not call village voice-messages',
    (tester) async {
      adapter.body = '''
{
  "mentors": [
    {"mentor_id": {"username": "stored.mentor"}}
  ],
  "mentees": []
}
''';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const AncestralTreeScreen()));
      await _pumpUntil(tester, find.text('stored.mentor'));

      expect(find.text('stored.mentor'), findsOneWidget);
      expect(_requestedPath(adapter, '/api/ancestry/me'), isTrue);
      expect(_requestedPath(adapter, '/voice-messages'), isFalse);
      expect(
        adapter.requests.where((request) {
          final path = '${request.path} ${request.uri.path}';
          return path.contains('/api/villages/') &&
              path.contains('voice-messages');
        }),
        isEmpty,
      );
      _expectNoInventedPeople();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
