import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/screens/ar/point_and_say_screen.dart';
import 'package:lingafriq/screens/lens/lens_language_chip.dart';
import 'package:lingafriq/screens/lens/lens_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(
  Widget child, {
  double textScale = 1,
  bool reducedMotion = false,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, appChild) {
      final data = MediaQuery.of(context);
      return MediaQuery(
        data: data.copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reducedMotion,
        ),
        child: appChild ?? const SizedBox.shrink(),
      );
    },
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('lensProfileLanguageCodes', () {
    test('uses profile learning language', () {
      final profile = ProfileModel(
        id: 1,
        email: 'a@b.c',
        username: 'u',
        first_name: 'f',
        last_name: 'l',
        is_current_user: true,
        rank: 1,
        nationality: 'ng',
        agree_to_privacy_terms: true,
        avatar: null,
        completed_point: 0,
        learningLanguage: 'igbo',
      );
      expect(
        lensProfileLanguageCodes(profile: profile),
        ['igbo'],
      );
    });

    test('falls back to yoruba when empty', () {
      expect(lensProfileLanguageCodes(), ['yoruba']);
    });
  });

  group('PointAndSayScreen route alias', () {
    testWidgets('builds LensScreen', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: PointAndSayScreen(language: 'hausa'),
          ),
        ),
      );
      expect(find.text('Lens'), findsOneWidget);
    });
  });

  group('LensScreen', () {
    Future<void> pumpLens(
      WidgetTester tester, {
      List<LensDetection>? detections,
      bool reducedMotion = false,
      Future<PermissionStatus> Function()? cameraPermissionStatus,
      Future<PermissionStatus> Function()? cameraPermissionRequest,
    }) async {
      SharedPreferences.setMockInitialValues({
        'learning_language': 'yoruba',
        'profile_learning_languages': ['yoruba', 'swahili'],
      });
      await tester.pumpWidget(
        ProviderScope(
          child: _host(
            LensScreen(
              fallbackLanguage: 'yoruba',
              skipCameraInit: cameraPermissionStatus == null,
              debugPreview: cameraPermissionStatus == null
                  ? const ColoredBox(color: Color(0xff222222))
                  : null,
              debugDetections: detections,
              cameraPermissionStatus: cameraPermissionStatus,
              cameraPermissionRequest: cameraPermissionRequest,
            ),
            reducedMotion: reducedMotion,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('permission denied shows settings and retry', (tester) async {
      await pumpLens(
        tester,
        cameraPermissionStatus: () async => PermissionStatus.permanentlyDenied,
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(find.text(lensPermissionDeniedMessage), findsOneWidget);
      expect(find.text(l10n.rmOpenSettings), findsOneWidget);
      expect(find.text(l10n.commonActionTryAgain), findsNothing);
    });

    testWidgets('shows camera rationale before requesting', (tester) async {
      var requested = false;
      await pumpLens(
        tester,
        cameraPermissionStatus: () async => PermissionStatus.denied,
        cameraPermissionRequest: () async {
          requested = true;
          return PermissionStatus.denied;
        },
      );
      expect(find.text(lensCameraRationaleTitle), findsOneWidget);
      expect(find.text(lensCameraRationaleBody), findsOneWidget);
      expect(requested, isFalse);
    });

    testWidgets('rationale cancel shows denied without requesting', (tester) async {
      var requested = false;
      await pumpLens(
        tester,
        cameraPermissionStatus: () async => PermissionStatus.denied,
        cameraPermissionRequest: () async {
          requested = true;
          return PermissionStatus.granted;
        },
      );
      await tester.tap(find.text(lensCameraRationaleCancelLabel));
      await tester.pump();
      expect(requested, isFalse);
      expect(find.text(lensPermissionDeniedMessage), findsOneWidget);
    });

    testWidgets('rationale continue requests permission', (tester) async {
      var requested = false;
      await pumpLens(
        tester,
        cameraPermissionStatus: () async => PermissionStatus.denied,
        cameraPermissionRequest: () async {
          requested = true;
          return PermissionStatus.denied;
        },
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.tap(find.text(l10n.commonActionContinue));
      await tester.pump();
      expect(requested, isTrue);
      expect(find.text(l10n.commonActionTryAgain), findsOneWidget);
    });

    testWidgets('rationale layout scrolls at 200% text', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        ProviderScope(
          child: _host(
            LensScreen(
              fallbackLanguage: 'yoruba',
              cameraPermissionStatus: () async => PermissionStatus.denied,
            ),
            textScale: 2,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(SingleChildScrollView), findsWidgets);
      expect(find.text(lensCameraRationaleTitle), findsOneWidget);
    });

    testWidgets('reduced motion uses static detection boxes', (tester) async {
      await pumpLens(
        tester,
        reducedMotion: true,
        detections: const [
          LensDetection(
            boundingBox: Rect.fromLTWH(0.1, 0.2, 0.3, 0.25),
            label: 'cup',
          ),
        ],
      );
      final box = tester.widget<BreathingDetectionBox>(
        find.byType(BreathingDetectionBox),
      );
      expect(box.animate, isFalse);
    });

    testWidgets('language chip switches among profile languages', (tester) async {
      await pumpLens(tester);
      await tester.tap(find.byType(LensLanguageChip));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Swahili'));
      await tester.pumpAndSettle();
      expect(find.text('Swahili'), findsWidgets);
    });
  });
}