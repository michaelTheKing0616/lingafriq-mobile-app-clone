import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/revenuecat_mapping.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/subscription_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/subscription/subscription_screen.dart';
import 'package:lingafriq/screens/subscription/subscription_terms_disclosure.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/services/revenuecat_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../../compliance/golden_kit.dart';

const _stored = StorePrices(
  premium: r'$4.99',
  family: r'$9.99',
  lifetime: r'$99.99',
  trialDays: 7,
);

const _invented = [r'$4.99', r'$9.99', r'$99.99'];

class _Sub extends SubscriptionNotifier {
  _Sub(this.initial, {this.restoreResult = false, this.restoreState});

  final SubscriptionState initial;
  final bool restoreResult;
  final SubscriptionState? restoreState;

  @override
  SubscriptionState build() => initial;

  @override
  Future<bool> restorePurchases() async {
    if (restoreState != null) state = restoreState!;
    return restoreResult;
  }
}

class _SilentRevenueCat extends RevenueCatService {
  @override
  Future<void> initialize({String? appUserId}) async {}

  @override
  bool get isConfigured => false;

  @override
  Future<Offerings?> getOfferings() async => null;
}

const _storeInfo = CustomerInfo(
  EntitlementInfos(<String, EntitlementInfo>{}, <String, EntitlementInfo>{}),
  <String, String?>{},
  <String>[],
  <String>[],
  <StoreTransaction>[],
  '2026-01-01',
  'learner',
  <String, String?>{},
  '2026-01-01',
);

class _PaidRevenueCat extends RevenueCatService {
  @override
  Future<void> initialize({String? appUserId}) async {}

  @override
  bool get isConfigured => true;

  @override
  Future<CustomerInfo?> getCustomerInfo() async => _storeInfo;

  @override
  Future<CustomerInfo?> purchaseTier(RevenueCatTier tier) async => _storeInfo;

  @override
  Future<CustomerInfo?> restorePurchases() async => _storeInfo;

  @override
  RevenueCatTier tierFromCustomerInfo(CustomerInfo info) =>
      RevenueCatTier.premium;
}

class _StatusAdapter implements HttpClientAdapter {
  _StatusAdapter(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ProfileModel _learner() => ProfileModel(
  id: 7,
  email: 'learner@example.com',
  username: 'learner',
  first_name: 'Amina',
  last_name: 'Okoye',
  is_current_user: true,
  rank: 1,
  nationality: 'NG',
  agree_to_privacy_terms: true,
  avatar: null,
  completed_point: 0,
);

Future<SubscriptionState> _awaitLoaded(ProviderContainer container) async {
  container.read(subscriptionProvider);
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return container.read(subscriptionProvider);
}

List<Override> _overrides({
  Future<StorePrices> Function()? prices,
  String? ageTier,
  SubscriptionState? state,
  SubscriptionNotifier Function()? notifier,
}) => [
  subscriptionProvider.overrideWith(
    notifier ??
        () => _Sub(
          state ??
              SubscriptionState(tier: SubscriptionTier.free, isActive: false),
        ),
  ),
  storePricesProvider.overrideWith(
    (ref) => prices == null ? Future.value(_stored) : prices(),
  ),
  subscriptionOnlineProvider.overrideWith((ref) async => true),
  ageTierStatusProvider.overrideWith(
    (ref) async => ageTier == null
        ? null
        : AgeTierStatus(assigned: true, tier: ageTier, status: 'active'),
  ),
];

Future<void> _pump(WidgetTester t, List<Override> overrides) async {
  await pumpVariant(
    t,
    goldenVariants.first,
    const SubscriptionScreen(),
    overrides: overrides,
  );
}

String _visibleText(WidgetTester t) => t
    .widgetList<Text>(find.byType(Text))
    .map((w) => w.data ?? w.textSpan?.toPlainText() ?? '')
    .join('\n');

void _expectNoInventedPrices(WidgetTester t) {
  final texts = _visibleText(t);
  for (final price in _invented) {
    expect(texts, isNot(contains(price)));
  }
}

void main() {
  setUpAll(
    () => loadComplianceFonts(
      'test/screens/subscription/subscription_honesty_test.dart',
    ),
  );

  test('fallback and missing package prices stay unlabeled', () {
    expect(StorePrices.fallback.premium, isEmpty);
    expect(StorePrices.fallback.family, isEmpty);
    expect(StorePrices.fallback.lifetime, isEmpty);
    final missing = StorePrices.fromPackages(
      premium: const Package(
        'p',
        PackageType.monthly,
        StoreProduct('p', '', '', 0, '£4.49', 'GBP'),
        PresentedOfferingContext('default', null, null),
      ),
    );
    expect(missing.premium, '£4.49');
    expect(missing.family, isEmpty);
    expect(missing.lifetime, isEmpty);
  });

  test(
    'storePricesProvider fails instead of inventing catalogue prices',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final container = ProviderContainer(
        overrides: [
          revenueCatServiceProvider.overrideWith((ref) => _SilentRevenueCat()),
        ],
      );
      addTearDown(container.dispose);
      await expectLater(
        container.read(storePricesProvider.future),
        throwsA(isA<StateError>()),
      );
    },
  );

  test('client default is free and the Plus override stays off', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(subscriptionProvider.notifier);
    final state = container.read(subscriptionProvider);
    expect(notifier.isOverrideActive, isFalse);
    expect(state.tier, SubscriptionTier.free);
    expect(state.isActive, isFalse);
    expect(state.pendingVerification, isFalse);
    expect(state.monthlyPrice, 0);
  });

