import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

import '../../games/tone_forge/tone_forge_models.dart';
import '../../learning/pronunciation/tone_models.dart';
import '../../models/game/game_session_model.dart';
import '../../models/game/phrase_card_model.dart';
import '../../services/offline/tone_trainer_queue_service.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../utils/pan_african_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import 'base_game_screen.dart';

/// Play hub slugs and ISO codes that already exist as keys in
/// `assets/data/tone/models.json`. Unknown values stay unchanged so one
/// language never inherits another language's tone inventory.
const Map<String, String> kToneTrainerPlaySlugToModelCode = {
  'yoruba': 'yo',
  'yo': 'yo',
  'igbo': 'ig',
  'ig': 'ig',
  'hausa': 'ha',
  'ha': 'ha',
  'swahili': 'sw',
  'kiswahili': 'sw',
  'sw': 'sw',
  'pidgin': 'pcm',
  'pcm': 'pcm',
  'zulu': 'zu',
  'zu': 'zu',
  'xhosa': 'xh',
  'xh': 'xh',
};

/// Maps a Play language slug or ISO code to a tone-model catalog key.
String toneTrainerModelCodeForPlayLanguage(String language) {
  final raw = language.trim().toLowerCase();
  if (raw.isEmpty) return raw;
  return kToneTrainerPlaySlugToModelCode[raw] ?? raw;
}

/// True when [audioUri] resolves to a real media URL or file path.
bool toneTrainerHasRealRecording(String? audioUri) {
  final resolved = resolveMediaUrl(audioUri);
  return resolved != null && resolved.isNotEmpty;
}

typedef ToneTrainerCatalogLoader = Future<ToneModelsCatalog> Function();

typedef ToneTrainerPoolLoader = Future<ToneGamePoolBuildResult> Function({
  required ToneModelsCatalog catalog,
  required String languageCode,
  required int fetchLimit,
});

class ToneTrainerGame extends BaseGameScreen {
  const ToneTrainerGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
    this.catalogLoader,
    this.poolLoader,
    this.playLexemeAudio,
  });

  final ToneTrainerCatalogLoader? catalogLoader;
  final ToneTrainerPoolLoader? poolLoader;
  final Future<void> Function(String audioUri)? playLexemeAudio;

  static const Key emptyKey = ValueKey<String>('tone-trainer-empty');
  static const Key unavailableKey = ValueKey<String>('tone-trainer-unavailable');
  static const Key retryKey = ValueKey<String>('tone-trainer-retry');
  static const Key audioMissingKey =
      ValueKey<String>('tone-trainer-audio-missing');
  static const Key playAudioKey = ValueKey<String>('tone-trainer-play-audio');
  static const Key lexicalToneUiKey =
      ValueKey<String>('tone-trainer-lexical-tone-ui');

  @override
  GameType getGameType() => GameType.toneTrainer;

  @override
  ConsumerState<ToneTrainerGame> createState() => _ToneTrainerGameState();
}

enum _ToneTrainerStatus { loading, empty, unavailable, ready }

class _ToneTrainerGameState extends BaseGameScreenState<ToneTrainerGame> {
  final List<_ToneQuestion> _questions = [];
  int _currentIndex = 0;
  int? _selectedTone;
  bool _answered = false;
  ToneLanguageModel? _inventory;
  _ToneTrainerStatus _status = _ToneTrainerStatus.loading;
  String? _audioNotice;
  AudioPlayer? _audioPlayer;

  @override
  bool get requiresPhraseCards => false;

  @override
  int getCardCount() => 8;

