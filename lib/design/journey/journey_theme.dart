import 'package:flutter/material.dart';
import 'package:lingafriq/design/brand_fill.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';

/// Colour roles for onboarding v2. Values live in design/tokens/tokens.json.
@immutable
class JourneyColors {
  const JourneyColors({
    required this.canvas,
    required this.surface,
    required this.raised,
    required this.ink,
    required this.muted,
    required this.line,
    required this.lineStrong,
    required this.brand,
    required this.brandMark,
    required this.brandSoft,
    required this.onBrand,
    required this.warm,
    required this.warmSoft,
    required this.gold,
    required this.goldSoft,
    required this.onWarm,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.warningSoft,
    required this.disabled,
    required this.onDisabled,
    required this.inverse,
    required this.onInverse,
    required this.isDark,
  });

  final Color canvas;
  final Color surface;
  final Color raised;
  final Color ink;
  final Color muted;
  final Color line;
  final Color lineStrong;
  final Color brand;
  final Color brandMark;
  final Color brandSoft;
  final Color onBrand;
  final Color warm;
  final Color warmSoft;
  final Color gold;
  final Color goldSoft;
  final Color onWarm;
  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warning;
  final Color warningSoft;
  final Color disabled;
  final Color onDisabled;
  final Color inverse;
  final Color onInverse;
  final bool isDark;

  /// Filled primary action. The same in both modes.
  Color get fill => LingBrandFill.fill;
  Color get onFill => LingBrandFill.onFill;

  static const light = JourneyColors(
    canvas: LingAfriqTokens.journeyLightCanvas,
    surface: LingAfriqTokens.journeyLightSurface,
    raised: LingAfriqTokens.journeyLightRaised,
    ink: LingAfriqTokens.journeyLightInk,
    muted: LingAfriqTokens.journeyLightMuted,
    line: LingAfriqTokens.journeyLightLine,
    lineStrong: LingAfriqTokens.journeyLightLineStrong,
    brand: LingAfriqTokens.journeyLightBrand,
    brandMark: LingAfriqTokens.journeyLightBrandMark,
    brandSoft: LingAfriqTokens.journeyLightBrandSoft,
    onBrand: LingAfriqTokens.journeyLightOnBrand,
    warm: LingAfriqTokens.journeyLightWarm,
    warmSoft: LingAfriqTokens.journeyLightWarmSoft,
    gold: LingAfriqTokens.journeyLightGold,
    goldSoft: LingAfriqTokens.journeyLightGoldSoft,
    onWarm: LingAfriqTokens.journeyLightOnWarm,
    success: LingAfriqTokens.journeyLightSuccess,
    successSoft: LingAfriqTokens.journeyLightSuccessSoft,
    danger: LingAfriqTokens.journeyLightDanger,
    dangerSoft: LingAfriqTokens.journeyLightDangerSoft,
    warning: LingAfriqTokens.journeyLightWarning,
    warningSoft: LingAfriqTokens.journeyLightWarningSoft,
    disabled: LingAfriqTokens.journeyLightDisabled,
    onDisabled: LingAfriqTokens.journeyLightOnDisabled,
    inverse: LingAfriqTokens.journeyLightInverse,
    onInverse: LingAfriqTokens.journeyLightOnInverse,
    isDark: false,
  );

  static const dark = JourneyColors(
    canvas: LingAfriqTokens.journeyDarkCanvas,
    surface: LingAfriqTokens.journeyDarkSurface,
    raised: LingAfriqTokens.journeyDarkRaised,
    ink: LingAfriqTokens.journeyDarkInk,
    muted: LingAfriqTokens.journeyDarkMuted,
    line: LingAfriqTokens.journeyDarkLine,
    lineStrong: LingAfriqTokens.journeyDarkLineStrong,
    brand: LingAfriqTokens.journeyDarkBrand,
    brandMark: LingAfriqTokens.journeyDarkBrandMark,
    brandSoft: LingAfriqTokens.journeyDarkBrandSoft,
    onBrand: LingAfriqTokens.journeyDarkOnBrand,
    warm: LingAfriqTokens.journeyDarkWarm,
    warmSoft: LingAfriqTokens.journeyDarkWarmSoft,
    gold: LingAfriqTokens.journeyDarkGold,
    goldSoft: LingAfriqTokens.journeyDarkGoldSoft,
    onWarm: LingAfriqTokens.journeyDarkOnWarm,
    success: LingAfriqTokens.journeyDarkSuccess,
    successSoft: LingAfriqTokens.journeyDarkSuccessSoft,
    danger: LingAfriqTokens.journeyDarkDanger,
    dangerSoft: LingAfriqTokens.journeyDarkDangerSoft,
    warning: LingAfriqTokens.journeyDarkWarning,
    warningSoft: LingAfriqTokens.journeyDarkWarningSoft,
    disabled: LingAfriqTokens.journeyDarkDisabled,
    onDisabled: LingAfriqTokens.journeyDarkOnDisabled,
    inverse: LingAfriqTokens.journeyDarkInverse,
    onInverse: LingAfriqTokens.journeyDarkOnInverse,
    isDark: true,
  );
}

