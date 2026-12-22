import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/games/picture_word_association_screen.dart';

Widget _host(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, __) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, placeholder, and sample URLs are not reviewed illustrations', () {
    expect(pictureWordHasReviewedIllustration(null), isFalse);
    expect(pictureWordHasReviewedIllustration(''), isFalse);
    expect(
      pictureWordHasReviewedIllustration('https://cdn.example/placeholder.png'),
      isFalse,
    );
    expect(
      pictureWordHasReviewedIllustration('https://cdn.example/sample-jollof.png'),
      isFalse,
    );
    expect(
      pictureWordHasReviewedIllustration(
        'https://cdn.example/reviewed/jollof.png',
      ),
      isTrue,
    );
  });

  testWidgets(
    'missing illustration shows content under review and no placeholder art',
    (tester) async {
      await tester.pumpWidget(
        _host(
          const PictureWordIllustrationSlot(imageUrl: null),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(PictureWordIllustrationSlot.underReviewKey),
        findsOneWidget,
      );
      expect(find.text('Content under review'), findsOneWidget);
      expect(
        find.byKey(PictureWordIllustrationSlot.illustrationKey),
        findsNothing,
      );
      expect(find.text('🍲'), findsNothing);
      expect(find.text('📘'), findsNothing);
      expect(find.textContaining('Score'), findsNothing);
    },
  );

  testWidgets(
    'placeholder illustration URL shows under review with retry',
    (tester) async {
      var retried = false;
      await tester.pumpWidget(
        _host(
          PictureWordIllustrationSlot(
            imageUrl: 'https://cdn.example/placeholder.png',
            onRetry: () => retried = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(PictureWordIllustrationSlot.underReviewKey),
        findsOneWidget,
      );
      expect(find.text('Try Again'), findsOneWidget);
      await tester.tap(find.text('Try Again'));
      expect(retried, isTrue);
      expect(
        find.byKey(PictureWordIllustrationSlot.illustrationKey),
        findsNothing,
      );
    },
  );
}
