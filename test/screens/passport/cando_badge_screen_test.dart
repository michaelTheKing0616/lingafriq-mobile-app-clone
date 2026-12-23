import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/passport/cando_badge_screen.dart';

Widget _wrap(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(home: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('locked state when badge not earned', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    await tester.pumpWidget(
      _wrap(
        const CanDoBadgeScreen(
          unitId: 'yoruba-A1-u1',
          canDoId: 'greet',
          canDoText: 'I can greet by time of day.',
          cefrLevel: 'A1',
          earned: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Finish the checkpoint first'), findsOneWidget);
    expect(find.textContaining('I can greet by time of day'), findsOneWidget);
  });

  testWidgets('failed badge load shows Retry', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    final dio = Dio()..httpClientAdapter = _CanDoBadgeFailAdapter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [client.overrideWithValue(dio)],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MaterialApp(
            home: CanDoBadgeScreen(
              unitId: 'yoruba-A1-u1',
              canDoId: 'greet',
              canDoText: 'I can greet by time of day.',
              cefrLevel: 'A1',
              earned: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('We could not load your badge right now.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
  });
}

class _CanDoBadgeFailAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/api/gamification/cando-badges/mine')) {
      return ResponseBody.fromString(
        '{"error":"unavailable"}',
        503,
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
