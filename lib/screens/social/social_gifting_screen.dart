import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/pan_african_design_system.dart';
import '../../utils/api_service.dart';
import '../../config/api_contract.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Social Gifting Screen — send a stored gift type using stored Cowrie cost.
class SocialGiftingScreen extends HookConsumerWidget {
  const SocialGiftingScreen({super.key, this.initialReceiverId});

  /// Stored id of the friend this gift is for (P-190). The backend resolves
  /// receiverId from a numeric id or ObjectId, so the profile passes friendId.
  final String? initialReceiverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gamificationState = ref.watch(gamificationProvider);
    final storedBalance = gamificationState.serverBalanceError == null
        ? gamificationState.gamification.cowries
        : null;
    final receiverController =
        useTextEditingController(text: initialReceiverId?.trim() ?? '');
    useListenable(receiverController);
    final selectedGiftType = useState<String?>(null);
    final giftTypes = useState<List<StoredGiftType>>(const <StoredGiftType>[]);
    final storedBenefits = useState<List<String>>(const <String>[]);
    final catalogLoading = useState<bool>(true);
    final catalogFailed = useState<bool>(false);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    Future<void> loadStoredGiftCatalog() async {
      catalogLoading.value = true;
      catalogFailed.value = false;
      try {
        await ApiService.initialize();
        final response = await ApiService.get(
          ApiContract.url(ApiContract.social.giftStats),
        );
        final parsed = parseStoredGiftCatalog(response.statusCode, response.data);
        if (parsed == null) {
          giftTypes.value = const <StoredGiftType>[];
          storedBenefits.value = const <String>[];
          selectedGiftType.value = null;
          catalogFailed.value = true;
        } else {
          giftTypes.value = parsed.giftTypes;
          storedBenefits.value = parsed.benefits;
          final selectedStillPresent = parsed.giftTypes.any(
            (StoredGiftType gift) => gift.id == selectedGiftType.value,
          );
          if (!selectedStillPresent) {
            selectedGiftType.value =
                parsed.giftTypes.isEmpty ? null : parsed.giftTypes.first.id;
          }
          catalogFailed.value = false;
        }
      } catch (_) {
        giftTypes.value = const <StoredGiftType>[];
        storedBenefits.value = const <String>[];
        selectedGiftType.value = null;
        catalogFailed.value = true;
      } finally {
        catalogLoading.value = false;
      }
    }

    useEffect(() {
      loadStoredGiftCatalog();
      return null;
    }, []);

