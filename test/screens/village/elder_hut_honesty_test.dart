import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/elder_hut_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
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
    return ResponseBody.fromString(
      '{"ok":true,"posts":[{"author":"Feed Author","body":"Village feed post"}],'
      '"data":[{"name":"Voice Author","duration":"0:12"}]}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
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

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void _expectNoHardcodedElderContent() {
  expect(find.text('Elder Otieno'), findsNothing);
  expect(find.text('Mti mmoja hauundi msitu.'), findsNothing);
  expect(find.text('One tree does not make a forest.'), findsNothing);
  expect(find.text('Haraka haraka haina baraka.'), findsNothing);
  expect(find.text('Hurry hurry has no blessing.'), findsNothing);
  expect(
    find.text('Asiyefunzwa na mamaye hufunzwa na ulimwengu.'),
    findsNothing,
  );
  expect(find.text('Kidole kimoja hakivunji chawa.'), findsNothing);
  expect(find.text('Penye nia pana njia.'), findsNothing);
  expect(
    find.text('Elder, what does it mean to truly learn a language?'),
    findsNothing,
  );
  expect(
    find.text(
      'A language is not words alone, child. It is the rhythm of a '
      'people, the shape of their dreams. To learn a language is to adopt '
      'a new soul alongside your own.',
    ),
    findsNothing,
  );
  expect(
    find.text('How do I keep going when it feels too difficult?'),
    findsNothing,
  );
  expect(find.textContaining('Haraka haraka haina baraka'), findsNothing);
  expect(find.text('3'), findsNothing);
  expect(find.textContaining('Elders'), findsNothing);
  expect(find.text('Ask'), findsNothing);
  expect(find.text('Explain'), findsNothing);
  expect(find.text('Practice'), findsNothing);
  expect(find.text('Seek wisdom'), findsNothing);
  expect(find.text('Deepen meaning'), findsNothing);
  expect(find.text('Speak aloud'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test(
    'parser skips unreviewed Elder Hut rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "swahili",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "elder_hut",
      "label": "draft",
      "text": "Mti mmoja hauundi msitu.",
      "gloss": "One tree does not make a forest."
    },
    {
      "id": "sw.elder.reviewed",
      "kind": "elder_hut",
      "label": "expert_reviewed",
      "text": "Stored proverb",
      "gloss": "Stored gloss",
      "elder_name": "Stored elder"
    }
  ]
}
''';
      final content = parseElderHutReviewedContentFromJson(
        raw,
        language: 'swahili',
      );
      expect(content.items, hasLength(1));
      expect(content.items.single.text, 'Stored proverb');
      expect(content.items.single.gloss, 'Stored gloss');
      expect(content.items.single.elderName, 'Stored elder');
    },
  );

  test(
    'parser skips reviewed rows that omit stored proverb text',
    () {
      const raw = '''
{
  "language": "swahili",
  "items": [
    {
      "id": "missing.text",
      "kind": "elder_hut",
      "label": "expert_reviewed",
      "gloss": "Stored gloss"
    }
  ]
}
''';
      final content = parseElderHutReviewedContentFromJson(
        raw,
        language: 'swahili',
      );
      expect(content.items, isEmpty);
      expect(content.hasContent, isFalse);
    },
  );

  test(
    'parser ignores village feed posts and voice-message lists',
    () {
      final fromFeed = parseElderHutReviewedContentFromMap(
        <String, dynamic>{
          'posts': [
            {'author': 'Feed Author', 'body': 'Village feed post'},
          ],
          'feed': [
            {'author': 'Feed Author', 'content': 'Village feed post'},
          ],
        },
      );
      expect(fromFeed.hasContent, isFalse);

      final fromVoice = parseElderHutReviewedContentFromMap(
        <String, dynamic>{
          'voice_messages': [
            {'name': 'Voice Author', 'duration': '0:12'},
          ],
        },
      );
      expect(fromVoice.hasContent, isFalse);
    },
  );

  test(
    'default loader reads reviewed packs or route session data and skips APIs',
    () async {
      final loaded = await defaultElderHutContentLoader();
      expect(loaded.hasContent, isFalse);
      expect(
        await defaultElderHutContentLoader(
          routeArgs: <String, dynamic>{
            'posts': [
              {'author': 'Feed Author', 'body': 'Village feed post'},
            ],
          },
        ).then((content) => content.hasContent),
        isFalse,
      );
      expect(adapter.requests, isEmpty);
      expect(
        adapter.requests.where(
          (request) =>
              request.path.contains('/voice-messages') ||
              request.uri.path.contains('/voice-messages') ||
              request.path.contains('/feed') ||
              request.uri.path.contains('/feed'),
        ),
        isEmpty,
      );
    },
  );

  testWidgets(
    'missing reviewed content shows content under review with Retry and no fake elder counsel',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          ElderHutScreen(
            language: 'swahili',
            contentLoader: ({language, routeArgs}) async {
              loads += 1;
              return const ElderHutReviewedContent();
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ElderHutScreen.emptyKey));

      expect(find.byKey(ElderHutScreen.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsWidgets);
      expect(find.text('Retry'), findsWidgets);
      _expectNoHardcodedElderContent();

      tester
          .widget<LingEmptyState>(find.byKey(ElderHutScreen.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ElderHutScreen.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(ElderHutScreen.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsWidgets);
      _expectNoHardcodedElderContent();
      await _unmount(tester);
    },
  );

  testWidgets(
    'live Elder Hut without a reviewed pack shows under review and no fake counsel',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_host(const ElderHutScreen()));
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ElderHutScreen.emptyKey));

      expect(find.byKey(ElderHutScreen.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsWidgets);
      expect(find.text('Retry'), findsWidgets);
      _expectNoHardcodedElderContent();
      expect(
        adapter.requests.where(
          (request) =>
              request.path.contains('/voice-messages') ||
              request.uri.path.contains('/voice-messages'),
        ),
        isEmpty,
      );
      await _unmount(tester);
    },
  );

  testWidgets(
    'load failure shows Retry and no hardcoded proverbs or Elder Otieno',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ElderHutScreen(
            language: 'swahili',
            contentLoader: ({language, routeArgs}) async {
              throw StateError('pack closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ElderHutScreen.unavailableKey));

      expect(find.byKey(ElderHutScreen.unavailableKey), findsOneWidget);
      expect(find.text('Retry'), findsWidgets);
      expect(find.text('Unavailable'), findsWidgets);
      _expectNoHardcodedElderContent();
      await _unmount(tester);
    },
  );

  testWidgets(
    'injected reviewed content shows stored proverb and elder without invented counsel',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ElderHutScreen(
            language: 'swahili',
            contentLoader: ({language, routeArgs}) async {
              return const ElderHutReviewedContent(
                elderName: 'Stored elder',
                items: [
                  ElderHutReviewedItem(
                    id: 'stored.one',
                    text: 'Stored proverb',
                    gloss: 'Stored gloss',
                    attribution: 'Stored attribution',
                    elderName: 'Stored elder',
                  ),
                ],
                dialogue: [
                  ElderHutDialogueTurn(
                    speaker: 'Stored learner',
                    text: 'Stored learner line',
                  ),
                  ElderHutDialogueTurn(
                    speaker: 'Stored elder',
                    text: 'Stored elder line',
                    isElder: true,
                  ),
                ],
                eldersConsulted: 1,
              );
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored proverb'));

      expect(find.text('Stored proverb'), findsOneWidget);
      expect(find.text('Stored gloss'), findsOneWidget);
      expect(find.text('Stored attribution'), findsOneWidget);
      expect(find.text('Stored elder'), findsWidgets);
      expect(find.text('Stored learner line'), findsOneWidget);
      expect(find.text('Stored elder line'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Elder Otieno'), findsNothing);
      expect(find.text('Mti mmoja hauundi msitu.'), findsNothing);
      expect(find.text('3'), findsNothing);
      expect(find.text('Ask'), findsNothing);
      await _unmount(tester);
    },
  );
}
