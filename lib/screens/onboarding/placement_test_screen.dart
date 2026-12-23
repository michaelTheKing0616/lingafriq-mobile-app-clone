import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/content/under_review.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/services/connectivity_service.dart';
import 'package:lingafriq/services/placement/cat_engine.dart';
import 'package:lingafriq/services/placement_test_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/utils/text_sanitizer.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Keys used by placement widget tests.
abstract final class PlacementTestKeys {
  static const skipBeginner = Key('learn.f_012.skip_beginner');
  static const retry = Key('learn.f_012.retry');
  static const empty = Key('learn.f_012.empty');
  static const loadFailed = Key('learn.f_012.load_failed');
  static const offline = Key('learn.f_012.offline');
  static const beginnerStart = Key('learn.f_012.beginner_start');
  static const noLevel = Key('learn.f_012.no_level');
  static const pathNotUpdated = Key('learn.f_012.path_not_updated');
  static const pathUpdated = Key('learn.f_012.path_updated');
  static const speakingUnavailable = Key('learn.f_012.speaking_unavailable');
}

enum PlacementLoadKind { loading, ready, empty, loadFailed, offline }

/// One reviewed placement item. Uncalibrated or unreviewed rows are dropped.
class ReviewedPlacementItem {
  const ReviewedPlacementItem({
    required this.id,
    required this.skill,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.a,
    required this.b,
    this.audioUrl,
  });

  final String id;
  final String skill;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final double a;
  final double b;
  final String? audioUrl;

  bool get isSpeaking => skill == 'speaking';
  bool get isListening => skill == 'listening';

  CatItem get catItem => CatItem(id: id, a: a, b: b, calibrated: true);
}

/// Outcome shown after skip or a finished attempt. Never invents a score.
class PlacementScreenOutcome {
  const PlacementScreenOutcome({
    required this.beginnerSkip,
    required this.startLevel,
    required this.serverValidated,
    this.level,
  });

  final bool beginnerSkip;
  final String startLevel;
  final bool serverValidated;
  final String? level;

  Map<String, dynamic> toMap() => {
        'beginner_skip': beginnerSkip,
        'start_level': startLevel,
        'server_validated': serverValidated,
        if (level != null) 'level': level,
      };
}

typedef PlacementItemLoader = Future<List<ReviewedPlacementItem>> Function(
  String language,
);
typedef PlacementConnectivityCheck = Future<bool> Function();
typedef PlacementResultSubmit = Future<Map<String, dynamic>?> Function(
  Map<String, dynamic> payload,
);

/// Honest placement: reviewed calibrated items only, beginner skip, no fake score.
class PlacementTestScreen extends HookConsumerWidget {
  const PlacementTestScreen({
    super.key,
    required this.language,
    this.isRetake = false,
    this.loadItems,
    this.hasInternet,
    this.submitResults,
    this.onFinished,
    this.onContinue,
  });

  final String language;
  final bool isRetake;
  final PlacementItemLoader? loadItems;
  final PlacementConnectivityCheck? hasInternet;
  final PlacementResultSubmit? submitResults;
  final ValueChanged<PlacementScreenOutcome>? onFinished;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loadKind = useState(PlacementLoadKind.loading);
    final items = useState<List<ReviewedPlacementItem>>(const []);
    final answers = useState<Map<String, bool>>({});
    final speakingAcknowledged = useState(false);
    final outcome = useState<PlacementScreenOutcome?>(null);
    final submitting = useState(false);
    final reloadToken = useState(0);

