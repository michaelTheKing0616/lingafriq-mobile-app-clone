import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';

import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';

/// Review markers that count as expert-reviewed learner catalog rows.
const Set<String> kVillageMarketReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Loads live Village Market catalog or stall data from route args or an
/// injected payload. The default loader does not call village APIs.
typedef VillageMarketLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

/// Reads named stalls, packs, categories, wallet, and promo from a payload.
/// Returns null when the payload has no expert-reviewed catalog rows.
Map<String, dynamic>? villageMarketPayloadFromMap(Map<String, dynamic> raw) {
  final nested = raw['market'] ?? raw['catalog'] ?? raw['payload'];
  final source = nested is Map
      ? Map<String, dynamic>.from(nested)
      : Map<String, dynamic>.from(raw);

  final stalls = _reviewedNamedRows(
    source['stalls'] ?? raw['stalls'],
  );
  final packs = _reviewedNamedRows(
    source['packs'] ??
        source['items'] ??
        source['catalog'] ??
        raw['packs'] ??
        raw['items'],
  );
  final categories = _reviewedCategories(
    source['categories'] ?? raw['categories'],
  );

  if (stalls.isEmpty && packs.isEmpty && categories.isEmpty) {
    return null;
  }

  final language = _nonEmpty(
    source['language'] ??
        source['languageName'] ??
        source['lang'] ??
        raw['language'] ??
        raw['lang'],
  );
  final walletBalance = _optionalCount(
    source['walletBalance'] ??
        source['wallet_balance'] ??
        source['balance'] ??
        raw['walletBalance'] ??
        raw['wallet_balance'] ??
        raw['balance'],
  );
  final promo = _reviewedPromo(source['promo'] ?? raw['promo']);

  return <String, dynamic>{
    if (language != null) 'language': language,
    if (walletBalance != null) 'walletBalance': walletBalance,
    'stalls': stalls,
    'packs': packs,
    'categories': categories,
    if (promo != null) 'promo': promo,
  };
}

List<Map<String, dynamic>> _reviewedNamedRows(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    if (!_isExpertReviewed(map)) continue;
    final name = _nonEmpty(
      map['name'] ?? map['title'] ?? map['label'] ?? map['pack'],
    );
    if (name == null) continue;
    final description = _nonEmpty(
      map['description'] ?? map['summary'] ?? map['blurb'],
    );
    final trader = _nonEmpty(
      map['trader'] ?? map['traderName'] ?? map['npc'] ?? map['vendor'],
    );
    final rating = _optionalRating(map['rating']);
    final price = _optionalCount(
      map['price'] ?? map['tokens'] ?? map['cowries'] ?? map['cost'],
    );
    out.add(<String, dynamic>{
      'name': name,
      if (description != null) 'description': description,
      if (trader != null) 'trader': trader,
      if (rating != null) 'rating': rating,
      if (price != null) 'price': price,
    });
  }
  return out;
}

List<Map<String, dynamic>> _reviewedCategories(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    if (!_isExpertReviewed(map)) continue;
    final name = _nonEmpty(map['name'] ?? map['title'] ?? map['label']);
    if (name == null) continue;
    final packs = _optionalCount(map['packs'] ?? map['packCount']);
    final words = _optionalCount(map['words'] ?? map['wordCount']);
    out.add(<String, dynamic>{
      'name': name,
      if (packs != null) 'packs': packs,
      if (words != null) 'words': words,
    });
  }
  return out;
}

Map<String, dynamic>? _reviewedPromo(dynamic raw) {
  if (raw is! Map) return null;
  final map = Map<String, dynamic>.from(raw);
  if (!_isExpertReviewed(map)) return null;
  final title = _nonEmpty(map['title'] ?? map['name'] ?? map['label']);
  if (title == null) return null;
  final description = _nonEmpty(map['description'] ?? map['summary']);
  return <String, dynamic>{
    'title': title,
    if (description != null) 'description': description,
  };
}

