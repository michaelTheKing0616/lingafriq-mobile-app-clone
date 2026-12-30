import 'package:lingafriq/widgets/gamification/collectible_emblem.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/gamification/items_service.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/gamification_services_provider.dart';
import '../../providers/user_provider.dart';
import '../../screens/loading/dynamic_loading_screen.dart';

/// Magic Items & Boosters Screen
class MagicItemsScreen extends ConsumerStatefulWidget {
  const MagicItemsScreen({super.key});

  @override
  ConsumerState<MagicItemsScreen> createState() => _MagicItemsScreenState();
}

class _MagicItemsScreenState extends ConsumerState<MagicItemsScreen> {
  bool _isLoading = false;
  bool _loadFailed = false;
  List<_StoredMagicItem> _availableItems = [];
  Map<String, dynamic>? _gamificationPayload;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });
    try {
      final itemsService = ref.read(itemsServiceProvider);
      final user = ref.read(userProvider);
      _gamificationPayload = await _loadStoredGamificationPayload();

      final List<dynamic> allItems = await itemsService.getAllItems();
      final List<_StoredMagicItem> storedItems = allItems
          .map(_storedMagicItemFromRow)
          .whereType<_StoredMagicItem>()
          .toList();

      if (user != null) {
        try {
          await itemsService.getUserInventory(user.id.toString());
        } catch (_) {
          // Catalog can still render from stored shop rows.
        }
      }

      if (!mounted) return;
      setState(() {
        _availableItems = storedItems;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = _availableItems.isEmpty;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(gamificationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final int? storedCowries = _honestBalance(
      payload: _gamificationPayload,
      keys: const <String>['cowries', 'ngwenya'],
    );
    final int? storedManillas = _honestBalance(
      payload: _gamificationPayload,
      keys: const <String>['manillas'],
    );

    if (_isLoading && _availableItems.isEmpty && !_loadFailed) {
      return const Scaffold(
        body: DynamicLoadingScreen(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Magic Items & Boosters',
          style: PanAfricanTypography.headlineMedium(context),
        ),
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, semanticLabel: 'Back'),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
      ),
      body: _loadFailed && _availableItems.isEmpty
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(PanAfricanSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Could not load magic items.',
                      style: PanAfricanTypography.bodyLarge(context),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: PanAfricanSpacing.md),
                    FilledButton(
                      onPressed: _loadItems,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: PanAfricanGradients.celebration,
                      borderRadius: PanAfricanRadius.lgBR,
                      boxShadow: PanAfricanShadows.md,
                    ),
                    padding: EdgeInsets.all(PanAfricanSpacing.lg),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildCurrencyDisplay(
                          context,
                          currency: WalletCurrency.cowries,
                          value: storedCowries,
                          label: 'Cowries',
                        ),
                        Container(
                          width: 1,
                          height: 48.h,
                          color: colorScheme.onPrimary.withValues(alpha: 0.3),
                        ),
                        _buildCurrencyDisplay(
                          context,
                          currency: WalletCurrency.manillas,
                          value: storedManillas,
                          label: 'Manillas',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.lg),
                  Text(
                    'Available Items',
                    style: PanAfricanTypography.titleMedium(context),
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  if (_availableItems.isEmpty)
                    Text(
                      'No stored magic items.',
                      style: PanAfricanTypography.bodyMedium(context),
                    )
                  else
                    ..._availableItems.map((item) {
                      return _MagicItemCard(
                        item: item,
                        isDark: isDark,
                        onPurchase: () {
                          HapticFeedback.lightImpact();
                          _purchaseItem(context, item);
                        },
                      );
                    }),
                ],
              ),
            ),
    );
  }

  Widget _buildCurrencyDisplay(
    BuildContext context, {
    required WalletCurrency currency,
    required int? value,
    required String label,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        CurrencyIcon(currency: currency, size: 28.w),
        SizedBox(height: PanAfricanSpacing.xxs),
        if (value != null)
          Text(
            '$value',
            style: PanAfricanTypography.displaySmall(
              context,
              color: colorScheme.onPrimary,
            ),
          ),
        Text(
          label,
          style: PanAfricanTypography.labelMedium(
            context,
            color: colorScheme.onPrimary.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  void _purchaseItem(BuildContext context, _StoredMagicItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final int? storedCowries = _honestBalance(
      payload: _gamificationPayload,
      keys: const <String>['cowries', 'ngwenya'],
    );
    final int? storedManillas = _honestBalance(
      payload: _gamificationPayload,
      keys: const <String>['manillas'],
    );

    if (item.costBeads != null &&
        item.costBeads! > 0 &&
        storedManillas != null &&
        storedManillas < item.costBeads!) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Not enough Manillas',
            style: PanAfricanTypography.bodyMedium(
              context,
              color: colorScheme.onPrimary,
            ),
          ),
          backgroundColor: context.panError,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.mdBR),
        ),
      );
      return;
    }

    if (item.costCowries != null &&
        item.costCowries! > 0 &&
        storedCowries != null &&
        storedCowries < item.costCowries!) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Not enough Cowries',
            style: PanAfricanTypography.bodyMedium(
              context,
              color: colorScheme.onPrimary,
            ),
          ),
          backgroundColor: context.panError,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.mdBR),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.lgBR),
        title: Text(
          'Purchase ${item.name}?',
          style: PanAfricanTypography.titleLarge(context),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.icon != null)
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  color: context.panSecondary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(item.icon!, style: TextStyle(fontSize: 32.sp)),
                ),
              ),
            if (item.icon != null) SizedBox(height: PanAfricanSpacing.md),
            if (item.description != null)
              Text(
                item.description!,
                style: PanAfricanTypography.bodyMedium(context),
              ),
            if (item.description != null)
              SizedBox(height: PanAfricanSpacing.md),
            if (item.durationHours != null)
              Container(
                padding: EdgeInsets.all(PanAfricanSpacing.sm),
                decoration: BoxDecoration(
                  color: isDark
                      ? PanAfricanColors.surfaceContainerDark
                      : PanAfricanColors.surfaceContainerLight,
                  borderRadius: PanAfricanRadius.mdBR,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer_rounded,
                      size: 18.sp,
                      color: PanAfricanColors.neutralMedium,
                    ),
                    SizedBox(width: PanAfricanSpacing.xs),
                    Text(
                      item.durationHours! > 0
                          ? 'Duration: ${item.durationHours} hours'
                          : 'One-time use',
                      style: PanAfricanTypography.bodySmall(context),
                    ),
                  ],
                ),
              ),
            if (item.durationHours != null)
              SizedBox(height: PanAfricanSpacing.sm),
            Row(
              children: [
                if (item.costCowries != null && item.costCowries! > 0) ...[
                  Text('🐚', style: TextStyle(fontSize: 18.sp)),
                  SizedBox(width: PanAfricanSpacing.xxs),
                  Text(
                    '${item.costCowries}',
                    style: PanAfricanTypography.titleSmall(context),
                  ),
                ],
                if (item.costCowries != null &&
                    item.costCowries! > 0 &&
                    item.costBeads != null &&
                    item.costBeads! > 0)
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: PanAfricanSpacing.xs),
                    child: Text(
                      ' + ',
                      style: PanAfricanTypography.bodyMedium(context),
                    ),
                  ),
                if (item.costBeads != null && item.costBeads! > 0) ...[
                  const CurrencyIcon(currency: WalletCurrency.manillas, size: 18),
                  SizedBox(width: PanAfricanSpacing.xxs),
                  Text(
                    '${item.costBeads}',
                    style: PanAfricanTypography.titleSmall(context),
                  ),
                ],
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(dialogContext);
            },
            child: Text(
              'Cancel',
              style: PanAfricanTypography.labelLarge(context),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.panSecondary,
              foregroundColor: PanAfricanColors.neutralDarkest,
            ),
            onPressed: () async {
              HapticFeedback.mediumImpact();
              final user = ref.read(userProvider);
              if (user == null) {
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Purchase was not recorded.',
                        style: PanAfricanTypography.bodyMedium(
                          context,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                      backgroundColor: context.panError,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: PanAfricanRadius.mdBR,
                      ),
                    ),
                  );
                }
                return;
              }

              try {
                final receipt = await ref.read(itemsServiceProvider).claimItem(
                      user.id.toString(),
                      item.code,
                    );
                if (storedItemClaimReceipt(
                      statusCode: 200,
                      data: receipt,
                      itemCode: item.code,
                    ) ==
                    null) {
                  throw StateError('Claim response has no stored receipt');
                }
                await ref
                    .read(gamificationProvider.notifier)
                    .refreshGamification();
                _gamificationPayload = await _loadStoredGamificationPayload();
                if (!mounted) return;
                setState(() {});
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${item.name} purchased.',
                        style: PanAfricanTypography.bodyMedium(
                          context,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                      backgroundColor: context.panSuccess,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: PanAfricanRadius.mdBR,
                      ),
                    ),
                  );
                }
              } catch (_) {
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Purchase was not recorded.',
                        style: PanAfricanTypography.bodyMedium(
                          context,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                      backgroundColor: context.panError,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: PanAfricanRadius.mdBR,
                      ),
                    ),
                  );
                }
              }
            },
            child: Text(
              'Purchase',
              style: PanAfricanTypography.labelLarge(
                context,
                color: PanAfricanColors.neutralDarkest,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoredMagicItem {
  const _StoredMagicItem({
    required this.code,
    required this.name,
    this.description,
    this.icon,
    this.durationHours,
    this.costCowries,
    this.costBeads,
  });

  final String code;
  final String name;
  final String? description;
  final String? icon;
  final int? durationHours;
  final int? costCowries;
  final int? costBeads;
}

_StoredMagicItem? _storedMagicItemFromRow(dynamic row) {
  final Map<String, dynamic>? json = _asStringKeyedMap(row);
  if (json == null) return null;
  final String? code = _storedText(
    json['code'] ?? json['item_code'] ?? json['itemCode'] ?? json['id'],
  );
  final String? name = _storedText(json['name'] ?? json['title']);
  if (code == null || name == null) return null;

  final int? durationHours = _storedInt(
        json['durationHours'] ?? json['duration_hours'],
      ) ??
      _hoursFromSeconds(json['duration_seconds'] ?? json['durationSeconds']);

  return _StoredMagicItem(
    code: code,
    name: name,
    description: _storedText(json['description']),
    icon: _storedText(json['icon']),
    durationHours: durationHours,
    costCowries: _storedInt(
      json['cost_cowries'] ?? json['costCowries'] ?? json['cowries'],
    ),
    costBeads: _storedInt(
      json['cost_beads'] ?? json['costBeads'] ?? json['beads'],
    ),
  );
}

int? _hoursFromSeconds(dynamic value) {
  final int? seconds = _storedInt(value);
  if (seconds == null) return null;
  if (seconds <= 0) return 0;
  return (seconds / 3600).round();
}

int? _honestBalance({
  required Map<String, dynamic>? payload,
  required List<String> keys,
}) {
  if (payload == null) return null;
  for (final String key in keys) {
    if (!payload.containsKey(key) || payload[key] == null) continue;
    return _storedInt(payload[key]);
  }
  return null;
}

Future<Map<String, dynamic>?> _loadStoredGamificationPayload() async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return _decodeStoredJsonMap(prefs.getString('user_gamification'));
  } catch (_) {
    return null;
  }
}

