import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/settings/privacy_settings_screen.dart';
import 'package:lingafriq/services/village/village_presence_api.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.preferencesBody, {this.putStatus = 200});
  final String preferencesBody;
  final int putStatus;
  final List<RequestOptions> puts = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('user/preferences')) {
      if (options.method == 'PUT') {
        puts.add(options);
        return _json(preferencesBody, putStatus);
      }
      return _json(preferencesBody, 200);
    }
    if (path.contains('voice-storage') || path.contains('training-contribution')) {
      return _json('{"consent":{"store_enabled":false,"contribute_enabled":false}}', 200);
    }
    return _json('{"status":"idle"}', 200);
  }

  ResponseBody _json(String body, int status) => ResponseBody.fromString(
        body,
        status,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

Widget _host(Dio dio) => ProviderScope(
      overrides: [client.overrideWithValue(dio)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PrivacySettingsScreen(),
        ),
      ),
    );

Future<void> _pump(WidgetTester tester, Dio dio) async {
  await tester.binding.setSurfaceSize(const Size(390, 3000));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(_host(dio));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

String? _groupValueFor(WidgetTester tester, String title) {
  final tiles = tester.widgetList<Widget>(find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_PrivacyRadioTile',
  ));
  for (final tile in tiles) {
    final d = tile as dynamic;
    if (d.title == title &&
        (title != 'Everyone' || (d.subtitle as String).contains('village'))) {
      return d.groupValue as String;
    }
  }
  return null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Dio dioWith(_Adapter adapter) {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
    return dio;
  }

  testWidgets('village presence sharing offers Everyone, Contacts, Nobody and defaults to Contacts',
      (tester) async {
    await _pump(tester, dioWith(_Adapter('{"profile_visibility":"public"}')));
    expect(find.text('Village Presence Sharing'), findsOneWidget);
    expect(find.text('Everyone'), findsOneWidget);
    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('Nobody'), findsOneWidget);
    expect(_groupValueFor(tester, 'Contacts'), 'friends');
  });

  testWidgets('choosing Nobody saves village_presence_sharing private',
      (tester) async {
    final adapter = _Adapter('{"village_presence_sharing":"friends"}');
    await _pump(tester, dioWith(adapter));
    await tester.ensureVisible(find.text('Nobody'));
    await tester.tap(find.text('Nobody'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(adapter.puts, isNotEmpty);
    expect((adapter.puts.last.data as Map)['village_presence_sharing'], 'private');
    expect(_groupValueFor(tester, 'Nobody'), 'private');
  });

  testWidgets('a failed save reverts the choice',
      (tester) async {
    final adapter = _Adapter('{"village_presence_sharing":"friends"}', putStatus: 500);
    await _pump(tester, dioWith(adapter));
    await tester.ensureVisible(find.text('Nobody'));
    await tester.tap(find.text('Nobody'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Village presence sharing was not saved.'), findsOneWidget);
    expect(_groupValueFor(tester, 'Contacts'), 'friends');
  });

  testWidgets('minor lock keeps Everyone from being selected',
      (tester) async {
    final adapter = _Adapter(
      '{"village_presence_sharing":"public","village_presence_minor_locked":true}',
    );
    await _pump(tester, dioWith(adapter));
    expect(_groupValueFor(tester, 'Contacts'), 'friends');
    await tester.ensureVisible(find.text('Everyone'));
    await tester.tap(find.text('Everyone'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(adapter.puts, isEmpty);
    expect(_groupValueFor(tester, 'Contacts'), 'friends');
  });

  test('presence response parser keeps server rows and fails closed', () {
    final ok = parseVillagePresenceResponse(200, {
      'success': true,
      'data': {
        'language': 'yo',
        'learners': [
          {'id': 'a', 'name': 'Ada Obi'},
          {'id': 'b'},
        ],
        'online_count': 2,
      },
    });
    expect(ok.ok, isTrue);
    expect(ok.learners.length, 2);
    expect(ok.onlineCount, 2);
    expect(parseVillagePresenceResponse(500, {'data': {'learners': []}}).ok, isFalse);
    expect(parseVillagePresenceResponse(200, {'data': {}}).ok, isFalse);
    expect(parseVillagePresenceResponse(401, null).ok, isFalse);
  });
}
