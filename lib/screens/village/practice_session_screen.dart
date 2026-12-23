import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';

/// Loads a live practice-session payload from route args, stored prefs, or API.
typedef PracticeSessionLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

const _kPracticeSessionPayloadKey = 'practice_session_payload';

/// Existing safety report path from the generated OpenAPI client.
const kPracticeSessionReportPath = '/api/safety/reports';

/// Stored participant user id. Blank or missing stays unavailable.
String? storedPracticeParticipantId(dynamic raw) {
  if (raw == null) return null;
  final id = raw.toString().trim();
  if (id.isEmpty) return null;
  return id;
}

/// Stored non-blank label. Missing or blank stays unlabeled.
String? storedPracticeSessionLabel(dynamic raw) {
  if (raw == null) return null;
  final value = raw.toString().trim();
  if (value.isEmpty) return null;
  return value;
}

const _kPracticeGoalTitles = <String>[
  'Pronunciation Lab',
  'Vocab Drill',
  'Casual Conversation',
];

/// Stored goal title, or the title for a stored setup goal index.
/// Missing title and missing index stay unlabeled.
String? storedPracticeSessionGoalTitle({
  dynamic title,
  dynamic index,
}) {
  final storedTitle = storedPracticeSessionLabel(title);
  if (storedTitle != null) return storedTitle;
  final parsedIndex =
      index is int ? index : int.tryParse(index?.toString() ?? '');
  if (parsedIndex == null ||
      parsedIndex < 0 ||
      parsedIndex >= _kPracticeGoalTitles.length) {
    return null;
  }
  return _kPracticeGoalTitles[parsedIndex];
}

/// Vocab labels present on a stored list. Missing or blank items are skipped.
List<String> storedPracticeSessionVocab(dynamic raw) {
  if (raw is! List) return const [];
  final out = <String>[];
  for (final item in raw) {
    if (item is String) {
      final word = item.trim();
      if (word.isEmpty) continue;
      out.add(word);
      continue;
    }
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final word = storedPracticeSessionLabel(
      map['word'] ??
          map['term'] ??
          map['text'] ??
          map['label'] ??
          map['target'] ??
          map['vocab'],
    );
    if (word == null) continue;
    out.add(word);
  }
  return out;
}

/// Vocab items stored on a session payload. Empty when none are present.
List<String> storedPracticeSessionVocabFrom(Map<String, dynamic>? source) {
  if (source == null) return const [];
  for (final key in const [
    'vocab',
    'vocabulary',
    'words',
    'summaryVocab',
    'summary_vocab',
    'vocabCovered',
    'vocab_covered',
  ]) {
    final items = storedPracticeSessionVocab(source[key]);
    if (items.isNotEmpty) return items;
  }
  return const [];
}

String? storedPracticeSessionLanguageFrom(Map<String, dynamic>? source) {
  if (source == null) return null;
  return storedPracticeSessionLabel(
    source['language'] ??
        source['languageTag'] ??
        source['language_tag'] ??
        source['lang'],
  );
}

String? storedPracticeSessionGoalFrom(Map<String, dynamic>? source) {
  if (source == null) return null;
  return storedPracticeSessionGoalTitle(
    title: source['goalTitle'] ?? source['goal_title'] ?? source['goal'],
    index: source['goalIndex'] ?? source['goal_index'],
  );
}

bool _isSuccessStatus(int? statusCode) =>
    statusCode != null && statusCode >= 200 && statusCode < 300;

/// Reads participants and optional focus phrase from a stored or server payload.
/// Returns null when the payload has no named participants.
Map<String, dynamic>? practiceSessionPayloadFromMap(Map<String, dynamic> raw) {
  final nested = raw['session'] ?? raw['data'] ?? raw['payload'];
  final source = nested is Map
      ? Map<String, dynamic>.from(nested)
      : Map<String, dynamic>.from(raw);
  final participants = _namedParticipants(
    source['participants'] ?? raw['participants'],
  );
  if (participants.isEmpty) return null;
  return <String, dynamic>{
    ...source,
    'participants': participants,
    if (_focusPhraseFrom(source) != null) 'focusPhrase': _focusPhraseFrom(source),
  };
}

