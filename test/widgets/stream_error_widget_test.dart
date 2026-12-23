import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/widgets/stream_error_widget.dart';

import '../helpers/test_utils.dart';

Future<void> pumpStreamError(
  WidgetTester tester,
  StreamErrorWidget widget,
) async {
  await tester.binding.setSurfaceSize(const Size(390, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await pumpWidgetWithScreenUtil(
    tester,
    SingleChildScrollView(child: widget),
  );
}

void main() {
  group('StreamErrorWidget', () {
    testWidgets('failed load shows Retry, not Try Again', (tester) async {
      await pumpStreamError(
        tester,
        StreamErrorWidget(
          error: Exception('load failed'),
          onTryAgain: () {},
        ),
      );

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try Again'), findsNothing);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('invokes onTryAgain when Retry is tapped', (tester) async {
      var tapped = false;

      await pumpStreamError(
        tester,
        StreamErrorWidget(
          error: Exception('load failed'),
          onTryAgain: () => tapped = true,
        ),
      );

      await tester.ensureVisible(find.text('Retry'));
      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('socket errors keep No internet Connection subtitle', (
      tester,
    ) async {
      await pumpStreamError(
        tester,
        StreamErrorWidget(
          error: Exception('SocketException: failed host lookup'),
          onTryAgain: () {},
        ),
      );

      expect(find.text('No internet Connection'), findsOneWidget);
      expect(find.text('Try Again'), findsNothing);
    });

    testWidgets('debug mode shows error text for non-socket failures', (
      tester,
    ) async {
      const message = 'Custom debug failure';
      final error = Exception(message);

      await pumpStreamError(
        tester,
        StreamErrorWidget(
          error: error,
          onTryAgain: () {},
        ),
      );

      expect(find.textContaining(message), findsWidgets);
      expect(find.text(error.toString()), findsWidgets);
    });
  });
}