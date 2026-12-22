import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/curriculum_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/social/language_villages_screen.dart';
import 'package:lingafriq/screens/village/language_village_place_screen.dart';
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

class _StoredLanguageCurriculumProvider extends CurriculumProvider {
  _StoredLanguageCurriculumProvider(this.language);

  final String language;

  @override
  String? get selectedLanguage => language;

  @override
  BaseProviderState build() => BaseProviderState();
}

Widget _host(
  Widget home, {
  Object? arguments,
  List<Override> overrides = const <Override>[],
  Map<String, WidgetBuilder>? routes,
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      routes: routes ?? const <String, WidgetBuilder>{},
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) {
            if (arguments == null) return home;
            return Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                settings: RouteSettings(arguments: arguments),
                builder: (_) => home,
              ),
            );
          },
        ),
      ),
    ),
  );
}

const _fakeAvatars = <String>['AK', 'OT', 'BI', 'ZN'];

int _inventedOnlineCount(String languageDisplayName) {
  return 18 + languageDisplayName.hashCode.abs() % 214;
}

void _expectNoInventedPresence({String languageDisplayName = 'Yoruba'}) {
  for (final initials in _fakeAvatars) {
    expect(find.text(initials), findsNothing);
  }
  final invented = _inventedOnlineCount(languageDisplayName);
  expect(find.text('$invented Active'), findsNothing);
  expect(find.text('$invented online'), findsNothing);
  expect(find.textContaining('$invented Active'), findsNothing);
  expect(find.textContaining('$invented online'), findsNothing);
}

void _expectNoYorubaDefault() {
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('Yoruba Village'), findsNothing);
  expect(find.text('YO'), findsNothing);
  expect(find.textContaining('Yoruba'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('default villages loader reads route args only and ignores feed posts',
      () async {
    expect(await defaultLanguageVillagesLoader(), isNull);
    expect(
      await defaultLanguageVillagesLoader(routeArgs: <String, dynamic>{}),
      isNull,
    );
    expect(
      await defaultLanguageVillagesLoader(
        routeArgs: <String, dynamic>{
          'posts': [
            {'author': 'Feed Author', 'body': 'Village feed post'},
          ],
          'feed': [
            {'author': 'Feed Author', 'content': 'Village feed post'},
          ],
          'voiceMessages': [
            {'name': 'Voice Author', 'duration': '0:12'},
          ],
        },
      ),
      isNull,
    );
    expect(adapter.requests, isEmpty);
  });

  testWidgets(
    'missing language and presence stays unavailable and does not default to Yoruba',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(_host(const LanguageVillagesScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectNoInventedPresence();
      _expectNoYorubaDefault();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('This content is not available yet.'), findsOneWidget);
      expect(find.text('Feed Author'), findsNothing);
      expect(find.text('Voice Author'), findsNothing);
      expect(
        adapter.requests.where(
          (request) =>
              request.path.contains('/feed') ||
              request.uri.path.contains('/feed') ||
              request.path.contains('voice-messages') ||
              request.uri.path.contains('voice-messages'),
        ),
        isEmpty,
      );
      expect(adapter.requests, isEmpty);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Unavailable'), findsOneWidget);
      _expectNoYorubaDefault();
      expect(adapter.requests, isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'language route without presence hides invented counts and wandering avatars',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          const LanguageVillagesScreen(),
          arguments: <String, dynamic>{
            'languageDisplayName': 'Swahili',
            'languageCode': 'sw',
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Swahili'), findsOneWidget);
      _expectNoInventedPresence(languageDisplayName: 'Swahili');
      _expectNoYorubaDefault();
      expect(find.textContaining(' Active'), findsNothing);
      expect(find.textContaining(' online'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'feed posts in the route payload are not treated as village presence',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          const LanguageVillagesScreen(),
          arguments: <String, dynamic>{
            'languageDisplayName': 'Hausa',
            'languageCode': 'ha',
            'posts': [
              {'author': 'Feed Author', 'body': 'Village feed post'},
            ],
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Hausa'), findsOneWidget);
      expect(find.text('Feed Author'), findsNothing);
      expect(find.text('Village feed post'), findsNothing);
      _expectNoInventedPresence(languageDisplayName: 'Hausa');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'injected roster is the only source of online count and avatars',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          LanguageVillagesScreen(
            villagesLoader: ({routeArgs}) async => <String, dynamic>{
              'languageDisplayName': 'Igbo',
              'languageCode': 'ig',
              'onlineCount': 2,
              'participants': [
                {'name': 'Nia B.'},
                {'name': 'Kojo D.'},
              ],
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Igbo'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(find.text('NB'), findsOneWidget);
      expect(find.text('KD'), findsOneWidget);
      _expectNoInventedPresence(languageDisplayName: 'Igbo');
      _expectNoYorubaDefault();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'place screen does not default a missing language to Yoruba',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          const LanguageVillagePlaceScreen(),
          arguments: <String, dynamic>{
            'placeName': 'Griot Stage',
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectNoYorubaDefault();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('This content is not available yet.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'no-argument Village tab uses stored selected language and hides invented presence',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();
      final prefs = await SharedPreferences.getInstance();
      Object? placeArgs;

      await tester.pumpWidget(
        _host(
          const LanguageVillagesScreen(),
          overrides: <Override>[
            curriculumProvider.overrideWith(
              () => _StoredLanguageCurriculumProvider('Swahili'),
            ),
            sharedPreferencesProvider.overrideWithValue(
              SharedPreferencesProvider(prefs),
            ),
          ],
          routes: <String, WidgetBuilder>{
            '/language-village-place': (context) {
              placeArgs = ModalRoute.of(context)?.settings.arguments;
              return const Scaffold(body: Text('place-opened'));
            },
          },
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Swahili'), findsOneWidget);
      expect(find.text('Unavailable'), findsNothing);
      _expectNoInventedPresence(languageDisplayName: 'Swahili');
      _expectNoYorubaDefault();
      expect(find.textContaining(' Active'), findsNothing);
      expect(find.textContaining(' online'), findsNothing);

      await tester.tap(find.text('School'));
      await tester.pump();
      await tester.tap(find.text('Enter'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(placeArgs, isA<Map>());
      final args = Map<String, dynamic>.from(placeArgs! as Map);
      expect(args['languageDisplayName'], 'Swahili');
      expect(args['languageCode'], 'sw');
      expect(args['languageDisplayName'], isNot('Yoruba'));
      expect(args['languageCode'], isNot('yo'));
      expect(find.text('place-opened'), findsOneWidget);
      expect(find.text('Unavailable'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'no stored language and no route language stays unavailable and does not show Yoruba',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _host(
          const LanguageVillagesScreen(),
          overrides: <Override>[
            sharedPreferencesProvider.overrideWithValue(
              SharedPreferencesProvider(prefs),
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectNoInventedPresence();
      _expectNoYorubaDefault();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
