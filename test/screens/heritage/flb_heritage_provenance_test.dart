import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/culture_content_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/heritage/flb_heritage_archive_screen.dart';
import 'package:lingafriq/screens/heritage/flb_heritage_detail_screen.dart';

import '../../support/content_test_host.dart';
import '../../support/fake_api_adapter.dart';

Map<String, dynamic> _doc([Map<String, dynamic> extra = const {}]) =>
    <String, dynamic>{
      '_id': 'h1',
      'title': 'The tortoise tale',
      'excerpt': 'A tale told at night.',
      'content': 'Long ago the tortoise walked to the river.',
      'language': 'yoruba',
      'tags': <String>['flb-heritage'],
      ...extra,
    };

const Map<String, dynamic> _recorded = <String, dynamic>{
  'license': 'CC BY 4.0',
  'contributor': 'Ada Obi',
  'consent_status': 'granted',
};

void main() {
  CultureConsent consentOf(Map<String, dynamic> extra) =>
      CultureContent.fromBackendMap(_doc(extra)).consent;

  test('only a clear yes counts as permission', () {
    expect(
      consentOf(<String, dynamic>{'consent_recorded': true}),
      CultureConsent.given,
    );
    expect(
      consentOf(<String, dynamic>{
        'consent': <String, dynamic>{'status': 'pending'},
      }),
      CultureConsent.pending,
    );
    expect(
      consentOf(<String, dynamic>{'consent_status': 'maybe'}),
      CultureConsent.notRecorded,
    );
    expect(
      consentOf(<String, dynamic>{'consent': false}),
      CultureConsent.notRecorded,
    );
  });

  test('details survive a round trip and respect a hidden credit', () {
    final CultureContent item = CultureContent.fromBackendMap(_doc(_recorded));
    final CultureContent copy = CultureContent.fromJson(
      item.copyWith(views: 2).toJson(),
    );
    expect(copy.contributor, 'Ada Obi');
    expect(copy.consent, CultureConsent.given);
    final CultureContent hidden = CultureContent.fromBackendMap(
      _doc(<String, dynamic>{'author': 'Ada Obi', 'credit_opt_out': true}),
    );
    expect(hidden.contributor, isNull);
    expect(hidden.creditHidden, isTrue);
  });

  testWidgets('opening an archive item shows licence, credit and consent', (
    tester,
  ) async {
    setContentTestSurface(tester);
    final FakeApiAdapter api = FakeApiAdapter()
      ..respond = (_) => <String, Object>{
        'success': true,
        'data': <String, Object>{
          'docs': <Object>[_doc(_recorded)],
        },
      };
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test/'))
      ..httpClientAdapter = api;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [client.overrideWithValue(dio)],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const FlbHeritageArchiveScreen(),
            onGenerateRoute: (RouteSettings settings) =>
                MaterialPageRoute<void>(
                  builder: (_) => FlbHeritageDetailScreen(
                    content: heritageDetailFromArguments(settings.arguments)!,
                  ),
                ),
          ),
        ),
      ),
    );
    await waitForContent(tester, find.text('The tortoise tale'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('The tortoise tale'));
    await tester.pumpAndSettle();

    expect(find.text('CC BY 4.0'), findsOneWidget);
    expect(find.text('Ada Obi'), findsOneWidget);
    expect(find.text('Permission given'), findsOneWidget);
  });

  testWidgets('missing details are stated plainly', (tester) async {
    setContentTestSurface(tester, const Size(360, 740));
    await tester.pumpWidget(
      contentTestHost(
        FlbHeritageDetailScreen(content: CultureContent.fromBackendMap(_doc())),
        brightness: Brightness.dark,
        textScale: 2,
      ),
    );
    expect(find.text('No license recorded'), findsOneWidget);
    expect(find.text('No contributor recorded'), findsOneWidget);
    expect(find.text('No permission recorded'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('content is hidden when permission was withdrawn', (
    tester,
  ) async {
    await tester.pumpWidget(
      contentTestHost(
        FlbHeritageDetailScreen(
          content: CultureContent.fromBackendMap(
            _doc(<String, dynamic>{'consent_status': 'withdrawn'}),
          ),
        ),
      ),
    );
    expect(find.text('Permission withdrawn'), findsOneWidget);
    expect(
      find.text('Long ago the tortoise walked to the river.'),
      findsNothing,
    );
  });
}
