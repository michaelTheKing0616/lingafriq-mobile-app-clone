import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/games/gamekit/game_session.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';

import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kMatchingPairsReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Matching Pairs may play. Other reviewed packs are ignored.
const Set<String> kMatchingPairsItemKinds = {
  'matching_pairs',
  'matching-pairs',
  'matchingpairs',
  'matching_pair',
  'matching-pair',
  'matching_pairs_item',
  'matching-pairs-item',
  'matching_pairs_pair',
  'matching-pairs-pair',
};

/// Asset folders that may hold reviewed Matching Pairs packs.
const List<String> kMatchingPairsReviewedAssetFolders = [
  'assets/data/matching_pairs',
  'assets/data/matching-pairs',
  'assets/data/matchingpairs',
];

/// Language codes scanned when the learner language is unknown.
const List<String> kMatchingPairsKnownLanguageCodes = [
  'yo',
  'yoruba',
  'ha',
  'hausa',
  'ig',
  'igbo',
  'sw',
  'swahili',
  'zu',
  'zulu',
  'xh',
  'xhosa',
  'pcm',
  'pidgin',
  'am',
  'amharic',
  'tw',
  'twi',
  'wo',
  'wolof',
  'af',
  'afrikaans',
];

/// One reviewed Matching Pairs row. Target and gloss come from stored data.
class MatchingPairsReviewedPair {
  const MatchingPairsReviewedPair({
    required this.id,
    required this.target,
    required this.gloss,
    this.language,
    this.glossLanguage,
  });

  final String id;
  final String target;
  final String gloss;
  final String? language;
  final String? glossLanguage;
}

/// Maps a Play language slug or name to pack file codes.
List<String> matchingPairsAssetCodes(String language) {
  final normalized = language.trim().toLowerCase();
  const aliases = <String, List<String>>{
    'yoruba': ['yo', 'yoruba'],
    'yo': ['yo', 'yoruba'],
    'hausa': ['ha', 'hausa'],
    'ha': ['ha', 'hausa'],
    'igbo': ['ig', 'igbo'],
    'ig': ['ig', 'igbo'],
    'swahili': ['sw', 'swahili'],
    'sw': ['sw', 'swahili'],
    'zulu': ['zu', 'zulu', 'isizulu'],
    'isizulu': ['zu', 'zulu', 'isizulu'],
    'zu': ['zu', 'zulu', 'isizulu'],
    'xhosa': ['xh', 'xhosa', 'isixhosa'],
    'isixhosa': ['xh', 'xhosa', 'isixhosa'],
    'xh': ['xh', 'xhosa', 'isixhosa'],
    'pidgin': ['pcm', 'pidgin'],
    'pcm': ['pcm', 'pidgin'],
    'amharic': ['am', 'amharic'],
    'am': ['am', 'amharic'],
    'twi': ['tw', 'twi', 'akan'],
    'akan': ['tw', 'twi', 'akan'],
    'tw': ['tw', 'twi', 'akan'],
    'wolof': ['wo', 'wolof'],
    'wo': ['wo', 'wolof'],
    'afrikaans': ['af', 'afrikaans'],
    'af': ['af', 'afrikaans'],
  };
  return aliases[normalized] ?? [normalized];
}