/// Spacing, radius and size scale.
abstract final class JSpace {
  static const double xs = LingAfriqTokens.spacing4;
  static const double sm = LingAfriqTokens.spacing8;
  static const double md = LingAfriqTokens.spacing12;
  static const double lg = LingAfriqTokens.spacing16;
  static const double lgx = LingAfriqTokens.spacing20;
  static const double xl = LingAfriqTokens.spacing24;
  static const double xxl = LingAfriqTokens.spacing32;
  static const double x3 = LingAfriqTokens.spacing40;
  static const double x4 = LingAfriqTokens.spacing48;
  static const double x5 = LingAfriqTokens.spacing56;
  static const double x6 = LingAfriqTokens.spacing64;
  static const double x7 = LingAfriqTokens.spacing72;
  static const double x8 = LingAfriqTokens.spacing96;
  static const double x9 = LingAfriqTokens.spacing120;

  static const double gutter = xl;
  static const double touch = x4;
  static const double control = x5;
  static const double maxWidth = 520;
  static const double iconSm = lg;
  static const double icon = lgx;
  static const double iconLg = xl;
  static const double iconXl = xxl;

  static const double hairline = LingAfriqTokens.strokehairline;
  static const double stroke = LingAfriqTokens.strokeregular;
  static const double strokeBold = LingAfriqTokens.strokebold;

  static const rSm = BorderRadius.all(
    Radius.circular(LingAfriqTokens.radiussm),
  );
  static const rMd = BorderRadius.all(
    Radius.circular(LingAfriqTokens.radiusmd),
  );
  static const rLg = BorderRadius.all(
    Radius.circular(LingAfriqTokens.radiuslg),
  );
  static const rCard = BorderRadius.all(
    Radius.circular(LingAfriqTokens.radiuscard),
  );
  static const rXl = BorderRadius.all(
    Radius.circular(LingAfriqTokens.radiusxl),
  );
  static const rHero = BorderRadius.all(
    Radius.circular(LingAfriqTokens.radiushero),
  );
  static const rPill = BorderRadius.all(
    Radius.circular(LingAfriqTokens.radiuspill),
  );

  /// Arch used to frame scenic art.
  static const arch = BorderRadius.vertical(
    top: Radius.circular(LingAfriqTokens.radiuspill),
    bottom: Radius.circular(LingAfriqTokens.radiuscard),
  );
}

/// Motion scale. Product motion never exceeds 300 ms.
abstract final class JMotion {
  static const Curve curve = Cubic(0.23, 1, 0.32, 1);
  static const instant = Duration(
    milliseconds: LingAfriqTokens.motionProductInstant,
  );
  static const fast = Duration(milliseconds: LingAfriqTokens.motionProductFast);
  static const base = Duration(milliseconds: LingAfriqTokens.motionProductBase);
  static const slow = Duration(milliseconds: LingAfriqTokens.motionProductSlow);
  static const celebrate = Duration(
    milliseconds: LingAfriqTokens.motionRareLessonComplete,
  );
  static const double travel = LingAfriqTokens.spacing24;
  static const double rise = LingAfriqTokens.spacing12;
  static const double pressScale = 0.97;

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [full], or the short fade length when motion is reduced.
  static Duration of(BuildContext context, Duration full) =>
      reduced(context) && full > fast ? fast : full;
}

/// Type scale. Sizes are in logical pixels before text scaling.
@immutable
class JourneyType {
  const JourneyType(this.colors, {this.connected = false});

  static const displayFamily = 'JourneyDisplay';
  static const textFamily = 'JourneyText';
  static const targetFamily = 'Andika';

  final JourneyColors colors;

  /// True for scripts such as Arabic, where tracking and italics break joins.
  final bool connected;

