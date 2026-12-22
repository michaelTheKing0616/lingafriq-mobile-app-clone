import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';

/// Review markers that count as expert-reviewed elder content.
const Set<String> kElderHutReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Elder Hut may show. Other reviewed packs are ignored.
const Set<String> kElderHutItemKinds = {
  'elder',
  'elder_hut',
  'elder-hut',
  'elderhut',
  'elder_counsel',
  'elder-counsel',
  'elder_proverb',
  'elder-proverb',
  'proverb_of_the_day',
  'proverb-of-the-day',
  'cultural_qa',
  'cultural-qa',
};

/// Asset folders that may hold reviewed Elder Hut packs.
const List<String> kElderHutReviewedAssetFolders = [
  'assets/data/elder_hut',
  'assets/data/elder-hut',
  'assets/data/elderhut',
  'assets/data/elders',
];

/// Language codes scanned when the learner language is unknown.
const List<String> kElderHutKnownLanguageCodes = [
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

/// One stored dialogue turn. Speaker and text come from stored data.
class ElderHutDialogueTurn {
  const ElderHutDialogueTurn({
    required this.speaker,
    required this.text,
    this.isElder = false,
  });

  final String speaker;
  final String text;
  final bool isElder;
}

/// One reviewed proverb or counsel row. Gloss and attribution stay stored.
class ElderHutReviewedItem {
  const ElderHutReviewedItem({
    required this.id,
    required this.text,
    this.gloss,
    this.attribution,
    this.elderName,
    this.language,
  });

  final String id;
  final String text;
  final String? gloss;
  final String? attribution;
  final String? elderName;
  final String? language;
}

/// Reviewed pack rows plus optional live session fields from stored data.
class ElderHutReviewedContent {
  const ElderHutReviewedContent({
    this.items = const [],
    this.dialogue = const [],
    this.elderName,
    this.eldersConsulted,
    this.proverbsLearned,
    this.dayStreak,
  });

  final List<ElderHutReviewedItem> items;
  final List<ElderHutDialogueTurn> dialogue;
  final String? elderName;
  final int? eldersConsulted;
  final int? proverbsLearned;
  final int? dayStreak;

  bool get hasContent =>
      items.isNotEmpty ||
      dialogue.isNotEmpty ||
      (elderName != null && elderName!.trim().isNotEmpty);
}

/// Loads reviewed Elder Hut content or a live session payload.
typedef ElderHutContentLoader = Future<ElderHutReviewedContent> Function({
  String? language,
  Map<String, dynamic>? routeArgs,
});

/// Maps a Play language slug or name to pack file codes.
List<String> elderHutAssetCodes(String language) {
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

/// Parses reviewed Elder Hut rows. Unreviewed rows are skipped.
///
/// Does not invent elders, proverbs, glosses, dialogue, or consultation counts.
ElderHutReviewedContent parseElderHutReviewedContentFromJson(
  String raw, {
  String? language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map) {
    return const ElderHutReviewedContent();
  }
  return parseElderHutReviewedContentFromMap(
    Map<String, dynamic>.from(decoded),
    language: language,
    requireReviewedMarker: true,
  );
}

/// Reads reviewed pack rows or a live session payload.
///
/// Village feed posts and voice-message lists are ignored.
ElderHutReviewedContent parseElderHutReviewedContentFromMap(
  Map<String, dynamic> raw, {
  String? language,
  bool requireReviewedMarker = false,
}) {
  if (_looksLikeVillageFeedOrVoiceMessages(raw)) {
    return const ElderHutReviewedContent();
  }

  final nested = raw['elderHut'] ??
      raw['elder_hut'] ??
      raw['session'] ??
      raw['payload'] ??
      raw['data'];
  final source = nested is Map
      ? Map<String, dynamic>.from(nested)
      : Map<String, dynamic>.from(raw);

  if (_looksLikeVillageFeedOrVoiceMessages(source)) {
    return const ElderHutReviewedContent();
  }

  final wanted = language?.trim().toLowerCase();
  final codes = wanted == null || wanted.isEmpty
      ? const <String>{}
      : elderHutAssetCodes(wanted).toSet();
  if (wanted != null &&
      wanted.isNotEmpty &&
      !_packLanguageMatches(source, wanted: wanted, codes: codes) &&
      !_packLanguageMatches(raw, wanted: wanted, codes: codes)) {
    return const ElderHutReviewedContent();
  }

  final packLanguage = _firstNonEmpty([
    source['language'],
    source['lang'],
    raw['language'],
    raw['lang'],
  ]);

  final items = <ElderHutReviewedItem>[];
  final seen = <String>{};
  for (final row in _collectItemRows(source, raw)) {
    final item = _itemFromRow(
      row,
      wanted: wanted,
      codes: codes,
      packLanguage: packLanguage,
      requireReviewedMarker: requireReviewedMarker,
    );
    if (item != null && seen.add(item.id)) items.add(item);
  }

  final dialogue = _dialogueFrom(
    source['dialogue'] ??
        source['turns'] ??
        source['counsel'] ??
        raw['dialogue'] ??
        raw['turns'],
    requireReviewedMarker: requireReviewedMarker,
  );

  final elderName = _firstNonEmpty([
    source['elderName'],
    source['elder_name'],
    source['mentorName'],
    source['mentor_name'],
    _nestedName(source['elder']),
    _nestedName(source['mentor']),
    raw['elderName'],
    raw['elder_name'],
  ]);

  return ElderHutReviewedContent(
    items: items,
    dialogue: dialogue,
    elderName: elderName,
    eldersConsulted: _optionalCount(
      source['eldersConsulted'] ??
          source['elders_consulted'] ??
          raw['eldersConsulted'] ??
          raw['elders_consulted'],
    ),
    proverbsLearned: _optionalCount(
      source['proverbsLearned'] ??
          source['proverbs_learned'] ??
          raw['proverbsLearned'] ??
          raw['proverbs_learned'],
    ),
    dayStreak: _optionalCount(
      source['dayStreak'] ??
          source['day_streak'] ??
          raw['dayStreak'] ??
          raw['day_streak'],
    ),
  );
}

bool _looksLikeVillageFeedOrVoiceMessages(Map<String, dynamic> raw) {
  final hasFeed = raw['posts'] is List || raw['feed'] is List;
  final hasVoice = raw['voiceMessages'] is List || raw['voice_messages'] is List;
  final hasElderRows = raw['items'] is List ||
      raw['proverbs'] is List ||
      raw['counsel'] is List ||
      raw['dialogue'] is List ||
      raw['turns'] is List ||
      raw['elderHut'] is Map ||
      raw['elder_hut'] is Map ||
      raw['session'] is Map;
  return (hasFeed || hasVoice) && !hasElderRows;
}

bool _packLanguageMatches(
  Map<String, dynamic> decoded, {
  required String wanted,
  required Set<String> codes,
}) {
  final packLanguage = (decoded['language'] as String?)?.trim().toLowerCase() ??
      (decoded['lang'] as String?)?.trim().toLowerCase();
  if (packLanguage == null || packLanguage.isEmpty) return true;
  return packLanguage == wanted || codes.contains(packLanguage);
}

List<Map<String, dynamic>> _collectItemRows(
  Map<String, dynamic> source,
  Map<String, dynamic> raw,
) {
  final rows = <Map<String, dynamic>>[];
  void collect(Object? value) {
    if (value is List) {
      for (final entry in value) {
        if (entry is Map) rows.add(Map<String, dynamic>.from(entry));
      }
    } else if (value is Map) {
      rows.add(Map<String, dynamic>.from(value));
    }
  }

  collect(source['items']);
  collect(source['proverbs']);
  collect(source['counsel']);
  collect(source['proverb']);
  collect(raw['items']);
  collect(raw['proverbs']);
  collect(raw['proverb']);
  return rows;
}

ElderHutReviewedItem? _itemFromRow(
  Map<String, dynamic> row, {
  required String? wanted,
  required Set<String> codes,
  required String? packLanguage,
  required bool requireReviewedMarker,
}) {
  if (requireReviewedMarker && !_hasReviewedMarker(row)) return null;
  if (!requireReviewedMarker &&
      _hasReviewField(row) &&
      !_hasReviewedMarker(row)) {
    return null;
  }

  final kind = (row['kind'] as String? ??
          row['type'] as String? ??
          row['game'] as String? ??
          '')
      .trim()
      .toLowerCase()
      .replaceAll(' ', '_');
  if (kind.isNotEmpty && !kElderHutItemKinds.contains(kind)) {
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

  final text = _firstNonEmpty([
    row['text'],
    row['proverb'],
    row['original'],
    row['target'],
    row['counsel'],
    row['body'],
  ]);
  if (text == null) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : text);

  return ElderHutReviewedItem(
    id: id,
    text: text,
    gloss: _firstNonEmpty([
      row['gloss'],
      row['translation'],
      row['english'],
      row['english_meaning'],
      row['meaning'],
    ]),
    attribution: _firstNonEmpty([
      row['attribution'],
      row['source'],
      row['credit'],
    ]),
    elderName: _firstNonEmpty([
      row['elderName'],
      row['elder_name'],
      row['speaker'],
      _nestedName(row['elder']),
    ]),
    language: _firstNonEmpty([row['language'], packLanguage]),
  );
}

List<ElderHutDialogueTurn> _dialogueFrom(
  Object? raw, {
  required bool requireReviewedMarker,
}) {
  if (raw is! List) return const [];
  final turns = <ElderHutDialogueTurn>[];
  for (final entry in raw) {
    if (entry is! Map) continue;
    final row = Map<String, dynamic>.from(entry);
    if (requireReviewedMarker && !_hasReviewedMarker(row)) continue;
    if (!requireReviewedMarker &&
        _hasReviewField(row) &&
        !_hasReviewedMarker(row)) {
      continue;
    }
    final speaker = _firstNonEmpty([
      row['speaker'],
      row['name'],
      row['author'],
      _nestedName(row['elder']),
    ]);
    final text = _firstNonEmpty([
      row['text'],
      row['body'],
      row['message'],
      row['content'],
    ]);
    if (speaker == null || text == null) continue;
    turns.add(
      ElderHutDialogueTurn(
        speaker: speaker,
        text: text,
        isElder: row['isElder'] == true ||
            row['is_elder'] == true ||
            row['role'] == 'elder',
      ),
    );
  }
  return turns;
}

bool _hasReviewField(Map<String, dynamic> row) {
  return row.containsKey('label') ||
      row.containsKey('review') ||
      row.containsKey('review_status') ||
      row.containsKey('verification_status') ||
      row.containsKey('status') ||
      row.containsKey('native_reviewed') ||
      row.containsKey('expert_reviewed') ||
      row.containsKey('human_reviewed');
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
        kElderHutReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kElderHutReviewedMarkers.contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return row['native_reviewed'] == true ||
      row['expert_reviewed'] == true ||
      row['human_reviewed'] == true;
}

String? _nestedName(Object? value) {
  if (value is String) return _firstNonEmpty([value]);
  if (value is Map) {
    return _firstNonEmpty([
      value['name'],
      value['display_name'],
      value['displayName'],
    ]);
  }
  return null;
}

int? _optionalCount(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

/// Loads reviewed Elder Hut packs already in the asset bundle.
///
/// Missing packs return empty content. Hardcoded proverbs, invented dialogue,
/// village feed posts, and GET /api/villages/{lang}/voice-messages are not read.
Future<ElderHutReviewedContent> loadElderHutReviewedContent({
  String? language,
}) async {
  final items = <ElderHutReviewedItem>[];
  ElderHutReviewedContent merged = const ElderHutReviewedContent();
  final codes = (language == null || language.trim().isEmpty)
      ? kElderHutKnownLanguageCodes
      : elderHutAssetCodes(language);
  final seen = <String>{};

  Set<String> bundled = const <String>{};
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    bundled = manifest.listAssets().toSet();
  } catch (_) {
    bundled = const <String>{};
  }

  Future<void> readPath(String path) async {
    if (!bundled.contains(path)) return;
    try {
      final raw = await rootBundle.loadString(path);
      final parsed = parseElderHutReviewedContentFromJson(
        raw,
        language: language,
      );
      for (final item in parsed.items) {
        if (seen.add(item.id)) items.add(item);
      }
      merged = ElderHutReviewedContent(
        items: items,
        dialogue: merged.dialogue.isNotEmpty ? merged.dialogue : parsed.dialogue,
        elderName: merged.elderName ?? parsed.elderName,
        eldersConsulted: merged.eldersConsulted ?? parsed.eldersConsulted,
        proverbsLearned: merged.proverbsLearned ?? parsed.proverbsLearned,
        dayStreak: merged.dayStreak ?? parsed.dayStreak,
      );
    } catch (_) {
      // A missing or unreadable pack is not learner content.
    }
  }

  for (final folder in kElderHutReviewedAssetFolders) {
    await readPath('$folder.json');
    for (final code in codes) {
      await readPath('$folder/$code.json');
    }
  }

  return ElderHutReviewedContent(
    items: items,
    dialogue: merged.dialogue,
    elderName: merged.elderName,
    eldersConsulted: merged.eldersConsulted,
    proverbsLearned: merged.proverbsLearned,
    dayStreak: merged.dayStreak,
  );
}

/// Default loader: route session payload, then reviewed packs in the repo.
///
/// Does not call village feed or voice-message routes.
Future<ElderHutReviewedContent> defaultElderHutContentLoader({
  String? language,
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs != null) {
    final fromRoute = parseElderHutReviewedContentFromMap(
      routeArgs,
      language: language,
    );
    if (fromRoute.hasContent) return fromRoute;
  }
  return loadElderHutReviewedContent(language: language);
}

enum _ElderHutStatus { loading, empty, unavailable, ready }

/// Elder Hut (F-107 / P-177).
///
/// Live counsel uses expert-reviewed elder packs or a real session payload.
/// Hardcoded proverbs, invented dialogue, consultation counts, and Ask /
/// Explain / Practice actions that imply a live elder session are not shown.
class ElderHutScreen extends ConsumerStatefulWidget {
  const ElderHutScreen({
    super.key,
    this.language,
    this.contentLoader,
  });

  final String? language;
  final ElderHutContentLoader? contentLoader;

  static const Key emptyKey = ValueKey<String>('elder-hut-empty');
  static const Key unavailableKey = ValueKey<String>('elder-hut-unavailable');
  static const Key loadingKey = ValueKey<String>('elder-hut-loading');

  @override
  ConsumerState<ElderHutScreen> createState() => _ElderHutScreenState();
}

class _ElderHutScreenState extends ConsumerState<ElderHutScreen> {
  _ElderHutStatus _status = _ElderHutStatus.loading;
  ElderHutReviewedContent _content = const ElderHutReviewedContent();
  int _selectedItem = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadContent());
  }

  String? _resolvedLanguage() {
    final explicit = widget.language?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    return null;
  }

  Map<String, dynamic>? _routeArgs() {
    final route = ModalRoute.of(context)?.settings.arguments;
    if (route is Map) return Map<String, dynamic>.from(route);
    return null;
  }

  Future<void> _loadContent() async {
    _selectedItem = 0;
    _content = const ElderHutReviewedContent();
    _status = _ElderHutStatus.loading;
    if (mounted) setState(() {});

    try {
      final language = _resolvedLanguage();
      final loader = widget.contentLoader ?? defaultElderHutContentLoader;
      final loaded = await loader(
        language: language,
        routeArgs: _routeArgs(),
      );
      if (!mounted) return;
      if (!loaded.hasContent) {
        setState(() {
          _status = _ElderHutStatus.empty;
          _content = const ElderHutReviewedContent();
        });
        return;
      }
      setState(() {
        _content = loaded;
        _status = _ElderHutStatus.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = _ElderHutStatus.unavailable;
        _content = const ElderHutReviewedContent();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return GriotScaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, l10n.hubHVillageElderHut),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _ElderHutStatus.loading:
        return Center(
          key: ElderHutScreen.loadingKey,
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        );
      case _ElderHutStatus.empty:
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: LingEmptyState(
              key: ElderHutScreen.emptyKey,
              title: l10n.liarLiar089UnderReview,
              whatHappened: l10n.liarLiar089UnderReview,
              why: l10n.content_not_available_yet,
              whatToDo: l10n.liarLiar089UnderReview,
              actionLabel: l10n.liarLiar089Retry,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadContent,
            ),
          ),
        );
      case _ElderHutStatus.unavailable:
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: LingErrorState(
              key: ElderHutScreen.unavailableKey,
              whatHappened: l10n.commonStateUnavailable,
              why: l10n.content_not_available_yet,
              whatToDo: l10n.commonStateUnavailable,
              actionLabel: l10n.lessonRetry,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadContent,
            ),
          ),
        );
      case _ElderHutStatus.ready:
        return _buildReady(context);
    }
  }

  Widget _buildTopBar(BuildContext context, String title) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 24.sp,
              color: cs.onSurface,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title,
              style: ModernGriotTypography.titleMedium(context: context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReady(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = _content.items;
    final selected = items.isEmpty
        ? null
        : items[_selectedItem.clamp(0, items.length - 1)];
    final elderName = _firstNonEmpty([
      _content.elderName,
      selected?.elderName,
    ]);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),
          if (elderName != null) ...[
            Text(
              elderName,
              style: ModernGriotTypography.titleSmall(context: context),
            ),
            SizedBox(height: 16.h),
          ],
          if (selected != null) _buildReviewedItem(context, selected, items),
          if (_content.dialogue.isNotEmpty) ...[
            SizedBox(height: 24.h),
            ..._content.dialogue.map(
              (turn) => _buildDialogueTurn(context, turn),
            ),
          ],
          if (_hasStoredStats) ...[
            SizedBox(height: 24.h),
            _buildStoredStats(context, cs),
          ],
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  bool get _hasStoredStats =>
      _content.proverbsLearned != null ||
      _content.dayStreak != null ||
      _content.eldersConsulted != null;

  Widget _buildReviewedItem(
    BuildContext context,
    ElderHutReviewedItem item,
    List<ElderHutReviewedItem> items,
  ) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: ModernGriotRadius.borderXl,
          ),
          child: Column(
            children: [
              Text(
                item.text,
                style: ModernGriotTypography.titleMedium(context: context),
                textAlign: TextAlign.center,
              ),
              if (item.gloss != null) ...[
                SizedBox(height: 8.h),
                Text(
                  item.gloss!,
                  style: ModernGriotTypography.bodyMedium(
                    context: context,
                    color: cs.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (item.attribution != null) ...[
                SizedBox(height: 12.h),
                Text(
                  item.attribution!,
                  style: ModernGriotTypography.labelSmall(
                    context: context,
                    color: cs.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
        if (items.length > 1) ...[
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(items.length, (i) {
              final isActive = i == _selectedItem;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedItem = i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: isActive ? 24.w : 8.w,
                  height: 8.h,
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  decoration: BoxDecoration(
                    color: isActive ? cs.primary : cs.surfaceContainerHighest,
                    borderRadius: ModernGriotRadius.borderPill,
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _buildDialogueTurn(BuildContext context, ElderHutDialogueTurn turn) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            turn.speaker,
            style: ModernGriotTypography.labelSmall(
              context: context,
              color: turn.isElder ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            turn.text,
            style: ModernGriotTypography.bodySmall(context: context),
          ),
        ],
      ),
    );
  }

  Widget _buildStoredStats(BuildContext context, ColorScheme cs) {
    final stats = <String>[
      if (_content.proverbsLearned != null) '${_content.proverbsLearned}',
      if (_content.dayStreak != null) '${_content.dayStreak}',
      if (_content.eldersConsulted != null) '${_content.eldersConsulted}',
    ];

    return Row(
      children: stats.map((stat) {
        return Expanded(
          child: Text(
            stat,
            style: ModernGriotTypography.titleMedium(
              context: context,
              color: cs.primary,
            ),
            textAlign: TextAlign.center,
          ),
        );
      }).toList(),
    );
  }
}
