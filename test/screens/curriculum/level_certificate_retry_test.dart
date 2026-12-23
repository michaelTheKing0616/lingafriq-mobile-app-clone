import 'dart:ui';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/curriculum/level_certificate_screen.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

Widget _app(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(home: home),
  );
}

class _FailingSharePlatform extends SharePlatform {
  @override
  Future<ShareResult> share(
    String text, {
    String? subject,
    Rect? sharePositionOrigin,
  }) async {
    throw Exception('share failed');
  }

  @override
  Future<ShareResult> shareUri(
    Uri uri, {
    Rect? sharePositionOrigin,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ShareResult> shareXFiles(
    List<XFile> files, {
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
    List<String>? fileNameOverrides,
  }) async {
    throw UnimplementedError();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharePlatform originalShare;

  setUp(() {
    originalShare = SharePlatform.instance;
    SharePlatform.instance = _FailingSharePlatform();
  });

  tearDown(() {
    SharePlatform.instance = originalShare;
  });

  testWidgets('failed share shows Retry, not Try again', (tester) async {
    await tester.pumpWidget(
      _app(
        const LevelCertificateScreen(
          language: 'Yoruba',
          level: 'A1',
          lessonsCompleted: 3,
        ),
      ),
    );
    expect(find.byKey(LevelCertificateScreen.contentKey), findsOneWidget);

    await tester.tap(find.text('Share progress note'));
    await tester.pumpAndSettle();

    expect(find.byKey(LevelCertificateScreen.errorKey), findsOneWidget);
    expect(
      find.textContaining('The progress note could not be shared. Retry.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
  });
}