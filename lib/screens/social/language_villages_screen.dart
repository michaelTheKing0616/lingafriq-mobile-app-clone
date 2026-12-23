import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/navigation/village_navigation.dart';
import 'package:lingafriq/providers/curriculum_provider.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/services/village/village_presence_api.dart';
import '../../providers/tab_scaffold_provider.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import 'package:lingafriq/design/tokens.g.dart';

/// Loads Language Village identity and presence from route args or an injected
/// payload. Default implementation does not call village APIs.
typedef LanguageVillagesLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

/// Reads language identity and named presence from a payload.
/// Feed posts and voice-message lists are ignored. Returns null when the
/// payload has neither a language nor real presence/roster data.
Map<String, dynamic>? languageVillagesPayloadFromMap(Map<String, dynamic> raw) {
  final nested = raw['village'] ?? raw['presence'] ?? raw['payload'];
  final source = nested is Map
      ? Map<String, dynamic>.from(nested)
      : Map<String, dynamic>.from(raw);

  final languageDisplayName = _nonEmpty(
    source['languageDisplayName'] ??
        source['language'] ??
        source['languageName'] ??
        source['lang'] ??
        raw['languageDisplayName'] ??
        raw['language'] ??
        raw['languageName'] ??
        raw['lang'],
  );
  final languageCode = _nonEmpty(
    source['languageCode'] ??
        source['code'] ??
        raw['languageCode'] ??
        raw['code'],
  );
  final participants = _namedParticipants(
    source['participants'] ??
        source['roster'] ??
        source['learners'] ??
        raw['participants'] ??
        raw['roster'] ??
        raw['learners'],
  );
  final onlineCount = _optionalCount(
    source['onlineCount'] ??
        source['online_count'] ??
        source['online'] ??
        source['currentParticipants'] ??
        source['current_participants'] ??
        raw['onlineCount'] ??
        raw['online_count'] ??
        raw['currentParticipants'] ??
        raw['current_participants'],
  );

  if (languageDisplayName == null &&
      languageCode == null &&
      participants.isEmpty &&
      onlineCount == null) {
    return null;
  }

  return <String, dynamic>{
    if (languageDisplayName != null) 'languageDisplayName': languageDisplayName,
    if (languageCode != null) 'languageCode': languageCode,
    if (onlineCount != null) 'onlineCount': onlineCount,
    'participants': participants,
  };
}

