import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../navigation/village_navigation.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';

/// Loads a session-summary payload from route args or a stored session payload.
typedef SessionSummaryLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

const _kPracticeSessionPayloadKey = 'practice_session_payload';

/// Stored non-blank label. Missing or blank stays unlabeled.
String? storedSessionSummaryLabel(dynamic raw) {
  if (raw == null) return null;
  final value = raw.toString().trim();
  if (value.isEmpty) return null;
  return value;
}

/// Stored stat text. Missing stays unlabeled. A stored 0 stays `0`.
String? storedSessionSummaryStat(dynamic raw) {
  if (raw == null) return null;
  if (raw is num) return raw.toString();
  if (raw is String) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    return value;
  }
  return storedSessionSummaryLabel(raw);
}

/// Vocab labels present on a stored list. Missing or blank items are skipped.
List<String> storedSessionSummaryVocab(dynamic raw) {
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
    final word = storedSessionSummaryLabel(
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

/// Moment labels present on a stored list. Missing or blank items are skipped.
List<String> storedSessionSummaryMoments(dynamic raw) {
  if (raw is! List) return const [];
  final out = <String>[];
  for (final item in raw) {
    if (item is String) {
      final moment = item.trim();
      if (moment.isEmpty) continue;
      out.add(moment);
      continue;
    }
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final moment = storedSessionSummaryLabel(
      map['title'] ??
          map['text'] ??
          map['label'] ??
          map['moment'] ??
          map['name'],
    );
    if (moment == null) continue;
    out.add(moment);
  }
  return out;
}

Map<String, dynamic> _sessionSummarySource(Map<String, dynamic> raw) {
  final nested = raw['summary'] ?? raw['session'] ?? raw['payload'] ?? raw['data'];
  if (nested is Map) {
    return <String, dynamic>{
      ...raw,
      ...Map<String, dynamic>.from(nested),
    };
  }
  return Map<String, dynamic>.from(raw);
}

dynamic _firstPresent(Map<String, dynamic> source, List<String> keys) {
  for (final key in keys) {
    if (source.containsKey(key) && source[key] != null) {
      return source[key];
    }
  }
  return null;
}

List<String> storedSessionSummaryVocabFrom(Map<String, dynamic>? source) {
  if (source == null) return const [];
  final map = _sessionSummarySource(source);
  for (final key in const [
    'vocab',
    'vocabulary',
    'words',
    'summaryVocab',
    'summary_vocab',
    'vocabCovered',
    'vocab_covered',
  ]) {
    final items = storedSessionSummaryVocab(map[key]);
    if (items.isNotEmpty) return items;
  }
  return const [];
}

List<String> storedSessionSummaryMomentsFrom(Map<String, dynamic>? source) {
  if (source == null) return const [];
  final map = _sessionSummarySource(source);
  for (final key in const [
    'moments',
    'sharedMoments',
    'shared_moments',
    'sessionMoments',
    'session_moments',
  ]) {
    final items = storedSessionSummaryMoments(map[key]);
    if (items.isNotEmpty) return items;
  }
  return const [];
}

/// Reads stored summary fields. Returns null when [raw] is empty of usable data
/// and is not itself a stored payload map.
Map<String, dynamic>? sessionSummaryPayloadFromMap(Map<String, dynamic> raw) {
  if (raw.isEmpty) return null;
  final source = _sessionSummarySource(raw);
  final vocab = storedSessionSummaryVocabFrom(source);
  final moments = storedSessionSummaryMomentsFrom(source);
  final duration = storedSessionSummaryStat(
    _firstPresent(source, const [
      'duration',
      'durationLabel',
      'duration_label',
      'durationMinutes',
      'duration_minutes',
      'elapsed',
      'elapsedMinutes',
      'elapsed_minutes',
    ]),
  );
  final wordCount = storedSessionSummaryStat(
    _firstPresent(source, const [
      'wordsPracticed',
      'words_practiced',
      'wordCount',
      'word_count',
      'wordsCount',
      'words_count',
    ]),
  );
  final xp = storedSessionSummaryStat(
    _firstPresent(source, const [
      'xp',
      'xpEarned',
      'xp_earned',
      'xpAwarded',
      'xp_awarded',
    ]),
  );
  final achievementTitle = storedSessionSummaryLabel(
    _firstPresent(source, const [
      'achievementTitle',
      'achievement_title',
      'achievement',
      'badge',
    ]),
  );
  final achievementDetail = storedSessionSummaryLabel(
    _firstPresent(source, const [
      'achievementDetail',
      'achievement_detail',
      'achievementDescription',
      'achievement_description',
    ]),
  );

  return <String, dynamic>{
    if (duration != null) 'duration': duration,
    if (wordCount != null) 'wordCount': wordCount,
    if (xp != null) 'xp': xp,
    'vocab': vocab,
    'moments': moments,
    if (achievementTitle != null) 'achievementTitle': achievementTitle,
    if (achievementDetail != null) 'achievementDetail': achievementDetail,
  };
}

Future<Map<String, dynamic>?> _storedSessionPayloadFromPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  final stored = prefs.getString(_kPracticeSessionPayloadKey);
  if (stored == null || stored.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(stored);
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
  } catch (_) {
    return null;
  }
  return null;
}

/// Default loader: route payload, then stored session payload. No invented data.
Future<Map<String, dynamic>?> defaultSessionSummaryLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs != null && routeArgs.isNotEmpty) {
    return sessionSummaryPayloadFromMap(routeArgs) ??
        Map<String, dynamic>.from(routeArgs);
  }
  final stored = await _storedSessionPayloadFromPrefs();
  if (stored == null) return null;
  return sessionSummaryPayloadFromMap(stored) ?? stored;
}

