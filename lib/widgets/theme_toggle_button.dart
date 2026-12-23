import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/providers/theme_mode_provider.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Easy-to-find dark mode toggle button
/// Can be placed in app bar, drawer, or as a floating action button
class ThemeToggleButton extends ConsumerWidget {
  final bool showLabel;
  final bool isFloating;
  final EdgeInsets? padding;

  const ThemeToggleButton({
    super.key,
    this.showLabel = false,
    this.isFloating = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (isFloating) {
      return FloatingActionButton(
        mini: true,
        onPressed: () => _toggleTheme(context, ref),
        backgroundColor:
            isDark ? ModernGriotColors.primary : context.panSecondary,
        child: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      )
          .animate()
          .fadeIn(duration: 300.ms)
          .scale(delay: 100.ms, duration: 300.ms);
    }

    return InkWell(
      onTap: () => _toggleTheme(context, ref),
      borderRadius: BorderRadius.circular(PanAfricanRadius.round),
      child: Container(
        padding: padding ??
            EdgeInsets.symmetric(
              horizontal: PanAfricanSpacing.sm,
              vertical: PanAfricanSpacing.xs,
            ),
        decoration: BoxDecoration(
          color: isDark
              ? ModernGriotColors.primary.withValues(alpha: 0.1)
              : context.panSecondary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(PanAfricanRadius.round),
          border: Border.all(
            color: isDark
                ? ModernGriotColors.primary.withValues(alpha: 0.3)
                : context.panSecondary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 20.sp,
              color:
                  isDark ? ModernGriotColors.primary : context.panSecondary,
            ),
            if (showLabel) ...[
              SizedBox(width: PanAfricanSpacing.xs),
              Text(
                isDark ? 'Light Mode' : 'Dark Mode',
                style: PanAfricanTypography.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? ModernGriotColors.primary
                      : context.panSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .scale(delay: 100.ms, duration: 300.ms);
  }

  Future<void> _toggleTheme(BuildContext context, WidgetRef ref) async {
    await ref.read(themeModeProvider.notifier).toggleDarkMode();
    if (!context.mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Dark mode ${isDark ? 'enabled' : 'disabled'}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