List<Map<String, dynamic>> _namedParticipants(dynamic raw) {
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
    out.add(<String, dynamic>{
      'name': name,
      if (_nonEmpty(map['id'] ?? map['user_id'] ?? map['userId']) != null)
        'id': _nonEmpty(map['id'] ?? map['user_id'] ?? map['userId']),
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

/// Default loader: village identity and presence from route args only.
/// Does not call GET /api/villages/{lang}/voice-messages or treat feed posts
/// as presence.
Future<Map<String, dynamic>?> defaultLanguageVillagesLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs == null) return null;
  return languageVillagesPayloadFromMap(routeArgs);
}

class LanguageVillagesScreen extends ConsumerStatefulWidget {
  const LanguageVillagesScreen({
    super.key,
    this.villagesLoader = defaultLanguageVillagesLoader,
  });

  final LanguageVillagesLoader villagesLoader;

  @override
  ConsumerState<LanguageVillagesScreen> createState() =>
      _LanguageVillagesScreenState();
}

class _LanguageVillagesScreenState extends ConsumerState<LanguageVillagesScreen> {
  static const _locations = [
    _VillageLocation(
      routeName: 'Griot Stage',
      icon: Icons.mic_rounded,
      position: Offset(0.5, 0.12),
    ),
    _VillageLocation(
      routeName: 'The Market',
      icon: Icons.storefront_rounded,
      position: Offset(0.18, 0.32),
    ),
    _VillageLocation(
      routeName: 'Sun Café',
      icon: Icons.coffee_rounded,
      position: Offset(0.72, 0.28),
    ),
    _VillageLocation(
      routeName: "Elder's Hut",
      icon: Icons.auto_stories_rounded,
      position: Offset(0.35, 0.52),
    ),
    _VillageLocation(
      routeName: 'The School',
      icon: Icons.school_rounded,
      position: Offset(0.68, 0.48),
    ),
  ];

  static const _avatarColors = [
    LingAfriqTokens.hexFF9E3D00,
    LingAfriqTokens.hexFF526124,
    LingAfriqTokens.hexFF7B5733,
    LingAfriqTokens.hexFFFF7A35,
  ];

  static const _avatarSlots = [
    Offset(0.3, 0.2),
    Offset(0.6, 0.38),
    Offset(0.45, 0.6),
    Offset(0.8, 0.15),
  ];

  int _selectedIdx = -1;
  bool _loading = true;
  bool _villageAvailable = false;
  String? _languageDisplayName;
  String? _languageCode;
  int? _onlineCount;
  List<_VillagePresence> _presence = const [];
  bool _presenceFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadVillage());
  }

  /// Real learner language already stored in app state. Never invents Yoruba.
  String? _storedSelectedLanguage() {
    try {
      final curriculum =
          _nonEmpty(ref.read(curriculumProvider.notifier).selectedLanguage);
      if (curriculum != null) return curriculum;
    } catch (_) {}
    try {
      ref.read(sharedPreferencesProvider);
      final onboarding = _nonEmpty(ref.read(onboardingProvider).selectedLanguage);
      if (onboarding != null) return onboarding;
    } catch (_) {}
    try {
      final learning = _nonEmpty(ref.read(userProvider)?.learningLanguage);
      if (learning != null) return learning;
    } catch (_) {}
    return null;
  }

  String? _languageCodeForStored(String stored) {
    final trimmed = stored.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.length <= 3 && RegExp(r'^[A-Za-z]+$').hasMatch(trimmed)) {
      return trimmed.toLowerCase();
    }
    return VillageNavigation.isoCodeForLanguageLabel(trimmed);
  }

  void _applyUnavailable() {
    setState(() {
      _loading = false;
      _villageAvailable = false;
      _languageDisplayName = null;
      _languageCode = null;
      _onlineCount = null;
      _presence = const [];
      _presenceFailed = false;
    });
  }

  Future<void> _loadVillage() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _villageAvailable = false;
      _selectedIdx = -1;
    });

    final route = ModalRoute.of(context)?.settings.arguments;
    Map<String, dynamic>? routeArgs;
    if (route is Map) {
      routeArgs = Map<String, dynamic>.from(route);
    }

    Map<String, dynamic>? payload;
    try {
      payload = await widget.villagesLoader(routeArgs: routeArgs);
    } catch (_) {
      payload = null;
    }

    if (!mounted) return;
    final parsed =
        payload == null ? null : languageVillagesPayloadFromMap(payload);

    var languageDisplayName = parsed?['languageDisplayName']?.toString();
    var languageCode = parsed?['languageCode']?.toString();
    final participants = parsed == null
        ? const <_VillagePresence>[]
        : (parsed['participants'] as List)
            .whereType<Map>()
            .map((item) => _VillagePresence(name: item['name']?.toString() ?? ''))
            .where((p) => p.name.isNotEmpty)
            .toList(growable: false);
    final onlineCount = parsed != null && parsed['onlineCount'] is int
        ? parsed['onlineCount'] as int
        : null;

    final routeHasLanguage = (languageDisplayName != null &&
            languageDisplayName.trim().isNotEmpty) ||
        (languageCode != null && languageCode.trim().isNotEmpty);
    if (!routeHasLanguage) {
      final stored = _storedSelectedLanguage();
      if (stored != null) {
        languageDisplayName = stored;
        languageCode = _languageCodeForStored(stored);
      }
    }

    var presenceFailed = false;
    var liveParticipants = participants;
    var liveOnlineCount = onlineCount;
    final usesDefaultLoader =
        widget.villagesLoader == defaultLanguageVillagesLoader;
    var resolvedCode = languageCode?.trim();
    if ((resolvedCode == null || resolvedCode.isEmpty) &&
        languageDisplayName != null &&
        languageDisplayName.trim().isNotEmpty) {
      resolvedCode = _languageCodeForStored(languageDisplayName);
    }
    if (usesDefaultLoader && resolvedCode != null && resolvedCode.isNotEmpty) {
      VillagePresenceResult live;
      try {
        live = await fetchVillagePresence(ref.read(client), resolvedCode);
      } catch (_) {
        live = const VillagePresenceResult.failed();
      }
      if (!mounted) return;
      if (live.ok) {
        final liveParsed = languageVillagesPayloadFromMap(live.toPayload());
        liveParticipants = liveParsed == null
            ? const <_VillagePresence>[]
            : (liveParsed['participants'] as List)
                .whereType<Map>()
                .map((item) =>
                    _VillagePresence(name: item['name']?.toString() ?? ''))
                .where((p) => p.name.isNotEmpty)
                .toList(growable: false);
        liveOnlineCount = live.onlineCount;
      } else {
        presenceFailed = true;
        liveParticipants = const <_VillagePresence>[];
        liveOnlineCount = null;
      }
    }

    final hasLanguage = (languageDisplayName != null &&
            languageDisplayName.trim().isNotEmpty) ||
        (languageCode != null && languageCode.trim().isNotEmpty);
    final hasPresence = liveParticipants.isNotEmpty || liveOnlineCount != null;

    if (!hasLanguage && !hasPresence) {
      _applyUnavailable();
      return;
    }

    setState(() {
      _loading = false;
      _villageAvailable = true;
      _languageDisplayName = languageDisplayName?.trim();
      _languageCode = languageCode?.trim();
      _onlineCount = liveOnlineCount;
      _presence = liveParticipants;
      _presenceFailed = presenceFailed;
    });
  }

  int? get _visibleOnlineCount {
    if (_onlineCount != null) return _onlineCount;
    if (_presence.isNotEmpty) return _presence.length;
    return null;
  }

  String _placeLabel(AppLocalizations? l10n, _VillageLocation loc) {
    switch (loc.routeName) {
      case "Elder's Hut":
        return l10n?.hubHVillageElderHut ?? loc.routeName;
      case 'The School':
        return l10n?.hubHVillageSchool ?? loc.routeName;
      default:
        return loc.routeName;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(curriculumProvider, (_, __) {
      if (!_loading && !_villageAvailable) {
        _loadVillage();
      }
    });
    try {
      ref.read(sharedPreferencesProvider);
      ref.listen(onboardingProvider, (_, __) {
        if (!_loading && !_villageAvailable) {
          _loadVillage();
        }
      });
    } catch (_) {}
    ref.listen(userProvider, (_, __) {
      if (!_loading && !_villageAvailable) {
        _loadVillage();
      }
    });
    final l10n = AppLocalizations.of(context);
    return GriotScaffold(
      body: GriotSvgPatternBackground(
        pattern: GriotPattern.dots,
        opacity: 0.05,
        color: ModernGriotColors.secondary,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : !_villageAvailable
                ? _buildUnavailable(l10n)
                : _buildVillageMap(context, l10n),
      ),
    );
  }

  Widget _buildUnavailable(AppLocalizations? l10n) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top + 8.h),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                final nav = Navigator.of(context);
                if (nav.canPop()) {
                  nav.maybePop();
                } else {
                  ref.read(scaffoldKeyProvider).currentState?.openDrawer();
                }
              },
              child: Icon(Icons.arrow_back_rounded, size: 24.sp),
            ),
          ),
          const Spacer(),
          Icon(Icons.holiday_village_outlined,
              size: 48.sp, color: ModernGriotColors.onSurfaceVariant),
          SizedBox(height: 16.h),
          Text(
            l10n?.commonStateUnavailable ?? '',
            style: ModernGriotTypography.titleMedium(),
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
            onPressed: _loadVillage,
            icon: const Icon(Icons.refresh),
            label: Text(l10n?.lessonRetry ?? ''),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildVillageMap(BuildContext context, AppLocalizations? l10n) {
    final languageTitle = (_languageDisplayName != null &&
            _languageDisplayName!.isNotEmpty)
        ? _languageDisplayName!
        : (_languageCode != null && _languageCode!.isNotEmpty)
            ? _languageCode!.toUpperCase()
            : (l10n?.shellLanguageVillages ?? '');
    final onlineCount = _visibleOnlineCount;
    final languageCodeUpper = _languageCode?.toUpperCase();

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                ModernGriotColors.secondary.withAlpha(25),
                ModernGriotColors.surface,
              ],
            ),
          ),
        ),
        CustomPaint(
          size: Size.infinite,
          painter: _VillagePathPainter(
            locations: _locations,
            color: ModernGriotColors.secondary.withAlpha(60),
          ),
        ),
        ..._presence.take(_avatarSlots.length).toList().asMap().entries.map(
              (entry) => _buildAvatar(
                context,
                entry.value,
                _avatarSlots[entry.key],
                _avatarColors[entry.key % _avatarColors.length],
              ),
            ),
        ..._locations.asMap().entries.map(
              (e) => _buildLocationNode(
                context,
                e.value,
                e.key,
                l10n,
              ),
            ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 8.h,
          left: 16.w,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              final nav = Navigator.of(context);
              if (nav.canPop()) {
                nav.maybePop();
              } else {
                ref.read(scaffoldKeyProvider).currentState?.openDrawer();
              }
            },
            child: Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withAlpha(220),
                shape: BoxShape.circle,
                boxShadow: ModernGriotShadows.sm,
              ),
              child: Icon(
                Navigator.of(context).canPop()
                    ? Icons.arrow_back_rounded
                    : Icons.menu_rounded,
                size: 20.sp,
              ),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 8.h,
          right: 16.w,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => VillageNavigation.pushTribeHub(context),
              child: Ink(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  gradient: ModernGriotGradients.signatureGradient,
                  shape: BoxShape.circle,
                  boxShadow: ModernGriotShadows.fab,
                ),
                child: Icon(Icons.shield_rounded,
                    size: 22.sp, color: ModernGriotColors.onPrimary),
              ),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 8.h,
          left: 0,
          right: 0,
          child: Center(
            child: GriotGlassPanel(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              borderRadius: ModernGriotRadius.borderPill,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8.r,
                    height: 8.r,
                    decoration: const BoxDecoration(
                      color: ModernGriotColors.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(languageTitle,
                      style: ModernGriotTypography.labelMedium()),
                  if (onlineCount != null) ...[
                    SizedBox(width: 4.w),
                    const Text('•',
                        style: TextStyle(
                            color: ModernGriotColors.onSurfaceVariant)),
                    SizedBox(width: 4.w),
                    Text('$onlineCount',
                        style: ModernGriotTypography.labelSmall(
                            color: ModernGriotColors.secondary)),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (_presenceFailed)
          Positioned(
            left: 16.w,
            right: 16.w,
            bottom: MediaQuery.of(context).padding.bottom + 16.h,
            child: GriotGlassPanel(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              borderRadius: ModernGriotRadius.borderPill,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      '${'Village presence'}: ${l10n?.commonStateUnavailable ?? 'Unavailable'}',
                      style: ModernGriotTypography.labelMedium(),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  TextButton(
                    onPressed: _loadVillage,
                    child: Text(l10n?.lessonRetry ?? 'Retry'),
                  ),
                ],
              ),
            ),
          ),
        if (_selectedIdx >= 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _DetailPanel(
              location: _locations[_selectedIdx],
              placeLabel: _placeLabel(l10n, _locations[_selectedIdx]),
              onlineLearners: onlineCount,
              languageCodeLabel: languageCodeUpper,
              onClose: () => setState(() => _selectedIdx = -1),
              onEnter: () {
                VillageNavigation.enterLanguageVillagePlace(
                  context,
                  placeName: _locations[_selectedIdx].routeName,
                  languageDisplayName: _languageDisplayName,
                  languageCode: _languageCode,
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildLocationNode(
    BuildContext context,
    _VillageLocation loc,
    int index,
    AppLocalizations? l10n,
  ) {
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    final x = loc.position.dx * size.width - 55.w;
    final y = loc.position.dy * size.height;

    return Positioned(
      left: x,
      top: y,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          setState(() => _selectedIdx = index);
        },
        child: GriotCard(
          padding: EdgeInsets.all(10.r),
          surfaceLevel: 0,
          child: SizedBox(
            width: 100.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: cs.primary.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(loc.icon, size: 18.sp, color: cs.primary),
                ),
                SizedBox(height: 6.h),
                Text(
                  _placeLabel(l10n, loc),
                  style: ModernGriotTypography.labelMedium(),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(
    BuildContext context,
    _VillagePresence person,
    Offset position,
    Color color,
  ) {
    final size = MediaQuery.of(context).size;
    final initials = _initialsFor(person.name);
    if (initials.isEmpty) return const SizedBox.shrink();
    return Positioned(
      left: position.dx * size.width,
      top: position.dy * size.height,
      child: Container(
        width: 30.r,
        height: 30.r,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: ModernGriotShadows.sm,
        ),
        child: Center(
          child: Text(
            initials,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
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

class _VillageLocation {
  const _VillageLocation({
    required this.routeName,
    required this.icon,
    required this.position,
  });
  final String routeName;
  final IconData icon;
  final Offset position;
}

class _VillagePresence {
  const _VillagePresence({required this.name});
  final String name;
}

class _DetailPanel extends StatelessWidget {
  const _DetailPanel({
    required this.location,
    required this.placeLabel,
    required this.onlineLearners,
    required this.languageCodeLabel,
    required this.onClose,
    required this.onEnter,
  });
  final _VillageLocation location;
  final String placeLabel;
  final int? onlineLearners;
  final String? languageCodeLabel;
  final VoidCallback onClose;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GriotGlassPanel(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      padding: EdgeInsets.all(20.r),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: cs.onSurfaceVariant.withAlpha(60),
                borderRadius: ModernGriotRadius.borderPill,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Container(
                  width: 48.r,
                  height: 48.r,
                  decoration: BoxDecoration(
                    gradient: ModernGriotGradients.signatureGradient,
                    borderRadius: ModernGriotRadius.borderLg,
                  ),
                  child:
                      Icon(location.icon, size: 24.sp, color: cs.onPrimary),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Text(placeLabel,
                      style: ModernGriotTypography.titleLarge()),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, size: 20.sp),
                  onPressed: onClose,
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                if (onlineLearners != null) ...[
                  GriotBadgePill(
                    label: '$onlineLearners',
                    icon: Icons.circle,
                    color: ModernGriotColors.secondaryContainer,
                    textColor: ModernGriotColors.onSecondaryContainer,
                  ),
                  SizedBox(width: 8.w),
                ],
                if (languageCodeLabel != null && languageCodeLabel!.isNotEmpty)
                  GriotBadgePill(
                    label: languageCodeLabel!,
                    color: ModernGriotColors.primaryContainer.withAlpha(40),
                    textColor: ModernGriotColors.primary,
                  ),
              ],
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: GriotGradientButton(
                label: 'Enter',
                icon: Icons.arrow_forward_rounded,
                onPressed: onEnter,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VillagePathPainter extends CustomPainter {
  _VillagePathPainter({required this.locations, required this.color});
  final List<_VillageLocation> locations;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < locations.length - 1; i++) {
      final from = Offset(
        locations[i].position.dx * size.width,
        locations[i].position.dy * size.height + 40,
      );
      final to = Offset(
        locations[i + 1].position.dx * size.width,
        locations[i + 1].position.dy * size.height + 40,
      );
      final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2 - 30);
      final path = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, to.dx, to.dy);
      _drawDashed(canvas, path, paint, 6, 5);
    }
  }

  void _drawDashed(
      Canvas canvas, Path path, Paint paint, double dash, double gap) {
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