Map<String, dynamic>? _decodeStoredJsonMap(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final dynamic decoded = jsonDecode(raw);
    return _asStringKeyedMap(decoded);
  } catch (_) {
    return null;
  }
}

Map<String, dynamic>? _asStringKeyedMap(dynamic data) {
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  return null;
}

String? _storedText(dynamic value) {
  if (value == null) return null;
  final String text = value.toString().trim();
  if (text.isEmpty) return null;
  return text;
}

int? _storedInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

class _MagicItemCard extends StatelessWidget {
  final _StoredMagicItem item;
  final bool isDark;
  final VoidCallback onPurchase;

  const _MagicItemCard({
    required this.item,
    required this.isDark,
    required this.onPurchase,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        border: Border.all(
          color: isDark ? PanAfricanColors.borderDark : PanAfricanColors.borderLight,
        ),
        boxShadow: PanAfricanShadows.sm,
      ),
      child: Padding(
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: context.panSecondary.withValues(alpha: 0.15),
                borderRadius: PanAfricanRadius.mdBR,
              ),
              child: Center(
                child: Text(
                  item.icon ?? '',
                  style: TextStyle(fontSize: 28.sp),
                ),
              ),
            ),
            SizedBox(width: PanAfricanSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: PanAfricanTypography.titleSmall(context),
                  ),
                  if (item.description != null) ...[
                    SizedBox(height: PanAfricanSpacing.xxxs),
                    Text(
                      item.description!,
                      style: PanAfricanTypography.bodySmall(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  SizedBox(height: PanAfricanSpacing.xs),
                  Row(
                    children: [
                      if (item.durationHours != null) ...[
                        Icon(
                          item.durationHours! > 0
                              ? Icons.timer_rounded
                              : Icons.bolt_rounded,
                          size: 14.sp,
                          color: PanAfricanColors.neutralMedium,
                        ),
                        SizedBox(width: PanAfricanSpacing.xxxs),
                        Text(
                          item.durationHours! > 0
                              ? '${item.durationHours}h'
                              : 'Instant',
                          style: PanAfricanTypography.labelSmall(context),
                        ),
                        SizedBox(width: PanAfricanSpacing.md),
                      ],
                      if (item.costCowries != null && item.costCowries! > 0) ...[
                        Text('🐚', style: TextStyle(fontSize: 12.sp)),
                        SizedBox(width: PanAfricanSpacing.xxxs),
                        Text(
                          '${item.costCowries}',
                          style: PanAfricanTypography.labelSmall(context),
                        ),
                      ],
                      if (item.costCowries != null &&
                          item.costCowries! > 0 &&
                          item.costBeads != null &&
                          item.costBeads! > 0)
                        Text(' + ', style: PanAfricanTypography.labelSmall(context)),
                      if (item.costBeads != null && item.costBeads! > 0) ...[
                        const CurrencyIcon(currency: WalletCurrency.manillas, size: 14),
                        SizedBox(width: PanAfricanSpacing.xxxs),
                        Text(
                          '${item.costBeads}',
                          style: PanAfricanTypography.labelSmall(context),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: PanAfricanSpacing.sm),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: context.panSecondary,
                foregroundColor: PanAfricanColors.neutralDarkest,
                padding: EdgeInsets.symmetric(
                  horizontal: PanAfricanSpacing.md,
                  vertical: PanAfricanSpacing.sm,
                ),
              ),
              onPressed: onPurchase,
              child: Text(
                'Buy',
                style: PanAfricanTypography.labelLarge(
                  context,
                  color: PanAfricanColors.neutralDarkest,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
