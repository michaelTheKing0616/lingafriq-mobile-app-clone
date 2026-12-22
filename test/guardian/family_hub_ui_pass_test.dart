import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/generated/app_localizations_ar.dart';
import 'package:lingafriq/l10n/generated/app_localizations_en.dart';
import 'package:lingafriq/screens/guardian/guardian_link_screen.dart';
import 'package:lingafriq/services/guardian_link_service.dart';

/// P-053: parents must see human policy copy, Arabic hub labels, and a
/// child header card named from the guardian link.
class _Hub extends GuardianLinkService {
  _Hub({this.links = const [], this.error});

  final List<GuardianHubLink> links;
  final GuardianApiException? error;

  @override
  Future<void> flushPending() async {}

  @override
  Future<List<GuardianHubLink>> fetchHubLinks() async {
    if (error != null) throw error!;
    return links;
  }
}

Widget _app({required Widget home, required Locale locale}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => ProviderScope(
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

Future<void> _pumpHub(
  WidgetTester tester, {
  required Locale locale,
  required GuardianLinkService service,
  Future<int> Function()? loadPendingApprovals,
}) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.binding.setSurfaceSize(const Size(390, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(
    _app(
      locale: locale,
      home: GuardianLinkScreen(
        guardianLinkService: service,
        loadPendingApprovals: loadPendingApprovals,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final adaLink = GuardianHubLink(
    childUserId: 42,
    status: 'active',
    regime: 'NDPA_2023',
    childName: 'Ada',
  );
  final chidiLink = GuardianHubLink(
    childUserId: 7,
    status: 'verifying',
    regime: 'NDPA_2023',
    childName: 'Chidi',
  );

  testWidgets(
    'English hub shows the human NDPA policy string, never NDPA_2023',
    (tester) async {
      final en = AppLocalizationsEn();
      await _pumpHub(
        tester,
        locale: const Locale('en'),
        service: _Hub(links: [adaLink]),
      );

      expect(find.textContaining('NDPA_2023'), findsNothing);
      expect(find.textContaining(en.gfamRegimeNdpa), findsOneWidget);
    },
  );

  testWidgets(
    'each linked learner has a header card with the guardian-link name',
    (tester) async {
      await _pumpHub(
        tester,
        locale: const Locale('en'),
        service: _Hub(links: [adaLink, chidiLink]),
      );

      expect(find.byKey(const ValueKey('family-member-42')), findsOneWidget);
      expect(find.byKey(const ValueKey('family-member-7')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('family-member-42')),
          matching: find.text('Ada'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('family-member-7')),
          matching: find.text('Chidi'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Learner #'), findsNothing);
      expect(find.textContaining('#42'), findsNothing);
      expect(find.textContaining('#7'), findsNothing);
    },
  );

  testWidgets(
    'Arabic hub uses existing Arabic labels on the loaded family hub',
    (tester) async {
      final ar = AppLocalizationsAr();
      await _pumpHub(
        tester,
        locale: const Locale('ar'),
        service: _Hub(links: [adaLink]),
        loadPendingApprovals: () async => 1,
      );

      expect(find.text(ar.gfamHubTitle), findsOneWidget);
      expect(find.text(ar.gfamMembersTitle), findsOneWidget);
      expect(find.text(ar.gfamToolsTitle), findsOneWidget);
      expect(find.text(ar.gfamLinkedLearners), findsOneWidget);
      expect(find.text(ar.gfamLinkLearner), findsOneWidget);
      expect(find.text(ar.gfamInviteSectionTitle), findsOneWidget);
      expect(find.textContaining(ar.gfamRegimeNdpa), findsOneWidget);
      expect(find.textContaining('NDPA_2023'), findsNothing);

      expect(find.text('Family hub'), findsNothing);
      expect(find.text('Your family'), findsNothing);
      expect(find.text('Family tools'), findsNothing);
      expect(find.text('Linked learners'), findsNothing);
      expect(find.text('Link learner'), findsNothing);
      expect(find.text('Learner waiting for you?'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('family-member-42')),
          matching: find.text('Ada'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Arabic hub retry uses the existing Arabic retry string', (
    tester,
  ) async {
    final ar = AppLocalizationsAr();
    await _pumpHub(
      tester,
      locale: const Locale('ar'),
      service: _Hub(error: GuardianApiException(message: null)),
    );

    expect(find.text(ar.gapRetry), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });
}