  @override
  Future<void> onGameInitialized() async {
    await _loadRound();
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _loadRound() async {
    _questions.clear();
    _currentIndex = 0;
    _selectedTone = null;
    _answered = false;
    _inventory = null;
    _audioNotice = null;
    _status = _ToneTrainerStatus.loading;

    try {
      final modelCode = toneTrainerModelCodeForPlayLanguage(widget.language);
      final catalogLoader =
          widget.catalogLoader ?? loadToneModelsCatalogFromAsset;
      final catalog = await catalogLoader();
      if (!mounted) return;

      if (!isToneTrainerAvailable(catalog, modelCode)) {
        setState(() {
          _status = _ToneTrainerStatus.unavailable;
        });
        return;
      }

      final poolLoader = widget.poolLoader ?? _defaultPoolLoader;
      final pool = await poolLoader(
        catalog: catalog,
        languageCode: modelCode,
        fetchLimit: 48,
      );
      ToneTrainerQueueService.instance
          .recordPoolDiagnostics(pool.diagnostics.formatLine());
      _inventory = pool.inventory;

      if (pool.lexemes.isEmpty ||
          pool.options.isEmpty ||
          pool.inventory == null) {
        if (!mounted) return;
        setState(() {
          _status = _ToneTrainerStatus.empty;
        });
        return;
      }

      final rng = Random();
      final shuffled = List<ToneGameLexeme>.from(pool.lexemes)..shuffle(rng);
      for (final lexeme in shuffled.take(getCardCount())) {
        final syllableIndex = lexeme.tonePattern.length == 1
            ? 0
            : rng.nextInt(lexeme.tonePattern.length);
        final spec = toneTrainerQuestionFromLexeme(
          lexeme: lexeme,
          options: pool.options,
          inventory: pool.inventory!,
          syllableIndex: syllableIndex,
        );
        if (spec == null) continue;
        _questions.add(_ToneQuestion.fromSpec(spec));
      }

      if (!mounted) return;
      if (_questions.isEmpty) {
        setState(() {
          _status = _ToneTrainerStatus.empty;
        });
        return;
      }

      setState(() {
        _status = _ToneTrainerStatus.ready;
      });
      await _prepareCurrentAudio();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _questions.clear();
        _inventory = null;
        _status = _ToneTrainerStatus.unavailable;
      });
    }
  }

  Future<ToneGamePoolBuildResult> _defaultPoolLoader({
    required ToneModelsCatalog catalog,
    required String languageCode,
    required int fetchLimit,
  }) {
    return buildToneGamePool(
      catalog: catalog,
      languageCode: languageCode,
      fetchLimit: fetchLimit,
    );
  }

  _ToneQuestion? get _currentQuestion =>
      _currentIndex < _questions.length ? _questions[_currentIndex] : null;

  Future<void> _prepareCurrentAudio() async {
    final q = _currentQuestion;
    if (q == null) return;
    if (!toneTrainerHasRealRecording(q.audioUri)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).toneTrainer072AudioMissing;
      });
      return;
    }
    await _playCurrentAudio();
  }

  Future<void> _playCurrentAudio() async {
    final q = _currentQuestion;
    if (q == null) return;
    final path = q.audioUri?.trim();
    if (path == null || path.isEmpty || !toneTrainerHasRealRecording(path)) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).toneTrainer072AudioMissing;
      });
      return;
    }

    try {
      final custom = widget.playLexemeAudio;
      if (custom != null) {
        await custom(path);
      } else {
        final resolved = resolveMediaUrl(path);
        if (resolved == null || resolved.isEmpty) {
          throw StateError('missing audio');
        }
        final player = _audioPlayer ??= AudioPlayer();
        await player.stop();
        if (resolved.startsWith('assets/')) {
          await player.setAsset(resolved);
        } else if (resolved.startsWith('http://') ||
            resolved.startsWith('https://')) {
          await player.setUrl(resolved);
        } else {
          await player.setFilePath(resolved);
        }
        await player.play();
      }
      if (!mounted) return;
      setState(() => _audioNotice = null);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _audioNotice = l10nOf(context).toneTrainer072AudioMissing;
      });
    }
  }

  void _selectTone(int index) {
    if (_answered) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedTone = index);
  }

  void _checkSelection() {
    if (_selectedTone == null || _answered) return;
    HapticFeedback.mediumImpact();

    final q = _currentQuestion!;
    final correct = _selectedTone == q.correctToneIndex;

    final duration = startTime != null
        ? DateTime.now().difference(startTime!).inMilliseconds
        : 0;
    completeTurn(
      cardId: q.card.cardId,
      result: correct ? GameResult.correct : GameResult.incorrect,
      durationMs: duration,
      confidence: correct ? 1.0 : 0.0,
      userAction: 'tone_selected_$_selectedTone',
      feedback: turnFeedbackWithWord(null, word: q.card.text, audioPath: q.audioUri ?? q.card.audioNativeUrl),
    );

    setState(() => _answered = true);
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedTone = null;
        _answered = false;
        _audioNotice = null;
      });
      await _prepareCurrentAudio();
    } else {
      await finishGame();
    }
  }

  @override
  String? get appBarTitle {
    final l10n = l10nOf(context);
    if (_questions.isEmpty) return l10n.toneTrainer072Title;
    return l10n.toneTrainer072Progress(
      _currentIndex + 1,
      _questions.length,
    );
  }

  @override
  String? get shellScoreLabel => null;

  Widget _statusScaffold({required Widget child}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }

  @override
  Widget buildGameContent(BuildContext context) {
    final l10n = l10nOf(context);
    switch (_status) {
      case _ToneTrainerStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case _ToneTrainerStatus.empty:
        return SingleChildScrollView(
          child: _statusScaffold(
            child: LingEmptyState(
              key: ToneTrainerGame.emptyKey,
              title: l10n.toneTrainer072EmptyTitle,
              whatHappened: l10n.toneTrainer072EmptyWhat,
              why: l10n.toneTrainer072EmptyWhy,
              whatToDo: l10n.toneTrainer072EmptyNext,
              actionLabel: l10n.toneTrainer072Retry,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadRound,
            ),
          ),
        );
      case _ToneTrainerStatus.unavailable:
        return SingleChildScrollView(
          child: _statusScaffold(
            child: LingErrorState(
              key: ToneTrainerGame.unavailableKey,
              whatHappened: l10n.toneTrainer072UnavailableWhat,
              why: l10n.toneTrainer072UnavailableWhy,
              whatToDo: l10n.toneTrainer072UnavailableNext,
              actionLabel: l10n.toneTrainer072Retry,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _loadRound,
            ),
          ),
        );
      case _ToneTrainerStatus.ready:
        break;
    }

    final q = _currentQuestion;
    if (q == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final progress = _questions.isEmpty
        ? 0.0
        : (_currentIndex + 1) / _questions.length;
    final showLexicalToneUi = _inventory != null && q.options.isNotEmpty;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
        child: Column(
          children: [
            SizedBox(height: PanAfricanSpacing.sm),
            GriotProgressBar(value: progress, height: 6, showGlowTip: true),
            SizedBox(height: PanAfricanSpacing.lg),
            Text(
              q.card.text,
              style: ModernGriotTypography.displaySmall(context: context),
              textAlign: TextAlign.center,
            ),
            if (q.syllableLabel.isNotEmpty) ...[
              SizedBox(height: PanAfricanSpacing.xxs),
              Text(
                q.syllableLabel,
                style: ModernGriotTypography.labelMedium(
                  context: context,
                  color: ModernGriotColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (q.card.ipa != null) ...[
              SizedBox(height: PanAfricanSpacing.xxs),
              Text(
                '/${q.card.ipa}/',
                style: ModernGriotTypography.bodyMedium(
                  context: context,
                  color: ModernGriotColors.onSurfaceVariant,
                ),
              ),
            ],
            SizedBox(height: PanAfricanSpacing.xs),
            Text(
              q.card.gloss,
              style: ModernGriotTypography.bodyLarge(
                context: context,
                color: ModernGriotColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: PanAfricanSpacing.md),
            if (_audioNotice != null) ...[
              Text(
                _audioNotice!,
                key: ToneTrainerGame.audioMissingKey,
                style: ModernGriotTypography.bodySmall(context: context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: PanAfricanSpacing.sm),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: ToneTrainerGame.playAudioKey,
                onPressed: _playCurrentAudio,
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(l10n.toneTrainer072PlayAudio),
              ),
            ),
            if (showLexicalToneUi) ...[
              SizedBox(height: PanAfricanSpacing.lg),
              Container(
                key: ToneTrainerGame.lexicalToneUiKey,
                width: double.infinity,
                height: 120.h,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: ModernGriotRadius.borderXl,
                  border: Border.all(
                    color: ModernGriotColors.outlineVariant
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: CustomPaint(
                  painter: _ToneArcPainter(
                    highlightedIndex: _selectedTone,
                    correctIndex: _answered ? q.correctToneIndex : null,
                    primaryColor: ModernGriotColors.primary,
                    secondaryColor: ModernGriotColors.secondary,
                    errorColor: ModernGriotColors.error,
                    surfaceColor: ModernGriotColors.outlineVariant,
                  ),
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: PanAfricanSpacing.xl),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(q.options.length, (i) {
                        final heights = _toneHeightsForCount(q.options.length);
                        final heightFactor =
                            i < heights.length ? heights[i] : 0.45;
                        final opt = q.options[i];
                        return Padding(
                          padding: EdgeInsets.only(top: heightFactor * 80.h),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 36.w,
                                  height: 36.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _selectedTone == i
                                        ? ModernGriotColors.primaryContainer
                                        : cs.surfaceContainerHighest,
                                    border: Border.all(
                                      color: _selectedTone == i
                                          ? ModernGriotColors.primary
                                          : ModernGriotColors.outlineVariant,
                                      width: _selectedTone == i ? 2 : 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      opt.symbol,
                                      style: ModernGriotTypography.titleMedium(
                                        context: context,
                                        color: _selectedTone == i
                                            ? ModernGriotColors.primary
                                            : ModernGriotColors.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  opt.label,
                                  style: ModernGriotTypography.labelSmall(
                                    context: context,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              Text(
                l10n.toneTrainer072SelectTone,
                style: ModernGriotTypography.titleSmall(context: context),
              ),
              SizedBox(height: PanAfricanSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(q.options.length, (i) {
                  final opt = q.options[i];
                  final isCorrect = _answered && i == q.correctToneIndex;
                  final isWrong =
                      _answered && _selectedTone == i && !isCorrect;
                  final isActive = _selectedTone == i && !_answered;

                  Color bg;
                  Color border;
                  if (isCorrect) {
                    bg = ModernGriotColors.secondary.withValues(alpha: 0.15);
                    border = ModernGriotColors.secondary;
                  } else if (isWrong) {
                    bg = ModernGriotColors.error.withValues(alpha: 0.12);
                    border = ModernGriotColors.error;
                  } else if (isActive) {
                    bg = ModernGriotColors.primaryContainer
                        .withValues(alpha: 0.3);
                    border = ModernGriotColors.primary;
                  } else {
                    bg = cs.surfaceContainerLowest;
                    border = ModernGriotColors.outlineVariant;
                  }

                  return GestureDetector(
                    onTap: () => _selectTone(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 90.w,
                      height: 90.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: bg,
                        border: Border.all(
                          color: border,
                          width: isActive ? 2.5 : 1.5,
                        ),
                        boxShadow: isActive ? ModernGriotShadows.sm : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            opt.symbol,
                            style: ModernGriotTypography.headlineSmall(
                              context: context,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${opt.symbol} (${opt.label})',
                            style: ModernGriotTypography.labelSmall(
                              context: context,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              if (!_answered)
                GriotGradientButton(
                  label: l10n.toneTrainer072CheckSelection,
                  icon: Icons.check_rounded,
                  onPressed: _selectedTone != null ? _checkSelection : null,
                )
              else ...[
                GriotGradientButton(
                  label: _currentIndex < _questions.length - 1
                      ? l10n.toneTrainer072NextWord
                      : l10n.toneTrainer072Finish,
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _nextQuestion,
                ),
              ],
            ],
            SizedBox(height: PanAfricanSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _ToneArcPainter extends CustomPainter {
  final int? highlightedIndex;
  final int? correctIndex;
  final Color primaryColor;
  final Color secondaryColor;
  final Color errorColor;
  final Color surfaceColor;

  _ToneArcPainter({
    this.highlightedIndex,
    this.correctIndex,
    required this.primaryColor,
    required this.secondaryColor,
    required this.errorColor,
    required this.surfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = surfaceColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final dashPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final x1 = size.width * 0.15;
    final x2 = size.width * 0.50;
    final x3 = size.width * 0.85;
    final y1 = size.height * 0.25;
    final y2 = size.height * 0.50;
    final y3 = size.height * 0.75;

    final path1 = Path()
      ..moveTo(x1, y1)
      ..quadraticBezierTo((x1 + x2) / 2, y1 - 10, x2, y2);
    canvas.drawPath(path1, highlightedIndex == 0 ? dashPaint : paint);

    final path2 = Path()
      ..moveTo(x2, y2)
      ..quadraticBezierTo((x2 + x3) / 2, y2 + 10, x3, y3);
    canvas.drawPath(path2, highlightedIndex == 2 ? dashPaint : paint);
  }

  @override
  bool shouldRepaint(_ToneArcPainter old) =>
      old.highlightedIndex != highlightedIndex ||
      old.correctIndex != correctIndex;
}

List<double> _toneHeightsForCount(int count) {
  if (count <= 1) return const [0.45];
  if (count == 2) return const [0.2, 0.7];
  return const [0.15, 0.45, 0.75];
}

class _ToneQuestion {
  final PhraseCard card;
  final int correctToneIndex;
  final List<ToneInventoryOption> options;
  final int syllableIndex;
  final String? audioUri;
  final String syllableLabel;

  const _ToneQuestion({
    required this.card,
    required this.correctToneIndex,
    required this.options,
    required this.syllableIndex,
    this.audioUri,
    this.syllableLabel = '',
  });

  factory _ToneQuestion.fromSpec(ToneTrainerQuestionSpec spec) {
    final lex = spec.lexeme;
    final syllable = spec.syllableIndex < lex.syllables.length
        ? lex.syllables[spec.syllableIndex]
        : '';
    final l10n = l10nEn();
    return _ToneQuestion(
      card: PhraseCard(
        cardId: 'tone_lex_${lex.lexemeId}',
        language: lex.language,
        text: lex.toneMarkedForm,
        ascii: lex.toneMarkedForm,
        gloss: lex.englishGloss ?? '',
        level: 'A1',
      ),
      correctToneIndex: spec.correctInventoryIndex,
      options: spec.options,
      syllableIndex: spec.syllableIndex,
      audioUri: lex.audioUri,
      syllableLabel: lex.tonePattern.length > 1
          ? (syllable.isNotEmpty
              ? l10n.toneTrainer072SyllableNamed(
                  spec.syllableIndex + 1,
                  syllable,
                )
              : l10n.toneTrainer072Syllable(spec.syllableIndex + 1))
          : '',
    );
  }
}
