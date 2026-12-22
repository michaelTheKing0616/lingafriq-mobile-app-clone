import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/social/community_corrections_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CorrectionsAdapter implements HttpClientAdapter {
  _CorrectionsAdapter({
    required this.feedStatusCode,
    required this.feedBody,
  });

  int feedStatusCode;
  String feedBody;
  int accessStatusCode = 200;
  String accessBody = '{"allowed":true}';
  int helpfulStatusCode = 200;
  String helpfulBody = '{"ok":true}';
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/native-corrections/access')) {
      return _json(accessBody, accessStatusCode);
    }
    if (path.contains('/native-corrections/feed')) {
      return _json(feedBody, feedStatusCode);
    }
    if (path.contains('/helpful')) {
      return _json(helpfulBody, helpfulStatusCode);
    }
    return _json('{"error":"unexpected corrections request"}', 500);
  }

  ResponseBody _json(String body, int statusCode) {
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
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _CorrectionsAdapter adapter;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    adapter = _CorrectionsAdapter(
      feedStatusCode: 200,
      feedBody: '{"corrections":[]}',
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  testWidgets('stored status and stored counts still show', (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"ncs_1","language":"yo","originalText":"Bawo ni","correctedText":"Báwo ni?","status":"answered","native_verified":true,"reputation_score":0.82,"helpful_count":4}]}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Bawo ni'));

    expect(find.text('Bawo ni'), findsOneWidget);
    expect(find.text('Báwo ni?'), findsOneWidget);
    expect(find.text('answered'), findsOneWidget);
    expect(find.text('Helpful (4)'), findsOneWidget);
    expect(find.text('82% helpful'), findsOneWidget);
    expect(find.text('YO'), findsOneWidget);
    expect(find.text('pending'), findsNothing);
    expect(find.text('Building reputation'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('missing language does not show an empty chip or General/Yoruba',
      (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"ncs_missing_language","originalText":"Missing language original","correctedText":"Missing language correction","status":"answered","helpful_count":1}]}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Missing language original'));

    expect(find.text('Missing language original'), findsOneWidget);
    expect(find.text('Missing language correction'), findsOneWidget);
    expect(find.text('answered'), findsOneWidget);
    expect(find.text(''), findsNothing);
    expect(find.text('YO'), findsNothing);
    expect(find.text('General'), findsNothing);
    expect(find.text('GENERAL'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('YORUBA'), findsNothing);
    expect(find.text('pending'), findsNothing);
  });

  testWidgets('blank language does not show an empty chip or General/Yoruba',
      (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"ncs_blank_language","language":"   ","originalText":"Blank language original","correctedText":"Blank language correction","status":"answered","helpful_count":1}]}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Blank language original'));

    expect(find.text('Blank language original'), findsOneWidget);
    expect(find.text('Blank language correction'), findsOneWidget);
    expect(find.text(''), findsNothing);
    expect(find.text('   '), findsNothing);
    expect(find.text('YO'), findsNothing);
    expect(find.text('General'), findsNothing);
    expect(find.text('GENERAL'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('YORUBA'), findsNothing);
  });

  testWidgets('stored language still shows on the chip', (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"ncs_stored_language","language":"yo","originalText":"Stored language original","correctedText":"Stored language correction","status":"answered","helpful_count":1}]}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Stored language original'));

    expect(find.text('Stored language original'), findsOneWidget);
    expect(find.text('YO'), findsOneWidget);
    expect(find.text('General'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
  });

  testWidgets('missing status is not pending', (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"ncs_missing_status","language":"yo","originalText":"Missing status original","correctedText":"Missing status correction","helpful_count":3}]}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Missing status original'));

    expect(find.text('Missing status original'), findsOneWidget);
    expect(find.text('Missing status correction'), findsOneWidget);
    expect(find.text('pending'), findsNothing);
    expect(find.text('Helpful (3)'), findsOneWidget);
  });

  testWidgets('missing count is not 0', (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"ncs_missing_count","language":"yo","originalText":"Missing count original","correctedText":"Missing count correction","status":"answered"}]}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Missing count original'));

    expect(find.text('Missing count original'), findsOneWidget);
    expect(find.text('answered'), findsOneWidget);
    expect(find.text('Helpful'), findsOneWidget);
    expect(find.text('Helpful (0)'), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('stored 0 still shows', (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"ncs_zero","language":"yo","originalText":"Zero count original","correctedText":"Zero count correction","status":"answered","helpful_count":0}]}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Zero count original'));

    expect(find.text('Zero count original'), findsOneWidget);
    expect(find.text('Helpful (0)'), findsOneWidget);
  });

  testWidgets('blank correction text stays hidden', (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"blank","language":"yo","originalText":"Only original"},{"id":"stored","language":"yo","originalText":"Stored original","correctedText":"Stored correction","status":"answered","helpful_count":1}]}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Stored original'));

    expect(find.text('Stored original'), findsOneWidget);
    expect(find.text('Stored correction'), findsOneWidget);
    expect(find.text('Only original'), findsNothing);
    expect(find.text('pending'), findsNothing);
  });

  testWidgets('missing reputation is not invented', (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"ncs_no_rep","language":"yo","originalText":"No reputation original","correctedText":"No reputation correction","status":"answered","native_verified":true,"helpful_count":2}]}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('No reputation original'));

    expect(find.text('No reputation original'), findsOneWidget);
    expect(find.text('Building reputation'), findsNothing);
    expect(find.textContaining('% helpful'), findsNothing);
  });

  testWidgets('failed load shows Retry', (tester) async {
    await _setSurface(tester);
    adapter.feedStatusCode = 404;
    adapter.feedBody = '{"error":"missing"}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.textContaining('try again'), findsNothing);
    expect(find.textContaining('Try again'), findsNothing);
    expect(find.text('No corrections yet'), findsNothing);
  });

  testWidgets('malformed live load shows Retry', (tester) async {
    await _setSurface(tester);
    adapter.feedStatusCode = 200;
    adapter.feedBody = '{"ok":true}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.textContaining('try again'), findsNothing);
    expect(find.textContaining('Try again'), findsNothing);
    expect(find.text('No corrections yet'), findsNothing);
  });

  testWidgets('failed helpful save does not show Try again', (tester) async {
    await _setSurface(tester);
    adapter.feedBody =
        '{"corrections":[{"id":"ncs_help","language":"yo","originalText":"Helpful fail original","correctedText":"Helpful fail correction","status":"answered","helpful_count":2}]}';
    adapter.helpfulStatusCode = 404;
    adapter.helpfulBody = '{"error":"save failed"}';

    await tester.pumpWidget(_host(const CommunityCorrectionsScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Helpful fail original'));

    await tester.tap(find.text('Helpful (2)'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Could not save your feedback.'));

    expect(find.text('Could not save your feedback.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.textContaining('try again'), findsNothing);
    expect(find.textContaining('Try again'), findsNothing);
    expect(find.text('Helpful (2)'), findsOneWidget);
  });
}
