import 'package:flutter/material.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:flutter/services.dart';
import '../../utils/polie_design_tokens.dart';

/// Core Polie card container.
/// Previously glassmorphism; now a clearer elevated surface for readability.
class PolieGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool hasGlow;
  final Color? glowColor;
  final double? borderRadius;

  const PolieGlassCard({
    super.key,
    required this.child,
    this.padding,
    this.hasGlow = false,
    this.glowColor,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final radius = borderRadius ?? PolieRadius.lg;
    return Container(
      padding: padding ?? EdgeInsets.all(PolieSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? PolieColors.surfaceContainer : PolieColors.surfaceContainerLight,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: hasGlow
            ? PolieElevation.level2(context, glowColor: glowColor ?? PolieColors.royalAmethyst)
            : PolieElevation.level1(context),
        border: Border.all(
          color: isDark ? colorScheme.outline.withValues(alpha: 0.24) : colorScheme.outline.withValues(alpha: 0.18),
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

/// Language pill — always visible, shows selected language. States: idle, selected (glow), detecting (pulse).
class PolieLanguagePill extends StatelessWidget {
  final String label;
  final String? regionTag;
  final bool isSelected;
  final bool isDetecting;
  final Color? accentColor;
  final VoidCallback? onTap;

  const PolieLanguagePill({
    super.key,
    required this.label,
    this.regionTag,
    this.isSelected = false,
    this.isDetecting = false,
    this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? PolieColors.royalAmethyst;
    return GestureDetector(
      onTap: onTap != null
          ? () {
              HapticFeedback.lightImpact();
              onTap!();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: PolieSpacing.md,
          vertical: PolieSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(PolieRadius.pill),
          border: Border.all(
            color: isSelected ? color : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isDetecting)
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            if (isDetecting) SizedBox(width: PolieSpacing.sm),
            Text(
              label,
              style: PolieTypography.label(context).copyWith(
                color: isSelected ? color : PolieColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            if (regionTag != null && regionTag!.isNotEmpty) ...[
              SizedBox(width: PolieSpacing.xs),
              Text(
                '— $regionTag',
                style: PolieTypography.bodySmall(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Chat bubble: user, AI (teacher/character), or correction overlay.
enum PolieChatBubbleRole { user, assistant, correction }

class PolieChatBubble extends StatelessWidget {
  final String text;
  final PolieChatBubbleRole role;
  final bool isCorrectionOverlay;
  final String? correctionText;

  const PolieChatBubble({
    super.key,
    required this.text,
    this.role = PolieChatBubbleRole.assistant,
    this.isCorrectionOverlay = false,
    this.correctionText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUser = role == PolieChatBubbleRole.user;
    final isCorrection = role == PolieChatBubbleRole.correction || isCorrectionOverlay;

    Color bubbleColor;
    Color textColor;
    Alignment alignment;
    if (isCorrection) {
      bubbleColor = PolieColors.errorMuted.withValues(alpha: 0.2);
      textColor = PolieColors.error;
      alignment = Alignment.centerLeft;
    } else if (isUser) {
      bubbleColor = PolieColors.royalAmethyst.withValues(alpha: 0.25);
      textColor = PolieColors.textPrimary;
      alignment = Alignment.centerRight;
    } else {
      bubbleColor = isDark ? PolieColors.surfaceContainer : PolieColors.surfaceContainerLight;
      textColor = isDark ? PolieColors.textPrimary : PolieColors.textPrimaryLight;
      alignment = Alignment.centerLeft;
    }

    return Align(
      alignment: alignment,
      child: Container(
        margin: EdgeInsets.symmetric(
          vertical: PolieSpacing.xs,
          horizontal: PolieSpacing.md,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: PolieSpacing.md,
          vertical: PolieSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(PolieRadius.md),
            topRight: Radius.circular(PolieRadius.md),
            bottomLeft: Radius.circular(isUser ? PolieRadius.md : 4),
            bottomRight: Radius.circular(isUser ? 4 : PolieRadius.md),
          ),
          border: Border.all(
            color: isUser
                ? PolieColors.royalAmethyst.withValues(alpha: 0.4)
                : Theme.of(context).colorScheme.outline.withValues(alpha: 0.08),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: PolieTypography.body(context).copyWith(color: textColor),
            ),
            if (isCorrectionOverlay && correctionText != null && correctionText!.isNotEmpty) ...[
              SizedBox(height: PolieSpacing.xs),
              Text(
                '→ $correctionText',
                style: PolieTypography.bodySmall(context).copyWith(
                  color: PolieColors.electricTeal,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Primary button with gradient glow. States: default, pressed, loading (orb morph), disabled.
class PoliePrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool enabled;
  final IconData? icon;

  const PoliePrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.enabled = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = (enabled && !loading && onPressed != null) ? onPressed! : null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: effectiveOnPressed != null
              ? () {
                  HapticFeedback.mediumImpact();
                  effectiveOnPressed();
                }
              : null,
          borderRadius: BorderRadius.circular(PolieRadius.md),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: PolieSpacing.xl,
              vertical: PolieSpacing.md,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(PolieRadius.md),
            ),
            child: loading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.onPrimary),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon!, color: Theme.of(context).colorScheme.onPrimary, size: 20),
                        SizedBox(width: PolieSpacing.sm),
                      ],
                      Text(
                        label,
                        style: PolieTypography.label(context).copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Glass morphism input field for Polie AI chat
class PolieInputField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool enabled;
  final int maxLines;
  final int? maxLength;

  const PolieInputField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final borderColor = isDark
        ? colorScheme.outline.withValues(alpha: 0.32)
        : colorScheme.outline.withValues(alpha: 0.22);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: PolieSpacing.md,
        vertical: PolieSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isDark ? PolieColors.surfaceContainer : PolieColors.surfaceContainerLight,
        borderRadius: BorderRadius.circular(PolieRadius.lg),
        border: Border.all(color: borderColor),
        boxShadow: PolieElevation.level1(context),
      ),
      child: Row(
        children: [
          if (prefixIcon != null) ...[
            Icon(prefixIcon, color: colorScheme.onSurfaceVariant, size: PolieSpacing.md),
            SizedBox(width: PolieSpacing.sm),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              maxLines: maxLines,
              maxLength: maxLength,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: PolieTypography.body(context).copyWith(
                color: colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: PolieTypography.body(context).copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (suffixIcon != null) ...[
            SizedBox(width: PolieSpacing.sm),
            GestureDetector(
              onTap: onSuffixTap,
              child: Icon(suffixIcon, color: colorScheme.onSurfaceVariant, size: PolieSpacing.md),
            ),
          ],
        ],
      ),
    );
  }
}

/// Floating language pill for Polie/AI Chat — always visible (e.g. top-right).
/// Use inside a Stack with Positioned, or as an AppBar action.
class PolieFloatingLanguagePill extends StatelessWidget {
  final String languageName;
  final String? regionTag;
  final Color? accentColor;
  final VoidCallback? onTap;

  const PolieFloatingLanguagePill({
    super.key,
    required this.languageName,
    this.regionTag,
    this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PolieLanguagePill(
      label: languageName,
      regionTag: regionTag,
      isSelected: false,
      isDetecting: false,
      accentColor: accentColor,
      onTap: onTap,
    );
  }
}

class PolieModeSwitcherItem<T> {
  final T value;
  final String icon;
  final IconData? iconData;
  final String label;
  const PolieModeSwitcherItem({
    required this.value,
    required this.icon,
    required this.label,
    this.iconData,
  });
}

class PolieModeSwitcherRail<T> extends StatefulWidget {
  final T selected;
  final List<PolieModeSwitcherItem<T>> items;
  final ValueChanged<T> onChanged;
  final Color? accent;
  final Color? activeTextColor;

  const PolieModeSwitcherRail({
    super.key,
    required this.selected,
    required this.items,
    required this.onChanged,
    this.accent,
    this.activeTextColor,
  });

  @override
  State<PolieModeSwitcherRail<T>> createState() =>
      _PolieModeSwitcherRailState<T>();
}

class _PolieModeSwitcherRailState<T> extends State<PolieModeSwitcherRail<T>> {
  final ScrollController _scroll = ScrollController();
  List<GlobalKey> _keys = const [];
  bool _canScrollLeft = false;
  bool _canScrollRight = true;

  @override
  void initState() {
    super.initState();
    _syncKeys();
    _scroll.addListener(_updateScrollFades);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelected();
      _updateScrollFades();
    });
  }

  void _updateScrollFades() {
    if (!mounted || !_scroll.hasClients) return;
    final pos = _scroll.position;
    final left = pos.pixels > 2;
    final right = pos.pixels < pos.maxScrollExtent - 2;
    if (left != _canScrollLeft || right != _canScrollRight) {
      setState(() {
        _canScrollLeft = left;
        _canScrollRight = right;
      });
    }
  }

  @override
  void didUpdateWidget(covariant PolieModeSwitcherRail<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _syncKeys();
    }
    if (oldWidget.selected != widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
    }
  }

  void _syncKeys() {
    _keys = List<GlobalKey>.generate(
      widget.items.length,
      (_) => GlobalKey(),
      growable: false,
    );
  }

  void _scrollToSelected() {
    if (!mounted || !_scroll.hasClients) return;
    final idx = widget.items.indexWhere((e) => e.value == widget.selected);
    if (idx < 0 || idx >= _keys.length) return;
    final ctx = _keys[idx].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.4,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final activeBg = widget.accent ?? cs.primary;
    final activeFg = widget.activeTextColor ?? cs.onPrimary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: 44,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            _canScrollLeft ? Colors.transparent : Colors.black,
            Colors.black,
            Colors.black,
            _canScrollRight ? Colors.transparent : Colors.black,
          ],
          stops: const [0.0, 0.08, 0.80, 1.0],
        ).createShader(bounds),
        child: ListView.separated(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: 2, right: 28),
          itemCount: widget.items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (context, index) {
            final item = widget.items[index];
            final active = item.value == widget.selected;
            return Semantics(
              key: _keys[index],
              button: true,
              selected: active,
              label: item.label,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onChanged(item.value);
                },
                child: Center(
                  child: AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: active ? activeBg : cs.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: active ? activeBg : cs.outlineVariant,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.iconData != null)
                          Icon(
                            item.iconData,
                            size: 15,
                            color: active ? activeFg : cs.onSurfaceVariant,
                          )
                        else
                          Text(
                            item.icon,
                            style: TextStyle(
                              fontSize: 14,
                              color: active ? activeFg : cs.onSurfaceVariant,
                            ),
                          ),
                        const SizedBox(width: 5),
                        Text(
                          item.label,
                          maxLines: 1,
                          style: LingAfriqFonts.roleStyle(
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                            color: active ? activeFg : cs.onSurface,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
