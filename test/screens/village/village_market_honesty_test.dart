import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/village_market_screen.dart';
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
      '{"ok":true,"stalls":[{"name":"Invented Stall","rating":4.8,"price":150}]}',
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

void _expectNoInventedMarketCatalog() {
  expect(find.text('Greetings Pack'), findsNothing);
  expect(find.text('Proverbs Collection'), findsNothing);
  expect(find.text('Market Vocab'), findsNothing);
  expect(find.text('Proverbs of the Sahel'), findsNothing);
  expect(find.text('4.8'), findsNothing);
  expect(find.text('4.6'), findsNothing);
  expect(find.text('4.5'), findsNothing);
  expect(find.text('4.9'), findsNothing);
  expect(find.text('150'), findsNothing);
  expect(find.text('200'), findsNothing);
  expect(find.text('120'), findsNothing);
  expect(find.text('300'), findsNothing);
  expect(find.text('1,250'), findsNothing);
  expect(find.text('1250'), findsNothing);
  expect(find.text('Family'), findsNothing);
  expect(find.text('12p · 86w'), findsNothing);
  expect(find.textContaining('12 packs'), findsNothing);
  expect(find.textContaining('86 words'), findsNothing);
  expect(find.text('Weekend Culture Bundle'), findsNothing);
  expect(find.text('Claim Bundle'), findsNothing);
  expect(find.text('SOKO LA KIJIJI'), findsNothing);
  expect(find.text('Trade Now'), findsNothing);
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

  test('default market loader reads reviewed route args only and skips APIs',
      () async {
    expect(await defaultVillageMarketLoader(), isNull);
    expect(
      await defaultVillageMarketLoader(routeArgs: <String, dynamic>{}),
      isNull,
    );
    expect(
      await defaultVillageMarketLoader(
        routeArgs: <String, dynamic>{
          'packs': [
            {
              'name': 'Greetings Pack',
              'rating': 4.8,
              'price': 150,
            },
          ],
        },
      ),
      isNull,
    );
    expect(
      await defaultVillageMarketLoader(
        routeArgs: <String, dynamic>{
          'packs': [
            {
              'name': 'Reviewed Market Pack',
              'description': 'Stored catalog row',
              'expert_reviewed': true,
            },
          ],
        },
      ),
      isNotNull,
    );
    expect(adapter.requests, isEmpty);
    expect(
      adapter.requests.where(
        (request) =>
            request.path.contains('/voice-messages') ||
            request.uri.path.contains('/voice-messages'),
      ),
      isEmpty,
    );
  });

  testWidgets(
    'no-argument live market stays unavailable and does not request voice-messages',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(_host(const VillageMarketScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectNoInventedMarketCatalog();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('This content is not available yet.'), findsOneWidget);
      expect(find.text('Invented Stall'), findsNothing);
      expect(
        adapter.requests.where(
          (request) =>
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
      _expectNoInventedMarketCatalog();
      expect(adapter.requests, isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live market hides invented ratings, prices, balance, counts, and promo',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          VillageMarketScreen(
            marketLoader: ({routeArgs}) async => null,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectNoInventedMarketCatalog();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('This content is not available yet.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'Retry reloads market catalog after a missing live payload',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      var calls = 0;
      await tester.pumpWidget(
        _host(
          VillageMarketScreen(
            marketLoader: ({routeArgs}) async {
              calls += 1;
              return null;
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(calls, 1);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(calls, 2);
      _expectNoInventedMarketCatalog();
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live market renders only injected reviewed catalog rows',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          VillageMarketScreen(
            marketLoader: ({routeArgs}) async => <String, dynamic>{
              'language': 'Yoruba',
              'packs': [
                {
                  'name': 'Reviewed Market Pack',
                  'description': 'Stored catalog row',
                  'expert_reviewed': true,
                },
                {
                  'name': 'Greetings Pack',
                  'rating': 4.8,
                  'price': 150,
                },
              ],
              'stalls': [
                {
                  'name': 'Reviewed Cloth Stall',
                  'trader': 'Ayo T.',
                  'reviewStatus': 'expert_reviewed',
                },
              ],
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Reviewed Market Pack'), findsOneWidget);
      expect(find.text('Stored catalog row'), findsOneWidget);
      expect(find.text('Reviewed Cloth Stall'), findsOneWidget);
      expect(find.text('Ayo T.'), findsOneWidget);
      expect(find.text('Yoruba'), findsOneWidget);
      _expectNoInventedMarketCatalog();
      expect(find.text('Unavailable'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
