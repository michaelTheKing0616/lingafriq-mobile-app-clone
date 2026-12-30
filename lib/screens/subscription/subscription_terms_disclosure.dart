import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lingafriq/config/url_constants.dart';
import 'package:lingafriq/models/revenuecat_mapping.dart';
import 'package:lingafriq/providers/subscription_provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// Store prices shown in the auto-renewal disclosure.
@immutable
class StorePrices {
  const StorePrices({
    required this.premium,
    required this.family,
    required this.lifetime,
    this.trialDays,
  });

  /// Missing store prices stay unlabeled. Never invent catalogue amounts.
  static const fallback = StorePrices(premium: '', family: '', lifetime: '');

  static String _storedPrice(Package? package) {
    final raw = package?.storeProduct.priceString.trim() ?? '';
    return raw;
  }

  final String premium;
  final String family;
  final String lifetime;

  /// Free-trial length on the Plus Monthly package, when the store offers one.
  final int? trialDays;

  static int? _trialDays(IntroductoryPrice? intro) {
    if (intro == null || intro.price > 0) return null;
    final n = intro.periodNumberOfUnits * intro.cycles;
    return switch (intro.periodUnit) {
      PeriodUnit.day => n,
      PeriodUnit.week => n * 7,
      PeriodUnit.month => n * 30,
      PeriodUnit.year => n * 365,
      _ => null,
    };
  }

  /// Localised store prices from RevenueCat packages. Missing fields stay empty.
  static StorePrices fromPackages({
    Package? premium,
    Package? family,
    Package? lifetime,
  }) => StorePrices(
    premium: _storedPrice(premium),
    family: _storedPrice(family),
    lifetime: _storedPrice(lifetime),
    trialDays: _trialDays(premium?.storeProduct.introductoryPrice),
  );
}

final storePricesProvider = FutureProvider<StorePrices>((ref) async {
  final rc = ref.watch(revenueCatServiceProvider);
  final offerings = await rc.getOfferings();
  if (offerings == null) {
    throw StateError('Store prices are unavailable');
  }
  return StorePrices.fromPackages(
    premium: rc.packageForTier(offerings, RevenueCatTier.premium),
    family: rc.packageForTier(offerings, RevenueCatTier.family),
    lifetime: rc.packageForTier(offerings, RevenueCatTier.lifetime),
  );
});

/// Auto-renewal disclosure shown beside the paywall CTAs (Cal. BPC §17602,
/// ROSCA, Apple 3.1.2, Play subscriptions policy). One global wording.
class SubscriptionTermsDisclosure extends ConsumerWidget {
  const SubscriptionTermsDisclosure({
    super.key,
    this.renewsOn,
    this.isApple,
    this.showPrices = true,
  });

  /// Next renewal date of the active auto-renewing plan, if any.
  final DateTime? renewsOn;

  /// Overrides platform detection (tests).
  final bool? isApple;

  /// When false, price and trial amounts stay hidden (kids/teens parent gate).
  final bool showPrices;

  static const appleManageUrl = 'https://apps.apple.com/account/subscriptions';
  static const playManageUrl =
      'https://play.google.com/store/account/subscriptions';

  /// Left-to-right isolate (LRI…PDI) for Latin brand names and prices inside
  /// RTL sentences, with non-breaking spaces so "App Store" never splits and
  /// trailing punctuation stays after the whole name.
  @visibleForTesting
  static String ltr(String s) => '\u2066${s.replaceAll(' ', '\u00A0')}\u2069';

  static final _brands = RegExp(r'App Store|Google Play|RevenueCat');

  /// Isolates any Latin brand name that a translation spells out inline.
  @visibleForTesting
  static String isolateBrands(String s) =>
      s.replaceAllMapped(_brands, (m) => ltr(m[0]!));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = l10nOf(context);
    final theme = Theme.of(context);
    final apple = isApple ?? defaultTargetPlatform == TargetPlatform.iOS;
    final pricesAsync = ref.watch(storePricesProvider);
    // Only stored store prices. Missing or failed loads stay unlabeled.
    final prices = showPrices ? pricesAsync.asData?.value : null;
    final loading =
        showPrices &&
        pricesAsync.isLoading &&
        !pricesAsync.hasValue &&
        !pricesAsync.hasError;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final body = theme.textTheme.bodyMedium;
    final premium = prices?.premium ?? '';
    final family = prices?.family ?? '';
    final lifetime = prices?.lifetime ?? '';

