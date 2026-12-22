import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/providers/snap_provider.dart';
import 'package:lingafriq/screens/snap/snap_viewer_screen.dart';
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
      '{"ok":true}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<void> _pumpViewer(
  WidgetTester tester, {
  String? snapId,
  String? storyId,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: SnapViewerScreen(snapId: snapId, storyId: storyId),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    adapter = _RecordingAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('replyToStory posts to the existing snap story reply path', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final bool ok = await container.read(snapProvider.notifier).replyToStory(
          storyId: 'story-1',
          text: 'Sawubona',
        );

    expect(ok, isTrue);
    expect(adapter.requests, isNotEmpty);
    expect(
      adapter.requests.last.path,
      ApiContract.url(ApiContract.snap.replyStory('story-1')),
    );
    expect(adapter.requests.last.method, 'POST');
  });

  testWidgets('story reply is posted and like stays unavailable',
      (WidgetTester tester) async {
    await _pumpViewer(tester, storyId: 'story-9');

    await tester.tap(find.byTooltip('Like'));
    await tester.pump();
    expect(find.text('Snap likes are unavailable.'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNothing);

    await tester.enterText(find.byType(TextField), 'Hello story');
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Reply sent.'), findsOneWidget);
    expect(
      adapter.requests.any(
        (RequestOptions request) =>
            request.path == ApiContract.url(ApiContract.snap.replyStory('story-9')),
      ),
      isTrue,
    );
  });

  testWidgets('snap message reply shows unavailable with retry, not a fake send',
      (WidgetTester tester) async {
    await _pumpViewer(tester, snapId: 'snap-3');

    await tester.enterText(find.byType(TextField), 'Hello snap');
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pump();

    expect(find.text('Reply sent: Hello snap'), findsNothing);
    expect(find.text('Reply sent.'), findsNothing);
    expect(
      find.text(
        'Replies to snap messages are unavailable. Retry to check again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(
      find.text(
        'Replies to snap messages are unavailable. Retry to check again.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('More still offers a real close action', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SnapViewerScreen(snapId: 'snap-4'),
                      ),
                    );
                  },
                  child: const Text('Open viewer'),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open viewer'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Close snap'), findsOneWidget);
    expect(find.text('Replay snap'), findsOneWidget);

    await tester.tap(find.text('Close snap'));
    await tester.pumpAndSettle();
    expect(find.text('Open viewer'), findsOneWidget);
  });
}