bool _isExpertReviewed(Map<String, dynamic> map) {
  if (map['expert_reviewed'] == true ||
      map['reviewed'] == true ||
      map['native_reviewed'] == true ||
      map['human_reviewed'] == true) {
    return true;
  }
  final status = _nonEmpty(
    map['reviewStatus'] ??
        map['review_status'] ??
        map['quality'] ??
        map['label'] ??
        map['status'],
  );
  if (status == null) return false;
  return kVillageMarketReviewedMarkers.contains(status.toLowerCase());
}

String? _nonEmpty(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

int? _optionalCount(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

double? _optionalRating(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

/// Default loader: Market catalog from route args only. No village feed or
/// voice-message list calls.
Future<Map<String, dynamic>?> defaultVillageMarketLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs == null) return null;
  return villageMarketPayloadFromMap(routeArgs);
}

class VillageMarketScreen extends ConsumerStatefulWidget {
  const VillageMarketScreen({
    super.key,
    this.marketLoader = defaultVillageMarketLoader,
  });

  final VillageMarketLoader marketLoader;

  @override
  ConsumerState<VillageMarketScreen> createState() => _VillageMarketScreenState();
}

class _VillageMarketScreenState extends ConsumerState<VillageMarketScreen> {
  bool _loading = true;
  bool _catalogAvailable = false;
  String? _language;
  int? _walletBalance;
  List<_MarketRow> _stalls = const [];
  List<_MarketRow> _packs = const [];
  List<_MarketCategory> _categories = const [];
  _MarketPromo? _promo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCatalog());
  }

  Future<void> _loadCatalog() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _catalogAvailable = false;
    });

    final route = ModalRoute.of(context)?.settings.arguments;
    Map<String, dynamic>? routeArgs;
    if (route is Map) {
      routeArgs = Map<String, dynamic>.from(route);
    }

    Map<String, dynamic>? payload;
    try {
      payload = await widget.marketLoader(routeArgs: routeArgs);
    } catch (_) {
      payload = null;
    }

    if (!mounted) return;
    final parsed = payload == null ? null : villageMarketPayloadFromMap(payload);
    if (parsed == null) {
      setState(() {
        _loading = false;
        _catalogAvailable = false;
        _language = null;
        _walletBalance = null;
        _stalls = const [];
        _packs = const [];
        _categories = const [];
        _promo = null;
      });
      return;
    }

    setState(() {
      _loading = false;
      _catalogAvailable = true;
      _language = parsed['language']?.toString();
      _walletBalance =
          parsed['walletBalance'] is int ? parsed['walletBalance'] as int : null;
      _stalls = _rowsFrom(parsed['stalls']);
      _packs = _rowsFrom(parsed['packs']);
      _categories = _categoriesFrom(parsed['categories']);
      _promo = _promoFrom(parsed['promo']);
    });
  }

  List<_MarketRow> _rowsFrom(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          return _MarketRow(
            name: map['name']?.toString() ?? '',
            description: map['description']?.toString(),
            trader: map['trader']?.toString(),
            rating: map['rating'] is num ? (map['rating'] as num).toDouble() : null,
            price: map['price'] is int ? map['price'] as int : null,
          );
        })
        .where((row) => row.name.isNotEmpty)
        .toList(growable: false);
  }

  List<_MarketCategory> _categoriesFrom(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          return _MarketCategory(
            name: map['name']?.toString() ?? '',
            packs: map['packs'] is int ? map['packs'] as int : null,
            words: map['words'] is int ? map['words'] as int : null,
          );
        })
        .where((category) => category.name.isNotEmpty)
        .toList(growable: false);
  }

  _MarketPromo? _promoFrom(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final title = map['title']?.toString().trim() ?? '';
    if (title.isEmpty) return null;
    return _MarketPromo(
      title: title,
      description: map['description']?.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GriotScaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : !_catalogAvailable
                ? _buildUnavailable(l10n)
                : _buildCatalog(context),
      ),
    );
  }

  Widget _buildUnavailable(AppLocalizations? l10n) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => Navigator.maybePop(context),
              child: Icon(Icons.arrow_back_rounded, size: 24.sp),
            ),
          ),
          const Spacer(),
          Icon(
            Icons.storefront_outlined,
            size: 48.sp,
            color: ModernGriotColors.onSurfaceVariant,
          ),
          SizedBox(height: 16.h),
          Text(
            l10n?.commonStateUnavailable ?? '',
            style: ModernGriotTypography.titleMedium(),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            l10n?.liarLiar089UnderReview ?? '',
            style: ModernGriotTypography.bodySmall(
              color: ModernGriotColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            l10n?.content_not_available_yet ?? '',
            style: ModernGriotTypography.bodySmall(
              color: ModernGriotColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          FilledButton.icon(
            onPressed: _loadCatalog,
            icon: const Icon(Icons.refresh),
            label: Text(l10n?.lessonRetry ?? l10n?.liarLiar089Retry ?? ''),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildCatalog(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),
                ..._stalls.map(_buildRowCard),
                ..._packs.map(_buildRowCard),
                if (_categories.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  ..._categories.map(_buildCategoryRow),
                ],
                if (_promo != null) ...[
                  SizedBox(height: 16.h),
                  _buildPromo(_promo!),
                ],
                SizedBox(height: 32.h),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: ModernGriotColors.surfaceContainerLow,
        boxShadow: ModernGriotShadows.sm,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Icon(Icons.arrow_back_rounded, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Icon(
            Icons.storefront_rounded,
            size: 22.sp,
            color: ModernGriotColors.primary,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: _language != null && _language!.isNotEmpty
                ? Text(
                    _language!,
                    style: ModernGriotTypography.titleSmall(),
                  )
                : const SizedBox.shrink(),
          ),
          if (_walletBalance != null)
            Text(
              '$_walletBalance',
              style: ModernGriotTypography.labelMedium(
                color: ModernGriotColors.primaryContainer,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRowCard(_MarketRow row) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: GriotCard(
        surfaceLevel: 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(row.name, style: ModernGriotTypography.titleSmall()),
            if (row.trader != null && row.trader!.isNotEmpty) ...[
              SizedBox(height: 4.h),
              Text(
                row.trader!,
                style: ModernGriotTypography.labelSmall(
                  color: ModernGriotColors.onSurfaceVariant,
                ),
              ),
            ],
            if (row.description != null && row.description!.isNotEmpty) ...[
              SizedBox(height: 4.h),
              Text(
                row.description!,
                style: ModernGriotTypography.bodySmall(),
              ),
            ],
            if (row.rating != null || row.price != null) ...[
              SizedBox(height: 8.h),
              Row(
                children: [
                  if (row.rating != null)
                    Text(
                      '${row.rating}',
                      style: ModernGriotTypography.labelSmall(),
                    ),
                  if (row.rating != null && row.price != null)
                    SizedBox(width: 12.w),
                  if (row.price != null)
                    Text(
                      '${row.price}',
                      style: ModernGriotTypography.labelSmall(
                        color: ModernGriotColors.primaryContainer,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow(_MarketCategory category) {
    final counts = <String>[
      if (category.packs != null) '${category.packs}',
      if (category.words != null) '${category.words}',
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              category.name,
              style: ModernGriotTypography.labelMedium(),
            ),
          ),
          if (counts.isNotEmpty)
            Text(
              counts.join(' · '),
              style: ModernGriotTypography.labelSmall(
                color: ModernGriotColors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPromo(_MarketPromo promo) {
    return GriotCard(
      surfaceLevel: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(promo.title, style: ModernGriotTypography.titleSmall()),
          if (promo.description != null && promo.description!.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              promo.description!,
              style: ModernGriotTypography.bodySmall(),
            ),
          ],
        ],
      ),
    );
  }
}

class _MarketRow {
  const _MarketRow({
    required this.name,
    this.description,
    this.trader,
    this.rating,
    this.price,
  });

  final String name;
  final String? description;
  final String? trader;
  final double? rating;
  final int? price;
}

class _MarketCategory {
  const _MarketCategory({
    required this.name,
    this.packs,
    this.words,
  });

  final String name;
  final int? packs;
  final int? words;
}

class _MarketPromo {
  const _MarketPromo({
    required this.title,
    this.description,
  });

  final String title;
  final String? description;
}