    final StoredGiftType? selectedGift = _giftById(
      giftTypes.value,
      selectedGiftType.value,
    );
    final int? storedCost = selectedGift?.cost;
    final String receiverId = receiverController.text.trim();
    final bool canSend = storedBalance != null &&
        storedCost != null &&
        storedBalance >= storedCost &&
        receiverId.isNotEmpty &&
        selectedGift != null &&
        !catalogLoading.value &&
        !catalogFailed.value;

    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.backgroundDark : PanAfricanColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Send a Gift'),
        backgroundColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
        foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimary,
        elevation: 0,
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
          icon: const Icon(Icons.arrow_back, semanticLabel: 'Back'),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            decoration: BoxDecoration(
              color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
              borderRadius: PanAfricanRadius.lgBR,
              boxShadow: PanAfricanShadows.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(PanAfricanSpacing.sm),
                      decoration: BoxDecoration(
                        color: ModernGriotColors.primary.withValues(alpha: 0.1),
                        borderRadius: PanAfricanRadius.mdBR,
                      ),
                      child: Icon(Icons.card_giftcard, color: ModernGriotColors.primary, size: 24.sp),
                    ),
                    SizedBox(width: PanAfricanSpacing.sm),
                    Expanded(
                      child: Text(
                        'Gift a Friend',
                        style: PanAfricanTypography.titleLarge(context).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                Text(
                  'Send a stored gift type to a friend. The Cowrie cost comes from the server catalog.',
                  style: PanAfricanTypography.bodyMedium(context),
                ),
              ],
            ),
          ),
          SizedBox(height: PanAfricanSpacing.md),
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            decoration: BoxDecoration(
              gradient: PanAfricanGradients.kente,
              borderRadius: PanAfricanRadius.lgBR,
              boxShadow: PanAfricanShadows.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Cowries',
                  style: PanAfricanTypography.titleMedium(context).copyWith(
                    color: colorScheme.onPrimary,
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                Row(
                  children: [
                    Text('🐚', style: TextStyle(fontSize: 32.sp)),
                    SizedBox(width: PanAfricanSpacing.sm),
                    Text(
                      storedBalance == null
                          ? 'Cowrie balance is unavailable'
                          : '$storedBalance',
                      style: PanAfricanTypography.headlineLarge(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.xs),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: PanAfricanSpacing.sm,
                    vertical: PanAfricanSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.onPrimary.withValues(alpha: 0.2),
                    borderRadius: PanAfricanRadius.roundBR,
                  ),
                  child: Text(
                    storedCost == null
                        ? 'Gift cost is unavailable'
                        : 'Cost: $storedCost Cowries',
                    style: PanAfricanTypography.labelLarge(context).copyWith(
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: PanAfricanSpacing.md),
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            decoration: BoxDecoration(
              color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
              borderRadius: PanAfricanRadius.lgBR,
              boxShadow: PanAfricanShadows.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Send Gift',
                  style: PanAfricanTypography.titleMedium(context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.md),
                Semantics(
                  label: 'Recipient username or email',
                  hint: 'Enter friend\'s username or email',
                  textField: true,
                  child: TextField(
                  controller: receiverController,
                  decoration: InputDecoration(
                    labelText: 'Friend\'s Username or Email',
                    hintText: 'Enter username or email',
                    prefixIcon: const Icon(Icons.person, color: ModernGriotColors.primary),
                    border: OutlineInputBorder(
                      borderRadius: PanAfricanRadius.mdBR,
                    ),
                    contentPadding: EdgeInsets.all(PanAfricanSpacing.md),
                  ),
                ),
                ),
                SizedBox(height: PanAfricanSpacing.md),
                if (catalogLoading.value)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (catalogFailed.value)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Stored gift types could not be loaded.',
                        style: PanAfricanTypography.bodyMedium(context),
                      ),
                      SizedBox(height: PanAfricanSpacing.sm),
                      OutlinedButton(
                        onPressed: loadStoredGiftCatalog,
                        child: const Text('Try again'),
                      ),
                    ],
                  )
                else if (giftTypes.value.isEmpty)
                  Text(
                    'No stored gift types are available.',
                    style: PanAfricanTypography.bodyMedium(context),
                  )
                else
                  DropdownButtonFormField<String>(
                    key: ValueKey<String?>(selectedGiftType.value),
                    initialValue: selectedGiftType.value,
                    decoration: InputDecoration(
                      labelText: 'Gift Type',
                      prefixIcon: const Icon(Icons.school, color: ModernGriotColors.primary),
                      border: OutlineInputBorder(
                        borderRadius: PanAfricanRadius.mdBR,
                      ),
                      contentPadding: EdgeInsets.all(PanAfricanSpacing.md),
                    ),
                    items: giftTypes.value
                        .map(
                          (StoredGiftType gift) => DropdownMenuItem<String>(
                            value: gift.id,
                            child: Text(gift.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      selectedGiftType.value = value;
                    },
                  ),
                SizedBox(height: PanAfricanSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: Semantics(
                    label: 'Send gift to friend',
                    button: true,
                    enabled: canSend,
                    child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: ModernGriotColors.primary,
                      padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: PanAfricanRadius.lgBR,
                      ),
                    ),
                    onPressed: canSend
                        ? () {
                            HapticFeedback.mediumImpact();
                            _showGiftConfirmation(
                              context,
                              ref,
                              receiverId,
                              selectedGift,
                            );
                          }
                        : null,
                    child: Text(
                      'Send Gift',
                      style: PanAfricanTypography.titleMedium(context).copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ),
                ),
              ],
            ),
          ),
          if (storedBenefits.value.isNotEmpty) ...[
            SizedBox(height: PanAfricanSpacing.md),
            Container(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              decoration: BoxDecoration(
                color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                borderRadius: PanAfricanRadius.lgBR,
                boxShadow: PanAfricanShadows.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Benefits',
                    style: PanAfricanTypography.titleMedium(context).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  ...storedBenefits.value.map(
                    (String benefit) => _BenefitItem(
                      icon: Icons.star,
                      text: benefit,
                    ),
                  ),
                ],
              ),
            ),
          ],
          ],
        ),
      ),
    );
  }

  void _showGiftConfirmation(
    BuildContext context,
    WidgetRef ref,
    String receiverId,
    StoredGiftType gift,
  ) {
    final String receiverLabel = receiverId.trim();
    if (receiverLabel.isEmpty) {
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Gift'),
        content: Text(
          'Send ${gift.label} to $receiverLabel? It will cost ${gift.cost} Cowries.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                final gamification = ref.read(gamificationProvider.notifier);
                final user = ref.read(userProvider);

                if (user == null) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(content: Text('Please log in to send gifts')),
                    );
                  }
                  return;
                }

                final response = await ApiService.post(
                  ApiContract.url(ApiContract.social.gift),
                  data: {
                    'receiverId': receiverLabel,
                    'giftType': gift.id,
                    'amount': 1,
                  },
                );

                if (isStoredGiftSendSuccess(response.statusCode, response.data)) {
                  await gamification.refreshGamification();

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Gift sent successfully!')),
                    );
                  }
                } else if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(_storedSendFailureMessage(response.data))),
                    );
                  }
                }
              } catch (_) {
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('The gift was not sent.')),
                  );
                }
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }
}

class StoredGiftType {
  const StoredGiftType({
    required this.id,
    required this.label,
    required this.cost,
  });

  final String id;
  final String label;
  final int cost;
}

class StoredGiftCatalog {
  const StoredGiftCatalog({
    required this.giftTypes,
    required this.benefits,
  });

  final List<StoredGiftType> giftTypes;
  final List<String> benefits;
}

