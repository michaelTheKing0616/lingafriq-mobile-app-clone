import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/x_feed_provider.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/screens/feed/ui/x_theme.dart';
import 'package:lingafriq/theme/stitch_theme_extensions.dart';

/// Explore / trending — data from `GET /api/feed/explore/trending` only (no mock lists).
class XExploreScreen extends ConsumerStatefulWidget {
  const XExploreScreen({
    super.key,
    this.appBarTitle = 'Explore',
    this.stitchCommunityChrome = false,
    this.onSearchTap,
  });

  final String appBarTitle;
  final bool stitchCommunityChrome;

  /// When set, the search field opens full search (e.g. `/search-community`). No dead CTA.
  final VoidCallback? onSearchTap;

  @override
  ConsumerState<XExploreScreen> createState() => _XExploreScreenState();
}

class _XExploreScreenState extends ConsumerState<XExploreScreen> {
  // P-201 (F-132 AC1): events and top correctors come from GET /api/v2/square/discover.
  bool _discoverLoading = true;
  bool _discoverFailed = false;
  List<Map<String, dynamic>> _events = const <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _correctors = const <Map<String, dynamic>>[];

  Future<void> _loadDiscover() async {
    if (mounted) {
      setState(() {
        _discoverLoading = true;
        _discoverFailed = false;
      });
    }
    try {
      final res = await ApiService.get('/api/v2/square/discover');
      final data = res.data;
      if (data is! Map || data['ok'] != true) throw StateError('discover');
      List<Map<String, dynamic>> rows(Object? v) => v is List
          ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _events = rows(data['events'])
            .where((e) => (e['name'] ?? '').toString().trim().isNotEmpty)
            .toList();
        _correctors = rows(data['top_correctors'])
            .where((c) => (c['display_name'] ?? '').toString().trim().isNotEmpty)
            .toList();
        _discoverLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _discoverLoading = false;
        _discoverFailed = true;
        _events = const <Map<String, dynamic>>[];
        _correctors = const <Map<String, dynamic>>[];
      });
    }
  }

  Widget _discoverSection(
    BuildContext context, {
    required String title,
    required String emptyText,
    required List<Widget> children,
    required Color card,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 20),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (_discoverLoading)
          Text('Loading…', style: Theme.of(context).textTheme.bodyMedium)
        else if (children.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(14)),
            child: Text(emptyText, style: Theme.of(context).textTheme.bodyMedium),
          )
        else
          ...children,
      ],
    );
  }

  Widget _discoverRow(BuildContext context, String title, String? trailing, Color card, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: XUi.divider(isDark)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (trailing != null) Text(trailing, style: TextStyle(color: XUi.secondaryText(isDark))),
        ],
      ),
    );
  }
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(xFeedProvider.notifier).loadTrending();
      _loadDiscover();
    });
  }

  Color _scaffoldBg(BuildContext context, bool isDark) {
    if (widget.stitchCommunityChrome && context.stitchCommunity != null) {
      return context.stitchCommunity!.warmCanvas;
    }
    return XUi.scaffoldBg(isDark);
  }

  Color _cardBg(BuildContext context, bool isDark) {
    if (widget.stitchCommunityChrome && context.stitchCommunity != null) {
      return context.stitchCommunity!.warmSurface;
    }
    return XUi.cardBg(isDark);
  }

  Color _accent(BuildContext context) {
    if (widget.stitchCommunityChrome && context.stitchCommunity != null) {
      return context.stitchCommunity!.accentCopper;
    }
    return XUi.accent();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(xFeedProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = _scaffoldBg(context, isDark);
    final card = _cardBg(context, isDark);
    final accent = _accent(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text(widget.appBarTitle),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(xFeedProvider.notifier).loadTrending();
          await _loadDiscover();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _SearchRow(
                    isDark: isDark,
                    cardBg: card,
                    accent: accent,
                    onSearchTap: widget.onSearchTap,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Trending now',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (state.trendingError != null)
                    _TrendingError(
                      message: state.trendingError!,
                      cardBg: card,
                      divider: XUi.divider(isDark),
                      secondary: XUi.secondaryText(isDark),
                      onRetry: () => ref.read(xFeedProvider.notifier).loadTrending(),
                    )
                  else if (_visibleTrending(state.trending).isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        state.trendingLoading ? 'Loading trends…' : 'No trends yet.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  else
                    ..._visibleTrending(state.trending).map(
                      (item) {
                        final tag = _storedTag(item);
                        final score = _storedScoreLabel(item['score']);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: XUi.divider(isDark)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: accent.withValues(alpha: 0.15),
                                child: Text('#', style: TextStyle(color: accent, fontWeight: FontWeight.w700)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  tag.startsWith('#') ? tag : '#$tag',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (score != null)
                                Text('$score score', style: TextStyle(color: XUi.secondaryText(isDark))),
                            ],
                          ),
                        );
                      },
                    ),
                  if (_discoverFailed) ...<Widget>[
                    const SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        const Expanded(child: Text('Events and top correctors: Unavailable')),
                        TextButton(onPressed: _loadDiscover, child: const Text('Retry loading')),
                      ],
                    ),
                  ] else ...<Widget>[
                    _discoverSection(
                      context,
                      title: 'Events',
                      emptyText: 'No events yet.',
                      card: card,
                      children: _events
                          .map((e) => _discoverRow(
                                context,
                                (e['name'] ?? '').toString().trim(),
                                (e['display_status'] ?? '').toString().trim().isEmpty
                                    ? null
                                    : (e['display_status'] ?? '').toString().trim(),
                                card,
                                isDark,
                              ))
                          .toList(),
                    ),
                    _discoverSection(
                      context,
                      title: 'Top correctors',
                      emptyText: 'No top correctors yet.',
                      card: card,
                      children: _correctors
                          .map((c) => _discoverRow(
                                context,
                                (c['display_name'] ?? '').toString().trim(),
                                c['reputation'] is num
                                    ? '${((c['reputation'] as num) * 100).round()}%'
                                    : null,
                                card,
                                isDark,
                              ))
                          .toList(),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _storedTag(Map<String, dynamic> item) {
  return (item['tag'] ?? '').toString().trim();
}

String? _storedScoreLabel(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toString();
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

List<Map<String, dynamic>> _visibleTrending(List<Map<String, dynamic>> rows) {
  return rows.where((item) => _storedTag(item).isNotEmpty).toList();
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.isDark,
    required this.cardBg,
    required this.accent,
    this.onSearchTap,
  });

  final bool isDark;
  final Color cardBg;
  final Color accent;
  final VoidCallback? onSearchTap;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      readOnly: true,
      decoration: InputDecoration(
        hintText: 'Search hashtags, phrases, topics',
        prefixIcon: Icon(Icons.search, color: accent.withValues(alpha: 0.9)),
        filled: true,
        fillColor: cardBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
      ),
    );

    if (onSearchTap == null) {
      return field;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onSearchTap,
        child: IgnorePointer(child: field),
      ),
    );
  }
}

class _TrendingError extends StatelessWidget {
  const _TrendingError({
    required this.message,
    required this.cardBg,
    required this.divider,
    required this.secondary,
    required this.onRetry,
  });

  final String message;
  final Color cardBg;
  final Color divider;
  final Color secondary;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
