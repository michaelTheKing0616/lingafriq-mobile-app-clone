import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lingafriq/services/voice/voice_recording_retention.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/config/bundled_fonts.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/local_schema_migrator.dart';

import 'web_support/platform_info.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
import 'my_app.dart';
import 'providers/firebase_messaging_provider.dart';
import 'providers/shared_preferences_provider.dart';
// Offline Services
import 'services/offline/persisted_outbox_service.dart';
import 'services/offline/conflict_resolution.dart';
import 'services/offline/cache_compression.dart';
import 'services/offline/cache_encryption.dart';
import 'services/offline/offline_analytics.dart';
import 'services/performance/low_bandwidth_mode.dart';
// Auth Services
import 'services/auth/credential_storage_service.dart';
// Localization & Features
import 'services/localization/dynamic_localization_service.dart' show DynamicLocalizationService, AppLanguage;
import 'services/advanced/smart_recommendations.dart';
import 'services/monitoring/crash_reporter.dart';
import 'services/monitoring/sentry_service.dart';
import 'services/monitoring/startup_schedule.dart';
import 'services/performance_monitor.dart';
import 'services/deep_link_service.dart';
import 'config/secrets_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rive/rive.dart';
import 'app_theme.dart';
import 'screens/splash/splash_ready_gate.dart';
import 'screens/splash/splash_screen_material3.dart';
import 'utils/performance_utils.dart';
import 'utils/structured_logger.dart';
import 'utils/polie_design_tokens.dart';

/// P12-012: process start → first rasterized frame (splash) → first [MyApp] frame (meaningful).
final ColdStartTelemetry coldStartTelemetry = ColdStartTelemetry();

class ColdStartTelemetry {
  final Stopwatch process = Stopwatch();
  int? firstFrameMs;
  int? firstMeaningfulFrameMs;
  StartupTrace? startupTrace;

  void emitTraceLine() {
    final trace = startupTrace;
    if (trace == null) return;
    // Logcat / CI harness parses `LingAfriqColdStart:` lines (AC2).
    debugPrint(
      'LingAfriqColdStart: trace=${trace.events.join(",")}',
    );
  }

  Map<String, dynamic> toJson() => {
        'first_frame_ms': firstFrameMs,
        'first_meaningful_frame_ms': firstMeaningfulFrameMs,
        'startup_trace': startupTrace?.events ?? const <String>[],
      };
}

/// Marks the first laid-out frame of the root app widget (meaningful UI shell).
class _ColdStartMeaningfulMarker extends StatefulWidget {
  const _ColdStartMeaningfulMarker({required this.child});

  final Widget child;

  @override
  State<_ColdStartMeaningfulMarker> createState() => _ColdStartMeaningfulMarkerState();
}

class _ColdStartMeaningfulMarkerState extends State<_ColdStartMeaningfulMarker> {
  var _marked = false;

  @override
  Widget build(BuildContext context) {
    if (!_marked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _marked = true;
        coldStartTelemetry.firstMeaningfulFrameMs =
            coldStartTelemetry.process.elapsedMilliseconds;
        debugPrint(
          'LingAfriqColdStart: first_meaningful_frame_ms=${coldStartTelemetry.firstMeaningfulFrameMs}',
        );
        coldStartTelemetry.emitTraceLine();
      });
    }
    return widget.child;
  }
}

class PreparedLaunch {
  const PreparedLaunch({required this.prefs, required this.recovery});

  final SharedPreferences prefs;
  final List<SchemaMigrationFailure> recovery;
}

void main() {
  coldStartTelemetry.process.start();
  final coldStart = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  configureBundledFonts();
  unawaited(VoiceRecordingRetention().sweep().catchError((_) => 0));

  FlutterError.onError = (details) {
    final report = CrashReporter.instance.report(
      details.exception,
      stackTrace: details.stack,
      context: {'library': details.library ?? 'flutter'},
    );
    logger.error('uncaught error', context: Map<String, dynamic>.from(report));
  };

  runZonedGuarded(() {
    final launch = _prepareLaunch(coldStart);
    runApp(SplashLaunchHost(launch: launch));
  }, (error, stack) {
    logger.error('Unhandled error', error: error, stackTrace: stack);
  });
}

