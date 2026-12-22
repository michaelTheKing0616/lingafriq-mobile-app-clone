import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/navigation/village_corrections_page.dart';
import 'package:lingafriq/services/social/peer_learning_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CorrectionsAdapter implements HttpClientAdapter {
  _CorrectionsAdapter({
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
    if (path.contains('/voice-messages')) {
      return ResponseBody.fromString(
        '{"error":"voice-messages must not be requested"}',
        500,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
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

bool _requestedVoiceMessages(_CorrectionsAdapter adapter) {
  return adapter.requests.any((RequestOptions request) {
    return request.path.contains('/voice-messages') ||
        request.uri.path.contains('/voice-messages') ||
        request.path.contains('voice-messages') ||
        request.uri.path.contains('voice-messages');
  });
}

CommunityCorrectionsPage _pageWith(List<CommunityCorrectionFeedItem> items) {
  return CommunityCorrectionsPage(
    corrections: items,
    total: items.length,
    page: 1,
    limit: 20,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _CorrectionsAdapter adapter;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    adapter = _CorrectionsAdapter(
      statusCode: 200,
      body: '{"corrections":[]}',
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('fromJson keeps stored correction text, status, and vote counts', () {
    final item = CommunityCorrectionFeedItem.fromJson(<String, dynamic>{
      'id': 'corr_1',
      'language': 'yo',
      'originalText': 'Bawo ni',
      'correctedText': 'Báwo ni?',
      'status': 'answered',
      'upvotes': 4,
      'downvotes': 1,
    });

    expect(item.originalText, 'Bawo ni');
    expect(item.correctedText, 'Báwo ni?');
    expect(item.status, 'answered');
    expect(item.upvotes, 4);
    expect(item.downvotes, 1);
    expect(item.hasStoredCorrectionText, isTrue);
  });

  test('fromJson does not invent pending, zero votes, or blank stored text', () {
    final item = CommunityCorrectionFeedItem.fromJson(<String, dynamic>{
      'id': 'corr_missing',
      'language': 'yo',
    });

    expect(item.originalText, isEmpty);
    expect(item.correctedText, isEmpty);
    expect(item.status, isNull);
    expect(item.status, isNot('pending'));
    expect(item.upvotes, isNull);
    expect(item.downvotes, isNull);
    expect(item.hasStoredCorrectionText, isFalse);
  });

  testWidgets('live feed shows stored correction rows', (tester) async {
    adapter.body =
        '{"corrections":[{"id":"corr_1","language":"yo","originalText":"Bawo ni","correctedText":"Báwo ni?","status":"answered","upvotes":4,"downvotes":1}]}';

    await tester.pumpWidget(_host(const VillageCorrectionsPage()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Bawo ni'));

    expect(find.text('Bawo ni'), findsOneWidget);
    expect(find.text('Báwo ni?'), findsOneWidget);
    expect(find.text('answered'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(_requestedVoiceMessages(adapter), isFalse);
  });

  testWidgets('rows missing stored text stay hidden and are not labeled Unknown',
      (tester) async {
    await tester.pumpWidget(
      _host(
        VillageCorrectionsPage(
          loader: () async => _pageWith(<CommunityCorrectionFeedItem>[
            CommunityCorrectionFeedItem.fromJson(<String, dynamic>{
              'id': 'blank',
              'language': 'yo',
            }),
            CommunityCorrectionFeedItem.fromJson(<String, dynamic>{
              'id': 'partial',
              'originalText': 'Only original',
            }),
            const CommunityCorrectionFeedItem(
              id: 'stored',
              language: 'yo',
              originalText: 'Stored original',
              correctedText: 'Stored correction',
            ),
          ]),
        ),
      ),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Stored original'));

    expect(find.text('Stored original'), findsOneWidget);
    expect(find.text('Stored correction'), findsOneWidget);
    expect(find.text('Only original'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('pending'), findsNothing);
  });

  testWidgets('missing vote counts stay unlabeled and are not shown as 0',
      (tester) async {
    await tester.pumpWidget(
      _host(
        VillageCorrectionsPage(
          loader: () async => _pageWith(<CommunityCorrectionFeedItem>[
            CommunityCorrectionFeedItem.fromJson(<String, dynamic>{
              'id': 'no_votes',
              'originalText': 'No votes original',
              'correctedText': 'No votes correction',
            }),
          ]),
        ),
      ),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('No votes original'));

    expect(find.text('No votes original'), findsOneWidget);
    expect(find.text('No votes correction'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(find.text('pending'), findsNothing);
  });

  testWidgets('stored zero vote counts may show 0', (tester) async {
    await tester.pumpWidget(
      _host(
        VillageCorrectionsPage(
          loader: () async => _pageWith(<CommunityCorrectionFeedItem>[
            CommunityCorrectionFeedItem.fromJson(<String, dynamic>{
              'id': 'zero_votes',
              'originalText': 'Zero votes original',
              'correctedText': 'Zero votes correction',
              'upvotes': 0,
              'downvotes': 0,
            }),
          ]),
        ),
      ),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Zero votes original'));

    expect(find.text('0'), findsWidgets);
  });

  testWidgets('failed load shows Retry and does not look like an empty feed',
      (tester) async {
    await tester.pumpWidget(
      _host(
        VillageCorrectionsPage(
          loader: () async => throw Exception('corrections unavailable'),
        ),
      ),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('The shelves have no games.'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
  });

  testWidgets('non-2xx live load shows Retry', (tester) async {
    adapter.statusCode = 404;
    adapter.body = '{"error":"missing"}';

    await tester.pumpWidget(_host(const VillageCorrectionsPage()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('The shelves have no games.'), findsNothing);
    expect(_requestedVoiceMessages(adapter), isFalse);
  });

  testWidgets('malformed live load shows Retry', (tester) async {
    adapter.statusCode = 200;
    adapter.body = '{"ok":true}';

    await tester.pumpWidget(_host(const VillageCorrectionsPage()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('The shelves have no games.'), findsNothing);
    expect(_requestedVoiceMessages(adapter), isFalse);
  });

  testWidgets('live corrections feed does not request village voice-messages',
      (tester) async {
    adapter.body = '{"corrections":[]}';

    await tester.pumpWidget(_host(const VillageCorrectionsPage()));
    await tester.pump();
    await _pumpUntil(tester, find.text('The shelves have no games.'));

    expect(_requestedVoiceMessages(adapter), isFalse);
    expect(
      adapter.requests.any(
        (RequestOptions request) =>
            request.path.contains('/api/learning/corrections') ||
            request.uri.path.contains('/api/learning/corrections'),
      ),
      isTrue,
    );
  });
}
