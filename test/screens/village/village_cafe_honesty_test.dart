import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/village_cafe_screen.dart';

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

const _fakeNames = <String>[
  'Amina K.',
  'Juma M.',
  'Lila S.',
  'Elder Mwangi',
];

void _expectNoFakeCafeActivity() {
  for (final name in _fakeNames) {
    expect(find.text(name), findsNothing);
  }
  expect(find.text('Swahili · 18 online'), findsNothing);
  expect(find.textContaining('18 online'), findsNothing);
  expect(find.text("Who's Brewing — 5 learners chatting"), findsNothing);
  expect(find.textContaining('5 learners chatting'), findsNothing);
  expect(find.text('Habari za asubuhi! Leo tunajifunza nini?'), findsNothing);
  expect(find.text('Tunaendelea na vitenzi vya wakati uliopita.'), findsNothing);
  expect(find.text('Nimefurahi sana kusikia hilo!'), findsNothing);
  expect(
    find.text('Karibu watoto. Lugha ni daraja la tamaduni.'),
    findsNothing,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'live café hides fake names and counts when live room data is missing',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          VillageCafeScreen(
            cafeLoader: ({routeArgs}) async => null,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectNoFakeCafeActivity();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('This content is not available yet.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'Retry reloads café room data after a missing live payload',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      var calls = 0;
      await tester.pumpWidget(
        _host(
          VillageCafeScreen(
            cafeLoader: ({routeArgs}) async {
              calls += 1;
              return null;
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(calls, 1);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(calls, 2);
      _expectNoFakeCafeActivity();
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live café renders only injected room activity and does not invent replies',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          VillageCafeScreen(
            cafeLoader: ({routeArgs}) async => <String, dynamic>{
              'language': 'Yoruba',
              'onlineCount': 2,
              'participants': [
                {'name': 'Nia B.'},
                {'name': 'Kojo D.'},
              ],
              'messages': [
                {
                  'name': 'Nia B.',
                  'text': 'Ẹ káàsán',
                  'translation': 'Good afternoon',
                },
              ],
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Nia B.'), findsOneWidget);
      expect(find.text('NB'), findsWidgets);
      expect(find.text('KD'), findsOneWidget);
      expect(find.text('2 learners'), findsOneWidget);
      expect(find.text('Ẹ káàsán'), findsOneWidget);
      expect(find.text('Good afternoon'), findsOneWidget);
      expect(find.text('Yoruba · 2 online'), findsOneWidget);
      _expectNoFakeCafeActivity();

      await tester.enterText(find.byType(TextField), 'Mo wa nibi');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();

      expect(find.text('Mo wa nibi'), findsOneWidget);
      _expectNoFakeCafeActivity();
      expect(find.text('Nia B.'), findsOneWidget);
      expect(find.text('Ẹ káàsán'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