/// Shows the splash immediately, then the app once startup has finished.
class SplashLaunchHost extends StatefulWidget {
  const SplashLaunchHost({super.key, required this.launch});

  final Future<PreparedLaunch> launch;

  @override
  State<SplashLaunchHost> createState() => _SplashLaunchHostState();
}

class _SplashLaunchHostState extends State<SplashLaunchHost> {
  PreparedLaunch? _launch;
  late final Future<void> _splashReady;

  @override
  void initState() {
    super.initState();
    _splashReady = widget.launch.then<void>((_) {});
    widget.launch.then((value) {
      if (!mounted) return;
      setState(() => _launch = value);
    }, onError: (Object error, StackTrace stack) {
      logger.error('Unhandled error', error: error, stackTrace: stack);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (coldStartTelemetry.firstFrameMs != null) return;
      coldStartTelemetry.firstFrameMs =
          coldStartTelemetry.process.elapsedMilliseconds;
      debugPrint(
        'LingAfriqColdStart: first_frame_ms=${coldStartTelemetry.firstFrameMs}',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final launch = _launch;
    if (launch == null) {
      return _BootstrapSplash(ready: _splashReady);
    }
    if (launch.recovery.isNotEmpty) {
      return SchemaRecoveryApp(failure: launch.recovery.single);
    }
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(SharedPreferencesProvider(launch.prefs)),
      ],
      child: const _ColdStartMeaningfulMarker(child: MyApp()),
    );
  }
}

class _BootstrapSplash extends StatelessWidget {
  const _BootstrapSplash({required this.ready});

  final Future<void> ready;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(428, 926),
      minTextAdapt: true,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          builder: (context, child) {
            ScreenUtil.init(context, designSize: const Size(428, 926));
            return child ?? const SizedBox.shrink();
          },
          home: SplashReadyGate(
            ready: ready,
            builder: (context, showProgress) => SplashArtwork(showProgress: showProgress),
          ),
        );
      },
    );
  }
}

Future<PreparedLaunch> _prepareLaunch(Stopwatch coldStart) async {
  try {
    await dotenv.load(fileName: ".env");
    logger.info('Loaded .env file successfully');
  } catch (e) {
    logger.debug('Note: .env file not found. Using build-time variables or secure storage.');
  }

  final recovery = <SchemaMigrationFailure>[];
  SharedPreferences? prefs;
  final trace = StartupTrace();
  coldStartTelemetry.startupTrace = trace;
  await runStartup(
    sentry: _startCrashReporter,
    trace: trace,
    parallel: {
      'database': () => _openDatabase(recovery),
      'preferences': () async {
        prefs = await SharedPreferences.getInstance();
      },
      'firebase': () async {
        if (kIsWeb && !DefaultFirebaseOptions.webConfigured) {
          logger.warning('Firebase is not configured for web; push setup is skipped');
          return;
        }
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options.apiKey.isEmpty) {
          logger.warning('Firebase API key is missing; push setup is skipped');
          return;
        }
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(options: options);
        }
      },
      'rive': RiveNative.init,
    },
    deferred: {
      'offline': _startDeferredServices,
      'recommendations': () => SmartRecommendationsService().initialize(),
    },
    onFirstFrame: (task) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(task());
      });
    },
  );

  final stored = prefs;
  if (stored == null) {
    throw StateError('preferences did not open');
  }
  ImageCacheManager.configureCache();
  PolieTypography.setUseSerifForLanguageText(stored.getBool('polie_serif_language_text') ?? false);
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  if (Firebase.apps.isNotEmpty) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await FirebaseMessagingProvider.init();
  }
  try {
    await CredentialStorageService().initialize();
    logger.info('Auth services initialized successfully');
  } catch (e) {
    logger.error('Error initializing auth services', error: e);
  }
  await _applyLanguage(stored);
  try {
    DeepLinkService().initialize();
    logger.info('Deep link service initialized successfully');
  } catch (e) {
    logger.error('Error initializing deep link service', error: e);
  }

  startupPerformance.recordTiming('cold_start', coldStart.elapsed);
  return PreparedLaunch(prefs: stored, recovery: recovery);
}

