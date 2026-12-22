import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/swahili_village_map_screen.dart';
import 'package:lingafriq/utils/api_service.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{"ok":true,"posts":[{"author":"Feed Author","body":"Village feed post"}],'
      '"data":[{"name":"Voice Author","duration":"0:12"}],'
      '"learners":[{"name":"Invented Learner"}],"activeCount":245}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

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

void _expectNoInventedPresence() {
  expect(find.text('245 Active'), findsNothing);
  expect(find.textContaining('245 Active'), findsNothing);
  expect(find.text('245'), findsNothing);
  expect(find.text('AS'), findsNothing);
  expect(find.text('MW'), findsNothing);
  expect(find.text('JK'), findsNothing);
}

void _expectNoVoiceOrFeedRequests(_RecordingAdapter adapter) {
  expect(
    adapter.requests.where(
      (request) =>
          request.path.contains('/feed') ||
          request.uri.path.contains('/feed') ||
          request.path.contains('/voice-messages') ||
          request.uri.path.contains('/voice-messages') ||
          request.path.contains('voice-messages') ||
          request.uri.path.contains('voice-messages'),
    ),
    isEmpty,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;

  setUp(() {
    adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('default map loader reads route presence only and skips village APIs',
      () async {
    expect(await defaultSwahiliVillageMapLoader(), isNull);
    expect(
      await defaultSwahiliVillageMapLoader(routeArgs: <String, dynamic>{}),
      isNull,
    );
    expect(
      await defaultSwahiliVillageMapLoader(
        routeArgs: <String, dynamic>{
          'posts': [
            {'author': 'Feed Author', 'body': 'Village feed post'},
          ],
          'feed': [
            {'author': 'Feed Author', 'content': 'Village feed post'},
          ],
        },
      ),
      isNull,
    );
    expect(
      await defaultSwahiliVillageMapLoader(
        routeArgs: <String, dynamic>{
          'voiceMessages': [
            {'name': 'Voice Author', 'duration': '0:12'},
          ],
        },
      ),
      isNull,
    );
    expect(
      await defaultSwahiliVillageMapLoader(
        routeArgs: <String, dynamic>{
          'activeCount': 2,
          'learners': [
            {'name': 'Nia B.'},
            {'name': 'Kojo D.'},
          ],
        },
      ),
      isNotNull,
    );
    expect(adapter.requests, isEmpty);
    _expectNoVoiceOrFeedRequests(adapter);
  });

  testWidgets(
    'missing presence hides 245 Active and AS MW JK avatars',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(_host(const SwahiliVillageMapScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectNoInventedPresence();
      expect(find.text('Feed Author'), findsNothing);
      expect(find.text('Village feed post'), findsNothing);
      expect(find.text('Voice Author'), findsNothing);
      expect(find.text('Invented Learner'), findsNothing);
      expect(find.text('Elder Hut'), findsOneWidget);
      expect(find.text('School'), findsOneWidget);
      expect(adapter.requests, isEmpty);
      _expectNoVoiceOrFeedRequests(adapter);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'injected missing presence does not invent active counts or avatars',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          SwahiliVillageMapScreen(
            presenceLoader: ({routeArgs}) async => null,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectNoInventedPresence();
      expect(find.text('NYUMBA YA WAZEE'), findsNothing);
      expect(find.text('SHULE'), findsNothing);
      expect(find.text('SOKO'), findsNothing);
      expect(find.text('MKAHWA'), findsNothing);
      expect(find.text('JUKWAA LA SIMULIZI'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'village feed posts are not treated as map presence',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          SwahiliVillageMapScreen(
            presenceLoader: ({routeArgs}) async => <String, dynamic>{
              'posts': [
                {'author': 'Feed Author', 'body': 'Village feed post'},
              ],
              'feed': [
                {'name': 'Feed Author', 'content': 'Village feed post'},
              ],
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectNoInventedPresence();
      expect(find.text('Feed Author'), findsNothing);
      expect(find.text('FA'), findsNothing);
      expect(adapter.requests, isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live map renders only injected presence learners and counts',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          SwahiliVillageMapScreen(
            presenceLoader: ({routeArgs}) async => <String, dynamic>{
              'activeCount': 2,
              'learners': [
                {'name': 'Nia B.', 'x': 0.4, 'y': 0.3},
                {'name': 'Kojo D.', 'x': 0.5, 'y': 0.5},
              ],
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('NB'), findsOneWidget);
      expect(find.text('KD'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      _expectNoInventedPresence();
      expect(adapter.requests, isEmpty);
      _expectNoVoiceOrFeedRequests(adapter);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
