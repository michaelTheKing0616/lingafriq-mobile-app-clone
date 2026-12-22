import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/navigation/hub_learn.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/learn/words_tab.dart';
import 'package:lingafriq/screens/learning/learn_hub_pages.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Widget> _app(
  Widget home, {
  Map<String, Object> prefsValues = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(prefs),
      ),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory storeDir;

  setUpAll(() async {
    storeDir = Directory.systemTemp.createTempSync('learn-words-language-');
    const MethodChannel channel = MethodChannel(
      'plugins.flutter.io/path_provider',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory' ||
              methodCall.method == 'getTemporaryDirectory' ||
              methodCall.method == 'getApplicationSupportDirectory') {
            return storeDir.path;
          }
          return null;
        });
    await LocalDatabaseService().init();
  });

  testWidgets('Learn Words opens with the stored non-Yoruba language', (
    tester,
  ) async {
    await tester.pumpWidget(
      await _app(
        const LearnOpenExistingPage(
          route: LearnRoutes.words,
          place: LearnPlace.words,
        ),
        prefsValues: const {'learning_language': 'hausa'},
      ),
    );
    await tester.tap(find.byKey(LearnHubKeys.row(LearnPlace.words)));
    await tester.pump();
    await tester.pump();
    expect(find.byType(WordsTab), findsOneWidget);
    expect(find.byKey(const Key('learn_words_language_missing')), findsNothing);
    expect(find.byKey(const Key('learn_words_review')), findsOneWidget);
  });

  testWidgets('Learn Words with no stored language does not open as yo', (
    tester,
  ) async {
    await tester.pumpWidget(
      await _app(
        const LearnOpenExistingPage(
          route: LearnRoutes.words,
          place: LearnPlace.words,
        ),
      ),
    );
    await tester.tap(find.byKey(LearnHubKeys.row(LearnPlace.words)));
    await tester.pump();
    await tester.pump();
    expect(find.byType(WordsTab), findsOneWidget);
    expect(
      find.byKey(const Key('learn_words_language_missing')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('learn_words_review')), findsNothing);
  });
}