Future<void> _startCrashReporter() async {
  try {
    await SecretsManager().initialize();
    final sentryDsn = SecretsManager().sentryDsn;
    CrashReporter.instance.log = (message) => logger.error(message);
    final started = await CrashReporter.instance.initialize(
      device: platformOperatingSystem,
      start: () async {
        if (sentryDsn != null && sentryDsn.isNotEmpty) {
          await SentryService().initialize(
            dsn: sentryDsn,
            environment: kDebugMode ? 'development' : 'production',
            enablePerformanceMonitoring: true,
          );
        }
      },
    );
    if (!started) {
      logger.error(CrashReporter.instance.diagnostic ?? 'crash reporter failed to start');
      return;
    }
    final previousAnrs = await CrashReporter.instance.collectPreviousAnrs();
    for (final anr in previousAnrs) {
      logger.error('previous anr', context: Map<String, dynamic>.from(anr));
    }
    if (sentryDsn == null || sentryDsn.isEmpty) {
      logger.debug('Sentry DSN not configured, skipping initialization');
    } else {
      logger.info('Sentry initialized successfully', context: {
        'environment': kDebugMode ? 'development' : 'production',
      });
    }
  } catch (e) {
    logger.error('Error initializing monitoring services', error: e);
  }
}

Future<void> _openDatabase(List<SchemaMigrationFailure> recovery) async {
  try {
    await LocalDatabaseService().init();
    logger.info('Local database initialized');
  } on SchemaMigrationFailure catch (failure) {
    recovery.add(failure);
    logger.warning('Local schema migration needs recovery', error: failure);
  } catch (e) {
    logger.warning('Failed to initialize local database: $e');
  }
}

Future<void> _startDeferredServices() async {
  try {
    await PersistedOutboxService.instance.start();
    await LowBandwidthMode.instance.refresh();
    await ConflictResolutionService().initialize();
    await CacheCompressionService().initialize();
    await CacheEncryptionService().initialize();
    await OfflineAnalyticsService().initialize();
    logger.info('Offline services initialized successfully');
  } catch (e) {
    logger.error('Error initializing offline services', error: e);
  }
}

Future<void> _applyLanguage(SharedPreferences prefs) async {
  try {
    await DynamicLocalizationService.initialize();
    final savedAppLang = prefs.getString('app_language');
    if (savedAppLang == null || savedAppLang.isEmpty) {
      final profLang = prefs.getString('proficiency_language');
      if (profLang != null && profLang.isNotEmpty) {
        await DynamicLocalizationService.setLanguage(profLang);
        logger.info('Applied onboarding UI language: $profLang');
      } else {
        final deviceLocale = platformLocaleName.split('_').first.toLowerCase();
        final detectedLanguage = _detectLanguageFromLocale(deviceLocale);
        if (detectedLanguage != null) {
          await DynamicLocalizationService.setLanguage(detectedLanguage.code);
          logger.info('First launch: device UI language ${detectedLanguage.code}');
        }
      }
    }
    logger.info('Localization and features initialized successfully');
  } catch (e) {
    logger.error('Error initializing localization services', error: e);
  }
}

/// Detect AppLanguage from device locale
AppLanguage? _detectLanguageFromLocale(String locale) {
  final localeMap = {
    'en': AppLanguage.english,
    'yo': AppLanguage.yoruba,
    'ha': AppLanguage.hausa,
    'ig': AppLanguage.igbo,
    'sw': AppLanguage.swahili,
    'zu': AppLanguage.zulu,
    'xh': AppLanguage.xhosa,
    'am': AppLanguage.amharic,
    'tw': AppLanguage.twi,
    'af': AppLanguage.afrikaans,
    'pcm': AppLanguage.pidgin,
    'wo': AppLanguage.wolof,
    'so': AppLanguage.somali,
  };
  
  return localeMap[locale.toLowerCase()];
}