  test('RevenueCat customer info alone does not mark Plus active', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final dio = Dio()..httpClientAdapter = _StatusAdapter(500, '{"ok":false}');
    final container = ProviderContainer(
      overrides: [
        client.overrideWithValue(dio),
        revenueCatServiceProvider.overrideWith((ref) => _PaidRevenueCat()),
      ],
    );
    addTearDown(container.dispose);
    container.read(userProvider.notifier).overrideUser(_learner());
    final state = await _awaitLoaded(container);
    expect(state.isActive, isFalse);
    expect(state.tier, SubscriptionTier.free);
    expect(state.pendingVerification, isTrue);
  });

  test('server-verified paid tier marks Plus active', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final dio = Dio()
      ..httpClientAdapter = _StatusAdapter(
        200,
        '{"tier":"premium","is_active":true}',
      );
    final container = ProviderContainer(
      overrides: [
        client.overrideWithValue(dio),
        revenueCatServiceProvider.overrideWith((ref) => _PaidRevenueCat()),
      ],
    );
    addTearDown(container.dispose);
    container.read(userProvider.notifier).overrideUser(_learner());
    final state = await _awaitLoaded(container);
    expect(state.isActive, isTrue);
    expect(state.tier, SubscriptionTier.premium);
    expect(state.pendingVerification, isFalse);
  });

  test('purchase stays pending until the server verifies Plus', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final dio = Dio()
      ..httpClientAdapter = _StatusAdapter(
        200,
        '{"tier":"free","is_active":false}',
      );
    final container = ProviderContainer(
      overrides: [
        client.overrideWithValue(dio),
        revenueCatServiceProvider.overrideWith((ref) => _PaidRevenueCat()),
      ],
    );
    addTearDown(container.dispose);
    container.read(userProvider.notifier).overrideUser(_learner());
    await _awaitLoaded(container);
    final bought = await container
        .read(subscriptionProvider.notifier)
        .subscribe(SubscriptionTier.premium);
    final state = container.read(subscriptionProvider);
    expect(bought, isFalse);
    expect(state.isActive, isFalse);
    expect(state.pendingVerification, isTrue);
  });

  test('restore stays unsuccessful until the server verifies Plus', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final dio = Dio()..httpClientAdapter = _StatusAdapter(500, '{"ok":false}');
    final container = ProviderContainer(
      overrides: [
        client.overrideWithValue(dio),
        revenueCatServiceProvider.overrideWith((ref) => _PaidRevenueCat()),
      ],
    );
    addTearDown(container.dispose);
    container.read(userProvider.notifier).overrideUser(_learner());
    await _awaitLoaded(container);
    final restored = await container
        .read(subscriptionProvider.notifier)
        .restorePurchases();
    final state = container.read(subscriptionProvider);
    expect(restored, isFalse);
    expect(state.isActive, isFalse);
    expect(state.pendingVerification, isTrue);
  });

  test('live Plus and offline routes do not open SubscriptionScreen', () {
    final app = File('lib/my_app.dart').readAsStringSync();
    expect(app, isNot(contains('SubscriptionScreen')));
    expect(app, contains('PlusEntryScreen'));
    expect(app, contains('OfflineDownloadsScreen'));
    expect(app, isNot(contains('OfflineContentScreen')));
    final offline = File(
      'lib/screens/offline/offline_content_screen.dart',
    ).readAsStringSync();
    expect(offline, contains('SubscriptionScreen'));
  });

  testWidgets('failed price load shows Retry and no invented prices', (
    t,
  ) async {
    await _pump(t, _overrides(prices: () => Future.error(Exception('store'))));
    expect(find.byKey(const Key('sub-price-error')), findsOneWidget);
    expect(
      find.text("We couldn't load store prices. Retry to try again."),
      findsOneWidget,
    );
    expect(find.textContaining('standard prices'), findsNothing);
    expect(find.byKey(const Key('sub-price-retry')), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byKey(const Key('plan-premium')), findsNothing);
    expect(find.byKey(const Key('sub-cta')), findsNothing);
    _expectNoInventedPrices(t);
  });

  testWidgets('stored store prices are shown and unlabeled gaps stay empty', (
    t,
  ) async {
    await _pump(
      t,
      _overrides(
        prices: () async => const StorePrices(
          premium: '€5,49',
          family: '',
          lifetime: '€109,99',
        ),
      ),
    );
    expect(find.textContaining('€5,49'), findsWidgets);
    expect(find.textContaining('€109,99'), findsWidgets);
    _expectNoInventedPrices(t);
    expect(find.byKey(const Key('plan-family')), findsOneWidget);
  });

  testWidgets('default free state does not paint Plus active', (t) async {
    await _pump(t, _overrides());
    expect(find.byKey(const Key('sub-current')), findsNothing);
    expect(find.byKey(const Key('plan-premium')), findsOneWidget);
  });

  testWidgets('stored Plus entitlement shows thanks, not a client default', (
    t,
  ) async {
    await _pump(
      t,
      _overrides(
        state: SubscriptionState(
          tier: SubscriptionTier.premium,
          isActive: true,
        ),
      ),
    );
    expect(find.byKey(const Key('sub-current')), findsOneWidget);
    expect(find.byKey(const Key('plan-premium')), findsNothing);
  });

  testWidgets('pending verification stays pending, not Plus active', (t) async {
    await _pump(
      t,
      _overrides(
        state: SubscriptionState(
          tier: SubscriptionTier.free,
          isActive: false,
          pendingVerification: true,
        ),
      ),
    );
    expect(find.byKey(const Key('sub-pending')), findsOneWidget);
    expect(find.byKey(const Key('sub-current')), findsNothing);
    expect(
      find.text('Plus was not confirmed by the server. Nothing was unlocked.'),
      findsOneWidget,
    );
  });

  testWidgets('restore true without stored Plus does not look restored', (
    t,
  ) async {
    await _pump(
      t,
      _overrides(
        notifier: () => _Sub(
          SubscriptionState(tier: SubscriptionTier.free, isActive: false),
          restoreResult: true,
        ),
      ),
    );
    await t.ensureVisible(find.byKey(const Key('sub-restore')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('sub-restore')));
    await t.pump();
    expect(find.text('Purchases restored'), findsNothing);
    expect(find.text('No purchases found to restore'), findsOneWidget);
    expect(find.byKey(const Key('sub-current')), findsNothing);
  });

  testWidgets('restore succeeds only with a stored Plus entitlement', (
    t,
  ) async {
    await _pump(
      t,
      _overrides(
        notifier: () => _Sub(
          SubscriptionState(tier: SubscriptionTier.free, isActive: false),
          restoreResult: true,
          restoreState: SubscriptionState(
            tier: SubscriptionTier.premium,
            isActive: true,
          ),
        ),
      ),
    );
    await t.ensureVisible(find.byKey(const Key('sub-restore')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('sub-restore')));
    await t.pump();
    expect(find.text('Purchases restored'), findsOneWidget);
    expect(find.byKey(const Key('sub-current')), findsOneWidget);
  });

  for (final tier in ['child', 'teen']) {
    testWidgets('$tier sees the parent gate instead of prices', (t) async {
      await _pump(t, _overrides(ageTier: tier));
      expect(find.byKey(const Key('sub-parent')), findsOneWidget);
      expect(find.byKey(const Key('plan-premium')), findsNothing);
      expect(find.byKey(const Key('sub-cta')), findsNothing);
      _expectNoInventedPrices(t);
    });
  }
}