StoredGiftType? _giftById(List<StoredGiftType> gifts, String? id) {
  if (id == null) return null;
  for (final StoredGiftType gift in gifts) {
    if (gift.id == id) return gift;
  }
  return null;
}

String? _storedText(dynamic value) {
  if (value == null) return null;
  final String text = value.toString().trim();
  if (text.isEmpty) return null;
  return text;
}

Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  return null;
}

int? _storedCost(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

bool _hasStoredSuccessFlag(Map<String, dynamic> payload) {
  return payload['success'] == true || payload['ok'] == true;
}

bool isStoredGiftSendSuccess(int? statusCode, dynamic data) {
  if (statusCode != 200 && statusCode != 201) return false;
  final Map<String, dynamic>? payload = _asStringKeyedMap(data);
  if (payload == null) return false;
  return _hasStoredSuccessFlag(payload);
}

String _storedSendFailureMessage(dynamic data) {
  final Map<String, dynamic>? payload = _asStringKeyedMap(data);
  final String? storedError = payload == null
      ? null
      : _storedText(payload['error'] ?? payload['message']);
  return storedError ?? 'The gift was not sent.';
}

StoredGiftCatalog? parseStoredGiftCatalog(int? statusCode, dynamic data) {
  if (statusCode != 200 && statusCode != 201) return null;
  final Map<String, dynamic>? payload = _asStringKeyedMap(data);
  if (payload == null || !_hasStoredSuccessFlag(payload)) return null;

  final Map<String, dynamic> source =
      _asStringKeyedMap(payload['data']) ??
      _asStringKeyedMap(payload['stats']) ??
      payload;

  final Map<String, dynamic>? costs = _asStringKeyedMap(
    source['costs'] ?? source['giftCosts'] ?? source['gift_costs'] ?? payload['costs'],
  );

  final List<dynamic> rawGifts = _rawGiftList(source) ?? _rawGiftList(payload) ?? const <dynamic>[];
  final List<StoredGiftType> giftTypes = <StoredGiftType>[];
  final Set<String> seenIds = <String>{};

  for (final dynamic item in rawGifts) {
    final StoredGiftType? parsed = _parseStoredGiftType(item, costs);
    if (parsed == null || seenIds.contains(parsed.id)) continue;
    seenIds.add(parsed.id);
    giftTypes.add(parsed);
  }

  if (giftTypes.isEmpty && costs != null) {
    for (final MapEntry<String, dynamic> entry in costs.entries) {
      final String? id = _storedText(entry.key);
      final int? cost = _storedCost(entry.value);
      if (id == null || cost == null || seenIds.contains(id)) continue;
      seenIds.add(id);
      giftTypes.add(
        StoredGiftType(
          id: id,
          label: id.replaceAll('_', ' '),
          cost: cost,
        ),
      );
    }
  }

  return StoredGiftCatalog(
    giftTypes: giftTypes,
    benefits: _parseStoredBenefits(source, payload),
  );
}

List<dynamic>? _rawGiftList(Map<String, dynamic> source) {
  final dynamic raw = source['gifts'] ??
      source['giftTypes'] ??
      source['gift_types'] ??
      source['catalog'] ??
      source['items'];
  return raw is List ? raw : null;
}

StoredGiftType? _parseStoredGiftType(dynamic item, Map<String, dynamic>? costs) {
  if (item is String) {
    final String? id = _storedText(item);
    final int? cost = id == null || costs == null ? null : _storedCost(costs[id]);
    if (id == null || cost == null) return null;
    return StoredGiftType(id: id, label: id.replaceAll('_', ' '), cost: cost);
  }

  final Map<String, dynamic>? row = _asStringKeyedMap(item);
  if (row == null) return null;
  final String? id = _storedText(
    row['type'] ?? row['giftType'] ?? row['gift_type'] ?? row['id'],
  );
  if (id == null) return null;
  final int? cost = _storedCost(
        row['cost'] ?? row['costCowries'] ?? row['cost_cowries'] ?? row['cowries'],
      ) ??
      (costs == null ? null : _storedCost(costs[id]));
  if (cost == null) return null;
  final String label = _storedText(row['name'] ?? row['label'] ?? row['title']) ??
      id.replaceAll('_', ' ');
  return StoredGiftType(id: id, label: label, cost: cost);
}

List<String> _parseStoredBenefits(
  Map<String, dynamic> source,
  Map<String, dynamic> payload,
) {
  final dynamic raw = source['benefits'] ?? payload['benefits'];
  if (raw is! List) return const <String>[];
  return raw
      .map(_storedText)
      .whereType<String>()
      .toList(growable: false);
}

class _BenefitItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BenefitItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.xs),
            decoration: BoxDecoration(
              color: ModernGriotColors.primary.withValues(alpha: 0.1),
              borderRadius: PanAfricanRadius.smBR,
            ),
            child: Icon(icon, size: 18.sp, color: ModernGriotColors.primary),
          ),
          SizedBox(width: PanAfricanSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: PanAfricanTypography.bodyMedium(context),
            ),
          ),
        ],
      ),
    );
  }
}
