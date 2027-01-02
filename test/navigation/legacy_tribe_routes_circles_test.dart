// F-111 AC3 (P-181): legacy tribe routes resolve to the consolidated Circles screen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/navigation/minor_gates.dart';
import 'package:lingafriq/screens/village/circles_screen.dart';

void main() {
  testWidgets('legacy tribe routes open the Circles screen', (tester) async {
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
    for (final String name in <String>['tribe-hub', 'tribe-discovery', 'my-tribe']) {
      final Route<dynamic>? route = generateAppRoute(RouteSettings(name: name));
      expect(route, isA<MaterialPageRoute<dynamic>>(), reason: name);
      final Widget page = (route! as MaterialPageRoute<dynamic>).builder(context);
      expect(page, isA<MinorGate>(), reason: name);
      expect((page as MinorGate).child, isA<CirclesScreen>(), reason: name);
    }
  });
}
