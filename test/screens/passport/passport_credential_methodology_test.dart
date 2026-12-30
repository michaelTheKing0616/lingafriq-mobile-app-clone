import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/passport/passport_credential_screen.dart';

import '../../compliance/golden_kit.dart';
import '../../golden/golden_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadComplianceFonts('test/screens/passport/passport_credential_methodology_test.dart');
    goldenFileComparator = ThresholdGoldenComparator(
      Uri.parse('test/screens/passport/passport_credential_methodology_test.dart'),
    );
  });

  testWidgets('methodology_link_golden shows CEFR methodology row', (tester) async {
    tester.view.physicalSize = const Size(400, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: complianceTheme(),
        home: const PassportCredentialScreen(
          verifyToken: 'payload.sig',
          level: 'B1',
          score: 72,
          methodologyVersionId: kPassportMethodologyVersionId,
          debugPortfolioLoading: false,
          debugPortfolioPrereqBlocked: false,
          debugPortfolioEntries: [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CEFR mapping methodology'), findsOneWidget);
    expect(find.textContaining('Version $kPassportMethodologyVersionId'), findsOneWidget);

    await expectLater(
      find.byType(PassportCredentialScreen),
      matchesGoldenFile('goldens/methodology_link_golden.png'),
    );
  });
}
