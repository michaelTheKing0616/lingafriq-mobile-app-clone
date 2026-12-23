import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/navigation/village_navigation.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/services/village/village_presence_api.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';

/// Loads live Swahili Village Map presence from route args or an injected payload.
typedef SwahiliVillageMapLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

/// Reads named learners and an optional active count from a payload.
/// Returns null when the payload has no real village presence.
Map<String, dynamic>? swahiliVillageMapPresenceFromMap(Map<String, dynamic> raw) {
  final nested = raw['presence'] ?? raw['map'] ?? raw['payload'];
  final source = nested is Map
      ? Map<String, dynamic>.from(nested)
      : Map<String, dynamic>.from(raw);

  final learners = _namedLearners(
    source['learners'] ??
        source['participants'] ??
        source['onlineLearners'] ??
        source['online_learners'] ??
        source['people'] ??
        raw['learners'] ??
        raw['participants'] ??
        raw['onlineLearners'] ??
        raw['online_learners'] ??
        raw['people'],
  );
  final activeCount = _optionalCount(
    source['activeCount'] ??
        source['active_count'] ??
        source['onlineCount'] ??
        source['online_count'] ??
        source['presenceCount'] ??
        source['presence_count'] ??
        source['active'] ??
        raw['activeCount'] ??
        raw['active_count'] ??
        raw['onlineCount'] ??
        raw['online_count'] ??
        raw['presenceCount'] ??
        raw['presence_count'] ??
        raw['active'],
  );

  if (learners.isEmpty && activeCount == null) {
    return null;
  }

  return <String, dynamic>{
    if (activeCount != null) 'activeCount': activeCount,
    'learners': learners,
  };
}

List<Map<String, dynamic>> _namedLearners(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is String) {
      final name = item.trim();
      if (name.isEmpty) continue;
      out.add(<String, dynamic>{'name': name});
      continue;
    }
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = _personName(map);
    if (name == null) continue;
    final x = _optionalUnit(map['x'] ?? map['dx']);
    final y = _optionalUnit(map['y'] ?? map['dy']);
    out.add(<String, dynamic>{
      'name': name,
      if (_nonEmpty(map['id'] ?? map['user_id'] ?? map['userId']) != null)
        'id': _nonEmpty(map['id'] ?? map['user_id'] ?? map['userId']),
      if (x != null) 'x': x,
      if (y != null) 'y': y,
    });
  }
  return out;
}

String? _personName(Map<String, dynamic> map) {
  return _nonEmpty(
    map['name'] ??
        map['user_name'] ??
        map['userName'] ??
        map['display_name'] ??
        map['displayName'] ??
        map['username'] ??
        map['sender'],
  );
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

double? _optionalUnit(dynamic value) {
  if (value is num) {
    final unit = value.toDouble();
    if (unit < 0 || unit > 1) return null;
    return unit;
  }
  if (value is String) {
    final unit = double.tryParse(value.trim());
    if (unit == null || unit < 0 || unit > 1) return null;
    return unit;
  }
  return null;
}

String _initialsFor(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) return '';
  if (parts.length == 1) {
    final value = parts.first;
    return value.substring(0, value.length >= 2 ? 2 : 1).toUpperCase();
  }
  return ('${parts.first[0]}${parts.last[0]}').toUpperCase();
}

/// Default loader: map presence from route args only. No village feed or
/// voice-message list calls.
Future<Map<String, dynamic>?> defaultSwahiliVillageMapLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs == null) return null;
  return swahiliVillageMapPresenceFromMap(routeArgs);
}

class SwahiliVillageMapScreen extends ConsumerStatefulWidget {
  const SwahiliVillageMapScreen({
    super.key,
    this.presenceLoader = defaultSwahiliVillageMapLoader,
  });

  final SwahiliVillageMapLoader presenceLoader;

  @override
  ConsumerState<SwahiliVillageMapScreen> createState() =>
      _SwahiliVillageMapScreenState();
}

