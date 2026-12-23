import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/design/tokens.g.dart';
import '../providers/loading_screen_provider.dart';
import '../models/loading_screen_content.dart';
import '../utils/pan_african_design_system.dart';
import '../utils/images.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Minimum time to show loading screen so users can read facts
const Duration kMinLoadingDuration = Duration(seconds: 4);

/// A beautiful, reusable loading overlay with African cultural facts
/// 
/// Usage:
/// ```dart
/// // As a full screen
/// AfricanLoadingOverlay.showFullScreen(context);
/// 
/// // As an overlay while loading
/// await AfricanLoadingOverlay.wrapAsync(
///   context: context,
///   ref: ref,
///   asyncOperation: () => fetchData(),
/// );
/// ```
class AfricanLoadingOverlay extends ConsumerStatefulWidget {
  /// If true, shows as full screen. If false, shows as overlay on existing content.
  final bool isFullScreen;
  
  /// Minimum duration to show the loading screen (so users can read facts)
  final Duration minDisplayDuration;
  
  /// Callback when loading animation completes
  final VoidCallback? onComplete;
  
  /// Optional message to display
  final String? message;
  
  /// Whether to show the progress bar
  final bool showProgress;

  const AfricanLoadingOverlay({
    super.key,
    this.isFullScreen = true,
    this.minDisplayDuration = kMinLoadingDuration,
    this.onComplete,
    this.message,
    this.showProgress = true,
  });

  /// Shows the loading overlay and executes an async operation
  /// Returns the result of the operation
  /// Ensures loading screen shows for at least [kMinLoadingDuration]
  static Future<T?> wrapAsync<T>({
    required BuildContext context,
    required WidgetRef ref,
    required Future<T> Function() asyncOperation,
    String? message,
    Duration minDuration = kMinLoadingDuration,
  }) async {
    final startTime = DateTime.now();
    
    // Show loading overlay
    final overlayEntry = OverlayEntry(
      builder: (context) => AfricanLoadingOverlay(
        isFullScreen: true,
        minDisplayDuration: minDuration,
        message: message,
      ),
    );
    
    Overlay.of(context).insert(overlayEntry);
    
    try {
      // Execute the async operation
      final result = await asyncOperation();
      
      // Ensure minimum display time
      final elapsed = DateTime.now().difference(startTime);
      if (elapsed < minDuration) {
        await Future.delayed(minDuration - elapsed);
      }
      
      return result;
    } finally {
      overlayEntry.remove();
    }
  }

  /// Shows a full-screen loading and returns after minDuration
  static Future<void> showForDuration({
    required BuildContext context,
    Duration duration = kMinLoadingDuration,
    String? message,
  }) async {
    final overlayEntry = OverlayEntry(
      builder: (context) => AfricanLoadingOverlay(
        isFullScreen: true,
        minDisplayDuration: duration,
        message: message,
      ),
    );
    
    Overlay.of(context).insert(overlayEntry);
    await Future.delayed(duration);
    overlayEntry.remove();
  }

  @override
  ConsumerState<AfricanLoadingOverlay> createState() => _AfricanLoadingOverlayState();
}

