import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/subscription_provider.dart';
import 'package:lingafriq/screens/subscription/family_dashboard_screen.dart';

class _FamilySub extends SubscriptionNotifier {
  @override
  SubscriptionState build() => SubscriptionState(
        tier: SubscriptionTier.family,
        isActive: true,
      );
}

class _FamilyDashboardAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/progress/family/dashboard')) {
      return ResponseBody.fromString(
        '{"error":"unavailable"}',
        500,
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

Dio _failingDio() {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
  dio.httpClientAdapter = _FamilyDashboardAdapter();
  return dio;
}

Widget _harness() {
  return ProviderScope(
    overrides: [
      client.overrideWithValue(_failingDio()),
      subscriptionProvider.overrideWith(_FamilySub.new),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => const MaterialApp(
        home: FamilyDashboardScreen(),
      ),
    ),
  );
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('failed family dashboard load shows Retry, not Try again', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness());
    await _pumpUntil(
      tester,
      find.text('Unable to load family progress right now.'),
    );

    expect(
      find.text('Unable to load family progress right now.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
  });
}