class _SwahiliVillageMapScreenState
    extends ConsumerState<SwahiliVillageMapScreen> {
  static const _buildings = [
    _Building("Elder's Hut", Icons.auto_stories_rounded, Offset(0.22, 0.18)),
    _Building('School', Icons.school_rounded, Offset(0.68, 0.15)),
    _Building('Market', Icons.storefront_rounded, Offset(0.15, 0.42)),
    _Building('Café', Icons.coffee_rounded, Offset(0.72, 0.38)),
    _Building('Griot Stage', Icons.mic_rounded, Offset(0.45, 0.58)),
  ];

  bool _loading = true;
  int? _activeCount;
  List<_PresenceLearner> _learners = const [];
  bool _presenceFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPresence());
  }

  Future<void> _loadPresence() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _presenceFailed = false;
      _activeCount = null;
      _learners = const [];
    });

    final route = ModalRoute.of(context)?.settings.arguments;
    Map<String, dynamic>? routeArgs;
    if (route is Map) {
      routeArgs = Map<String, dynamic>.from(route);
    }

    Map<String, dynamic>? payload;
    try {
      payload = await widget.presenceLoader(routeArgs: routeArgs);
    } catch (_) {
      payload = null;
    }
    var presenceFailed = false;
    if (widget.presenceLoader == defaultSwahiliVillageMapLoader) {
      final rawCode = routeArgs?['languageCode'] ?? routeArgs?['language_code'];
      final code = rawCode is String && rawCode.trim().isNotEmpty
          ? rawCode.trim().toLowerCase()
          : 'sw';
      VillagePresenceResult live;
      try {
        live = await fetchVillagePresence(ref.read(client), code);
      } catch (_) {
        live = const VillagePresenceResult.failed();
      }
      if (!mounted) return;
      if (live.ok) {
        payload = live.toPayload();
      } else {
        presenceFailed = true;
        payload = null;
      }
    }

    if (!mounted) return;
    final parsed =
        payload == null ? null : swahiliVillageMapPresenceFromMap(payload);
    if (parsed == null) {
      setState(() {
        _presenceFailed = presenceFailed;
        _loading = false;
        _activeCount = null;
        _learners = const [];
      });
      return;
    }

    final learners = (parsed['learners'] as List)
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          final name = map['name']?.toString() ?? '';
          final x = map['x'];
          final y = map['y'];
          return _PresenceLearner(
            name: name,
            initials: _initialsFor(name),
            position: x is num && y is num
                ? Offset(x.toDouble(), y.toDouble())
                : null,
          );
        })
        .where((learner) => learner.name.isNotEmpty && learner.initials.isNotEmpty)
        .toList(growable: false);

    setState(() {
      _presenceFailed = false;
      _loading = false;
      _activeCount =
          parsed['activeCount'] is int ? parsed['activeCount'] as int : null;
      _learners = learners;
    });
  }

  int? get _visibleCount {
    if (_activeCount != null) return _activeCount;
    if (_learners.isNotEmpty) return _learners.length;
    return null;
  }

  String _buildingLabel(AppLocalizations? l10n, String routeLabel) {
    switch (routeLabel) {
      case "Elder's Hut":
        return l10n?.hubHVillageElderHut ?? routeLabel;
      case 'School':
        return l10n?.hubHVillageSchool ?? routeLabel;
      default:
        return routeLabel;
    }
  }

  String _mapTitle(AppLocalizations? l10n) {
    final language = l10n?.homeLangSwahili;
    final village = l10n?.hubHVillageTitle;
    if (language != null &&
        language.isNotEmpty &&
        village != null &&
        village.isNotEmpty) {
      return '$language $village';
    }
    return l10n?.hubHVillageMap ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final positionedLearners =
        _learners.where((learner) => learner.position != null).toList();
    final unpositionedLearners =
        _learners.where((learner) => learner.position == null).toList();

    return GriotScaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, -0.3),
                radius: 1.4,
                colors: [
                  LingAfriqTokens.hexFFFFF3D6,
                  LingAfriqTokens.surface,
                  LingAfriqTokens.hexFFF8F0E0,
                ],
              ),
            ),
          ),
          CustomPaint(
            size: Size.infinite,
            painter: _SavannahDotsPainter(),
          ),
          CustomPaint(
            size: Size.infinite,
            painter: _BuildingPathPainter(buildings: _buildings),
          ),
          ...positionedLearners.map(
            (learner) => _buildFloatingAvatar(context, learner),
          ),
          ..._buildings.map((b) => _buildBuildingNode(context, l10n, b)),
          Positioned(
            top: MediaQuery.of(context).padding.top + 12.h,
            left: 64.w,
            right: 16.w,
            child: GriotGlassPanel(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              borderRadius: ModernGriotRadius.borderPill,
              child: Row(
                children: [
                  Container(
                    width: 8.r,
                    height: 8.r,
                    decoration: const BoxDecoration(
                      color: ModernGriotColors.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      _mapTitle(l10n),
                      style: ModernGriotTypography.titleSmall(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_visibleCount != null) ...[
                    SizedBox(width: 6.w),
                    const Text(
                      '•',
                      style: TextStyle(
                        color: ModernGriotColors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      '$_visibleCount',
                      style: ModernGriotTypography.labelSmall(
                        color: ModernGriotColors.secondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_presenceFailed)
            Positioned(
              top: MediaQuery.of(context).padding.top + 56.h,
              left: 16.w,
              right: 16.w,
              child: Material(
                color: Theme.of(context).colorScheme.surface.withAlpha(230),
                borderRadius: BorderRadius.circular(16.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${'Village presence'}: ${l10n?.commonStateUnavailable ?? 'Unavailable'}',
                          style: ModernGriotTypography.labelMedium(),
                        ),
                      ),
                      TextButton(
                        onPressed: _loadPresence,
                        child: Text(l10n?.lessonRetry ?? 'Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (unpositionedLearners.isNotEmpty)
            Positioned(
              top: MediaQuery.of(context).padding.top + 56.h,
              left: 16.w,
              right: 16.w,
              child: Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: unpositionedLearners
                    .map((learner) => _buildPresenceChip(learner))
                    .toList(growable: false),
              ),
            ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 12.h,
            left: 16.w,
            child: GestureDetector(
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: ModernGriotColors.surface.withAlpha(220),
                  shape: BoxShape.circle,
                  boxShadow: ModernGriotShadows.sm,
                ),
                child: Icon(Icons.arrow_back_rounded, size: 20.sp),
              ),
            ),
          ),
          if (_loading)
            const Positioned.fill(
              child: IgnorePointer(
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 24.h,
            right: 24.w,
            child: const _PulseMicFab(),
          ),
        ],
      ),
    );
  }

  Widget _buildBuildingNode(
    BuildContext context,
    AppLocalizations? l10n,
    _Building b,
  ) {
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    final x = b.position.dx * size.width - 55.w;
    final y = b.position.dy * size.height;

    return Positioned(
      left: x,
      top: y,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          VillageNavigation.enterSwahiliMapBuilding(
            context,
            englishLabel: b.routeLabel,
          );
        },
        child: Container(
          width: 110.w,
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: ModernGriotRadius.borderXl,
            boxShadow: ModernGriotShadows.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: cs.primary.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: Icon(b.icon, size: 20.sp, color: cs.primary),
              ),
              SizedBox(height: 6.h),
              Text(
                _buildingLabel(l10n, b.routeLabel),
                style: ModernGriotTypography.labelMedium(),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingAvatar(BuildContext context, _PresenceLearner learner) {
    final size = MediaQuery.of(context).size;
    final position = learner.position!;
    return Positioned(
      left: position.dx * size.width,
      top: position.dy * size.height,
      child: _buildPresenceChip(learner),
    );
  }

  Widget _buildPresenceChip(_PresenceLearner learner) {
    return Container(
      width: 28.r,
      height: 28.r,
      decoration: BoxDecoration(
        color: ModernGriotColors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: ModernGriotShadows.sm,
      ),
      child: Center(
        child: Text(
          learner.initials,
          style: TextStyle(
            fontSize: 9.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _Building {
  const _Building(this.routeLabel, this.icon, this.position);
  final String routeLabel;
  final IconData icon;
  final Offset position;
}

class _PresenceLearner {
  const _PresenceLearner({
    required this.name,
    required this.initials,
    this.position,
  });
  final String name;
  final String initials;
  final Offset? position;
}

class _PulseMicFab extends StatefulWidget {
  const _PulseMicFab();

  @override
  State<_PulseMicFab> createState() => _PulseMicFabState();
}

class _PulseMicFabState extends State<_PulseMicFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) => Transform.scale(scale: _pulse.value, child: child),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.of(context)
              .pushNamed('/${VillageRouteNames.polieModeSelection}');
        },
        child: Container(
          width: 60.r,
          height: 60.r,
          decoration: BoxDecoration(
            gradient: ModernGriotGradients.signatureGradient,
            shape: BoxShape.circle,
            boxShadow: ModernGriotShadows.fab,
          ),
          child: Icon(
            Icons.mic_rounded,
            size: 24.sp,
            color: ModernGriotColors.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _SavannahDotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ModernGriotColors.onSurface.withAlpha(8)
      ..style = PaintingStyle.fill;
    const spacing = 24.0;
    final cols = (size.width / spacing).ceil() + 1;
    final rows = (size.height / spacing).ceil() + 1;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        canvas.drawCircle(
          Offset(c * spacing + spacing / 2, r * spacing + spacing / 2),
          1.2,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BuildingPathPainter extends CustomPainter {
  _BuildingPathPainter({required this.buildings});
  final List<_Building> buildings;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ModernGriotColors.primary.withAlpha(40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < buildings.length - 1; i++) {
      final from = Offset(
        buildings[i].position.dx * size.width,
        buildings[i].position.dy * size.height + 40,
      );
      final to = Offset(
        buildings[i + 1].position.dx * size.width,
        buildings[i + 1].position.dy * size.height + 40,
      );
      final ctrl = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2 - 20);
      final path = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, to.dx, to.dy);
      _drawDashed(canvas, path, paint, 6, 5);
    }
  }

  void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        final end = (d + dash).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(d, end), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
