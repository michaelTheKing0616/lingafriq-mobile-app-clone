import 'dart:io';

import 'package:dio/dio.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/user_gamification_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/screens/village/preservation_fund_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FundNotifier extends GamificationProvider {
  @override
  GamificationState build() => GamificationState();

  @override
  UserGamificationModel get gamification => UserGamificationModel(cowries: 250);

  @override
  Future<void> refreshGamification() async {}
}

class _FundSummaryFailAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('preservation-fund/summary') && options.method.toUpperCase() == 'GET') {
      return ResponseBody.fromString(
        '{"error":"server"}',
        500,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{"data":{}}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _wrap(
  Widget child, {
  List overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      gamificationProvider.overrideWith(() => _FundNotifier()),
      ...overrides,
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(home: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('fund screen empty impact and donate affordance', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      _wrap(
        const PreservationFundScreen(
          initialSummaryForTest: {
            'total_cowries_received': 0,
            'total_cowries_disbursed': 0,
            'disbursements': [],
            'your_donations_count': 0,
            'impact_recorded': false,
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.text(
        'Community impact will appear here once funded projects are recorded in our ledger. Nothing has been funded yet.',
      ),
      findsOneWidget,
    );
    expect(find.text('Heritage Fund'), findsOneWidget);
  });

  testWidgets('ledger totals omit missing fields but show stored zero', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      _wrap(
        const PreservationFundScreen(
          initialSummaryForTest: {
            'impact_recorded': true,
            'total_cowries_received': 0,
            'disbursements': [],
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.textContaining('0 Cowries received from learners'), findsOneWidget);
    expect(find.textContaining('Cowries disbursed'), findsNothing);
    expect(find.textContaining('null'), findsNothing);
  });

  testWidgets('failed fund load copy uses Retry not Try again', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    final Dio dio = Dio(
      BaseOptions(
        baseUrl: 'https://example.test/',
        validateStatus: (status) => status != null && status < 600,
      ),
    )..httpClientAdapter = _FundSummaryFailAdapter();

    await tester.pumpWidget(
      _wrap(
        const PreservationFundScreen(),
        overrides: [client.overrideWithValue(dio)],
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('We could not load the fund page. Retry.'), findsOneWidget);
    expect(find.textContaining('Try again'), findsNothing);
  });

  test('failed gift fallback copy uses Retry not Try again', () {
    final source = File(
      'lib/screens/village/preservation_fund_screen.dart',
    ).readAsStringSync();
    expect(source, contains('Your gift did not go through. Retry.'));
    expect(source, isNot(contains('Your gift did not go through. Try again.')));
  });
}