    Future<void> persistBeginnerStart() async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('placement_beginner_skip', true);
        await prefs.setString('placement_start_level', 'A1');
        await prefs.remove('placement_score');
      } catch (e) {
        logger.warn('Could not persist beginner placement skip', error: e);
      }
    }

    Future<void> skipAsBeginner() async {
      await persistBeginnerStart();
      final skipped = const PlacementScreenOutcome(
        beginnerSkip: true,
        startLevel: 'A1',
        serverValidated: false,
      );
      outcome.value = skipped;
      onFinished?.call(skipped);
    }

    Future<List<ReviewedPlacementItem>> defaultLoad(String lang) async {
      final dio = ref.read(client);
      final response = await dio.get(
        ApiContract.url(ApiContract.onboarding.placementTestGenerate),
        queryParameters: {'language': lang},
      );
      if (response.statusCode != 200 || response.data == null) {
        throw StateError('Placement generate returned no body');
      }
      return parseReviewedPlacementItems(response.data, language: lang);
    }

    Future<void> load() async {
      loadKind.value = PlacementLoadKind.loading;
      outcome.value = null;
      answers.value = {};
      speakingAcknowledged.value = false;
      try {
        final online = await (hasInternet ?? ConnectivityService.hasInternet)();
        if (!online) {
          loadKind.value = PlacementLoadKind.offline;
          return;
        }
        final loaded = await (loadItems ?? defaultLoad)(language);
        items.value = loaded;
        final scoredCount = loaded.where((item) => !item.isSpeaking).length;
        loadKind.value = scoredCount < CatEngine.minimumBank
            ? PlacementLoadKind.empty
            : PlacementLoadKind.ready;
      } on DioException catch (e) {
        logger.warn('Placement load failed', error: e);
        final offline = e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout;
        loadKind.value =
            offline ? PlacementLoadKind.offline : PlacementLoadKind.loadFailed;
      } catch (e) {
        logger.error('Placement load failed', error: e);
        loadKind.value = PlacementLoadKind.loadFailed;
      }
    }

    useEffect(() {
      load();
      return null;
    }, [reloadToken.value, language]);

    Future<void> finishAttempt() async {
      if (submitting.value || outcome.value != null) return;
      submitting.value = true;
      final scoredItems = [
        for (final item in items.value)
          if (!item.isSpeaking) item,
      ];
      final catBank = [for (final item in scoredItems) item.catItem];
      CatPlacement placement = const CatPlacement.unsure();
      if (catBank.length >= CatEngine.minimumBank) {
        placement = PlacementTestService.place(
          items: catBank,
          respond: (item) => answers.value[item.id] ?? false,
        );
      }
      final precise = !placement.provisional && placement.label != 'unsure';
      Map<String, dynamic>? server;
      try {
        server = await (submitResults ??
            (payload) async {
              final response = await ApiService.post(
                '/onboarding/placement-test',
                data: payload,
              ).timeout(const Duration(seconds: 8));
              final data = response.data;
              if (data is Map<String, dynamic>) return data;
              if (data is Map) return data.cast<String, dynamic>();
              return null;
            })({
          'language': language,
          'item_ids': [for (final item in scoredItems) item.id],
          'answers': answers.value,
          'beginner_skip': false,
          'speaking_attempted': speakingAcknowledged.value,
          'retake': isRetake,
        });
      } catch (e) {
        logger.warn('Placement server submit failed', error: e);
        server = null;
      }
      final validated = serverValidatedPlacement(server);
      final result = PlacementScreenOutcome(
        beginnerSkip: false,
        startLevel: validated
            ? (serverLevel(server) ?? (precise ? placement.label : 'A1'))
            : (precise ? placement.label : 'A1'),
        serverValidated: validated,
        level: validated
            ? serverLevel(server)
            : (precise ? placement.label : null),
      );
      outcome.value = result;
      onFinished?.call(result);
      submitting.value = false;
    }

    final scoredItemsNow = [
      for (final item in items.value)
        if (!item.isSpeaking) item,
    ];
    final speakingItemsNow = [
      for (final item in items.value)
        if (item.isSpeaking) item,
    ];
    final catBankNow = [for (final item in scoredItemsNow) item.catItem];
    final pendingNow = loadKind.value == PlacementLoadKind.ready
        ? nextUnansweredCatItem(catBankNow, answers.value)
        : null;
    final catDoneNow =
        loadKind.value == PlacementLoadKind.ready && pendingNow == null;
    final needsSpeakingNow = catDoneNow &&
        speakingItemsNow.isNotEmpty &&
        !speakingAcknowledged.value;

    useEffect(() {
      if (loadKind.value == PlacementLoadKind.ready &&
          catDoneNow &&
          !needsSpeakingNow &&
          outcome.value == null &&
          outcome.value?.beginnerSkip != true &&
          !submitting.value) {
        finishAttempt();
      }
      return null;
    }, [
      loadKind.value,
      catDoneNow,
      needsSpeakingNow,
      speakingAcknowledged.value,
      answers.value.length,
    ]);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = l10nOf(context);

    Widget skipButton({Key? key}) {
      return TextButton(
        key: key,
        onPressed: skipAsBeginner,
        child: Text(l10n.learnF012SkipBeginner),
      );
    }

    Widget retryButton() {
      return ElevatedButton(
        key: PlacementTestKeys.retry,
        onPressed: () => reloadToken.value++,
        style: ElevatedButton.styleFrom(
          backgroundColor: ModernGriotColors.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          minimumSize: Size(double.infinity, 48.h),
        ),
        child: Text(l10n.learnF012Retry),
      );
    }

    Widget statusScaffold({
      required Key key,
      required String title,
      required String what,
      required String why,
      required String next,
    }) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.onboardingPlacementTest),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [skipButton()],
        ),
        body: ResponsiveSafeArea(
          child: Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.xl),
            child: Column(
              key: key,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: PanAfricanTypography.headlineSmall(context)),
                SizedBox(height: PanAfricanSpacing.md),
                Text(what, style: PanAfricanTypography.bodyMedium(context)),
                SizedBox(height: PanAfricanSpacing.sm),
                Text(why, style: PanAfricanTypography.bodyMedium(context)),
                SizedBox(height: PanAfricanSpacing.sm),
                Text(next, style: PanAfricanTypography.bodyMedium(context)),
                const Spacer(),
                retryButton(),
                SizedBox(height: PanAfricanSpacing.md),
                skipButton(key: PlacementTestKeys.skipBeginner),
              ],
            ),
          ),
        ),
      );
    }

    if (outcome.value?.beginnerSkip == true) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.onboardingPlacementTest),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: ResponsiveSafeArea(
          child: Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.learnF012BeginnerStart,
                  key: PlacementTestKeys.beginnerStart,
                  style: PanAfricanTypography.headlineSmall(context),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    if (onContinue != null) {
                      onContinue!();
                      return;
                    }
                    Navigator.of(context).maybePop(outcome.value!.toMap());
                  },
                  child: Text(l10n.learnF012Continue),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (loadKind.value == PlacementLoadKind.loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.onboardingPlacementTest),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [skipButton()],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              SizedBox(height: PanAfricanSpacing.lg),
              Text(
                l10n.onboardingLoadingPlacementTest,
                style: PanAfricanTypography.bodyLarge(context),
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              skipButton(),
            ],
          ),
        ),
      );
    }

    if (loadKind.value == PlacementLoadKind.offline) {
      return statusScaffold(
        key: PlacementTestKeys.offline,
        title: l10n.learnF012OfflineTitle,
        what: l10n.learnF012OfflineWhat,
        why: l10n.learnF012OfflineWhy,
        next: l10n.learnF012OfflineNext,
      );
    }

    if (loadKind.value == PlacementLoadKind.loadFailed) {
      return statusScaffold(
        key: PlacementTestKeys.loadFailed,
        title: l10n.learnF012LoadFailedTitle,
        what: l10n.learnF012LoadFailedWhat,
        why: l10n.learnF012LoadFailedWhy,
        next: l10n.learnF012LoadFailedNext,
      );
    }

    if (loadKind.value == PlacementLoadKind.empty) {
      return statusScaffold(
        key: PlacementTestKeys.empty,
        title: l10n.learnF012EmptyTitle,
        what: l10n.learnF012EmptyWhat,
        why: l10n.learnF012EmptyWhy,
        next: l10n.learnF012EmptyNext,
      );
    }

    final scoredItems = [
      for (final item in items.value)
        if (!item.isSpeaking) item,
    ];
    final speakingItems = [
      for (final item in items.value)
        if (item.isSpeaking) item,
    ];
    final catBank = [for (final item in scoredItems) item.catItem];

    if (outcome.value != null) {
      return _PlacementOutcomeView(
        outcome: outcome.value!,
        isRetake: isRetake,
        isDark: isDark,
        onContinue: onContinue,
      );
    }

    final pending = pendingNow;
    final catDone = catDoneNow;
    final needsSpeaking = needsSpeakingNow;
    final speakingMissing = catDone && speakingItems.isEmpty;

    if (catDone && !needsSpeaking) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              if (speakingMissing) ...[
                SizedBox(height: PanAfricanSpacing.lg),
                Padding(
                  padding: EdgeInsets.all(PanAfricanSpacing.lg),
                  child: Text(
                    l10n.learnF012SpeakingUnavailable,
                    key: PlacementTestKeys.speakingUnavailable,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (needsSpeaking) {
      final prompt = speakingItems.first;
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.onboardingPlacementTest),
          actions: [skipButton()],
        ),
        body: ResponsiveSafeArea(
          child: Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.learnF012SpeakingPrompt,
                  style: PanAfricanTypography.labelMedium(context),
                ),
                SizedBox(height: PanAfricanSpacing.md),
                Text(
                  prompt.prompt,
                  style: PanAfricanTypography.headlineSmall(context),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => speakingAcknowledged.value = true,
                  child: Text(l10n.learnF012SpeakingDone),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final current = scoredItems.firstWhere((item) => item.id == pending!.id);
    return _PlacementItemView(
      item: current,
      answeredCount: answers.value.length,
      totalHint: catBank.length,
      isDark: isDark,
      skipButton: skipButton(),
      onAnswer: (correct) {
        answers.value = {...answers.value, current.id: correct};
        HapticFeedback.mediumImpact();
      },
    );
  }
}

class _PlacementItemView extends HookWidget {
  const _PlacementItemView({
    required this.item,
    required this.answeredCount,
    required this.totalHint,
    required this.isDark,
    required this.skipButton,
    required this.onAnswer,
  });

  final ReviewedPlacementItem item;
  final int answeredCount;
  final int totalHint;
  final bool isDark;
  final Widget skipButton;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final selected = useState<int?>(null);
    final player = useMemoized(AudioPlayer.new);
    useEffect(() => player.dispose, [player]);
    final l10n = l10nOf(context);

    Future<void> playAudio() async {
      final url = item.audioUrl;
      if (url == null || url.isEmpty) return;
      try {
        await player.setUrl(url);
        await player.play();
      } catch (e) {
        logger.warn('Placement listening audio failed', error: e);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.onboardingPlacementTest),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [skipButton],
      ),
      body: ResponsiveSafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              child: LinearProgressIndicator(
                value: totalHint == 0
                    ? 0
                    : ((answeredCount + 1) / totalHint).clamp(0.0, 1.0),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(PanAfricanSpacing.lg),
                children: [
                  if (item.isListening) ...[
                    if (item.audioUrl == null || item.audioUrl!.isEmpty)
                      Text(l10n.learnF012ListeningUnavailable)
                    else
                      OutlinedButton(
                        onPressed: playAudio,
                        child: Text(l10n.learnF012PlayAudio),
                      ),
                    SizedBox(height: PanAfricanSpacing.md),
                  ],
                  Text(
                    item.prompt,
                    style: PanAfricanTypography.headlineSmall(context),
                  ),
                  SizedBox(height: PanAfricanSpacing.lg),
                  for (var i = 0; i < item.options.length; i++)
                    Card(
                      color: selected.value == i
                          ? ModernGriotColors.primary
                          : (isDark
                              ? PanAfricanColors.cardDark
                              : PanAfricanColors.cardLight),
                      child: ListTile(
                        title: Text(item.options[i]),
                        onTap: () => selected.value = i,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(PanAfricanSpacing.lg),
              child: ElevatedButton(
                onPressed: selected.value == null
                    ? null
                    : () => onAnswer(selected.value == item.correctIndex),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48.h),
                  backgroundColor: ModernGriotColors.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: Text(l10n.learnF012Continue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlacementOutcomeView extends StatelessWidget {
  const _PlacementOutcomeView({
    required this.outcome,
    required this.isRetake,
    required this.isDark,
    this.onContinue,
  });

  final PlacementScreenOutcome outcome;
  final bool isRetake;
  final bool isDark;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final showLevel = outcome.serverValidated &&
        outcome.level != null &&
        outcome.level != 'unsure';
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.onboardingPlacementTest),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ResponsiveSafeArea(
        child: Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showLevel)
                Text(
                  outcome.level!,
                  style: PanAfricanTypography.displayLarge(context),
                  textAlign: TextAlign.center,
                )
              else
                Text(
                  l10n.learnF012NoLevelYet,
                  key: PlacementTestKeys.noLevel,
                  style: PanAfricanTypography.headlineSmall(context),
                ),
              SizedBox(height: PanAfricanSpacing.lg),
              if (isRetake)
                Text(
                  outcome.serverValidated
                      ? l10n.learnF012PathUpdated
                      : l10n.learnF012PathNotUpdated,
                  key: outcome.serverValidated
                      ? PlacementTestKeys.pathUpdated
                      : PlacementTestKeys.pathNotUpdated,
                ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  if (onContinue != null) {
                    onContinue!();
                    return;
                  }
                  Navigator.of(context).maybePop(outcome.toMap());
                },
                child: Text(l10n.learnF012Continue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Parse only reviewed, calibrated items. Listening rows need a real audio URL.
List<ReviewedPlacementItem> parseReviewedPlacementItems(
  dynamic root, {
  required String language,
}) {
  final payload = root is Map ? (root['data'] ?? root) : root;
  final raw = payload is Map ? (payload['questions'] as List?) ?? const [] : const [];
  final parsed = <ReviewedPlacementItem>[];
  for (final row in raw) {
    if (row is! Map) continue;
    final map = row.cast<String, dynamic>();
    if (isItemMarkedUnderReview(map)) continue;
    final calibrated = map['calibrated'] == true;
    if (map['reviewed'] == false) continue;
    final reviewed = map['reviewed'] == true ||
        map['review_status']?.toString() == 'reviewed';
    if (!reviewed || !calibrated) continue;
    final a = _asDouble(map['a']);
    final b = _asDouble(map['b']);
    if (a == null || b == null || a <= 0 || !b.isFinite) continue;
    final skill = (map['skill'] ?? 'reading').toString().toLowerCase();
    final prompt = TextSanitizer.sanitize((map['prompt'] ?? '').toString());
    if (prompt.trim().isEmpty) continue;
    final audioUrl = (map['audioUrl'] ?? map['audio_url'] ?? map['audio'])
        ?.toString()
        .trim();
    if (skill == 'listening' && (audioUrl == null || audioUrl.isEmpty)) {
      continue;
    }
    if (skill == 'speaking') {
      parsed.add(
        ReviewedPlacementItem(
          id: (map['id'] ?? '').toString(),
          skill: skill,
          prompt: prompt,
          options: const [],
          correctIndex: 0,
          a: a,
          b: b,
          audioUrl: audioUrl,
        ),
      );
      continue;
    }
    final optsRaw = map['options'];
    final options = (optsRaw is List)
        ? [for (final o in optsRaw) TextSanitizer.sanitize(o.toString())]
        : const <String>[];
    if (options.length < 2) continue;
    final correct = map['correctIndex'] ?? map['correct_index'];
    final correctIndex =
        correct is int ? correct : int.tryParse(correct?.toString() ?? '');
    if (correctIndex == null ||
        correctIndex < 0 ||
        correctIndex >= options.length) {
      continue;
    }
    final id = (map['id'] ?? '').toString();
    if (id.isEmpty) continue;
    parsed.add(
      ReviewedPlacementItem(
        id: id,
        skill: skill,
        prompt: prompt,
        options: options,
        correctIndex: correctIndex,
        a: a,
        b: b,
        audioUrl: audioUrl,
      ),
    );
  }
  return parsed;
}

CatItem? nextUnansweredCatItem(List<CatItem> bank, Map<String, bool> answers) {
  CatItem? pending;
  try {
    const CatEngine().run(
      bank: bank,
      respond: (item) {
        final known = answers[item.id];
        if (known == null) {
          pending = item;
          throw StateError('placement item pending');
        }
        return known;
      },
    );
  } catch (_) {}
  return pending;
}

bool serverValidatedPlacement(Map<String, dynamic>? server) {
  if (server == null) return false;
  final payload = server['data'] is Map
      ? (server['data'] as Map).cast<String, dynamic>()
      : server;
  if (payload['validated'] == true || payload['server_validated'] == true) {
    return serverLevel(payload) != null;
  }
  return false;
}

String? serverLevel(Map<String, dynamic>? server) {
  if (server == null) return null;
  final payload = server['data'] is Map
      ? (server['data'] as Map).cast<String, dynamic>()
      : server;
  final level = (payload['cefr_level'] ?? payload['level'])?.toString();
  if (level == null || level.isEmpty || level == 'unsure') return null;
  return level;
}

double? _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}
