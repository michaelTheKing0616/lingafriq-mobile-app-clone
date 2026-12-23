import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../config/api_contract.dart';
import '../../models/offline/local_vocabulary.dart';
import '../../services/offline/vocabulary_store.dart';
import '../../utils/api_service.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../utils/pan_african_design_system.dart' show PanAfricanSpacing;
import '../../widgets/griot/griot_widgets.dart';
import 'package:lingafriq/design/tokens.g.dart';

/// Starred chat snippets loaded from `GET /api/wa/messages/starred`.
class WaStarredMessagesScreen extends StatefulWidget {
  const WaStarredMessagesScreen({super.key});

  @override
  State<WaStarredMessagesScreen> createState() => _WaStarredMessagesScreenState();
}

class _WaStarredMessagesScreenState extends State<WaStarredMessagesScreen> {
  static const _filterOptions = [
    _FilterChip(label: 'All', icon: Icons.star_rounded),
    _FilterChip(label: 'Grammar', icon: Icons.auto_stories_rounded),
    _FilterChip(label: 'Phrase', icon: Icons.format_quote_rounded),
    _FilterChip(label: 'Vocabulary', icon: Icons.menu_book_rounded),
    _FilterChip(label: 'Chat Fragment', icon: Icons.chat_bubble_outline_rounded),
    _FilterChip(label: 'Literature', icon: Icons.library_books_rounded),
  ];

  List<_StarredItem> _starredItems = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  final Set<String> _savedToMyWords = <String>{};