List<Map<String, dynamic>> _namedParticipants(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is String) {
      final name = item.trim();
      if (name.isEmpty) continue;
      out.add(<String, dynamic>{'name': name, 'isSpeaking': false});
      continue;
    }
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = (map['name'] ??
            map['user_name'] ??
            map['userName'] ??
            map['display_name'] ??
            map['displayName'])
        ?.toString()
        .trim();
    if (name == null || name.isEmpty) continue;
    out.add(<String, dynamic>{
      'name': name,
      'id': storedPracticeParticipantId(
        map['id'] ?? map['user_id'] ?? map['userId'],
      ),
      'isSpeaking': map['isSpeaking'] == true ||
          map['is_speaking'] == true ||
          map['speaking'] == true,
      'isCurrentUser': map['is_current_user'] == true ||
          map['isCurrentUser'] == true ||
          map['isSelf'] == true ||
          map['is_self'] == true,
    });
  }
  return out;
}

Map<String, String>? _focusPhraseFrom(Map<String, dynamic> source) {
  final nested = source['focusPhrase'] ?? source['focus_phrase'] ?? source['focus'];
  final map = nested is Map
      ? Map<String, dynamic>.from(nested)
      : source;
  final target = (map['target'] ?? map['phrase'] ?? map['focusPhrase'])
      ?.toString()
      .trim();
  final translation =
      (map['translation'] ?? map['focusTranslation'])?.toString().trim();
  final tip = (map['tip'] ?? map['focusTip'])?.toString().trim();
  if (target == null ||
      target.isEmpty ||
      translation == null ||
      translation.isEmpty ||
      tip == null ||
      tip.isEmpty) {
    return null;
  }
  return <String, String>{
    'target': target,
    'translation': translation,
    'tip': tip,
  };
}

String? _roomIdFrom(Map<String, dynamic>? args) {
  if (args == null) return null;
  final id = (args['roomId'] ?? args['room_id'] ?? args['sessionId'])
      ?.toString()
      .trim();
  if (id == null || id.isEmpty) return null;
  return id;
}

Future<Map<String, dynamic>?> _loadParticipantsFromRoomApi(String roomId) async {
  await ApiService.initialize();
  final response = await ApiService.get(
    ApiContract.url(ApiContract.socialAudio.roomParticipants(roomId)),
  );
  final data = response.data;
  if (data is! Map) return null;
  final payload = Map<String, dynamic>.from(data);
  final list = payload['data'] ?? payload['participants'] ?? payload;
  return practiceSessionPayloadFromMap(<String, dynamic>{
    ...payload,
    'participants': list is List ? list : const [],
  });
}

/// Default loader: route payload, stored session payload, then room participants API.
Future<Map<String, dynamic>?> defaultPracticeSessionLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs != null) {
    final fromRoute = practiceSessionPayloadFromMap(routeArgs);
    if (fromRoute != null) return fromRoute;
    final roomId = _roomIdFrom(routeArgs);
    if (roomId != null) {
      try {
        return await _loadParticipantsFromRoomApi(roomId);
      } catch (_) {
        return null;
      }
    }
  }

  final prefs = await SharedPreferences.getInstance();
  final stored = prefs.getString(_kPracticeSessionPayloadKey);
  if (stored != null && stored.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(stored);
      if (decoded is Map) {
        final payload = Map<String, dynamic>.from(decoded);
        final fromStored = practiceSessionPayloadFromMap(payload);
        if (fromStored != null) return fromStored;
        final roomId = _roomIdFrom(payload);
        if (roomId != null) {
          try {
            return await _loadParticipantsFromRoomApi(roomId);
          } catch (_) {
            return null;
          }
        }
      }
    } catch (_) {
      return null;
    }
  }
  return null;
}

class PracticeSessionScreen extends ConsumerStatefulWidget {
  const PracticeSessionScreen({
    super.key,
    this.sessionLoader = defaultPracticeSessionLoader,
  });

