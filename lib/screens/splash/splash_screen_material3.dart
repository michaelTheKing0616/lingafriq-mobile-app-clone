import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/providers/auth_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/splash/splash_greeting.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/app_logo.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/screens/splash/splash_ready_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Splash that leaves when the app is ready.
///
/// [ready] is a test seam. Production waits for startup navigation, which
/// opens the unified onboarding flow when onboarding is still incomplete.
class SplashScreenMaterial3 extends ConsumerStatefulWidget {
  const SplashScreenMaterial3({super.key, this.ready, this.greeting});

  final Future<void>? ready;
  final SplashGreeting? greeting;

  @override
  ConsumerState<SplashScreenMaterial3> createState() => _SplashScreenMaterial3State();
}

class _SplashScreenMaterial3State extends ConsumerState<SplashScreenMaterial3> {
  late Future<void> _ready;
  SplashGreeting? _greeting;
  String? _error;
  var _offline = false;

  @override
  void initState() {
    super.initState();
    _greeting = widget.greeting;
    _ready = widget.ready ?? _navigateWhenReady();
    if (widget.greeting == null) {
      _loadGreeting();
    }
  }

  Future<void> _loadGreeting() async {
    try {
      SharedPreferences prefs;
      try {
        prefs = ref.read(sharedPreferencesProvider).prefs;
      } catch (_) {
        prefs = await SharedPreferences.getInstance();
      }
      final greeting = await SplashGreeting.load(prefs);
      if (!mounted) return;
      setState(() => _greeting = greeting);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _greeting = const SplashGreeting(languageCode: 'yo', text: 'Báwo');
        _offline = true;
      });
    }
  }

  Future<void> _navigateWhenReady() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    try {
      await ref.read(authProvider.notifier).navigateBasedOnCondition().timeout(
            const Duration(seconds: 30),
          );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'LingAfriq could not finish starting. Try again.';
      });
      rethrow;
    }
  }

  void _retry() {
    setState(() {
      _error = null;
      _ready = _navigateWhenReady();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return SplashArtwork(
        showProgress: false,
        greeting: _greeting,
        offline: _offline,
        error: _error,
        onRetry: _retry,
      );
    }
    return SplashReadyGate(
      ready: _ready,
      builder: (context, showProgress) => SplashArtwork(
        showProgress: showProgress,
        greeting: _greeting,
        offline: _offline,
      ),
    );
  }
}

/// Pan-African splash artwork. The progress cue appears only for a slow start.
/// Brand mark plus a cached target-language greeting. No fake Rive wave.
class SplashArtwork extends StatelessWidget {
  const SplashArtwork({
    super.key,
    required this.showProgress,
    this.greeting,
    this.offline = false,
    this.error,
    this.onRetry,
  });

  final bool showProgress;
  final SplashGreeting? greeting;
  final bool offline;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final greetingText = greeting?.text ?? 'Báwo';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? PanAfricanGradients.darkSurface : PanAfricanGradients.forest,
        ),
        child: ResponsiveSafeArea(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppLogo(
                  width: 0.6.sw,
                  logoOverride: Images.splash,
                )
                    .animate()
                    .fadeIn(duration: 600.ms, curve: Curves.easeOut)
                    .scale(
                      begin: const Offset(0.8, 0.8),
                      end: const Offset(1.0, 1.0),
                      duration: 600.ms,
                      curve: Curves.easeOut,
                    )
                    .then()
                    .shimmer(
                      duration: 1000.ms,
                      color: context.panSecondary.withValues(alpha: 0.3),
                    ),
                SizedBox(height: 24.h),
                Semantics(
                  header: true,
                  child: Text(
                    greetingText,
                    key: const Key('splash-greeting'),
                    style: PanAfricanTypography.headlineMedium(context).copyWith(
                      color: isDark
                          ? PanAfricanColors.textPrimaryDark
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 16.h),
                showProgress ? const SplashProgressCue() : SizedBox(width: 36.w, height: 36.w),
                SizedBox(height: 16.h),
                Text(
                  'Connecting Africa Through Language',
                  style: PanAfricanTypography.bodyMedium(context).copyWith(
                    color: isDark
                        ? PanAfricanColors.textPrimaryDark
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 600.ms)
                    .slideY(begin: 0.2, duration: 600.ms),
                if (offline) ...[
                  SizedBox(height: 12.h),
                  Text(
                    'Offline. Showing the greeting saved on this phone.',
                    key: const Key('splash-offline'),
                    textAlign: TextAlign.center,
                    style: PanAfricanTypography.bodyMedium(context),
                  ),
                ],
                if (error != null) ...[
                  SizedBox(height: 16.h),
                  Text(
                    error!,
                    key: const Key('splash-error'),
                    textAlign: TextAlign.center,
                    style: PanAfricanTypography.bodyMedium(context),
                  ),
                  SizedBox(height: 12.h),
                  FilledButton(
                    key: const Key('splash-retry'),
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
                ],
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }
}