  /// P-198: saves the stored starred text to My Words under the stored
  /// learning language. Without a stored learning language nothing is saved.
  Future<void> _saveStarredToMyWords(_StarredItem item) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String language =
          prefs.getString('learning_language')?.trim() ?? '';
      if (language.isEmpty) {
        messenger.showSnackBar(const SnackBar(
          content: Text(
            'Choose a learning language before saving to My Words.',
          ),
        ));
        return;
      }
      await VocabularyStore().addWord(LocalVocabulary(
        id: 'starred_${language.toLowerCase()}_${item.text}',
        word: item.text,
        translation: '',
        language: language,
      ));
      if (!mounted) return;
      setState(() => _savedToMyWords.add(item.text));
      messenger.showSnackBar(
        const SnackBar(content: Text('Saved to My Words.')),
      );
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Could not save to My Words. Try again.'),
      ));
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.get(
        ApiContract.url(ApiContract.wa.starred),
      );
      final parsed = _parseStarredRows(res.data);
      if (parsed == null) {
        throw StateError('Starred messages payload was not a list.');
      }
      if (!mounted) return;
      setState(() {
        _starredItems = parsed
            .map(_StarredItem.fromStored)
            .whereType<_StarredItem>()
            .toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _starredItems = const [];
        _loading = false;
        _error = 'Could not load starred messages.';
      });
    }
  }

  /// Returns stored starred rows, or null when the payload is not a list.
  static List<Map<String, dynamic>>? _parseStarredRows(dynamic raw) {
    final List<dynamic>? source;
    if (raw is List) {
      source = raw;
    } else if (raw is Map && raw['data'] is List) {
      source = raw['data'] as List<dynamic>;
    } else if (raw is Map && raw['data'] is Map) {
      final data = Map<String, dynamic>.from(raw['data'] as Map);
      final nested = data['docs'] ?? data['messages'] ?? data['starred'];
      if (nested is! List) return null;
      source = nested;
    } else if (raw is Map && raw['messages'] is List) {
      source = raw['messages'] as List<dynamic>;
    } else {
      return null;
    }
    return source
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: ModernGriotColors.surface,
      body: CustomScrollView(
        slivers: [
          _buildHeroHeader(cs),
          if (_loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            _buildUnavailableState(cs)
          else ...[
            _buildSearchAndFilters(cs),
            _starredItems.isEmpty
                ? _buildEmptyState(cs)
                : _buildMasonryGrid(cs),
          ],
          SliverPadding(padding: EdgeInsets.only(bottom: 32.h)),
        ],
      ),
    );
  }

  SliverToBoxAdapter _buildHeroHeader(ColorScheme cs) {
    return SliverToBoxAdapter(
      child: Builder(
        builder: (context) {
          final topPadding = MediaQuery.of(context).padding.top;
          return Container(
            padding: EdgeInsets.only(
              top: topPadding + PanAfricanSpacing.md,
              left: PanAfricanSpacing.lg,
              right: PanAfricanSpacing.lg,
              bottom: PanAfricanSpacing.lg,
            ),
            decoration: const BoxDecoration(
              gradient: ModernGriotGradients.sunsetWarm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: ModernGriotColors.onSurface,
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                      },
                    ),
                    const Spacer(),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                Text(
                  'CULTURAL ARCHIVE',
                  style: ModernGriotTypography.labelMedium(
                    color: ModernGriotColors.primary,
                  ).copyWith(letterSpacing: 2.0),
                ),
                SizedBox(height: PanAfricanSpacing.xs),
                Text(
                  'Your Starred Snippets',
                  style: ModernGriotTypography.headlineMedium(
                    color: ModernGriotColors.onSurface,
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.xxs),
                Text(
                  _headerSubtitle(),
                  style: ModernGriotTypography.bodySmall(
                    color: ModernGriotColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _headerSubtitle() {
    if (_loading) return 'Loading starred messages';
    if (_error != null) return 'Starred messages unavailable';
    if (_starredItems.isEmpty) return 'No saved items yet';
    return '${_starredItems.length} saved items across your learning journey';
  }

  SliverToBoxAdapter _buildSearchAndFilters(ColorScheme cs) {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: PanAfricanSpacing.md,
              vertical: PanAfricanSpacing.sm,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: PanAfricanSpacing.md,
                vertical: PanAfricanSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: ModernGriotRadius.borderXl,
                border: Border.all(
                  color: cs.outlineVariant.withAlpha(38),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 20.sp,
                    color: cs.onSurfaceVariant,
                  ),
                  SizedBox(width: PanAfricanSpacing.xs),
                  Expanded(
                    child: Text(
                      'Search starred snippets...',
                      style: ModernGriotTypography.bodyMedium(
                        color: cs.onSurfaceVariant.withAlpha(153),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 44.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
              itemCount: _filterOptions.length,
              separatorBuilder: (_, __) => SizedBox(width: PanAfricanSpacing.xs),
              itemBuilder: (context, index) {
                final filter = _filterOptions[index];
                final isSelected = index == 0;
                return GriotChip(
                  label: filter.label,
                  selected: isSelected,
                  icon: filter.icon,
                );
              },
            ),
          ),
          SizedBox(height: PanAfricanSpacing.sm),
        ],
      ),
    );
  }

  SliverPadding _buildMasonryGrid(ColorScheme cs) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
      sliver: SliverToBoxAdapter(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final halfWidth =
                (constraints.maxWidth - PanAfricanSpacing.sm) / 2;

            return Wrap(
              spacing: PanAfricanSpacing.sm,
              runSpacing: PanAfricanSpacing.sm,
              children: _starredItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final isWide = index % 3 == 0;

                return SizedBox(
                  width: isWide ? constraints.maxWidth : halfWidth,
                  child: _buildStarredCard(item, cs),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStarredCard(_StarredItem item, ColorScheme cs) {
    return GriotCard(
      surfaceLevel: 1,
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.type != null)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: item.typeColor.withAlpha(25),
                borderRadius: ModernGriotRadius.borderPill,
              ),
              child: Text(
                item.type!.toUpperCase(),
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: item.typeColor,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          if (item.type != null) SizedBox(height: PanAfricanSpacing.sm),
          Text(
            item.text,
            style: ModernGriotTypography.bodyMedium(color: cs.onSurface),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: PanAfricanSpacing.sm),
          Row(
            children: [
              if (item.timestamp != null)
                Text(
                  item.timestamp!,
                  style: ModernGriotTypography.labelSmall(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              const Spacer(),
              Semantics(
                button: true,
                label: _savedToMyWords.contains(item.text)
                    ? 'Saved to My Words'
                    : 'Save to My Words',
                child: GestureDetector(
                  key: ValueKey<String>('starred-save-my-words-${item.text}'),
                  onTap: _savedToMyWords.contains(item.text)
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          _saveStarredToMyWords(item);
                        },
                  child: Icon(
                    _savedToMyWords.contains(item.text)
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_add_outlined,
                    size: 18.sp,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              SizedBox(width: PanAfricanSpacing.sm),
              GestureDetector(
                onTap: () => HapticFeedback.selectionClick(),
                child: Icon(
                  Icons.copy_rounded,
                  size: 18.sp,
                  color: cs.onSurfaceVariant,
                ),
              ),
              SizedBox(width: PanAfricanSpacing.sm),
              GestureDetector(
                onTap: () => HapticFeedback.selectionClick(),
                child: Icon(
                  Icons.share_outlined,
                  size: 18.sp,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  SliverFillRemaining _buildEmptyState(ColorScheme cs) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96.r,
                height: 96.r,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.star_outline_rounded,
                  size: 48.sp,
                  color: cs.onSurfaceVariant,
                ),
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              Text(
                'No starred messages yet',
                style: ModernGriotTypography.titleMedium(color: cs.onSurface),
              ),
              SizedBox(height: PanAfricanSpacing.xs),
              Text(
                'Long-press any message in a chat to star it.\n'
                'Your cultural archive will grow here.',
                textAlign: TextAlign.center,
                style: ModernGriotTypography.bodySmall(
                  color: cs.onSurfaceVariant,
                ),
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              TextButton(
                onPressed: _load,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverFillRemaining _buildUnavailableState(ColorScheme cs) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48.sp,
                color: cs.error,
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              Text(
                _error ?? 'Could not load starred messages.',
                textAlign: TextAlign.center,
                style: ModernGriotTypography.titleMedium(color: cs.onSurface),
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              TextButton(
                onPressed: _load,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip {
  final String label;
  final IconData icon;

  const _FilterChip({required this.label, required this.icon});
}

class _StarredItem {
  final String? type;
  final String text;
  final String? timestamp;
  final Color typeColor;

  const _StarredItem({
    required this.type,
    required this.text,
    required this.timestamp,
    required this.typeColor,
  });

  static _StarredItem? fromStored(Map<String, dynamic> row) {
    final text = _storedText(row);
    if (text == null) return null;
    final type = _storedType(row);
    return _StarredItem(
      type: type,
      text: text,
      timestamp: _storedTimestamp(row),
      typeColor: _colorForType(type),
    );
  }

  static String? _storedText(Map<String, dynamic> row) {
    for (final key in const [
      'message',
      'text',
      'content',
      'body',
      'file_name',
      'fileName',
      'filename',
    ]) {
      final value = row[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  static String? _storedType(Map<String, dynamic> row) {
    for (final key in const [
      'type',
      'category',
      'message_type',
      'messageType',
    ]) {
      final value = row[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  static String? _storedTimestamp(Map<String, dynamic> row) {
    for (final key in const [
      'starred_at',
      'starredAt',
      'timestamp',
      'createdAt',
      'created_at',
    ]) {
      final raw = row[key];
      if (raw == null) continue;
      final asString = raw.toString().trim();
      if (asString.isEmpty) continue;
      final parsed = DateTime.tryParse(asString);
      if (parsed != null) {
        return DateFormat.yMMMd().add_jm().format(parsed.toLocal());
      }
      return asString;
    }
    return null;
  }

  static Color _colorForType(String? type) {
    switch (type?.toLowerCase()) {
      case 'grammar':
        return LingAfriqTokens.hexFF1565C0;
      case 'phrase':
        return LingAfriqTokens.hexFF9E3D00;
      case 'vocabulary':
        return LingAfriqTokens.hexFF526124;
      case 'chat fragment':
      case 'chat_fragment':
        return LingAfriqTokens.hexFF7B5733;
      case 'literature':
        return LingAfriqTokens.hexFF6A1B9A;
      default:
        return LingAfriqTokens.hexFF7B5733;
    }
  }
}