  final PracticeSessionLoader sessionLoader;

  @override
  ConsumerState<PracticeSessionScreen> createState() =>
      _PracticeSessionScreenState();
}

class _PracticeSessionScreenState extends ConsumerState<PracticeSessionScreen>
    with TickerProviderStateMixin {
  bool _micOn = true;
  bool _cameraOn = true;
  bool _focusToolOpen = false;
  int _secondsElapsed = 0;
  String _sessionLanguage = '';
  String _sessionGoalTitle = '';
  List<String> _summaryVocab = const [];
  bool _loading = true;
  bool _sessionAvailable = false;
  bool _showingSummary = false;
  List<_SessionParticipant> _participants = const [];
  _PronunciationFocus? _focusPhrase;
  final Set<String> _reportBusyIds = <String>{};
  final Set<String> _blockBusyIds = <String>{};
  final Set<String> _reportFailedIds = <String>{};
  final Set<String> _blockFailedIds = <String>{};
  final Set<String> _reportedIds = <String>{};
  final Set<String> _blockedIds = <String>{};
  late final AnimationController _pulseController;
  late final AnimationController _slideController;
  late final Animation<Offset> _slideAnimation;
  Timer? _sessionTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSession());
  }

  Future<void> _loadSession() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _sessionAvailable = false;
      _showingSummary = false;
      _sessionLanguage = '';
      _sessionGoalTitle = '';
      _summaryVocab = const [];
    });

    String? language;
    String? goalTitle;
    var vocab = const <String>[];

    final route = ModalRoute.of(context)?.settings.arguments;
    Map<String, dynamic>? routeArgs;
    if (route is Map) {
      routeArgs = Map<String, dynamic>.from(route);
    }

    final prefs = await SharedPreferences.getInstance();
    language = storedPracticeSessionLabel(prefs.getString('practice_room_language'));
    goalTitle = storedPracticeSessionGoalTitle(
      index: prefs.getInt('practice_room_goal_index'),
    );

    if (routeArgs != null) {
      language = storedPracticeSessionLanguageFrom(routeArgs) ?? language;
      goalTitle = storedPracticeSessionGoalFrom(routeArgs) ?? goalTitle;
      final routeVocab = storedPracticeSessionVocabFrom(routeArgs);
      if (routeVocab.isNotEmpty) vocab = routeVocab;
    }

    Map<String, dynamic>? payload;
    try {
      payload = await widget.sessionLoader(routeArgs: routeArgs);
    } catch (_) {
      payload = null;
    }

    if (!mounted) return;
    final parsed = payload == null
        ? null
        : practiceSessionPayloadFromMap(payload);
    if (parsed == null) {
      _pulseController.stop();
      _sessionTimer?.cancel();
      setState(() {
        _loading = false;
        _sessionAvailable = false;
        _participants = const [];
        _focusPhrase = null;
        _summaryVocab = const [];
        _showingSummary = false;
        _clearSafetyState();
      });
      return;
    }

    language = storedPracticeSessionLanguageFrom(parsed) ?? language;
    goalTitle = storedPracticeSessionGoalFrom(parsed) ??
        storedPracticeSessionGoalFrom(payload) ??
        goalTitle;
    final payloadVocab = storedPracticeSessionVocabFrom(parsed);
    if (payloadVocab.isNotEmpty) {
      vocab = payloadVocab;
    } else {
      final rawVocab = storedPracticeSessionVocabFrom(payload);
      if (rawVocab.isNotEmpty) vocab = rawVocab;
    }

    final participants = (parsed['participants'] as List)
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          return _SessionParticipant(
            name: map['name']?.toString() ?? '',
            id: storedPracticeParticipantId(map['id']),
            isSpeaking: map['isSpeaking'] == true,
            isCurrentUser: map['isCurrentUser'] == true,
          );
        })
        .where((p) => p.name.isNotEmpty)
        .toList(growable: false);

    if (participants.isEmpty) {
      _pulseController.stop();
      _sessionTimer?.cancel();
      setState(() {
        _loading = false;
        _sessionAvailable = false;
        _participants = const [];
        _focusPhrase = null;
        _summaryVocab = const [];
        _showingSummary = false;
        _clearSafetyState();
      });
      return;
    }

    final focusMap = parsed['focusPhrase'];
    _PronunciationFocus? focus;
    if (focusMap is Map) {
      final target = focusMap['target']?.toString() ?? '';
      final translation = focusMap['translation']?.toString() ?? '';
      final tip = focusMap['tip']?.toString() ?? '';
      if (target.isNotEmpty && translation.isNotEmpty && tip.isNotEmpty) {
        focus = _PronunciationFocus(
          target: target,
          translation: translation,
          tip: tip,
        );
      }
    }

    if (!_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
    _startTimer();

    setState(() {
      _loading = false;
      _sessionAvailable = true;
      _sessionLanguage = language ?? '';
      _sessionGoalTitle = goalTitle ?? '';
      _summaryVocab = vocab;
      _showingSummary = false;
      _participants = participants;
      _focusPhrase = focus;
      _clearSafetyState();
    });
  }

  void _clearSafetyState() {
    _reportBusyIds.clear();
    _blockBusyIds.clear();
    _reportFailedIds.clear();
    _blockFailedIds.clear();
    _reportedIds.clear();
    _blockedIds.clear();
  }

  String? _currentLearnerId() {
    final me = ref.read(userProvider);
    if (me == null) return null;
    if (me.id > 0) return me.id.toString();
    return storedPracticeParticipantId(me.global_id);
  }

  bool _isCurrentLearner(_SessionParticipant participant) {
    if (participant.isCurrentUser) return true;
    final currentId = _currentLearnerId();
    final participantId = participant.id;
    if (currentId == null || participantId == null) return false;
    if (participantId == currentId) return true;
    final globalId = storedPracticeParticipantId(ref.read(userProvider)?.global_id);
    return globalId != null && participantId == globalId;
  }

  bool _canModerate(_SessionParticipant participant) {
    return participant.id != null && !_isCurrentLearner(participant);
  }

  Future<void> _reportParticipant(String userId) async {
    if (_reportBusyIds.contains(userId) || _reportedIds.contains(userId)) {
      return;
    }
    setState(() {
      _reportBusyIds.add(userId);
      _reportFailedIds.remove(userId);
    });
    var confirmed = false;
    try {
      await ApiService.initialize();
      final response = await ApiService.post(
        kPracticeSessionReportPath,
        data: <String, dynamic>{
          'targetType': 'user',
          'targetId': userId,
          'reason': 'other',
        },
      );
      confirmed = _isSuccessStatus(response.statusCode);
    } catch (_) {
      confirmed = false;
    }
    if (!mounted) return;
    setState(() {
      _reportBusyIds.remove(userId);
      if (confirmed) {
        _reportedIds.add(userId);
        _reportFailedIds.remove(userId);
      } else {
        _reportFailedIds.add(userId);
      }
    });
  }

  Future<void> _blockParticipant(String userId) async {
    if (_blockBusyIds.contains(userId) || _blockedIds.contains(userId)) {
      return;
    }
    setState(() {
      _blockBusyIds.add(userId);
      _blockFailedIds.remove(userId);
    });
    var confirmed = false;
    try {
      await ApiService.initialize();
      final response = await ApiService.post(
        ApiContract.url(ApiContract.social.connectionBlock),
        data: <String, dynamic>{'targetUserId': userId},
      );
      confirmed = _isSuccessStatus(response.statusCode);
    } catch (_) {
      confirmed = false;
    }
    if (!mounted) return;
    setState(() {
      _blockBusyIds.remove(userId);
      if (confirmed) {
        _blockedIds.add(userId);
        _blockFailedIds.remove(userId);
      } else {
        _blockFailedIds.add(userId);
      }
    });
  }

  void _startTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_sessionAvailable) return;
      setState(() => _secondsElapsed++);
    });
  }

  String get _timerText {
    final m = (_secondsElapsed ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _toggleFocusTool() {
    if (_focusPhrase == null) return;
    HapticFeedback.lightImpact();
    setState(() => _focusToolOpen = !_focusToolOpen);
    if (_focusToolOpen) {
      _slideController.forward();
    } else {
      _slideController.reverse();
    }
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _pulseController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    ref.watch(userProvider);

    return GriotScaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : !_sessionAvailable
                ? _buildUnavailable(cs, l10n)
                : _showingSummary
                    ? _buildSessionSummary(cs)
                    : Column(
                    children: [
                      SizedBox(height: 8.h),
                      _buildTopBar(cs),
                      SizedBox(height: 12.h),
                      Expanded(child: _buildVideoGridWithOverlay(cs)),
                      SizedBox(height: 12.h),
                      _buildBottomBar(cs),
                      SizedBox(height: 16.h),
                    ],
                  ),
      ),
    );
  }

  Widget _buildUnavailable(ColorScheme cs, AppLocalizations? l10n) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Icon(Icons.arrow_back_rounded,
                  size: 24.sp, color: cs.onSurface),
            ),
          ),
          const Spacer(),
          Icon(Icons.groups_outlined, size: 48.sp, color: cs.onSurfaceVariant),
          SizedBox(height: 16.h),
          Text(
            l10n?.commonStateUnavailable ?? '',
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            l10n?.content_not_available_yet ?? '',
            style: ModernGriotTypography.bodySmall(
              context: context,
              color: cs.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          FilledButton.icon(
            onPressed: _loadSession,
            icon: const Icon(Icons.refresh),
            label: Text(l10n?.lessonRetry ?? ''),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildTopBar(ColorScheme cs) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Icon(Icons.arrow_back_rounded,
                size: 24.sp, color: cs.onSurface),
          ),
          SizedBox(width: 12.w),
          _buildLiveBadge(),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_sessionLanguage.isNotEmpty)
                  Text(
                    _sessionLanguage,
                    style: ModernGriotTypography.titleSmall(
                      context: context,
                      color: cs.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (_sessionGoalTitle.isNotEmpty)
                  Text(
                    _sessionGoalTitle,
                    style: ModernGriotTypography.labelSmall(
                      context: context,
                      color: cs.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: GriotBadgePill(
                label: _timerText,
                icon: Icons.timer_outlined,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveBadge() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: ModernGriotColors.error.withAlpha(20),
            borderRadius: ModernGriotRadius.borderPill,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8.r,
                height: 8.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ModernGriotColors.error.withAlpha(
                    (180 + 75 * _pulseController.value).round(),
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              Text('LIVE',
                  style: ModernGriotTypography.labelMedium(
                      context: context,
                      color: ModernGriotColors.error)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVideoGridWithOverlay(ColorScheme cs) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Stack(
        children: [
          _buildVideoGrid(cs),
          if (_focusToolOpen && _focusPhrase != null)
            Positioned(
              right: 0,
              bottom: 16.h,
              child: SlideTransition(
                position: _slideAnimation,
                child: _buildFocusTool(cs),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoGrid(ColorScheme cs) {
    if (_participants.isEmpty) {
      return const SizedBox.shrink();
    }
    final rows = <Widget>[];
    for (var i = 0; i < _participants.length; i += 2) {
      if (rows.isNotEmpty) {
        rows.add(SizedBox(height: 8.h));
      }
      final second = i + 1 < _participants.length;
      rows.add(
        Expanded(
          child: Row(
            children: [
              Expanded(child: _videoTile(i, cs)),
              if (second) ...[
                SizedBox(width: 8.w),
                Expanded(child: _videoTile(i + 1, cs)),
              ],
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _videoTile(int index, ColorScheme cs) {
    final p = _participants[index];
    final isActive = p.isSpeaking;
    final glowColor = LingAfriqTokens.hexFFD4A017;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: ModernGriotRadius.borderXl,
        border: isActive
            ? Border.all(color: glowColor, width: 2.5)
            : Border.all(color: Colors.transparent, width: 2.5),
        boxShadow: isActive
            ? ModernGriotShadows.glow(glowColor)
            : ModernGriotShadows.sm,
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(Icons.person_rounded,
                size: 48.sp, color: cs.onSurfaceVariant.withAlpha(80)),
          ),
          Positioned(
            left: 10.w,
            bottom: 10.h,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: cs.inverseSurface.withAlpha(180),
                borderRadius: ModernGriotRadius.borderPill,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isActive)
                    Icon(Icons.graphic_eq_rounded,
                        size: 12.sp, color: glowColor),
                  if (isActive) SizedBox(width: 4.w),
                  Text(p.name,
                      style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: cs.onInverseSurface)),
                ],
              ),
            ),
          ),
          if (isActive)
            Positioned(
              right: 10.w,
              top: 10.h,
              child: Container(
                padding: EdgeInsets.all(4.r),
                decoration: BoxDecoration(
                  color: glowColor.withAlpha(40),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.mic_rounded,
                    size: 14.sp, color: glowColor),
              ),
            ),
          if (_canModerate(p))
            Positioned(
              left: 8.w,
              right: 8.w,
              top: 8.h,
              child: _buildParticipantSafety(p, cs),
            ),
        ],
      ),
    );
  }

  Widget _buildParticipantSafety(_SessionParticipant participant, ColorScheme cs) {
    final userId = participant.id;
    if (userId == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final reportBusy = _reportBusyIds.contains(userId);
    final blockBusy = _blockBusyIds.contains(userId);
    final reportFailed = _reportFailedIds.contains(userId);
    final blockFailed = _blockFailedIds.contains(userId);
    final reported = _reportedIds.contains(userId);
    final blocked = _blockedIds.contains(userId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 4.w,
          runSpacing: 4.h,
          children: [
            if (!reported)
              _safetyActionChip(
                key: Key('practice-session-report-$userId'),
                label: l10n?.gcReport ?? '',
                onTap: reportBusy ? null : () => _reportParticipant(userId),
                cs: cs,
              ),
            if (!blocked)
              _safetyActionChip(
                key: Key('practice-session-block-$userId'),
                label: l10n?.gcBlock ?? '',
                onTap: blockBusy ? null : () => _blockParticipant(userId),
                cs: cs,
              ),
          ],
        ),
        if (reported)
          Text(
            l10n?.revChatReported ?? '',
            key: Key('practice-session-reported-$userId'),
            style: TextStyle(fontSize: 10.sp, color: cs.onSurface),
          ),
        if (blocked)
          Text(
            l10n?.revChatBlocked ?? '',
            key: Key('practice-session-blocked-$userId'),
            style: TextStyle(fontSize: 10.sp, color: cs.onSurface),
          ),
        if (reportFailed)
          TextButton(
            key: Key('practice-session-report-retry-$userId'),
            onPressed: reportBusy ? null : () => _reportParticipant(userId),
            child: Text(l10n?.lessonRetry ?? ''),
          ),
        if (blockFailed)
          TextButton(
            key: Key('practice-session-block-retry-$userId'),
            onPressed: blockBusy ? null : () => _blockParticipant(userId),
            child: Text(l10n?.lessonRetry ?? ''),
          ),
      ],
    );
  }

  Widget _safetyActionChip({
    required Key key,
    required String label,
    required VoidCallback? onTap,
    required ColorScheme cs,
  }) {
    return Material(
      color: cs.surface.withAlpha(220),
      borderRadius: ModernGriotRadius.borderPill,
      child: InkWell(
        key: key,
        onTap: onTap,
        borderRadius: ModernGriotRadius.borderPill,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFocusTool(ColorScheme cs) {
    final phrase = _focusPhrase;
    if (phrase == null) return const SizedBox.shrink();
    return GriotGlassPanel(
      padding: EdgeInsets.all(14.r),
      borderRadius: ModernGriotRadius.borderXl,
      child: SizedBox(
        width: 210.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.center_focus_strong_rounded,
                    size: 16.sp, color: cs.primary),
                SizedBox(width: 6.w),
                Text('Focus Phrase',
                    style: ModernGriotTypography.labelMedium(
                        context: context, color: cs.primary)),
              ],
            ),
            SizedBox(height: 10.h),
            Text(phrase.target,
                style: ModernGriotTypography.titleLarge(context: context)),
            SizedBox(height: 4.h),
            Text(phrase.translation,
                style: ModernGriotTypography.bodySmall(context: context)),
            SizedBox(height: 6.h),
            Text(phrase.tip,
                style: ModernGriotTypography.labelSmall(
                    context: context, color: cs.secondary)),
            SizedBox(height: 10.h),
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: () => HapticFeedback.lightImpact(),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  decoration: BoxDecoration(
                    gradient: ModernGriotGradients.signatureGradient,
                    borderRadius: ModernGriotRadius.borderPill,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded,
                          size: 18.sp, color: ModernGriotColors.onPrimary),
                      SizedBox(width: 4.w),
                      Text('Play',
                          style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: ModernGriotColors.onPrimary)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(ColorScheme cs) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: ModernGriotRadius.borderPill,
        boxShadow: ModernGriotShadows.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _controlButton(
            icon: _micOn ? Icons.mic_rounded : Icons.mic_off_rounded,
            label: 'Mic',
            active: _micOn,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _micOn = !_micOn);
            },
            cs: cs,
          ),
          _controlButton(
            icon: _cameraOn
                ? Icons.videocam_rounded
                : Icons.videocam_off_rounded,
            label: 'Camera',
            active: _cameraOn,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _cameraOn = !_cameraOn);
            },
            cs: cs,
          ),
          if (_focusPhrase != null)
            _controlButton(
              icon: Icons.center_focus_strong_rounded,
              label: 'Focus',
              active: _focusToolOpen,
              onTap: _toggleFocusTool,
              cs: cs,
            ),
          _endButton(cs),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
    required ColorScheme cs,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: active
                  ? cs.primary.withAlpha(25)
                  : cs.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(icon,
                size: 22.sp,
                color: active ? cs.primary : cs.onSurfaceVariant),
          ),
          SizedBox(height: 3.h),
          Text(label,
              style: TextStyle(
                  fontSize: 10.sp, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _buildSessionSummary(ColorScheme cs) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Icon(Icons.arrow_back_rounded,
                size: 24.sp, color: cs.onSurface),
          ),
          SizedBox(height: 16.h),
          if (_sessionLanguage.isNotEmpty)
            Text(
              _sessionLanguage,
              style: ModernGriotTypography.titleSmall(
                context: context,
                color: cs.onSurface,
              ),
            ),
          if (_sessionGoalTitle.isNotEmpty)
            Text(
              _sessionGoalTitle,
              style: ModernGriotTypography.labelSmall(
                context: context,
                color: cs.onSurfaceVariant,
              ),
            ),
          SizedBox(height: 16.h),
          if (_summaryVocab.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: _summaryVocab.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: Text(
                      _summaryVocab[index],
                      key: Key('practice-session-summary-vocab-$index'),
                      style: ModernGriotTypography.bodyMedium(context: context),
                    ),
                  );
                },
              ),
            )
          else
            const Spacer(),
        ],
      ),
    );
  }

  Widget _endButton(ColorScheme cs) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.heavyImpact();
        _sessionTimer?.cancel();
        _pulseController.stop();
        setState(() => _showingSummary = true);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: const BoxDecoration(
              color: ModernGriotColors.error,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.call_end_rounded,
                size: 22.sp, color: ModernGriotColors.onError),
          ),
          SizedBox(height: 3.h),
          Text('End',
              style: TextStyle(
                  fontSize: 10.sp, color: ModernGriotColors.error)),
        ],
      ),
    );
  }
}

class _SessionParticipant {
  const _SessionParticipant({
    required this.name,
    required this.isSpeaking,
    this.id,
    this.isCurrentUser = false,
  });
  final String name;
  final String? id;
  final bool isSpeaking;
  final bool isCurrentUser;
}

class _PronunciationFocus {
  const _PronunciationFocus({
    required this.target,
    required this.translation,
    required this.tip,
  });
  final String target;
  final String translation;
  final String tip;
}