    return Container(
      key: const ValueKey('subscription-terms'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l.paywallTermsTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _TermRow(
            key: const ValueKey('row-price'),
            label: l.paywallRowPrice,
            loading: loading,
            values: [
              if (showPrices)
                l.paywallPriceValue(ltr(premium), ltr(family), ltr(lifetime)),
              l.paywallChargedTo(ltr(apple ? 'App Store' : 'Google Play')),
            ],
          ),
          _TermRow(
            key: const ValueKey('row-renews'),
            label: l.paywallRowRenews,
            values: [
              if (renewsOn != null)
                l.paywallRenewsOn(DateFormat.yMMMd(locale).format(renewsOn!)),
              l.paywallRenewsAuto,
            ],
            emphasiseFirst: renewsOn != null,
          ),
          _TermRow(
            key: const ValueKey('row-trial'),
            label: l.paywallRowTrial,
            loading: loading,
            values: [
              if (!showPrices)
                l.paywallTrialGeneric
              else
                prices?.trialDays != null
                    ? l.paywallTrialOffered(prices!.trialDays!, ltr(premium))
                    : l.paywallTrialGeneric,
            ],
          ),
          _TermRow(
            key: const ValueKey('how-to-cancel'),
            label: l.paywallRowCancel,
            values: [
              apple ? l.paywallCancelApple : l.paywallCancelGoogle,
              l.paywallFreeStays,
            ],
            divider: false,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('manage-subscription'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              padding: MediaQuery.textScalerOf(context).scale(10) > 15
                  ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
                  : null,
              shape: MediaQuery.textScalerOf(context).scale(10) > 15
                  ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                  : null,
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            onPressed: () => launchUrl(
              Uri.parse(apple ? appleManageUrl : playManageUrl),
              mode: LaunchMode.externalApplication,
            ),
            label: Text(l.paywallManage, textAlign: TextAlign.center),
          ),
          if (MediaQuery.textScalerOf(context).scale(10) > 15)
            const SizedBox(height: 12),
          // Each link is one tap target that moves as a unit: no orphaned
          // words when the row wraps at 320 dp / 200 % text.
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(
                key: const ValueKey('terms-link'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => launchUrl(Uri.parse(UrlConstants.termsUrl)),
                child: Text(l.paywallTerms, style: body),
              ),
              TextButton(
                key: const ValueKey('privacy-link'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => launchUrl(Uri.parse(UrlConstants.privacyUrl)),
                child: Text(l.paywallPrivacy, style: body),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TermRow extends StatelessWidget {
  const _TermRow({
    super.key,
    required this.label,
    required this.values,
    this.emphasiseFirst = false,
    this.divider = true,
    this.loading = false,
  });

  final bool loading;
  final String label;
  final List<String> values;
  final bool emphasiseFirst;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelText = Text(
      label,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
      ),
    );
    final bar = theme.colorScheme.outlineVariant;
    final valueText = loading
        ? Semantics(
            key: ValueKey('${(key as ValueKey?)?.value}-loading'),
            label: l10nOf(context).subLoading,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final w in [0.9, 0.6])
                  FractionallySizedBox(
                    widthFactor: w,
                    child: Container(
                      height: 12,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: bar,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
              ],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, v) in values.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 4),
                  child: Text(
                    Directionality.of(context).name == 'rtl'
                        ? SubscriptionTermsDisclosure.isolateBrands(v)
                        : v,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: i == 0 && emphasiseFirst
                          ? FontWeight.w700
                          : null,
                    ),
                  ),
                ),
            ],
          );
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: divider
            ? BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              )
            : null,
        child: LayoutBuilder(
          builder: (context, c) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            // Side-by-side when there is room; stacked at large text / narrow.
            if (c.maxWidth >= 300 && scale < 1.3) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 88, child: labelText),
                  const SizedBox(width: 12),
                  Expanded(child: valueText),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [labelText, const SizedBox(height: 4), valueText],
            );
          },
        ),
      ),
    );
  }
}
