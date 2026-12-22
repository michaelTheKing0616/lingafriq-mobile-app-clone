import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/social/share_progress_screen.dart';
import 'package:lingafriq/services/share_progress_gallery_save.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(home: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpShareScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_host(screen));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('Save writes the progress card into the gallery', (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_gamification': jsonEncode({'dailyStreak': 12}),
    });
    Uint8List? savedBytes;
    await pumpShareScreen(
      tester,
      ShareProgressScreen(
        gallerySaveSupported: true,
        gallerySave: ShareProgressGallerySave(
          putImageBytes: (bytes, {album, name = 'image'}) async {
            savedBytes = bytes;
          },
        ),
      ),
    );

    expect(find.text('🔥 12 Day Streak! 🔥'), findsOneWidget);
    expect(find.text('🔥 30 Day Streak! 🔥'), findsNothing);
    expect(find.text('Save'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 3));
      while (savedBytes == null && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();

    expect(savedBytes, isNotNull);
    expect(savedBytes, isNotEmpty);
    expect(find.text('Saved to your photos.'), findsOneWidget);
  });

  testWidgets(
    'Save is hidden with honest copy when gallery save is unavailable',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'user_gamification': jsonEncode({'dailyStreak': 12}),
      });
      await pumpShareScreen(
        tester,
        const ShareProgressScreen(gallerySaveSupported: false),
      );

      expect(find.text('Save'), findsNothing);
      expect(find.text(shareProgressSaveUnsupportedMessage), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
    },
  );

  testWidgets(
    'Save does not look successful when stored progress is missing',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      Uint8List? savedBytes;
      await pumpShareScreen(
        tester,
        ShareProgressScreen(
          gallerySaveSupported: true,
          gallerySave: ShareProgressGallerySave(
            putImageBytes: (bytes, {album, name = 'image'}) async {
              savedBytes = bytes;
            },
          ),
        ),
      );

      expect(find.text('🔥 30 Day Streak! 🔥'), findsNothing);
      expect(find.text('This progress card is unavailable.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      expect(savedBytes, isNull);
      expect(find.text('Saved to your photos.'), findsNothing);
    },
  );
}