/// Parses reviewed Matching Pairs rows. Unreviewed rows are skipped.
///
/// Does not invent words, translations, scores, or accuracy percents.
List<MatchingPairsReviewedPair> parseMatchingPairsReviewedPairsFromJson(
  String raw, {
  String? language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language?.trim().toLowerCase();
  final codes = wanted == null || wanted.isEmpty
      ? const <String>{}
      : matchingPairsAssetCodes(wanted).toSet();
  if (wanted != null &&
      wanted.isNotEmpty &&
      !_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final packLanguage = _firstNonEmpty([
    decoded['language'],
    decoded['lang'],
  ]);
  final packGlossLanguage = _firstNonEmpty([
    decoded['gloss_language'],
    decoded['glossLanguage'],
    decoded['translation_language'],
  ]);

  final pairs = <MatchingPairsReviewedPair>[];
  for (final row in _collectRows(decoded)) {
    final pair = _pairFromReviewedRow(
      row,
      wanted: wanted,
      codes: codes,
      packLanguage: packLanguage,
      packGlossLanguage: packGlossLanguage,
    );
    if (pair != null) pairs.add(pair);
  }
  return pairs;
}

bool _packLanguageMatches(
  Map<String, dynamic> decoded, {
  required String wanted,
  required Set<String> codes,
}) {
  final packLanguage = (decoded['language'] as String?)?.trim().toLowerCase();
  if (packLanguage == null || packLanguage.isEmpty) return true;
  return packLanguage == wanted || codes.contains(packLanguage);
}

List<Map<String, dynamic>> _collectRows(Map<String, dynamic> decoded) {
  final rows = <Map<String, dynamic>>[];
  void collect(Object? value) {
    if (value is List) {
      for (final entry in value) {
        if (entry is Map<String, dynamic>) rows.add(entry);
      }
    }
  }

  collect(decoded['items']);
  collect(decoded['pairs']);
  collect(decoded['rounds']);
  collect(decoded['matching_pairs']);
  return rows;
}

MatchingPairsReviewedPair? _pairFromReviewedRow(
  Map<String, dynamic> row, {
  required String? wanted,
  required Set<String> codes,
  required String? packLanguage,
  required String? packGlossLanguage,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind =
      (row['kind'] as String? ??
              row['type'] as String? ??
              row['game'] as String? ??
              '')
          .trim()
          .toLowerCase()
          .replaceAll(' ', '_');
  if (kind.isNotEmpty && !kMatchingPairsItemKinds.contains(kind)) {
    return null;
  }

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (wanted != null &&
      wanted.isNotEmpty &&
      rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _pairFromFields(
    row,
    fallbackId: '${row['id'] ?? 'matching_pairs'}',
    packLanguage: packLanguage,
    packGlossLanguage: packGlossLanguage,
  );
}

MatchingPairsReviewedPair? _pairFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
  required String? packLanguage,
  required String? packGlossLanguage,
}) {
  final target = _firstNonEmpty([
    row['target'],
    row['target_text'],
    row['targetText'],
    row['word'],
    row['text'],
    row['lemma'],
    row['left'],
  ]);
  if (target == null) return null;

  final gloss = _firstNonEmpty([
    row['gloss'],
    row['translation'],
    row['english_meaning'],
    row['meaning'],
    row['right'],
  ]);
  if (gloss == null) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return MatchingPairsReviewedPair(
    id: id,
    target: target,
    gloss: gloss,
    language: _firstNonEmpty([row['language'], packLanguage]),
    glossLanguage: _firstNonEmpty([
      row['gloss_language'],
      row['glossLanguage'],
      packGlossLanguage,
    ]),
  );
}

bool _hasReviewedMarker(Map<String, dynamic> row) {
  final candidates = [
    row['label'],
    row['review'],
    row['review_status'],
    row['verification_status'],
    row['status'],
  ];
  for (final candidate in candidates) {
    if (candidate is String &&
        kMatchingPairsReviewedMarkers.contains(
          candidate.trim().toLowerCase(),
        )) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kMatchingPairsReviewedMarkers.contains(
            nested.trim().toLowerCase(),
          )) {
        return true;
      }
    }
  }
  return row['native_reviewed'] == true ||
      row['expert_reviewed'] == true ||
      row['human_reviewed'] == true;
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

/// Loads reviewed Matching Pairs packs already in the asset bundle.
///
/// Missing packs return an empty list. Hardcoded village pairs, unreviewed
/// bundled words, fallback lists, invented scores, and invented accuracy
/// percents are not read.
Future<List<MatchingPairsReviewedPair>> loadMatchingPairsReviewedPairs(
  String? language,
) async {
  final pairs = <MatchingPairsReviewedPair>[];
  final codes = (language == null || language.trim().isEmpty)
      ? kMatchingPairsKnownLanguageCodes
      : matchingPairsAssetCodes(language);
  final seen = <String>{};
  for (final folder in kMatchingPairsReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        for (final pair in parseMatchingPairsReviewedPairsFromJson(
          raw,
          language: language,
        )) {
          if (seen.add(pair.id)) pairs.add(pair);
        }
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return pairs;
}

enum _MatchingPairsStatus { loading, empty, unavailable, ready }

/// Matching Pairs (F-110 / P-180).
///
/// Live play uses expert-reviewed Matching Pairs packs only, each with
/// stored pairs. Hardcoded village lists, invented point scores, and
/// invented multiplayer sessions are not shown. This route stays a solo
/// matching board; Memory Map remains the flip-card game.
class MatchingPairsScreen extends ConsumerStatefulWidget {
  const MatchingPairsScreen({
    super.key,
    this.language,
    this.reviewedPairsResolver,
  });

  final String? language;
  final Future<List<MatchingPairsReviewedPair>> Function(String? language)?
  reviewedPairsResolver;

  static const Key emptyKey = ValueKey<String>('matching-pairs-empty');
  static const Key unavailableKey = ValueKey<String>(
    'matching-pairs-unavailable',
  );
  static const Key loadingKey = ValueKey<String>('matching-pairs-loading');
  static const Key checkKey = ValueKey<String>('matching-pairs-check');

  @override
  ConsumerState<MatchingPairsScreen> createState() =>
      _MatchingPairsScreenState();
}

class _MatchingPairsScreenState extends ConsumerState<MatchingPairsScreen> {
  int _secondsElapsed = 0;
  String? _selectedLeftId;
  String? _selectedRightId;
  final Set<String> _matchedIds = {};
  List<MatchingPairsReviewedPair> _pairs = [];
  List<MatchingPairsReviewedPair> _rightOrder = [];
  _MatchingPairsStatus _status = _MatchingPairsStatus.loading;
  DateTime? _roundStartedAt;
  bool _timerRunning = false;
  bool _roundFinished = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRound());
  }

  String? _resolvedLanguage() {
    final explicit = widget.language?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    return null;
  }

  Future<void> _loadRound() async {
    _timerRunning = false;
    _roundFinished = false;
    _secondsElapsed = 0;
    _selectedLeftId = null;
    _selectedRightId = null;
    _matchedIds.clear();
    _pairs = [];
    _rightOrder = [];
    _status = _MatchingPairsStatus.loading;
    if (mounted) setState(() {});

    try {
      final language = _resolvedLanguage();
      final resolver = widget.reviewedPairsResolver;
      final reviewed = resolver != null
          ? await resolver(language)
          : await loadMatchingPairsReviewedPairs(language);
      if (!mounted) return;
      final playable = reviewed
          .where(
            (pair) =>
                pair.target.trim().isNotEmpty && pair.gloss.trim().isNotEmpty,
          )
          .toList();
      if (playable.isEmpty) {
        setState(() {
          _status = _MatchingPairsStatus.empty;
          _pairs = [];
          _rightOrder = [];
        });
        return;
      }
      final rightOrder = List<MatchingPairsReviewedPair>.from(playable)
        ..shuffle(Random());
      setState(() {
        _pairs = playable;
        _rightOrder = rightOrder;
        _status = _MatchingPairsStatus.ready;
        _roundStartedAt = DateTime.now();
      });
      _startTimer();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _MatchingPairsStatus.unavailable;
        _pairs = [];
        _rightOrder = [];
      });
    }
  }

  void _startTimer() {
    if (_timerRunning) return;
    _timerRunning = true;
    Future.doWhile(() async {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted || !_timerRunning) return false;
      if (_status != _MatchingPairsStatus.ready) return false;
      setState(() => _secondsElapsed++);
      return _matchedIds.length < _pairs.length;
    });
  }

  String get _timerText {
    final m = (_secondsElapsed ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _selectLeft(String id) {
    if (_matchedIds.contains(id)) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedLeftId = id);
    _checkPair();
  }

  void _selectRight(String id) {
    if (_matchedIds.contains(id)) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedRightId = id);
    _checkPair();
  }

  void _checkPair() {
    if (_selectedLeftId != null &&
        _selectedRightId != null &&
        _selectedLeftId == _selectedRightId) {
      HapticFeedback.mediumImpact();
      setState(() {
        _matchedIds.add(_selectedLeftId!);
        _selectedLeftId = null;
        _selectedRightId = null;
      });
      _finishIfComplete();
    }
  }

  void _confirmPair() {
    if (_selectedLeftId == null || _selectedRightId == null) return;
    if (_selectedLeftId == _selectedRightId) {
      HapticFeedback.heavyImpact();
      setState(() {
        _matchedIds.add(_selectedLeftId!);
        _selectedLeftId = null;
        _selectedRightId = null;
      });
      _finishIfComplete();
    } else {
      HapticFeedback.lightImpact();
      setState(() {
        _selectedLeftId = null;
        _selectedRightId = null;
      });
    }
  }

  Future<void> _finishIfComplete() async {
    if (_roundFinished) return;
    if (_pairs.isEmpty || _matchedIds.length < _pairs.length) return;
    _roundFinished = true;
    _timerRunning = false;
    if (!mounted) return;
    final started = _roundStartedAt ?? DateTime.now();
    final language = _resolvedLanguage() ?? _pairs.first.language ?? '';
    final payload = GameMasteryResultsPayload(
      session: GameSession(
        sessionId: 'matching_pairs_${started.millisecondsSinceEpoch}',
        userId: 'local',
        gameId: 'matching_pairs',
        language: language,
        startTime: started,
        metadata: const {'practice_not_scored': true},
      ),
      skillDeltas: const [],
      practiceNotScored: true,
    );
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameMasteryResultsScreen(payload: payload),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = l10nOf(context);

    return GriotScaffold(
      body: Stack(
        children: [
          _decorativeBlobs(cs),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(cs, l10n.hubHPlayGameMatchingPairs),
                SizedBox(height: 16.h),
                Expanded(child: _buildBody(cs)),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _status == _MatchingPairsStatus.ready
          ? _buildCheckFab(cs)
          : null,
    );
  }

  Widget _buildBody(ColorScheme cs) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _MatchingPairsStatus.loading:
        return Center(
          key: MatchingPairsScreen.loadingKey,
          child: CircularProgressIndicator(color: cs.primary),
        );
      case _MatchingPairsStatus.empty:
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: LingEmptyState(
              key: MatchingPairsScreen.emptyKey,
              title: l10n.liarLiar089UnderReview,
              whatHappened: l10n.liarLiar089UnderReview,
              why: l10n.commonStateUnavailable,
              whatToDo: l10n.liarLiar089UnderReview,
              actionLabel: l10n.liarLiar089Retry,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadRound,
            ),
          ),
        );
      case _MatchingPairsStatus.unavailable:
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: LingErrorState(
              key: MatchingPairsScreen.unavailableKey,
              whatHappened: l10n.commonStateUnavailable,
              why: l10n.commonStateUnavailable,
              whatToDo: l10n.commonStateUnavailable,
              actionLabel: l10n.lessonRetry,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadRound,
            ),
          ),
        );
      case _MatchingPairsStatus.ready:
        return _buildGrid(cs);
    }
  }

  Widget _buildTopBar(ColorScheme cs, String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 24.sp,
              color: cs.onSurface,
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            title,
            style: ModernGriotTypography.titleMedium(context: context),
          ),
          const Spacer(),
          if (_status == _MatchingPairsStatus.ready)
            GriotBadgePill(
              label: _timerText,
              icon: Icons.timer_outlined,
            ),
        ],
      ),
    );
  }

  Widget _buildGrid(ColorScheme cs) {
    final leftHeader = _pairs
        .map((pair) => pair.language)
        .whereType<String>()
        .map((value) => value.trim())
        .firstWhere((value) => value.isNotEmpty, orElse: () => '');
    final rightHeader = _pairs
        .map((pair) => pair.glossLanguage)
        .whereType<String>()
        .map((value) => value.trim())
        .firstWhere((value) => value.isNotEmpty, orElse: () => '');

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (leftHeader.isNotEmpty)
                    Text(
                      leftHeader,
                      style: ModernGriotTypography.labelMedium(
                        context: context,
                        color: cs.primary,
                      ),
                    ),
                  if (leftHeader.isNotEmpty) SizedBox(height: 8.h),
                  ..._pairs.map(
                    (pair) => _tile(pair.id, pair.target, true, cs),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (rightHeader.isNotEmpty)
                    Text(
                      rightHeader,
                      style: ModernGriotTypography.labelMedium(
                        context: context,
                        color: cs.secondary,
                      ),
                    ),
                  if (rightHeader.isNotEmpty) SizedBox(height: 8.h),
                  ..._rightOrder.map(
                    (pair) => _tile(pair.id, pair.gloss, false, cs),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(String id, String text, bool isLeft, ColorScheme cs) {
    final matched = _matchedIds.contains(id);
    final selected = isLeft ? _selectedLeftId == id : _selectedRightId == id;

    Color bg;
    Color borderColor;
    double opacity;
    if (matched) {
      bg = ModernGriotColors.secondaryContainer.withAlpha(150);
      borderColor = cs.secondary;
      opacity = 0.6;
    } else if (selected) {
      bg = cs.surfaceContainerLowest;
      borderColor = cs.primary;
      opacity = 1.0;
    } else {
      bg = cs.surfaceContainerLowest;
      borderColor = Colors.transparent;
      opacity = 1.0;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: GestureDetector(
        onTap: () => isLeft ? _selectLeft(id) : _selectRight(id),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: opacity,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: ModernGriotRadius.borderXl,
              border: Border.all(color: borderColor, width: 2),
              boxShadow: ModernGriotShadows.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: ModernGriotTypography.titleSmall(context: context),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (matched)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18.sp,
                    color: cs.secondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckFab(ColorScheme cs) {
    final enabled = _selectedLeftId != null && _selectedRightId != null;
    return FloatingActionButton.large(
      key: MatchingPairsScreen.checkKey,
      onPressed: enabled ? _confirmPair : null,
      backgroundColor: enabled ? cs.secondary : cs.surfaceContainerHighest,
      elevation: 0,
      shape: const CircleBorder(),
      child: Icon(
        Icons.check_rounded,
        size: 32.sp,
        color: enabled ? cs.onSecondary : cs.onSurfaceVariant,
      ),
    );
  }

  Widget _decorativeBlobs(ColorScheme cs) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              left: -40.w,
              top: 120.h,
              child: _blur(80.r, cs.primaryContainer.withAlpha(40)),
            ),
            Positioned(
              right: -30.w,
              bottom: 180.h,
              child: _blur(70.r, cs.secondaryContainer.withAlpha(35)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blur(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
