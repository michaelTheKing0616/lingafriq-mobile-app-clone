import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/practice_session_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'live practice session hides fake names, Random speaker rotation, and hardcoded phrase',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(_host(const PracticeSessionScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Amina K.'), findsNothing);
      expect(find.text('Kwame O.'), findsNothing);
      expect(find.text('Zuri M.'), findsNothing);
      expect(find.text('You'), findsNothing);
      expect(find.text('Bá mi sọ̀rọ̀'), findsNothing);
      expect(find.text('Talk to me'), findsNothing);
      expect(find.text('Rising tone on sọ̀rọ̀'), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));

      expect(find.text('Amina K.'), findsNothing);
      expect(find.text('Kwame O.'), findsNothing);
      expect(find.text('Zuri M.'), findsNothing);
      expect(find.text('Bá mi sọ̀rọ̀'), findsNothing);
      expect(find.byIcon(Icons.graphic_eq_rounded), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live practice session renders only payload participants and keeps the reported speaker',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          PracticeSessionScreen(
            sessionLoader: ({routeArgs}) async => <String, dynamic>{
              'participants': [
                {'name': 'Nia B.', 'isSpeaking': true},
                {'name': 'Kojo D.', 'isSpeaking': false},
              ],
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Nia B.'), findsOneWidget);
      expect(find.text('Kojo D.'), findsOneWidget);
      expect(find.text('Amina K.'), findsNothing);
      expect(find.text('Kwame O.'), findsNothing);
      expect(find.text('Zuri M.'), findsNothing);
      expect(find.text('Bá mi sọ̀rọ̀'), findsNothing);
      expect(find.byIcon(Icons.graphic_eq_rounded), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));

      expect(find.text('Nia B.'), findsOneWidget);
      expect(find.text('Kojo D.'), findsOneWidget);
      expect(find.byIcon(Icons.graphic_eq_rounded), findsOneWidget);
      expect(find.text('Bá mi sọ̀rọ̀'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