  TextStyle _display(
    double size,
    double height, {
    FontWeight weight = FontWeight.w600,
    double tracking = 0,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontFamilyFallback: LingAfriqFonts.fallback,
      fontSize: size,
      height: connected ? height + 0.2 : height,
      fontWeight: weight,
      letterSpacing: connected ? 0 : tracking,
      color: colors.ink,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  TextStyle _text(
    double size,
    double height,
    FontWeight weight, {
    Color? color,
    double tracking = 0,
  }) {
    return TextStyle(
      fontFamily: textFamily,
      fontFamilyFallback: LingAfriqFonts.fallback,
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: connected ? 0 : tracking,
      color: color ?? colors.ink,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  TextStyle get hero => _display(44, 1.08, tracking: -1);
  TextStyle get h1 => _display(32, 1.15, tracking: -0.5);
  TextStyle get h2 => _display(24, 1.2, tracking: -0.2);
  TextStyle get h3 => _display(20, 1.25);
  TextStyle get numeral => _display(28, 1.1);

  /// Large greeting in the target language. Generous leading keeps stacked
  /// diacritics clear.
  TextStyle get greeting => _display(52, 1.3, weight: FontWeight.w500);
  TextStyle get greetingSm => _display(24, 1.35, weight: FontWeight.w500);

  TextStyle get italic =>
      _display(44, 1.08, weight: FontWeight.w500, tracking: -1).copyWith(
        fontStyle: connected ? FontStyle.normal : FontStyle.italic,
        color: colors.brand,
      );

  TextStyle get bodyLg => _text(18, 1.5, FontWeight.w400, color: colors.muted);
  TextStyle get body => _text(16, 1.5, FontWeight.w400);
  TextStyle get bodyMuted => body.copyWith(color: colors.muted);
  TextStyle get title => _text(16, 1.35, FontWeight.w600);
  TextStyle get small => _text(14, 1.45, FontWeight.w400, color: colors.muted);
  TextStyle get label => _text(14, 1.3, FontWeight.w600);
  TextStyle get caption =>
      _text(13, 1.35, FontWeight.w500, color: colors.muted);
  TextStyle get overline =>
      _text(12, 1.3, FontWeight.w600, color: colors.brand, tracking: 1.2);
  TextStyle get button => _text(16, 1.25, FontWeight.w600);

  /// Lesson text in the target language.
  TextStyle get target => const TextStyle(
    fontFamily: targetFamily,
    fontFamilyFallback: LingAfriqFonts.fallback,
    fontSize: _targetSize,
    height: 1.5,
    leadingDistribution: TextLeadingDistribution.even,
  ).copyWith(color: colors.ink);
  TextStyle get targetLg =>
      target.copyWith(fontSize: _targetLgSize, fontWeight: FontWeight.w700);

  static const double _targetSize = 20;
  static const double _targetLgSize = 32;
}

/// Resolved theme for one subtree.
@immutable
class JourneyThemeData {
  JourneyThemeData(this.colors, {bool connected = false})
    : type = JourneyType(colors, connected: connected);

  final JourneyColors colors;
  final JourneyType type;

  static final light = JourneyThemeData(JourneyColors.light);
  static final dark = JourneyThemeData(JourneyColors.dark);
  static final lightConnected = JourneyThemeData(
    JourneyColors.light,
    connected: true,
  );
  static final darkConnected = JourneyThemeData(
    JourneyColors.dark,
    connected: true,
  );

  static JourneyThemeData resolve(Brightness b, {bool connected = false}) {
    if (b == Brightness.dark) return connected ? darkConnected : dark;
    return connected ? lightConnected : light;
  }
}

/// Installs the onboarding v2 theme and restores the device text scale.
class JourneyTheme extends StatelessWidget {
  const JourneyTheme({super.key, required this.child, this.textScale});

  final Widget child;

  /// Overrides the scale. When null the device scale is used, capped at 2.
  final double? textScale;

  static const double maxTextScale = 2;
  static const double _largeScale = 1.3;

  static JourneyThemeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_JourneyScope>();
    return scope?.data ??
        JourneyThemeData.resolve(Theme.of(context).brightness);
  }

  /// True when layouts should stack and the action bar should scroll inline.
  static bool isLarge(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) / 10 > _largeScale;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final locale = Localizations.maybeLocaleOf(context);
    final data = JourneyThemeData.resolve(
      brightness,
      connected: locale?.languageCode == 'ar',
    );
    final c = data.colors;
    final media = MediaQuery.of(context);
    final device = MediaQueryData.fromView(View.of(context)).textScaler;
    // The app root pins the scale to 1, so read the device value directly.
    final inherited = media.textScaler;
    final base = textScale != null
        ? TextScaler.linear(textScale!)
        : (inherited.scale(10) != 10 ? inherited : device);
    return _JourneyScope(
      data: data,
      child: Theme(
        data: ThemeData(
          brightness: brightness,
          useMaterial3: true,
          fontFamily: JourneyType.textFamily,
          fontFamilyFallback: LingAfriqFonts.fallback,
          scaffoldBackgroundColor: c.canvas,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          colorScheme:
              ColorScheme.fromSeed(
                seedColor: c.fill,
                brightness: brightness,
              ).copyWith(
                primary: c.brand,
                onPrimary: c.onFill,
                surface: c.canvas,
                onSurface: c.ink,
                error: c.danger,
              ),
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: c.brand,
            selectionColor: c.brandMark.withValues(alpha: 0.25),
            selectionHandleColor: c.brand,
          ),
        ),
        child: MediaQuery(
          data: media.copyWith(
            textScaler: base.clamp(maxScaleFactor: maxTextScale),
          ),
          child: DefaultTextStyle(style: data.type.body, child: child),
        ),
      ),
    );
  }
}

class _JourneyScope extends InheritedWidget {
  const _JourneyScope({required this.data, required super.child});
  final JourneyThemeData data;
  @override
  bool updateShouldNotify(_JourneyScope old) => old.data != data;
}

extension JourneyContext on BuildContext {
  JourneyColors get jc => JourneyTheme.of(this).colors;
  JourneyType get jt => JourneyTheme.of(this).type;
}
