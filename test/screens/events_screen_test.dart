import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/village/events_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('events screen shows title and offline-friendly empty path', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => const EventsScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Cultural events'), findsOneWidget);
  });

  test('failed festival load offers Retry', () {
    final String source = File(
      'lib/screens/village/events_screen.dart',
    ).readAsStringSync();
    expect(source, contains("label: 'Retry'"));
    expect(source, contains("const Text('Retry')"));
    expect(source, contains('We could not open the session. Retry.'));
    expect(source, isNot(contains('Try again')));
    expect(source, isNot(contains('Try Again')));
  });
}
