// F-120 AC2 (P-189): the share-progress route is wrapped in the age policy gate.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/screens/home_screen.dart';
import 'package:lingafriq/screens/social/share_progress_screen.dart';

void main() {
  testWidgets('share-progress route opens behind AgePolicyRouteShell', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final Route<dynamic>? route = generateAppRoute(
      const RouteSettings(name: 'share-progress', arguments: <String, dynamic>{'cardType': 'weekly_stats'}),
    );
    expect(route, isA<MaterialPageRoute<dynamic>>());
    final Widget page = (route! as MaterialPageRoute<dynamic>).builder(context);
    expect(page, isA<AgePolicyRouteShell>());
    final Widget child = (page as AgePolicyRouteShell).child;
    expect(child, isA<ShareProgressScreen>());
    expect((child as ShareProgressScreen).cardType, 'weekly_stats');
  });
}
