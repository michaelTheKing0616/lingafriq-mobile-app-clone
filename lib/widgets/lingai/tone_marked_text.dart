import 'package:flutter/material.dart';
import 'package:lingafriq/design/tokens.g.dart';

/// Renders target-language text with subtle, WCAG-AA tone-mark colouring.
///
/// Works purely from Unicode combining marks (acute = high, grave = low,
/// circumflex/caron = contour) so it never invents tone information on
/// unmarked text.
class ToneMarkedText extends StatelessWidget {
  const ToneMarkedText({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.selectable = false,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool selectable;

  static const Set<int> _highMarks = <int>{0x0301, 0x030B}; // acute, double acute
  static const Set<int> _lowMarks = <int>{0x0300, 0x030F}; // grave, double grave
  static const Set<int> _contourMarks = <int>{0x0302, 0x030C}; // circumflex, caron

  static bool hasToneMarks(String input) {
    for (final rune in input.runes) {
      if (_highMarks.contains(rune) ||
          _lowMarks.contains(rune) ||
          _contourMarks.contains(rune)) {
        return true;
      }
    }
    return false;
  }

  /// Decomposes common precomposed Latin accented letters into base + combining
  /// tone mark so words stored in NFC still receive accurate tone colouring.
  static final Map<int, String> _nfcHints = <int, String>{
    0x00E1: 'a\u0301', 0x00C1: 'A\u0301', 0x00E0: 'a\u0300', 0x00C0: 'A\u0300',
    0x00E9: 'e\u0301', 0x00C9: 'E\u0301', 0x00E8: 'e\u0300', 0x00C8: 'E\u0300',
    0x00ED: 'i\u0301', 0x00CD: 'I\u0301', 0x00EC: 'i\u0300', 0x00CC: 'I\u0300',
    0x00F3: 'o\u0301', 0x00D3: 'O\u0301', 0x00F2: 'o\u0300', 0x00D2: 'O\u0300',
    0x00FA: 'u\u0301', 0x00DA: 'U\u0301', 0x00F9: 'u\u0300', 0x00D9: 'U\u0300',
    0x0144: 'n\u0301', 0x0143: 'N\u0301', 0x01F9: 'n\u0300', 0x01F8: 'N\u0300',
    0x1E3F: 'm\u0301', 0x1E3E: 'M\u0301',
  };

  static bool hasAnyToneSignal(String input) {
    for (final rune in input.runes) {
      if (_highMarks.contains(rune) ||
          _lowMarks.contains(rune) ||
          _contourMarks.contains(rune) ||
          _nfcHints.containsKey(rune)) {
        return true;
      }
    }
    return false;
  }

  static List<(String cluster, ToneMarkKind kind)> _clusters(String input) {
    final result = <(String, ToneMarkKind)>[];
    final runes = input.runes.toList();
    var i = 0;
    while (i < runes.length) {
      final base = runes[i];
      final nfc = _nfcHints[base];
      final buf = StringBuffer()..writeCharCode(base);
      var kind = ToneMarkKind.neutral;
      if (nfc != null) {
        for (final r in nfc.runes) {
          if (_highMarks.contains(r)) kind = ToneMarkKind.high;
          if (_lowMarks.contains(r)) kind = ToneMarkKind.low;
        }
      }
      var j = i + 1;
      while (j < runes.length && _isCombining(runes[j])) {
        final r = runes[j];
        buf.writeCharCode(r);
        if (_highMarks.contains(r)) {
          kind = ToneMarkKind.high;
        } else if (_lowMarks.contains(r)) {
          kind = ToneMarkKind.low;
        } else if (_contourMarks.contains(r)) {
          kind = ToneMarkKind.contour;
        }
        j++;
      }
      result.add((buf.toString(), kind));
      i = j;
    }
    return result;
  }

  static bool _isCombining(int r) =>
      (r >= 0x0300 && r <= 0x036F) ||
      (r >= 0x1AB0 && r <= 0x1AFF) ||
      (r >= 0x1DC0 && r <= 0x1DFF);

  static Color colorFor(ToneMarkKind kind, ThemeData theme, Color fallback) {
    final isDark = theme.brightness == Brightness.dark;
    return switch (kind) {
      ToneMarkKind.high => theme.colorScheme.primary,
      ToneMarkKind.low => isDark
          ? LingAfriqTokens.hexFFF2B35B
          : LingAfriqTokens.hexFF8A4A10,
      ToneMarkKind.contour => isDark
          ? LingAfriqTokens.hexFFF2B35B
          : LingAfriqTokens.hexFF8A4A10,
      ToneMarkKind.neutral => fallback,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = (style ?? DefaultTextStyle.of(context).style);
    final fallback = baseStyle.color ?? theme.colorScheme.onSurface;

    if (!hasAnyToneSignal(text)) {
      if (selectable) {
        return SelectableText(
          text,
          style: baseStyle,
          textAlign: textAlign,
          maxLines: maxLines,
        );
      }
      return Text(
        text,
        style: baseStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final spans = <TextSpan>[];
    final buf = StringBuffer();
    ToneMarkKind? currentKind;

    void flush() {
      if (buf.isEmpty || currentKind == null) return;
      final c = colorFor(currentKind, theme, fallback);
      spans.add(
        TextSpan(
          text: buf.toString(),
          style: currentKind == ToneMarkKind.neutral
              ? null
              : TextStyle(color: c),
        ),
      );
      buf.clear();
    }

    for (final (cluster, kind) in _clusters(text)) {
      if (currentKind != null && currentKind != kind) flush();
      currentKind = kind;
      buf.write(cluster);
    }
    flush();

    final rich = TextSpan(style: baseStyle, children: spans);
    if (selectable) {
      return SelectableText.rich(
        rich,
        textAlign: textAlign,
        maxLines: maxLines,
      );
    }
    return Text.rich(
      rich,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

enum ToneMarkKind { neutral, high, low, contour }
