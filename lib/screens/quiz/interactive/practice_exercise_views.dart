import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';

import 'interactive_practice.dart';
import 'line_art.dart';

typedef PracticeRegister = void Function(
  bool Function() grader,
  bool ready, {

  /// Optional getter for the learner's current typed/selected answer, used
  /// for diacritic near-miss feedback.
  String Function()? attempt,
});
typedef PracticeReport = void Function(bool correct, {String? answer, String? why});

/// Renders one interactive exercise in its reference-app style.
class PracticeExerciseView extends StatelessWidget {
  const PracticeExerciseView({
    super.key,
    required this.exercise,
    required this.speak,
    required this.register,
    required this.report,
    this.verdict,
  });

  final PracticeExercise exercise;
  final PracticeSpeak speak;
  final PracticeRegister register;
  final PracticeReport report;
  final LqVerdict? verdict;

  @override
  Widget build(BuildContext context) {
    final d = exercise.data;
    switch (exercise.style) {
      case PracticeStyle.pictureChoice:
        return _ChoiceExercise(
          header: Column(
            children: [
              Text('What is this called?', style: lqText(22, weight: FontWeight.w800)),
              const SizedBox(height: 14),
              LineArt(concept: d['concept'] as String, size: 190),
            ],
          ),
          options: (d['options'] as List).cast<String>(),
          answer: d['answer'] as String,
          verdict: verdict,
          register: register,
        );
      case PracticeStyle.choiceCheck:
        return _ChoiceExercise(
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What does this mean?', style: lqText(22, weight: FontWeight.w800)),
              const SizedBox(height: 14),
              _PhraseCard(text: d['prompt'] as String, speak: speak),
            ],
          ),
          options: (d['options'] as List).cast<String>(),
          answer: d['answer'] as String,
          verdict: verdict,
          register: register,
          radio: true,
        );
      case PracticeStyle.listenChoose:
        return _ChoiceExercise(
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Listen and choose the meaning', style: lqText(22, weight: FontWeight.w800)),
              const SizedBox(height: 18),
              _AudioStrip(text: d['audio'] as String, speak: speak),
            ],
          ),
          options: (d['options'] as List).cast<String>(),
          answer: d['answer'] as String,
          verdict: verdict,
          register: register,
        );
      case PracticeStyle.imageChoice:
        return _ImageChoice(
          prompt: d['prompt'] as String,
          tiles: (d['tiles'] as List).cast<String>(),
          answer: d['answer'] as String,
          speak: speak,
          verdict: verdict,
          register: register,
        );
      case PracticeStyle.wordBank:
        return _WordBank(
          title: 'Translate this phrase',
          prompt: d['prompt'] as String,
          tokens: (d['tokens'] as List).cast<String>(),
          bank: (d['bank'] as List).cast<String>(),
          verdict: verdict,
          register: register,
        );
      case PracticeStyle.pictureBuild:
        return _LetterWheel(
          concept: d['concept'] as String,
          answer: d['answer'] as String,
          letters: (d['letters'] as List).cast<String>(),
          verdict: verdict,
          register: register,
        );
      case PracticeStyle.fillBlank:
        return _FillBlank(
          tokens: (d['tokens'] as List).cast<String>(),
          blank: d['blank'] as int,
          answer: d['answer'] as String,
          meaning: d['meaning'] as String,
          meaningOnly: d['sentenceMeaning'] == true,
          options: (d['options'] as List).cast<String>(),
          verdict: verdict,
          register: register,
        );
      case PracticeStyle.matchPairs:
        return _MatchPairs(
          pairs: [for (final p in d['pairs'] as List) (p as List).cast<String>()],
          left: (d['left'] as List).cast<String>(),
          right: (d['right'] as List).cast<String>(),
          report: report,
          speak: speak,
          done: verdict != null,
        );
      case PracticeStyle.trueFalse:
        return _TrueFalse(
          concept: d['concept'] as String?,
          word: d['word'] as String?,
          shown: d['shown'] as String,
          answer: d['answer'] as bool,
          truth: d['truth'] as String,
          speak: speak,
          report: report,
          verdict: verdict,
        );
      case PracticeStyle.flashcard:
        return _Flashcard(
          word: d['word'] as String,
          meaning: d['meaning'] as String,
          speak: speak,
          report: report,
          done: verdict != null,
        );
      case PracticeStyle.speak:
      case PracticeStyle.speakPhoto:
        return _SpeakDrill(
          word: d['word'] as String,
          meaning: d['meaning'] as String?,
          concept: d['concept'] as String?,
          speak: speak,
          report: report,
          done: verdict != null,
        );
      case PracticeStyle.dialogue:
        return _Dialogue(
          lines: [for (final l in d['lines'] as List) (l as List).cast<String>()],
          replyIndex: d['replyIndex'] as int,
          tokens: (d['tokens'] as List).cast<String>(),
          bank: (d['bank'] as List).cast<String>(),
          speak: speak,
          verdict: verdict,
          register: register,
        );
      case PracticeStyle.nativeClip:
        return _NativeClip(
          pills: [for (final p in d['pills'] as List) (p as List).cast<String>()],
          speak: speak,
          report: report,
          done: verdict != null,
        );
      case PracticeStyle.roleplay:
        return _Roleplay(
          scene: d['scene'] as String,
          tasks: (d['tasks'] as List).cast<String>(),
          speak: speak,
          report: report,
          done: verdict != null,
        );
      case PracticeStyle.teachCheck:
        return _TeachCheck(
          word: d['word'] as String,
          meaning: d['meaning'] as String,
          example: d['example'] as String?,
          options: (d['options'] as List).cast<String>(),
          speak: speak,
          verdict: verdict,
          register: register,
        );
    }
  }
}

