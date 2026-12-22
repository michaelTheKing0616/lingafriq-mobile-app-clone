import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/gamification/seasonal_events_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _fallbackFestivalNames = <String>[
  'Festival of Masks',
  'Eid/Ramadan Challenge',
  'Yam Festival',
  'Heritage Month Mega-Event',
  'Harmattan Hustle',
];

class _EventsAdapter implements HttpClientAdapter {
  _EventsAdapter({required this.statusCode, required this.body});

  int statusCode;
  String body;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls += 1;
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

Future<void> _pumpSeasonalEvents(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SeasonalEventsScreen(),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pumpAndSettle();
}

void _expectNoFallbackFestivals() {
  for (final name in _fallbackFestivalNames) {
    expect(find.text(name), findsNothing);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _EventsAdapter adapter;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    adapter = _EventsAdapter(statusCode: 404, body: '{"error":"unavailable"}');
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  testWidgets(
    'API failure does not show fallback festivals and offers Retry',
    (tester) async {
      await _pumpSeasonalEvents(tester);

      _expectNoFallbackFestivals();
      expect(find.text('Could not load events right now.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('LIVE'), findsNothing);
    },
  );

  testWidgets(
    'empty events API response does not invent festivals and offers Retry',
    (tester) async {
      adapter.statusCode = 200;
      adapter.body = '[]';

      await _pumpSeasonalEvents(tester);

      _expectNoFallbackFestivals();
      expect(find.text('No events right now.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    },
  );
}
