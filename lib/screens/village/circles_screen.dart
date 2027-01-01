import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/screens/chat/tribe_chat_screen.dart';
import 'package:lingafriq/screens/classroom/class_code_join_sheet.dart';
import 'package:lingafriq/screens/chat/space_host_controls.dart';

/// Stored circle maps from a list payload. Non-maps are dropped; nothing is invented.
List<Map<String, dynamic>> storedCircleMaps(Object? raw) {
  if (raw is! List) return const <Map<String, dynamic>>[];
  return raw
      .whereType<Map>()
      .map((entry) => Map<String, dynamic>.from(entry))
      .toList();
}

/// Stored circle text. Missing, null, or blank stays unlabeled.
String? storedCircleText(Object? raw) {
  final text = raw?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

/// Stored circle count. Missing or non-numeric stays unlabeled. A stored 0 is kept.
int? storedCircleCount(Object? raw) {
  if (raw is num) return raw.toInt();
  return null;
}

/// Parsed `GET /api/v2/circles` list. Section lists are used only when present.
class CirclesListPayload {
  const CirclesListPayload({
    required this.sectioned,
    required this.joined,
    required this.suggested,
    required this.legacy,
  });

  final bool sectioned;
  final List<Map<String, dynamic>> joined;
  final List<Map<String, dynamic>> suggested;
  final List<Map<String, dynamic>> legacy;

  List<Map<String, dynamic>> get visible =>
      sectioned ? <Map<String, dynamic>>[...joined, ...suggested] : legacy;

  static const empty = CirclesListPayload(
    sectioned: false,
    joined: <Map<String, dynamic>>[],
    suggested: <Map<String, dynamic>>[],
    legacy: <Map<String, dynamic>>[],
  );
}

/// Reads joined/suggested when those lists exist; otherwise keeps a circles-only list.
CirclesListPayload? parseCirclesListPayload(Object? data) {
  if (data is! Map || data['ok'] != true) return null;
  final hasJoined = data['joined'] is List;
  final hasSuggested = data['suggested'] is List;
  if (hasJoined || hasSuggested) {
    return CirclesListPayload(
      sectioned: true,
      joined: storedCircleMaps(data['joined']),
      suggested: storedCircleMaps(data['suggested']),
      legacy: const <Map<String, dynamic>>[],
    );
  }
  if (data['circles'] is List) {
    return CirclesListPayload(
      sectioned: false,
      joined: const <Map<String, dynamic>>[],
      suggested: const <Map<String, dynamic>>[],
      legacy: storedCircleMaps(data['circles']),
    );
  }
  return null;
}

/// Village circles list. Reference pack: docs/design/references/circles (recoloured, own copy).
/// Uses the app theme text styles so it matches the screens around it.
class CirclesScreen extends HookConsumerWidget {
  const CirclesScreen({super.key, this.fetchCircles});

  /// Test seam; defaults to `GET /api/v2/circles`.
  final Future<Object?> Function()? fetchCircles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payload = useState<CirclesListPayload>(CirclesListPayload.empty);
    final loading = useState(true);
    // Error kind: 'load' or 'offline'; text is resolved at build time.
    final error = useState<String?>(null);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Future<void> load() async {
      loading.value = true;
      error.value = null;
      try {
        final data = fetchCircles != null
            ? await fetchCircles!()
            : (await ApiService.get('/api/v2/circles')).data;
        final parsed = parseCirclesListPayload(data);
        if (parsed != null) {
          payload.value = parsed;
        } else {
          error.value = 'load';
        }
      } catch (_) {
        error.value = 'offline';
      } finally {
        loading.value = false;
      }
    }

    useEffect(() {
      load();
      return null;
    }, const []);

    return Scaffold(
      backgroundColor: isDark
          ? PanAfricanColors.backgroundDark
          : PanAfricanColors.backgroundLight,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.gcirTitle ?? 'Your circles'),
      ),
      body: ResponsiveSafeArea(
        child: RefreshIndicator(
          onRefresh: load,
          child: _body(
            context,
            loading.value,
            error.value,
            payload.value,
            load,
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    bool loading,
    String? error,
    CirclesListPayload payload,
    Future<void> Function() reload,
  ) {
    final circles = payload.visible;
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    const pad = EdgeInsets.all(16);
    if (loading && circles.isEmpty) {
      // Skeleton rows at the final card height.
      return Semantics(
        key: const ValueKey('gcir-loading'),
        label: l.gcirLoading,
        liveRegion: true,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: pad,
          children: List.generate(
            4,
            (_) => Container(
              height: 76,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(PanAfricanRadius.md),
              ),
            ),
          ),
        ),
      );
    }
    if (error != null && circles.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: pad,
        children: [
          const SizedBox(height: 32),
          Center(
            child: _ErrorIllustration(
              offline: error == 'offline',
              scheme: scheme,
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            liveRegion: true,
            child: Text(
              error == 'offline' ? l.gcirOffline : l.gcirLoadError,
              key: const ValueKey('gcir-error'),
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    reload();
                  },
                  style: MediaQuery.textScalerOf(context).scale(10) > 15
                      ? FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        )
                      : null,
                  icon: MediaQuery.textScalerOf(context).scale(10) > 15
                      ? const Padding(
                          padding: EdgeInsetsDirectional.only(end: 10),
                          child: Icon(Icons.refresh),
                        )
                      : const Icon(Icons.refresh),
                  label: Text(l.gcirRetry, textAlign: TextAlign.center),
                ),
            ),
          ),
        ],
      );
    }
    if (circles.isEmpty) {
      // Pin the primary action so 320dp / 200% / RTL still shows the full
      // button. Copy above it scrolls when the scaled type needs the room.
      return Column(
        key: const ValueKey('gcir-empty'),
        children: [
          Expanded(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: MediaQuery.textScalerOf(context).scale(10) > 15
                  ? const EdgeInsets.fromLTRB(24, 16, 24, 16)
                  : const EdgeInsets.fromLTRB(24, 24, 24, 16),
              children: [
                // At large text sizes, give the message priority over decoration.
                if (MediaQuery.textScalerOf(context).scale(10) <= 15) ...[
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.groups_outlined,
                        size: 48,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    l.gcirEmptyTitle,
                    textAlign: TextAlign.center,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.gcirEmpty,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: MediaQuery.textScalerOf(context).scale(10) > 15
                ? const EdgeInsets.fromLTRB(16, 12, 16, 8)
                : const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _WrappingActionButton(
                  key: const ValueKey('gcir-join-code'),
                  filled: true,
                  icon: Icons.vpn_key_outlined,
                  label: l.gcirJoinWithCode,
                  onPressed: () =>
                      ClassCodeJoinSheet.show(context, onJoined: reload),
                ),
                TextButton.icon(
                  key: const Key('circles-invite-join'),
                  onPressed: () =>
                      SpaceInviteJoinSheet.show(context, onJoined: reload),
                  icon: const Icon(Icons.link_rounded),
                  label: Text(l.gcirUseInviteLink, textAlign: TextAlign.center),
                ),
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(10) > 15 ? 4 : 12,
                ),
                _WrappingActionButton(
                  key: const ValueKey('gcir-explore'),
                  filled: false,
                  icon: Icons.explore_outlined,
                  label: l.gcirExplore,
                  onPressed: () => Navigator.of(context).pushNamed('/villages'),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final palette = [
      scheme.primaryContainer,
      scheme.secondaryContainer,
      scheme.tertiaryContainer,
    ];
    final onPalette = [
      scheme.onPrimaryContainer,
      scheme.onSecondaryContainer,
      scheme.onTertiaryContainer,
    ];
    final children = <Widget>[];
    var paletteIndex = 0;

    void addCards(List<Map<String, dynamic>> items) {
      for (final circle in items) {
        if (children.isNotEmpty) {
          children.add(const SizedBox(height: 12));
        }
        children.add(
          _circleCard(
            context: context,
            circle: circle,
            index: paletteIndex,
            palette: palette,
            onPalette: onPalette,
            l: l,
            scheme: scheme,
            text: text,
          ),
        );
        paletteIndex += 1;
      }
    }

    if (payload.sectioned) {
      if (payload.joined.isNotEmpty) {
        children.add(
          _sectionHeader(
            key: const ValueKey('gcir-section-joined'),
            label: l.gcirJoined,
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        );
        addCards(payload.joined);
      }
      if (payload.suggested.isNotEmpty) {
        if (children.isNotEmpty) {
          children.add(const SizedBox(height: 16));
        }
        children.add(
          _sectionHeader(
            key: const ValueKey('gcir-section-suggested'),
            label: l.gcirSuggested,
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        );
        addCards(payload.suggested);
      }
    } else {
      addCards(payload.legacy);
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: pad,
      children: children,
    );
  }

  Widget _sectionHeader({
    required Key key,
    required String label,
    required TextStyle? style,
  }) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(label, key: key, style: style),
      ),
    );
  }

  /// Count subtitle from stored numbers only. Missing counts stay unlabeled.
  String? _countSubtitle({
    required AppLocalizations l,
    required String? status,
    required int? count,
    required int? max,
    required int? minOpen,
  }) {
    if (count == null) return null;
    if (status == 'open' && max != null) return l.gcirOpen(count, max);
    if (status == 'full') return l.gcirFull(count);
    if (status == 'draft' && minOpen != null) {
      return l.gcirOpensAt(count, minOpen);
    }
    return l.gcirMemberCount(count);
  }

  String? _statusPill(AppLocalizations l, String? status) {
    if (status == 'open') return l.gcirPillOpen;
    if (status == 'full') return l.gcirPillFull;
    if (status == 'draft') return l.gcirPillSoon;
    return null;
  }

  Widget _circleCard({
    required BuildContext context,
    required Map<String, dynamic> circle,
    required int index,
    required List<Color> palette,
    required List<Color> onPalette,
    required AppLocalizations l,
    required ColorScheme scheme,
    required TextTheme text,
  }) {
    final name = storedCircleText(circle['name']);
    final status = storedCircleText(circle['status']);
    final count = storedCircleCount(circle['member_count']);
    final max = storedCircleCount(circle['max_members']);
    final minOpen = storedCircleCount(circle['min_open']);
    final id = storedCircleText(circle['id']) ?? '';
    final open = status == 'open';
    final subtitle = _countSubtitle(
      l: l,
      status: status,
      count: count,
      max: max,
      minOpen: minOpen,
    );
    final pill = _statusPill(l, status);
    final preview = (circle['member_preview'] is List)
        ? (circle['member_preview'] as List)
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList()
        : const <Map<String, dynamic>>[];
    final lastActivity = DateTime.tryParse(
      circle['last_activity_at']?.toString() ?? '',
    )?.toLocal();
    final tile = palette[index % palette.length];
    final onTile = onPalette[index % onPalette.length];
    final semantics = <String>[
      if (name != null) name,
      if (subtitle != null) subtitle,
      if (pill != null) pill,
    ].join(', ');
    final extra = count == null ? 0 : (count - preview.length).clamp(0, count);

    return Semantics(
      button: true,
      label: semantics,
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: id.isEmpty
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TribeChatScreen(
                        tribeId: id,
                        tribeName: name ?? '',
                        circleMode: true,
                      ),
                    ),
                  );
                },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tile,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    name != null && name.characters.isNotEmpty
                        ? name.characters.first.toUpperCase()
                        : '?',
                    style: text.titleLarge?.copyWith(
                      color: onTile,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (name != null)
                        Text(
                          name,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (name != null && subtitle != null)
                        const SizedBox(height: 4),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      if (lastActivity != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          l.gcirLastActivity(
                            MaterialLocalizations.of(
                              context,
                            ).formatShortDate(lastActivity),
                          ),
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (preview.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _MemberFaces(
                          members: preview,
                          extra: extra,
                          scheme: scheme,
                        ),
                      ],
                      if (pill != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            // Grows with the label so large text keeps
                            // clear space above and below it.
                            vertical:
                                4 *
                                MediaQuery.textScalerOf(
                                  context,
                                ).scale(1).clamp(1.0, 2.0),
                          ),
                          decoration: BoxDecoration(
                            color: open
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                open
                                    ? Icons.lock_open_outlined
                                    : Icons.lock_outline,
                                size: 16,
                                color: open
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                pill,
                                style: text.labelMedium?.copyWith(
                                  color: open
                                      ? scheme.onPrimaryContainer
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width empty-state action whose label wraps at 200% text instead of
/// clipping the icon or the last word.
class _WrappingActionButton extends StatelessWidget {
  const _WrappingActionButton({
    super.key,
    required this.filled,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final bool filled;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Flexible(
          child: Text(label, textAlign: TextAlign.center, softWrap: true),
        ),
      ],
    );
    final large = MediaQuery.textScalerOf(context).scale(10) > 15;
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 14);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    final button = filled
        ? FilledButton(
            onPressed: onPressed,
            style: large
                ? FilledButton.styleFrom(padding: padding, shape: shape)
                : null,
            child: child,
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: large
                ? OutlinedButton.styleFrom(padding: padding, shape: shape)
                : null,
            child: child,
          );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: button,
    );
  }
}

/// Overlapping initials for the first few members ("you" ringed in primary),
/// plus a "+N" chip. Initials only: no names or photos of other learners.
class _MemberFaces extends StatelessWidget {
  const _MemberFaces({
    required this.members,
    required this.extra,
    required this.scheme,
  });

  final List<Map<String, dynamic>> members;
  final int extra;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    const size = 28.0;
    const step = 20.0;
    final faces = members.length + (extra > 0 ? 1 : 0);
    final style = Theme.of(context).textTheme.labelMedium;
    Widget face(Widget child, Color bg, {bool me = false}) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(
          color: me ? scheme.primary : scheme.surface,
          width: 2,
        ),
      ),
      child: child,
    );
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: SizedBox(
          key: const ValueKey('gcir-faces'),
          height: size,
          width: size + step * (faces - 1),
          child: Stack(
            children: [
              for (var i = 0; i < members.length; i++)
                PositionedDirectional(
                  start: step * i,
                  child: face(
                    Text(
                      members[i]['initial']?.toString() ?? '?',
                      style: style?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    scheme.secondaryContainer,
                    me: members[i]['is_me'] == true,
                  ),
                ),
              if (extra > 0)
                PositionedDirectional(
                  start: step * members.length,
                  child: face(
                    Text(
                      '+$extra',
                      style: style?.copyWith(
                        fontSize: 10,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    scheme.surfaceContainerHighest,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Own-art error illustration: the circle badge with a broken-link or
/// offline mark, instead of a bare banner.
class _ErrorIllustration extends StatelessWidget {
  const _ErrorIllustration({required this.offline, required this.scheme});

  final bool offline;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        key: const ValueKey('gcir-error-art'),
        width: 120,
        height: 120,
        child: Stack(
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.groups_outlined,
                size: 56,
                color: scheme.onSurfaceVariant,
              ),
            ),
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.brightness == Brightness.dark
                      ? (offline ? scheme.secondaryContainer : scheme.errorContainer)
                      : (offline ? const Color(0xFFFFF3CD) : const Color(0xFFFBE4E8)),
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 3),
                ),
                child: Icon(
                  offline ? Icons.cloud_off_outlined : Icons.link_off,
                  size: 24,
                  color: scheme.brightness == Brightness.dark
                      ? (offline
                            ? scheme.onSecondaryContainer
                            : scheme.onErrorContainer)
                      : (offline
                            ? const Color(0xFF5A3D00)
                            : const Color(0xFF8E1428)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
