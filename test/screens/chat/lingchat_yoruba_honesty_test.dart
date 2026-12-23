import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_screen.dart';
import 'package:lingafriq/screens/chat/lingchat_ai_conversation_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(428, 926),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
    ),
  );
}

Future<void> _drain(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
}

PolieWorkspaceScreen _polie(WidgetTester tester) {
  return tester.widget<PolieWorkspaceScreen>(find.byType(PolieWorkspaceScreen));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'first_use_tip_dismissed_tip.polie': true,
    });
  });

  test('stored yo or Yoruba maps to the Yoruba Polie label', () {
    expect(polieLabelForStoredLearnerLanguage('yo'), 'Yoruba');
    expect(polieLabelForStoredLearnerLanguage('Yoruba'), 'Yoruba');
    expect(polieLabelForStoredLearnerLanguage('hausa'), 'Hausa');
  });

  testWidgets('missing language does not open Learner Polie as Yoruba', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const LearnerPolieScreen()));
    await _drain(tester);
    expect(find.byType(PolieWorkspaceScreen), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Unavailable'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('blank language does not open LingChat Polie as Yoruba', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': '   ',
      'first_use_tip_dismissed_tip.polie': true,
    });
    await tester.pumpWidget(_host(const LingChatAiConversationScreen()));
    await _drain(tester);
    expect(find.byType(PolieWorkspaceScreen), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Unavailable'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('stored yo still opens Learner Polie with Yoruba', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yo',
      'first_use_tip_dismissed_tip.polie': true,
    });
    await tester.pumpWidget(_host(const LearnerPolieScreen()));
    await _drain(tester);
    expect(find.byType(PolieWorkspaceScreen), findsOneWidget);
    expect(_polie(tester).targetLanguage, 'Yoruba');
    await _unmount(tester);
  });

  testWidgets('stored Yoruba still opens LingChat Polie with Yoruba', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'Yoruba',
      'first_use_tip_dismissed_tip.polie': true,
    });
    await tester.pumpWidget(_host(const LingChatAiConversationScreen()));
    await _drain(tester);
    expect(find.byType(PolieWorkspaceScreen), findsOneWidget);
    expect(_polie(tester).targetLanguage, 'Yoruba');
    await _unmount(tester);
  });

  testWidgets(
    'failed Learner Polie language load shows Retry and Retry reruns the load',
    (tester) async {
      var attempts = 0;
      await tester.pumpWidget(
        _host(
          LearnerPolieScreen(
            loadLanguage: () async {
              attempts += 1;
              if (attempts == 1) {
                throw Exception('language store unavailable');
              }
              return 'Hausa';
            },
          ),
        ),
      );
      await _drain(tester);
      expect(find.text(kLingChatLanguageRetry), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      expect(find.byType(PolieWorkspaceScreen), findsNothing);
      await tester.tap(find.text(kLingChatLanguageRetry));
      await _drain(tester);
      expect(attempts, 2);
      expect(find.byType(PolieWorkspaceScreen), findsOneWidget);
      expect(_polie(tester).targetLanguage, 'Hausa');
      await _unmount(tester);
    },
  );

  testWidgets(
    'failed LingChat language load shows Retry and Retry reruns the load',
    (tester) async {
      var attempts = 0;
      await tester.pumpWidget(
        _host(
          LingChatAiConversationScreen(
            loadLanguage: () async {
              attempts += 1;
              if (attempts == 1) {
                throw Exception('language store unavailable');
              }
              return 'Yoruba';
            },
          ),
        ),
      );
      await _drain(tester);
      expect(find.text(kLingChatLanguageRetry), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      expect(find.byType(PolieWorkspaceScreen), findsNothing);
      await tester.tap(find.text(kLingChatLanguageRetry));
      await _drain(tester);
      expect(attempts, 2);
      expect(find.byType(PolieWorkspaceScreen), findsOneWidget);
      expect(_polie(tester).targetLanguage, 'Yoruba');
      await _unmount(tester);
    },
  );
}