class SessionSummaryScreen extends ConsumerStatefulWidget {
  const SessionSummaryScreen({
    super.key,
    this.summaryLoader = defaultSessionSummaryLoader,
  });

  final SessionSummaryLoader summaryLoader;

  @override
  ConsumerState<SessionSummaryScreen> createState() =>
      _SessionSummaryScreenState();
}

class _SessionSummaryScreenState extends ConsumerState<SessionSummaryScreen>
    with TickerProviderStateMixin {
  late final AnimationController _confettiController;
  late final AnimationController _heroFadeController;
  late final Animation<double> _heroFade;
  final _random = Random();

  bool _loading = true;
  bool _summaryAvailable = false;
  String? _duration;
  String? _wordCount;
  String? _xp;
  List<String> _vocabCovered = const [];
  List<String> _moments = const [];
  String? _achievementTitle;
  String? _achievementDetail;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _heroFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _heroFade = CurvedAnimation(
        parent: _heroFadeController, curve: Curves.easeOutCubic);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSummary());
  }

  Future<void> _loadSummary() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _summaryAvailable = false;
      _duration = null;
      _wordCount = null;
      _xp = null;
      _vocabCovered = const [];
      _moments = const [];
      _achievementTitle = null;
      _achievementDetail = null;
    });

    final route = ModalRoute.of(context)?.settings.arguments;
    Map<String, dynamic>? routeArgs;
    if (route is Map) {
      routeArgs = Map<String, dynamic>.from(route);
    }

    Map<String, dynamic>? payload;
    var loadFailed = false;
    try {
      payload = await widget.summaryLoader(routeArgs: routeArgs);
    } catch (_) {
      payload = null;
      loadFailed = true;
    }

    if (!mounted) return;
    final parsed =
        payload == null ? null : sessionSummaryPayloadFromMap(payload);
    if (loadFailed || parsed == null) {
      setState(() {
        _loading = false;
        _summaryAvailable = false;
      });
      return;
    }

    setState(() {
      _loading = false;
      _summaryAvailable = true;
      _duration = parsed['duration']?.toString();
      _wordCount = parsed['wordCount']?.toString();
      _xp = parsed['xp']?.toString();
      _vocabCovered = (parsed['vocab'] as List?)
              ?.map((item) => item.toString())
              .where((item) => item.trim().isNotEmpty)
              .toList(growable: false) ??
          const [];
      _moments = (parsed['moments'] as List?)
              ?.map((item) => item.toString())
              .where((item) => item.trim().isNotEmpty)
              .toList(growable: false) ??
          const [];
      _achievementTitle = storedSessionSummaryLabel(parsed['achievementTitle']);
      _achievementDetail =
          storedSessionSummaryLabel(parsed['achievementDetail']);
    });

    _confettiController.forward(from: 0);
    _heroFadeController.forward(from: 0);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _heroFadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return GriotScaffold(
      appBar: AppBar(title: const Text('Session summary')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : !_summaryAvailable
                ? _buildUnavailable(cs, l10n)
                : _buildSummary(cs),
      ),
    );
  }

  Widget _buildUnavailable(ColorScheme cs, AppLocalizations? l10n) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          const Spacer(),
          Icon(Icons.summarize_outlined,
              size: 48.sp, color: cs.onSurfaceVariant),
          SizedBox(height: 16.h),
          Text(
            l10n?.commonStateUnavailable ?? '',
            style: ModernGriotTypography.titleMedium(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          FilledButton.icon(
            onPressed: _loadSummary,
            icon: const Icon(Icons.refresh),
            label: Text(l10n?.lessonRetry ?? 'Retry'),
          ),
          SizedBox(height: 20.h),
          _buildFinishButton(),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildSummary(ColorScheme cs) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          SizedBox(height: 12.h),
          _buildCelebrationHero(cs),
          if (_hasStoredStats) ...[
            SizedBox(height: 24.h),
            _buildStatsBento(cs),
          ],
          if (_vocabCovered.isNotEmpty) ...[
            SizedBox(height: 24.h),
            _buildVocabCovered(cs),
          ],
          if (_moments.isNotEmpty) ...[
            SizedBox(height: 24.h),
            _buildSharedMoments(cs),
          ],
          if (_achievementTitle != null) ...[
            SizedBox(height: 24.h),
            _buildAchievementBadge(cs),
          ],
          SizedBox(height: 28.h),
          _buildFinishButton(),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  bool get _hasStoredStats =>
      _duration != null || _wordCount != null || _xp != null;

  Widget _buildFinishButton() {
    return SizedBox(
      width: double.infinity,
      child: GriotGradientButton(
        label: 'Finish & Exit',
        icon: Icons.check_circle_rounded,
        onPressed: () {
          VillageNavigation.finishPracticeFlowToHub(context);
        },
      ),
    );
  }

  Widget _buildCelebrationHero(ColorScheme cs) {
    return FadeTransition(
      opacity: _heroFade,
      child: SizedBox(
        height: 180.h,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _confettiController,
              builder: (context, _) {
                return CustomPaint(
                  size: Size(double.infinity, 180.h),
                  painter: _ConfettiPainter(
                    progress: _confettiController.value,
                    random: _random,
                    colors: [
                      cs.primary,
                      cs.primaryContainer,
                      cs.secondary,
                      cs.secondaryContainer,
                      ModernGriotColors.tertiaryContainer,
                    ],
                  ),
                );
              },
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64.r,
                  height: 64.r,
                  decoration: BoxDecoration(
                    gradient: ModernGriotGradients.signatureGradient,
                    shape: BoxShape.circle,
                    boxShadow: ModernGriotShadows.fab,
                  ),
                  child: Icon(Icons.celebration_rounded,
                      size: 32.sp, color: ModernGriotColors.onPrimary),
                ),
                SizedBox(height: 16.h),
                Text('Session Complete!',
                    style: ModernGriotTypography.headlineMedium(
                        context: context)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsBento(ColorScheme cs) {
    final cards = <Widget>[
      if (_duration != null)
        Expanded(
          child: GriotStatCard(
            icon: Icons.schedule_rounded,
            value: _duration!,
            label: 'Duration',
            iconColor: cs.primary,
          ),
        ),
      if (_wordCount != null)
        Expanded(
          child: GriotStatCard(
            icon: Icons.translate_rounded,
            value: _wordCount!,
            label: 'Words Practiced',
            iconColor: cs.secondary,
          ),
        ),
      if (_xp != null)
        Expanded(
          child: GriotStatCard(
            icon: Icons.bolt_rounded,
            value: _xp!,
            label: 'XP Earned',
            iconColor: ModernGriotColors.primaryContainer,
          ),
        ),
    ];

    return Row(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) SizedBox(width: 10.w),
          cards[i],
        ],
      ],
    );
  }

  Widget _buildVocabCovered(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Vocabulary Covered',
            style: ModernGriotTypography.titleMedium(context: context)),
        SizedBox(height: 12.h),
        GriotCard(
          surfaceLevel: 1,
          padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 14.r),
          child: Column(
            children: _vocabCovered.map((word) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Row(
                  children: [
                    Container(
                      width: 22.r,
                      height: 22.r,
                      decoration: BoxDecoration(
                        color: cs.secondary.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.check_rounded,
                          size: 14.sp, color: cs.secondary),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(word,
                          style: ModernGriotTypography.bodyMedium(
                              context: context)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSharedMoments(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Shared Moments',
            style: ModernGriotTypography.titleMedium(context: context)),
        SizedBox(height: 12.h),
        SizedBox(
          height: 110.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _moments.length,
            separatorBuilder: (_, __) => SizedBox(width: 10.w),
            itemBuilder: (_, i) {
              return Container(
                width: 140.w,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: ModernGriotRadius.borderXl,
                  boxShadow: ModernGriotShadows.sm,
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(Icons.photo_camera_rounded,
                          size: 28.sp,
                          color: cs.onSurfaceVariant.withAlpha(60)),
                    ),
                    Positioned(
                      left: 8.w,
                      bottom: 8.h,
                      right: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 6.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: cs.inverseSurface.withAlpha(180),
                          borderRadius: ModernGriotRadius.borderPill,
                        ),
                        child: Text(_moments[i],
                            style: TextStyle(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w600,
                                color: cs.onInverseSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementBadge(ColorScheme cs) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ModernGriotColors.primaryContainer.withAlpha(40),
            ModernGriotColors.secondaryContainer.withAlpha(30),
          ],
        ),
        borderRadius: ModernGriotRadius.borderXl,
        border: Border.all(
            color: ModernGriotColors.primaryContainer.withAlpha(80)),
      ),
      child: Row(
        children: [
          Container(
            width: 52.r,
            height: 52.r,
            decoration: BoxDecoration(
              gradient: ModernGriotGradients.signatureGradient,
              borderRadius: ModernGriotRadius.borderLg,
              boxShadow: ModernGriotShadows.fab,
            ),
            child: Icon(Icons.workspace_premium_rounded,
                size: 28.sp, color: ModernGriotColors.onPrimary),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_achievementTitle!,
                    style: ModernGriotTypography.titleMedium(
                        context: context)),
                if (_achievementDetail != null) ...[
                  SizedBox(height: 2.h),
                  Text(_achievementDetail!,
                      style: ModernGriotTypography.bodySmall(
                          context: context)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.random,
    required this.colors,
  });

  final double progress;
  final Random random;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress >= 1.0) return;

    final particleCount = 30;
    final rng = Random(42);

    for (int i = 0; i < particleCount; i++) {
      final x = rng.nextDouble() * size.width;
      final startY = -10.0;
      final endY = size.height + 20;
      final yOffset = rng.nextDouble() * 0.3;
      final currentY =
          startY + (endY - startY) * ((progress + yOffset).clamp(0.0, 1.0));
      final drift = sin(progress * pi * 3 + i) * 15;

      final paint = Paint()
        ..color = colors[i % colors.length]
            .withAlpha((200 * (1.0 - progress)).round())
        ..style = PaintingStyle.fill;

      final rectWidth = 4.0 + rng.nextDouble() * 4;
      final rectHeight = 6.0 + rng.nextDouble() * 6;

      canvas.save();
      canvas.translate(x + drift, currentY);
      canvas.rotate(progress * pi * 2 * (rng.nextBool() ? 1 : -1));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: rectWidth, height: rectHeight),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) =>
      progress != old.progress;
}