String _n(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

class _PhraseCard extends StatelessWidget {
  const _PhraseCard({required this.text, required this.speak, this.sub});
  final String text;
  final PracticeSpeak speak;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LqColors.canvas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LqColors.border, width: 1.5),
      ),
      child: Row(
        children: [
          LqAudioButton(size: 48, onTap: () => speak(text)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: lqText(24, weight: FontWeight.w800)),
                if (sub != null)
                  Text(sub!, style: lqText(14, color: LqColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Speak-style slim audio strip: play, slow, and a flat progress line.
class _AudioStrip extends StatelessWidget {
  const _AudioStrip({required this.text, required this.speak});
  final String text;
  final PracticeSpeak speak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: LqColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LqColors.border, width: 1.5),
      ),
      child: Row(
        children: [
          LqAudioButton(size: 56, onTap: () => speak(text)),
          const SizedBox(width: 12),
          LqAudioButton(size: 44, slow: true, onTap: () => speak(text, slow: true)),
          const SizedBox(width: 14),
          Expanded(
            child: Row(
              children: [
                for (var i = 0; i < 18; i++)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      height: 6.0 + (i * 7 % 5) * 4,
                      decoration: BoxDecoration(
                        color: i < 7 ? LqColors.accent : LqColors.track,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceExercise extends StatefulWidget {
  const _ChoiceExercise({
    required this.header,
    required this.options,
    required this.answer,
    required this.register,
    this.verdict,
    this.radio = false,
  });
  final Widget header;
  final List<String> options;
  final String answer;
  final PracticeRegister register;
  final LqVerdict? verdict;
  final bool radio;

  @override
  State<_ChoiceExercise> createState() => _ChoiceExerciseState();
}

class _ChoiceExerciseState extends State<_ChoiceExercise> {
  String? _sel;

  @override
  Widget build(BuildContext context) {
    final v = widget.verdict;
    widget.register(() => _sel != null && _n(_sel!) == _n(widget.answer), _sel != null, attempt: () => _sel ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.header,
        const SizedBox(height: 20),
        for (var i = 0; i < widget.options.length; i++) ...[
          Builder(
            builder: (context) {
              final o = widget.options[i];
              final sel = _sel == o;
              var state = LqTileState.idle;
              if (v != null) {
                if (_n(o) == _n(widget.answer)) {
                  state = LqTileState.correct;
                } else if (sel) {
                  state = LqTileState.wrong;
                }
              }
              void tap() {
                if (v != null) return;
                setState(() => _sel = o);
              }
              if (widget.radio) {
                return LqRadioChoice(
                  text: o,
                  selected: sel,
                  state: state,
                  onTap: v == null ? tap : null,
                );
              }
              return LqTactile(
                onTap: v == null ? tap : null,
                selected: sel,
                state: state,
                child: Text(o, style: lqText(17, weight: FontWeight.w600)),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ImageChoice extends StatefulWidget {
  const _ImageChoice({
    required this.prompt,
    required this.tiles,
    required this.answer,
    required this.speak,
    required this.register,
    this.verdict,
  });
  final String prompt;
  final List<String> tiles;
  final String answer;
  final PracticeSpeak speak;
  final PracticeRegister register;
  final LqVerdict? verdict;

  @override
  State<_ImageChoice> createState() => _ImageChoiceState();
}

class _ImageChoiceState extends State<_ImageChoice> {
  String? _sel;

  @override
  Widget build(BuildContext context) {
    final v = widget.verdict;
    widget.register(() => _sel == widget.answer, _sel != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Select the matching picture', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 12),
        _PhraseCard(text: widget.prompt, speak: widget.speak),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.95,
          children: [
            for (final t in widget.tiles)
              Builder(
                builder: (context) {
                  final sel = _sel == t;
                  var state = LqTileState.idle;
                  if (v != null) {
                    if (t == widget.answer) {
                      state = LqTileState.correct;
                    } else if (sel) {
                      state = LqTileState.wrong;
                    }
                  }
                  return LqTactile(
                    selected: sel,
                    state: state,
                    semanticLabel: 'Picture ${widget.tiles.indexOf(t) + 1}',
                    onTap: v == null ? () => setState(() => _sel = t) : null,
                    // No visible caption: the English concept name would give
                    // the answer away. Screen readers hear only the position.
                    child: Center(
                      child: LineArt(
                        concept: t,
                        size: 120,
                        framed: false,
                        semanticLabel:
                            'Picture ${widget.tiles.indexOf(t) + 1}',
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Duolingo-style word bank: underlined answer slots on top, chip tray below.
class _WordBank extends StatefulWidget {
  const _WordBank({
    required this.title,
    required this.prompt,
    required this.tokens,
    required this.bank,
    required this.register,
    this.verdict,
    this.compactHeader,
  });
  final String title;
  final String? prompt;
  final List<String> tokens;
  final List<String> bank;
  final PracticeRegister register;
  final LqVerdict? verdict;
  final Widget? compactHeader;

  @override
  State<_WordBank> createState() => _WordBankState();
}

class _WordBankState extends State<_WordBank> {
  final List<int> _placed = [];

  @override
  Widget build(BuildContext context) {
    final v = widget.verdict;
    final built = [for (final i in _placed) widget.bank[i]];
    widget.register(
      () => _n(built.join(' ')) == _n(widget.tokens.join(' ')),
      _placed.isNotEmpty,
      attempt: () => built.join(' '),
    );
    final slotState = v == null
        ? LqTileState.idle
        : (v.correct ? LqTileState.correct : LqTileState.wrong);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.compactHeader != null)
          widget.compactHeader!
        else ...[
          Text(widget.title, style: lqText(22, weight: FontWeight.w800)),
          if (widget.prompt != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: LqColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: LqColors.border, width: 1.5),
              ),
              child: Text(widget.prompt!, style: lqText(20, weight: FontWeight.w700)),
            ),
          ],
        ],
        const SizedBox(height: 18),
        // Answer area: chips land on underlined slots.
        Container(
          constraints: const BoxConstraints(minHeight: 110),
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: LqColors.border, width: 1.5),
              bottom: BorderSide(color: LqColors.border, width: 1.5),
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              for (var s = 0; s < math.max(widget.tokens.length, _placed.length); s++)
                LqUnderline(
                  color: slotState == LqTileState.correct
                      ? LqColors.goldLip
                      : slotState == LqTileState.wrong
                      ? LqColors.accent
                      : LqColors.muted,
                  child: s < _placed.length
                      ? LqChip(
                          text: widget.bank[_placed[s]],
                          state: slotState,
                          onTap: v == null
                              ? () => setState(() => _placed.removeAt(s))
                              : null,
                        )
                      : const SizedBox(width: 64, height: 44),
                ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 10,
          children: [
            for (var i = 0; i < widget.bank.length; i++)
              LqChip(
                text: widget.bank[i],
                used: _placed.contains(i),
                onTap: v == null && !_placed.contains(i)
                    ? () => setState(() => _placed.add(i))
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}

/// Drops-style letter wheel: line art on top, built word, letters in a ring.
class _LetterWheel extends StatefulWidget {
  const _LetterWheel({
    required this.concept,
    required this.answer,
    required this.letters,
    required this.register,
    this.verdict,
  });
  final String concept;
  final String answer;
  final List<String> letters;
  final PracticeRegister register;
  final LqVerdict? verdict;

  @override
  State<_LetterWheel> createState() => _LetterWheelState();
}

class _LetterWheelState extends State<_LetterWheel> {
  final List<int> _picked = [];

  @override
  Widget build(BuildContext context) {
    final v = widget.verdict;
    final built = [for (final i in _picked) widget.letters[i]].join();
    widget.register(() => _n(built) == _n(widget.answer), _picked.isNotEmpty, attempt: () => built);
    final target = widget.answer.replaceAll(' ', '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Spell what the picture shows', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 12),
        Center(child: LineArt(concept: widget.concept, size: 150)),
        const SizedBox(height: 14),
        Semantics(
          label: built.isEmpty ? 'No letters yet' : 'Built word: $built',
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            children: [
              for (var i = 0; i < math.max(target.characters.length, _picked.length); i++)
                LqUnderline(
                  child: SizedBox(
                    width: 26,
                    height: 38,
                    child: Center(
                      child: Text(
                        i < _picked.length ? widget.letters[_picked[i]] : '',
                        style: lqText(
                          24,
                          weight: FontWeight.w800,
                          color: v == null
                              ? LqColors.ink
                              : (v.correct ? LqColors.ink : LqColors.accent),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: SizedBox.square(
            dimension: 230,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 226,
                  height: 226,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: LqColors.border, width: 1.5),
                    color: LqColors.surface,
                  ),
                ),
                for (var i = 0; i < widget.letters.length; i++)
                  Builder(
                    builder: (context) {
                      final a = -math.pi / 2 + 2 * math.pi * i / widget.letters.length;
                      final used = _picked.contains(i);
                      return Transform.translate(
                        offset: Offset(math.cos(a) * 86, math.sin(a) * 86),
                        child: LqChip(
                          text: widget.letters[i],
                          used: used,
                          fontSize: 20,
                          onTap: v == null && !used
                              ? () => setState(() => _picked.add(i))
                              : null,
                        ),
                      );
                    },
                  ),
                Semantics(
                  button: true,
                  label: 'Remove last letter',
                  child: IconButton(
                    icon: const Icon(Icons.backspace_outlined, color: LqColors.accent),
                    onPressed: v == null && _picked.isNotEmpty
                        ? () => setState(() => _picked.removeLast())
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FillBlank extends StatefulWidget {
  const _FillBlank({
    required this.tokens,
    required this.blank,
    required this.answer,
    required this.meaning,
    required this.options,
    required this.register,
    this.meaningOnly = false,
    this.verdict,
  });
  final List<String> tokens;
  final int blank;
  final String answer;
  final String meaning;
  final List<String> options;
  final PracticeRegister register;
  final bool meaningOnly;
  final LqVerdict? verdict;

  @override
  State<_FillBlank> createState() => _FillBlankState();
}

class _FillBlankState extends State<_FillBlank> {
  String? _sel;

  @override
  Widget build(BuildContext context) {
    final v = widget.verdict;
    widget.register(() => _sel != null && _n(_sel!) == _n(widget.answer), _sel != null, attempt: () => _sel ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Fill in the blank', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: LqColors.canvas,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: LqColors.border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < widget.tokens.length; i++)
                    if (i == widget.blank)
                      LqUnderline(
                        color: _sel == null ? LqColors.muted : LqColors.accent,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 72),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _sel == null ? Colors.transparent : LqColors.accentTint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _sel ?? ' ',
                            textAlign: TextAlign.center,
                            style: lqText(22, weight: FontWeight.w800, color: LqColors.accent),
                          ),
                        ),
                      )
                    else
                      Text(widget.tokens[i], style: lqText(22, weight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.meaningOnly
                    ? 'Meaning: ${widget.meaning}'
                    : widget.meaning,
                style: lqText(15, color: LqColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final o in widget.options)
              LqChip(
                text: o,
                selected: _sel == o,
                fontSize: 18,
                state: v != null && _n(o) == _n(widget.answer)
                    ? LqTileState.correct
                    : (v != null && _sel == o && !v.correct
                          ? LqTileState.wrong
                          : LqTileState.idle),
                onTap: v == null ? () => setState(() => _sel = o) : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _MatchPairs extends StatefulWidget {
  const _MatchPairs({
    required this.pairs,
    required this.left,
    required this.right,
    required this.report,
    required this.speak,
    required this.done,
  });
  final List<List<String>> pairs;
  final List<String> left;
  final List<String> right;
  final PracticeReport report;
  final PracticeSpeak speak;
  final bool done;

  @override
  State<_MatchPairs> createState() => _MatchPairsState();
}

class _MatchPairsState extends State<_MatchPairs> {
  String? _l;
  String? _r;
  final Set<String> _matchedL = {};
  final Set<String> _matchedR = {};
  String? _wrongL;
  String? _wrongR;
  int _misses = 0;

  bool _isPair(String a, String b) =>
      widget.pairs.any((p) => p[0] == a && p[1] == b);

  void _tryMatch() {
    if (_l == null || _r == null) return;
    if (_isPair(_l!, _r!)) {
      _matchedL.add(_l!);
      _matchedR.add(_r!);
      _l = null;
      _r = null;
      if (_matchedL.length == widget.pairs.length) {
        widget.report(
          _misses == 0,
          answer: _misses == 0 ? null : 'All pairs matched',
          why: _misses == 0 ? null : 'You matched every pair after $_misses miss${_misses == 1 ? '' : 'es'}.',
        );
      }
    } else {
      _misses++;
      _wrongL = _l;
      _wrongR = _r;
      _l = null;
      _r = null;
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          setState(() {
            _wrongL = null;
            _wrongR = null;
          });
        }
      });
    }
  }

  Widget _cell(String text, bool isLeft) {
    final matched = isLeft ? _matchedL.contains(text) : _matchedR.contains(text);
    final sel = isLeft ? _l == text : _r == text;
    final wrong = isLeft ? _wrongL == text : _wrongR == text;
    return LqTactile(
      selected: sel,
      state: matched
          ? LqTileState.muted
          : wrong
          ? LqTileState.wrong
          : LqTileState.idle,
      onTap: matched || widget.done
          ? null
          : () {
              setState(() {
                if (isLeft) {
                  _l = text;
                  widget.speak(text);
                } else {
                  _r = text;
                }
                _tryMatch();
              });
            },
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: lqText(
          16,
          weight: FontWeight.w700,
          color: matched ? LqColors.muted : LqColors.ink,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Tap the matching pairs', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  for (final w in widget.left) ...[
                    _cell(w, true),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  for (final m in widget.right) ...[
                    _cell(m, false),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Matched ${_matchedL.length} of ${widget.pairs.length}',
          textAlign: TextAlign.center,
          style: lqText(14, color: LqColors.muted),
        ),
      ],
    );
  }
}

class _TrueFalse extends StatelessWidget {
  const _TrueFalse({
    required this.shown,
    required this.answer,
    required this.truth,
    required this.speak,
    required this.report,
    this.concept,
    this.word,
    this.verdict,
  });
  final String? concept;
  final String? word;
  final String shown;
  final bool answer;
  final String truth;
  final PracticeSpeak speak;
  final PracticeReport report;
  final LqVerdict? verdict;

  @override
  Widget build(BuildContext context) {
    final v = verdict;
    Widget choice(String label, bool value, IconData icon) {
      var state = LqTileState.idle;
      if (v != null && value == answer) state = LqTileState.correct;
      if (v != null && value != answer && v.correct == false) {
        // highlight the learner's wrong pick
      }
      return Expanded(
        child: LqTactile(
          state: state,
          onTap: v == null
              ? () => report(
                  value == answer,
                  answer: answer ? 'True' : 'False',
                  why: concept != null
                      ? 'The picture shows "$truth".'
                      : '"$word" means "$truth".',
                )
              : null,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: value ? LqColors.ink : LqColors.accent, size: 28),
              const SizedBox(height: 4),
              Text(label, style: lqText(16, weight: FontWeight.w800)),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Is this correct?', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 14),
        // Busuu-style media frame.
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: LqColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: LqColors.border, width: 1.5),
          ),
          child: Column(
            children: [
              if (concept != null)
                LineArt(concept: concept!, size: 170, framed: false)
              else
                LqAudioButton(size: 64, onTap: () => speak(word ?? '')),
              const SizedBox(height: 10),
              if (word != null)
                Text(word!, style: lqText(18, weight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: LqColors.canvas,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: LqColors.border, width: 1.5),
          ),
          child: Text(
            concept != null ? 'This is "$shown".' : 'It means "$shown".',
            textAlign: TextAlign.center,
            style: lqText(18, weight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            choice('False', false, Icons.close_rounded),
            const SizedBox(width: 12),
            choice('True', true, Icons.check_rounded),
          ],
        ),
      ],
    );
  }
}

/// Quizlet-style flashcard with a 3D flip and SM-2 style rating pills.
class _Flashcard extends StatefulWidget {
  const _Flashcard({
    required this.word,
    required this.meaning,
    required this.speak,
    required this.report,
    required this.done,
  });
  final String word;
  final String meaning;
  final PracticeSpeak speak;
  final PracticeReport report;
  final bool done;

  @override
  State<_Flashcard> createState() => _FlashcardState();
}

class _FlashcardState extends State<_Flashcard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _flip() {
    if (lqReduceMotion(context)) {
      _c.value = _c.value < 0.5 ? 1 : 0;
    } else if (_c.value < 0.5) {
      _c.forward();
    } else {
      _c.reverse();
    }
  }

  Widget _face(bool back) => Container(
    height: 300,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: back ? LqColors.goldTint : LqColors.canvas,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: back ? LqColors.gold : LqColors.border, width: 2),
      boxShadow: const [BoxShadow(color: Color(0xFFD1D5DB), offset: Offset(0, 4))],
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          back ? 'MEANING' : 'TAP TO FLIP',
          style: lqText(12, weight: FontWeight.w800, color: LqColors.muted)
              .copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 14),
        Text(
          back ? widget.meaning : widget.word,
          textAlign: TextAlign.center,
          style: lqText(30, weight: FontWeight.w800),
        ),
        const SizedBox(height: 18),
        LqAudioButton(size: 52, onTap: () => widget.speak(widget.word)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Review this word', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 14),
        Semantics(
          button: true,
          label: 'Flashcard. Tap to flip.',
          child: GestureDetector(
            onTap: _flip,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final t = _c.value;
                final back = t >= 0.5;
                final m = Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(t * math.pi);
                return Transform(
                  alignment: Alignment.center,
                  transform: m,
                  child: back
                      ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()..rotateY(math.pi),
                          child: _face(true),
                        )
                      : _face(false),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'How well did you know it?',
          textAlign: TextAlign.center,
          style: lqText(14, color: LqColors.muted),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final r in const [
              ('Again', LqColors.accentTint, false),
              ('Hard', LqColors.warmTint, true),
              ('Good', LqColors.goldTint, true),
              ('Easy', LqColors.gold, true),
            ]) ...[
              Expanded(
                child: LqTactile(
                  fill: r.$2,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  onTap: widget.done
                      ? null
                      : () => widget.report(
                          r.$3,
                          answer: widget.meaning,
                          why: '"${widget.word}" means "${widget.meaning}".',
                        ),
                  child: Text(
                    r.$1,
                    textAlign: TextAlign.center,
                    style: lqText(14, weight: FontWeight.w800),
                  ),
                ),
              ),
              if (r.$1 != 'Easy') const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );
  }
}

/// Speak / Babbel style speaking prompt with inline self-check feedback.
class _SpeakDrill extends StatefulWidget {
  const _SpeakDrill({
    required this.word,
    required this.speak,
    required this.report,
    required this.done,
    this.meaning,
    this.concept,
  });
  final String word;
  final String? meaning;
  final String? concept;
  final PracticeSpeak speak;
  final PracticeReport report;
  final bool done;

  @override
  State<_SpeakDrill> createState() => _SpeakDrillState();
}

class _SpeakDrillState extends State<_SpeakDrill> {
  bool _said = false;

  @override
  Widget build(BuildContext context) {
    final photo = widget.concept != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          photo ? 'Say what the picture shows' : 'Say this phrase',
          style: lqText(22, weight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: LqColors.canvas,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: LqColors.border, width: 1.5),
          ),
          child: Column(
            children: [
              if (photo) ...[
                LineArt(concept: widget.concept!, size: 170, framed: false),
                const SizedBox(height: 10),
              ],
              Text(
                widget.word,
                textAlign: TextAlign.center,
                style: lqText(photo ? 26 : 32, weight: FontWeight.w800),
              ),
              if (widget.meaning != null) ...[
                const SizedBox(height: 4),
                Text(widget.meaning!, style: lqText(15, color: LqColors.muted)),
              ],
              const SizedBox(height: 14),
              _AudioStrip(text: widget.word, speak: widget.speak),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Semantics(
            button: true,
            label: _said ? 'Said it' : 'Tap after you say it',
            child: GestureDetector(
              onTap: widget.done ? null : () => setState(() => _said = true),
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _said ? LqColors.gold : LqColors.accent,
                  boxShadow: [
                    BoxShadow(
                      color: _said ? LqColors.goldLip : LqColors.accentLip,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  _said ? Icons.check_rounded : Icons.mic_rounded,
                  color: _said ? LqColors.ink : Colors.white,
                  size: 40,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _said ? 'Now compare with the audio' : 'Say it aloud, then tap the mic',
          textAlign: TextAlign.center,
          style: lqText(14, color: LqColors.muted),
        ),
        if (_said && !widget.done) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: LqButton(
                  label: 'Needs Practice',
                  outlined: true,
                  onPressed: () => widget.report(
                    false,
                    answer: widget.word,
                    why: 'Listen once more, slowly, and copy the rhythm.',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LqButton(
                  label: 'I said it well',
                  onPressed: () => widget.report(true),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Duolingo-style dialogue bubbles; the learner builds the reply in one
/// bottom reply bar (Babbel).
class _Dialogue extends StatelessWidget {
  const _Dialogue({
    required this.lines,
    required this.replyIndex,
    required this.tokens,
    required this.bank,
    required this.speak,
    required this.register,
    this.verdict,
  });
  final List<List<String>> lines;
  final int replyIndex;
  final List<String> tokens;
  final List<String> bank;
  final PracticeSpeak speak;
  final PracticeRegister register;
  final LqVerdict? verdict;

  @override
  Widget build(BuildContext context) {
    Widget bubble(List<String> l, bool me, {bool reply = false}) => Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: const BoxConstraints(maxWidth: 290),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: me ? LqColors.accentTint : LqColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(me ? 18 : 4),
            bottomRight: Radius.circular(me ? 4 : 18),
          ),
          border: Border.all(
            color: me ? LqColors.accent : LqColors.border,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (reply && verdict == null)
              Text('Your reply: build it below', style: lqText(15, color: LqColors.muted))
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => speak(l[1]),
                    child: const Icon(Icons.volume_up_rounded, size: 20, color: LqColors.accent),
                  ),
                  const SizedBox(width: 6),
                  Flexible(child: Text(l[1], style: lqText(17, weight: FontWeight.w700))),
                ],
              ),
            if (l.length > 2 && l[2].isNotEmpty && !(reply && verdict == null))
              Text(l[2], style: lqText(13, color: LqColors.muted)),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Complete the conversation', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 14),
        for (var i = 0; i < lines.length; i++)
          bubble(lines[i], i == replyIndex, reply: i == replyIndex),
        const SizedBox(height: 8),
        _WordBank(
          title: '',
          prompt: null,
          tokens: tokens,
          bank: bank,
          verdict: verdict,
          register: register,
          compactHeader: Text(
            'Your reply',
            style: lqText(14, weight: FontWeight.w800, color: LqColors.muted),
          ),
        ),
      ],
    );
  }
}

/// Memrise-style native clip frame with tappable phrase pills.
class _NativeClip extends StatefulWidget {
  const _NativeClip({
    required this.pills,
    required this.speak,
    required this.report,
    required this.done,
  });
  final List<List<String>> pills;
  final PracticeSpeak speak;
  final PracticeReport report;
  final bool done;

  @override
  State<_NativeClip> createState() => _NativeClipState();
}

class _NativeClipState extends State<_NativeClip> {
  int _sel = 0;
  bool _slow = false;
  final Set<int> _heard = {};

  @override
  Widget build(BuildContext context) {
    final pill = widget.pills[_sel];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Listen to a native speaker', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 14),
        Container(
          height: 250,
          decoration: BoxDecoration(
            color: LqColors.warmTint,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: LqColors.border, width: 1.5),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Center(
                  child: CustomPaint(
                    size: const Size(190, 200),
                    painter: _SpeakerSilhouette(),
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < widget.pills.length; i++)
                      LqChip(
                        text: widget.pills[i][0],
                        selected: i == _sel,
                        state: _heard.contains(i) && i != _sel
                            ? LqTileState.correct
                            : LqTileState.idle,
                        onTap: () {
                          setState(() {
                            _sel = i;
                            _heard.add(i);
                          });
                          widget.speak(widget.pills[i][0], slow: _slow);
                        },
                      ),
                  ],
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: LqPill(
                  text: _slow ? '0.75x' : '1x',
                  color: LqColors.canvas,
                  border: LqColors.border,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            LqAudioButton(
              size: 48,
              onTap: () {
                setState(() => _heard.add(_sel));
                widget.speak(pill[0]);
              },
            ),
            const SizedBox(width: 10),
            LqAudioButton(
              size: 40,
              slow: true,
              onTap: () {
                setState(() {
                  _slow = true;
                  _heard.add(_sel);
                });
                widget.speak(pill[0], slow: true);
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                pill.length > 1 ? pill[1] : '',
                style: lqText(16, color: LqColors.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        LqButton(
          label: 'Continue',
          onPressed: widget.done ? null : () => widget.report(true),
        ),
      ],
    );
  }
}

/// Simple original line-art bust of a speaker (same stroke style).
class _SpeakerSilhouette extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height / 200;
    canvas.scale(s);
    final p = Paint()
      ..color = LqColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(95, 62), 34, p);
    final body = Path()
      ..moveTo(20, 200)
      ..quadraticBezierTo(26, 120, 95, 112)
      ..quadraticBezierTo(164, 120, 170, 200);
    canvas.drawPath(body, p);
    final smile = Path()
      ..moveTo(82, 72)
      ..quadraticBezierTo(95, 82, 108, 72);
    canvas.drawPath(smile, p);
    // sound lines
    for (var i = 0; i < 2; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(150, 60), radius: 14.0 + i * 10),
        -0.7,
        1.4,
        false,
        Paint()
          ..color = LqColors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ELSA-style roleplay task checklist.
class _Roleplay extends StatefulWidget {
  const _Roleplay({
    required this.scene,
    required this.tasks,
    required this.speak,
    required this.report,
    required this.done,
  });
  final String scene;
  final List<String> tasks;
  final PracticeSpeak speak;
  final PracticeReport report;
  final bool done;

  @override
  State<_Roleplay> createState() => _RoleplayState();
}

class _RoleplayState extends State<_Roleplay> {
  final Set<int> _done = {};

  @override
  Widget build(BuildContext context) {
    final all = _done.length == widget.tasks.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Roleplay', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(widget.scene, style: lqText(15, color: LqColors.muted)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LqColors.canvas,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: LqColors.border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.checklist_rounded, color: LqColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    'Tasks ${_done.length}/${widget.tasks.length}',
                    style: lqText(16, weight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < widget.tasks.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: LqTactile(
                    state: _done.contains(i) ? LqTileState.correct : LqTileState.idle,
                    onTap: widget.done
                        ? null
                        : () {
                            setState(() => _done.add(i));
                            widget.speak(widget.tasks[i]);
                          },
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Icon(
                          _done.contains(i)
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: _done.contains(i) ? LqColors.ink : LqColors.muted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Say: ${widget.tasks[i]}',
                            style: lqText(16, weight: FontWeight.w600),
                          ),
                        ),
                        const Icon(Icons.volume_up_rounded, color: LqColors.accent, size: 20),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        LqButton(
          label: all ? 'Continue' : 'Finish tasks to continue',
          onPressed: all && !widget.done ? () => widget.report(true) : null,
        ),
      ],
    );
  }
}

/// Brilliant-style visual teach card with an instant check and a guided
/// "why" hint after a wrong try.
class _TeachCheck extends StatefulWidget {
  const _TeachCheck({
    required this.word,
    required this.meaning,
    required this.options,
    required this.speak,
    required this.register,
    this.example,
    this.verdict,
  });
  final String word;
  final String meaning;
  final String? example;
  final List<String> options;
  final PracticeSpeak speak;
  final PracticeRegister register;
  final LqVerdict? verdict;

  @override
  State<_TeachCheck> createState() => _TeachCheckState();
}

class _TeachCheckState extends State<_TeachCheck> {
  String? _sel;

  @override
  Widget build(BuildContext context) {
    final v = widget.verdict;
    widget.register(() => _sel != null && _n(_sel!) == _n(widget.meaning), _sel != null, attempt: () => _sel ?? '');
    final hint = widget.example?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Learn, then check', style: lqText(22, weight: FontWeight.w800)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: LqColors.goldTint,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: LqColors.gold, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  LqAudioButton(size: 44, onTap: () => widget.speak(widget.word)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: widget.word,
                            style: lqText(22, weight: FontWeight.w800),
                          ),
                          TextSpan(
                            text: '  =  ',
                            style: lqText(20, color: LqColors.muted),
                          ),
                          TextSpan(
                            text: widget.meaning,
                            style: lqText(
                              20,
                              weight: FontWeight.w700,
                            ).copyWith(
                              backgroundColor: LqColors.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (hint != null && hint.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(hint, style: lqText(14, color: LqColors.muted)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Quick check: what does "${widget.word}" mean?', style: lqText(16, weight: FontWeight.w700)),
        const SizedBox(height: 10),
        for (final o in widget.options) ...[
          LqRadioChoice(
            text: o,
            selected: _sel == o,
            state: v == null
                ? LqTileState.idle
                : _n(o) == _n(widget.meaning)
                ? LqTileState.correct
                : (_sel == o ? LqTileState.wrong : LqTileState.idle),
            onTap: v == null ? () => setState(() => _sel = o) : null,
          ),
          const SizedBox(height: 10),
        ],
        if (v != null && !v.correct)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LqColors.warmTint,
              borderRadius: BorderRadius.circular(12),
              border: const BorderDirectional(
                start: BorderSide(color: LqColors.warm, width: 4),
              ),
            ),
            child: Text(
              'Try again: look back at the highlighted meaning above. "${widget.word}" means "${widget.meaning}".',
              style: lqText(14),
            ),
          ),
      ],
    );
  }
}