class _AfricanLoadingOverlayState extends ConsumerState<AfricanLoadingOverlay>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _creepController;
  late AnimationController _pulseController;
  late Animation<double> _progressAnimation;
  late Animation<double> _creepAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;
  
  int _currentFactIndex = 0;
  Timer? _factRotationTimer;
  
  // Pre-loaded facts about Africa for instant display
  static const List<Map<String, String>> _africanFacts = [
    {
      'fact': 'Africa has over 2,000 distinct languages, making it the most linguistically diverse continent.',
      'country': 'Africa',
      'flag': '🌍',
    },
    {
      'fact': 'The Yoruba language has three tones: high, mid, and low, which change word meanings.',
      'country': 'Nigeria',
      'flag': '🇳🇬',
    },
    {
      'fact': 'Swahili is spoken by over 100 million people across East Africa.',
      'country': 'Tanzania',
      'flag': '🇹🇿',
    },
    {
      'fact': 'Ethiopia has its own unique alphabet called Ge\'ez with 231 characters.',
      'country': 'Ethiopia',
      'flag': '🇪🇹',
    },
    {
      'fact': 'The click consonants in Xhosa and Zulu are among the rarest sounds in human language.',
      'country': 'South Africa',
      'flag': '🇿🇦',
    },
    {
      'fact': 'Ancient Egypt developed one of the world\'s first writing systems: hieroglyphics.',
      'country': 'Egypt',
      'flag': '🇪🇬',
    },
    {
      'fact': 'The Akan languages of Ghana use a system of day names based on the day you were born.',
      'country': 'Ghana',
      'flag': '🇬🇭',
    },
    {
      'fact': 'Hausa is one of Africa\'s most widely spoken languages with 70+ million speakers.',
      'country': 'Nigeria',
      'flag': '🇳🇬',
    },
    {
      'fact': 'The Amharic script runs from left to right, unlike Arabic and Hebrew.',
      'country': 'Ethiopia',
      'flag': '🇪🇹',
    },
    {
      'fact': 'Igbo has over 20 dialects, with some being mutually unintelligible.',
      'country': 'Nigeria',
      'flag': '🇳🇬',
    },
    {
      'fact': 'The Berber languages have been spoken in North Africa for over 4,000 years.',
      'country': 'Morocco',
      'flag': '🇲🇦',
    },
    {
      'fact': 'Wolof greetings in Senegal can last several minutes as a sign of respect.',
      'country': 'Senegal',
      'flag': '🇸🇳',
    },
    {
      'fact': 'Zulu has 15 noun classes, each affecting how other words in a sentence are formed.',
      'country': 'South Africa',
      'flag': '🇿🇦',
    },
    {
      'fact': 'Many African proverbs teach life lessons and are passed down through generations.',
      'country': 'Africa',
      'flag': '🌍',
    },
    {
      'fact': 'The African Union recognizes 6 official languages: Arabic, English, French, Portuguese, Spanish, and Swahili.',
      'country': 'Africa',
      'flag': '🌍',
    },
  ];

  @override
  void initState() {
    super.initState();
    
    _currentFactIndex = Random().nextInt(_africanFacts.length);
    
    // Phase 1: fast progress to 90% over minDisplayDuration (4s)
    _progressController = AnimationController(
      duration: widget.minDisplayDuration,
      vsync: this,
    );
    
    _progressAnimation = Tween<double>(begin: 0.0, end: 0.9).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );
    
    // Phase 2: slow creep from 90% to 95% over 26s (for long API calls)
    _creepController = AnimationController(
      duration: const Duration(seconds: 26),
      vsync: this,
    );
    
    _creepAnimation = Tween<double>(begin: 0.9, end: 0.95).animate(
      CurvedAnimation(parent: _creepController, curve: Curves.linear),
    );
    
    // Fade in animation
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _progressController, 
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );
    
    // Pulse animation for the circle
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    // Start phase 1, then chain to phase 2
    _progressController.forward().then((_) {
      widget.onComplete?.call();
      if (mounted) {
        _creepController.forward();
      }
    });
    
    // Rotate facts every 5 seconds if loading takes longer
    _factRotationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() {
          _currentFactIndex = (_currentFactIndex + 1) % _africanFacts.length;
        });
      }
    });
    
    // Try to load from backend too
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(loadingScreenProvider.notifier).refreshContent();
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    _creepController.dispose();
    _pulseController.dispose();
    _factRotationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backendContent = ref.watch(loadingScreenProvider);
    final currentFact = _africanFacts[_currentFactIndex];
    
    return Material(
      color: Colors.transparent,
      child: AnimatedBuilder(
        animation: _progressController,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnimation.value.clamp(0.0, 1.0),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    LingAfriqTokens.hexFF0D2818, // Deep forest green
                    LingAfriqTokens.hexFF1A1A2E, // Dark blue-black
                    LingAfriqTokens.hexFF16213E, // Navy
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 1),
                    
                    // Logo
                    _buildLogo(),
                    
                    SizedBox(height: 32.h),
                    
                    // Animated circle with flag/content
                    _buildAnimatedCircle(currentFact, backendContent),
                    
                    SizedBox(height: 24.h),
                    
                    // Greeting (from backend if available)
                    _buildGreeting(backendContent),
                    
                    SizedBox(height: 24.h),
                    
                    // Fact card
                    _buildFactCard(currentFact, backendContent),
                    
                    const Spacer(flex: 1),
                    
                    // Loading indicator
                    if (widget.showProgress) _buildLoadingIndicator(),
                    
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogo() {
    return Hero(
      tag: 'app_logo',
      child: Image.asset(
        Images.logo,
        width: 180.w,
        height: 60.h,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildAnimatedCircle(Map<String, String> currentFact, LoadingScreenContent backendContent) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 160.w,
            height: 160.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.panSecondary.withValues(alpha: 0.8),
                  context.panTertiary.withValues(alpha: 0.6),
                  ModernGriotColors.primary.withValues(alpha: 0.4),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: context.panSecondary.withValues(alpha: 0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
                BoxShadow(
                  color: ModernGriotColors.primary.withValues(alpha: 0.2),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Container(
              margin: EdgeInsets.all(4.w),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: LingAfriqTokens.hexFF1A1A2E,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      currentFact['flag'] ?? '🌍',
                      style: TextStyle(fontSize: 48.sp),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      currentFact['country'] ?? 'Africa',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGreeting(LoadingScreenContent backendContent) {
    final greeting = backendContent.greeting.isNotEmpty 
        ? backendContent.greeting 
        : 'Sannu'; // Default Hausa greeting
    final translation = backendContent.greetingTranslation.isNotEmpty
        ? backendContent.greetingTranslation
        : 'Hello';
    
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              context.panSecondary,
              Theme.of(context).colorScheme.onSurface,
              context.panSecondary,
            ],
          ).createShader(bounds),
          child: Text(
            greeting,
            style: TextStyle(
              fontSize: 32.sp,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: 2,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          '"$translation"',
          style: TextStyle(
            fontSize: 14.sp,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildFactCard(Map<String, String> currentFact, LoadingScreenContent backendContent) {
    final fact = backendContent.fact.isNotEmpty 
        ? backendContent.fact 
        : currentFact['fact'] ?? '';
    
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: Container(
        key: ValueKey(fact),
        margin: EdgeInsets.symmetric(horizontal: 24.w),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: context.panSecondary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: context.panSecondary.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lightbulb_outline_rounded,
                    color: context.panSecondary,
                    size: 18.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  'Did you know?',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: context.panSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Text(
              fact,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.sp,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9),
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  double get _currentProgress {
    if (_creepController.isAnimating || _creepController.value > 0) {
      return _creepAnimation.value;
    }
    return _progressAnimation.value;
  }

  Widget _buildLoadingIndicator() {
    return AnimatedBuilder(
      animation: Listenable.merge([_progressController, _creepController]),
      builder: (context, child) {
        final progress = _currentProgress;
        final waitingBeyondInitialWindow =
            _progressController.status == AnimationStatus.completed;
        return Column(
          children: [
            Text(
              waitingBeyondInitialWindow
                  ? 'Still loading... this can take a little longer on weak networks.'
                  : (widget.message ?? 'Loading your experience...'),
              style: TextStyle(
                fontSize: 13.sp,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 16.h),
            if (!waitingBeyondInitialWindow)
              Container(
                width: 200.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Stack(
                  children: [
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              context.panSecondary,
                              context.panTertiary,
                              ModernGriotColors.primary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: context.panSecondary.withValues(alpha: 0.5),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                width: 200.w,
                child: LinearProgressIndicator(
                  minHeight: 4.h,
                  color: context.panSecondary,
                  backgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
                ),
              ),
            SizedBox(height: 8.h),
            if (!waitingBeyondInitialWindow)
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: context.panSecondary.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              Text(
                'Finishing up...',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: context.panSecondary.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Simple wrapper for showing the loading overlay during any async operation
Future<T?> showAfricanLoading<T>({
  required BuildContext context,
  required WidgetRef ref,
  required Future<T> Function() operation,
  String? message,
}) {
  return AfricanLoadingOverlay.wrapAsync(
    context: context,
    ref: ref,
    asyncOperation: operation,
    message: message,
  );
}

