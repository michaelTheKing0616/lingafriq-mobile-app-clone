import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/lens/lens_language_chip.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Copy key: [lens.permission.denied]
const String lensPermissionDeniedMessage =
    'Lens needs camera access to show what you are pointing at.';

/// Copy key: [lens.permission.rationale.title]
const String lensCameraRationaleTitle = 'Point at things to learn';

/// Copy key: [lens.permission.rationale.body]
const String lensCameraRationaleBody =
    'Point & Say Lens uses your camera to see what you are pointing at. '
    'You can tap detected objects to hear their names in your learning language.';

/// Copy key: [lens.permission.rationale.continue]
const String lensCameraRationaleContinueLabel = 'Continue';

/// Copy key: [lens.permission.rationale.cancel]
const String lensCameraRationaleCancelLabel = 'Cancel';

const String _sessionLanguageKey = 'lens_session_language';

/// Copy key: [lens.language.retry]
const String lensLanguageRetryLabel = 'Retry';

class LensDetection {
  const LensDetection({
    required this.boundingBox,
    required this.label,
  });

  /// Normalised rect in preview coordinates (0–1).
  final Rect boundingBox;
  final String label;
}

enum LensCameraPhase {
  loading,
  permissionRationale,
  live,
  permissionDenied,
  noCamera,
}

class LensScreen extends ConsumerStatefulWidget {
  const LensScreen({
    super.key,
    required this.fallbackLanguage,
    this.debugPreview,
    this.debugDetections,
    this.skipCameraInit = false,
    this.onDetectionLabelTap,
    this.cameraPermissionStatus,
    this.cameraPermissionRequest,
    this.loadLanguageCodes,
  });

  final String fallbackLanguage;
  final Widget? debugPreview;
  final List<LensDetection>? debugDetections;
  final bool skipCameraInit;
  final void Function(String mlKitLabel)? onDetectionLabelTap;

  /// Test hook: replaces [Permission.camera.status].
  final Future<PermissionStatus> Function()? cameraPermissionStatus;

  /// Test hook: replaces [Permission.camera.request].
  final Future<PermissionStatus> Function()? cameraPermissionRequest;

  /// Test hook: replaces profile/prefs language resolution.
  final Future<List<String>> Function()? loadLanguageCodes;

  @override
  ConsumerState<LensScreen> createState() => _LensScreenState();
}

class _LensScreenState extends ConsumerState<LensScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  LensCameraPhase _phase = LensCameraPhase.loading;
  List<LensDetection> _detections = const [];
  String? _languageCode;
  List<String> _profileCodes = const [];
  bool _languageLoading = true;
  bool _languageLoadFailed = false;
  ObjectDetector? _detector;
  bool _processingFrame = false;
  DateTime _lastDetectAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _permissionPermanentlyDenied = false;

  Future<PermissionStatus> _readCameraStatus() {
    return widget.cameraPermissionStatus?.call() ?? Permission.camera.status;
  }

  Future<PermissionStatus> _requestCameraPermission() {
    return widget.cameraPermissionRequest?.call() ?? Permission.camera.request();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrap();
  }

  Future<void> _bootstrap({bool showLoading = false}) async {
    if (showLoading && mounted) {
      setState(() {
        _languageLoading = true;
        _languageLoadFailed = false;
      });
    }

    late final List<String> codes;
    late final String? initial;
    try {
      final prefs = await SharedPreferences.getInstance();
      codes = widget.loadLanguageCodes != null
          ? await widget.loadLanguageCodes!()
          : lensProfileLanguageCodes(
              profile: ref.read(userProvider),
              prefs: prefs,
            );
      initial = resolveLensLanguageCode(
        profileCodes: codes,
        sessionLanguage: prefs.getString(_sessionLanguageKey),
        routeLanguage: widget.fallbackLanguage,
      );
    } catch (e, st) {
      debugPrint('LensScreen language load: $e\n$st');
      if (!mounted) return;
      setState(() {
        _languageLoading = false;
        _languageLoadFailed = true;
        _languageCode = null;
        _profileCodes = const [];
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _profileCodes = codes;
      _languageCode = initial;
      _languageLoading = false;
      _languageLoadFailed = false;
    });
    if (initial == null) return;

    if (widget.debugDetections != null) {
      setState(() {
        _detections = widget.debugDetections!;
        _phase = LensCameraPhase.live;
      });
      return;
    }

    if (widget.skipCameraInit || widget.debugPreview != null) {
      setState(() => _phase = LensCameraPhase.live);
      return;
    }

    await _initCamera();
  }

  Future<void> _initCamera() async {
    if (!mounted) return;
    setState(() => _phase = LensCameraPhase.loading);

    final status = await _readCameraStatus();
    if (status.isGranted) {
      await _startCamera();
      return;
    }
    if (status.isPermanentlyDenied) {
      if (mounted) {
        setState(() {
          _permissionPermanentlyDenied = true;
          _phase = LensCameraPhase.permissionDenied;
        });
      }
      return;
    }
    if (mounted) {
      setState(() => _phase = LensCameraPhase.permissionRationale);
    }
  }

  Future<void> _onRationaleContinue() async {
    if (!mounted) return;
    setState(() => _phase = LensCameraPhase.loading);
    final status = await _requestCameraPermission();
    if (!status.isGranted) {
      if (mounted) {
        setState(() {
          _permissionPermanentlyDenied = status.isPermanentlyDenied;
          _phase = LensCameraPhase.permissionDenied;
        });
      }
      return;
    }
    await _startCamera();
  }

  void _onRationaleCancel() {
    if (!mounted) return;
    setState(() {
      _permissionPermanentlyDenied = false;
      _phase = LensCameraPhase.permissionDenied;
    });
  }

  Future<void> _onRetryPermission() async {
    if (!mounted) return;
    setState(() => _phase = LensCameraPhase.loading);
    var status = await _readCameraStatus();
    if (!status.isGranted && !status.isPermanentlyDenied) {
      status = await _requestCameraPermission();
    }
    if (status.isGranted) {
      await _startCamera();
      return;
    }
    if (mounted) {
      setState(() {
        _permissionPermanentlyDenied = status.isPermanentlyDenied;
        _phase = LensCameraPhase.permissionDenied;
      });
    }
  }

  Future<void> _startCamera() async {
    if (!mounted) return;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _phase = LensCameraPhase.noCamera);
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );
      await controller.initialize();
      _detector = ObjectDetector(
        options: ObjectDetectorOptions(
          mode: DetectionMode.stream,
          classifyObjects: true,
          multipleObjects: true,
        ),
      );
      _controller = controller;
      if (!mounted) return;
      setState(() => _phase = LensCameraPhase.live);
      await controller.startImageStream(_onCameraImage);
    } catch (e, st) {
      debugPrint('LensScreen._initCamera: $e\n$st');
      if (mounted) setState(() => _phase = LensCameraPhase.noCamera);
    }
  }

  Future<void> _onCameraImage(CameraImage image) async {
    if (_processingFrame || _detector == null) return;
    final now = DateTime.now();
    if (now.difference(_lastDetectAt).inMilliseconds < 900) return;
    _lastDetectAt = now;
    _processingFrame = true;
    try {
      final input = _inputImageFromCamera(image, _controller!.description);
      if (input == null) return;
      final objects = await _detector!.processImage(input);
      final next = <LensDetection>[];
      for (final o in objects) {
        final label = o.labels.isNotEmpty ? o.labels.first.text.trim() : 'object';
        if (label.isEmpty) continue;
        final box = o.boundingBox;
        final size = _controller!.value.previewSize;
        if (size == null) continue;
        next.add(
          LensDetection(
            label: label,
            boundingBox: Rect.fromLTWH(
              box.left / size.width,
              box.top / size.height,
              box.width / size.width,
              box.height / size.height,
            ),
          ),
        );
      }
      if (mounted) setState(() => _detections = next.take(8).toList());
    } catch (_) {
      // Detection is best-effort; preview must stay live.
    } finally {
      _processingFrame = false;
    }
  }

  InputImage? _inputImageFromCamera(CameraImage image, CameraDescription desc) {
    final rotation = InputImageRotationValue.fromRawValue(desc.sensorOrientation);
    if (rotation == null) return null;
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;
    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  Future<void> _persistSessionLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionLanguageKey, code);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _phase == LensCameraPhase.permissionDenied) {
      unawaited(_retryPermissionAfterSettings());
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      controller.stopImageStream();
    } else if (state == AppLifecycleState.resumed && _phase == LensCameraPhase.live) {
      controller.startImageStream(_onCameraImage);
    }
  }

  Future<void> _retryPermissionAfterSettings() async {
    final status = await _readCameraStatus();
    if (!mounted || !status.isGranted) return;
    await _startCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _detector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black54,
        foregroundColor: Colors.white,
        title: const Text('Lens'),
        actions: [
          if (_languageCode != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: LensLanguageChip(
                selectedCode: _languageCode!,
                profileCodes: _profileCodes,
                onSelected: (code) {
                  setState(() => _languageCode = code);
                  _persistSessionLanguage(code);
                },
              ),
            ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_languageLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_languageLoadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10nOf(context).errorOccurred,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              TextButton(
                key: const ValueKey<String>('lens-language-retry'),
                onPressed: () => unawaited(_bootstrap(showLoading: true)),
                child: const Text(lensLanguageRetryLabel),
              ),
            ],
          ),
        ),
      );
    }
    if (_languageCode == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10nOf(context).commonStateUnavailable,
            key: const ValueKey<String>('lens-language-missing'),
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    switch (_phase) {
      case LensCameraPhase.loading:
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      case LensCameraPhase.permissionRationale:
        return _CameraPermissionRationale(
          onContinue: _onRationaleContinue,
          onCancel: _onRationaleCancel,
        );
      case LensCameraPhase.permissionDenied:
        return _PermissionDeniedState(
          permanentlyDenied: _permissionPermanentlyDenied,
          onOpenSettings: () => openAppSettings(),
          onRetry: _permissionPermanentlyDenied ? null : _onRetryPermission,
        );
      case LensCameraPhase.noCamera:
        return const Center(
          child: Text(
            'No camera is available on this device.',
            style: TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        );
      case LensCameraPhase.live:
        return Stack(
          fit: StackFit.expand,
          children: [
            _buildPreview(),
            LensDetectionOverlay(
              detections: _detections,
              reducedMotion: MediaQuery.disableAnimationsOf(context),
              onLabelTap: widget.onDetectionLabelTap,
            ),
          ],
        );
    }
  }

  Widget _buildPreview() {
    if (widget.debugPreview != null) return widget.debugPreview!;
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      return CameraPreview(controller);
    }
    return const ColoredBox(color: Colors.black);
  }
}

class _CameraPermissionRationale extends StatelessWidget {
  const _CameraPermissionRationale({
    required this.onContinue,
    required this.onCancel,
  });

  static const Key rationaleKey = ValueKey<String>('lens-camera-rationale');

  final Future<void> Function() onContinue;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    return SafeArea(
      child: SingleChildScrollView(
        key: rationaleKey,
        padding: EdgeInsets.all(LingAfriqTokens.spacing16 * textScaler.scale(1).clamp(1, 2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: LingAfriqTokens.spacing24),
            const Icon(
              Icons.photo_camera_outlined,
              size: 48,
              color: Colors.white70,
            ),
            const SizedBox(height: LingAfriqTokens.spacing16),
            Text(
              lensCameraRationaleTitle,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20 * textScaler.scale(1).clamp(1, 2),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              softWrap: true,
            ),
            const SizedBox(height: LingAfriqTokens.spacing12),
            Text(
              lensCameraRationaleBody,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16 * textScaler.scale(1).clamp(1, 2),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
              softWrap: true,
            ),
            const SizedBox(height: LingAfriqTokens.spacing24),
            FilledButton(
              onPressed: () => unawaited(onContinue()),
              child: Text(l10n.commonActionContinue),
            ),
            const SizedBox(height: LingAfriqTokens.spacing8),
            TextButton(
              onPressed: onCancel,
              child: const Text(
                lensCameraRationaleCancelLabel,
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionDeniedState extends StatelessWidget {
  const _PermissionDeniedState({
    required this.onOpenSettings,
    required this.permanentlyDenied,
    this.onRetry,
  });

  static const Key deniedKey = ValueKey<String>('lens-camera-permission-denied');

  final VoidCallback onOpenSettings;
  final bool permanentlyDenied;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    return SafeArea(
      child: SingleChildScrollView(
        key: deniedKey,
        padding: EdgeInsets.all(LingAfriqTokens.spacing16 * textScaler.scale(1).clamp(1, 2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: LingAfriqTokens.spacing24),
            const Icon(Icons.videocam_off_outlined, size: 48, color: Colors.white70),
            const SizedBox(height: LingAfriqTokens.spacing16),
            Text(
              l10n.lensPermissionWhat,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18 * textScaler.scale(1).clamp(1, 2),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              softWrap: true,
            ),
            const SizedBox(height: LingAfriqTokens.spacing12),
            Text(
              lensPermissionDeniedMessage,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16 * textScaler.scale(1).clamp(1, 2),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
              softWrap: true,
            ),
            const SizedBox(height: LingAfriqTokens.spacing8),
            Text(
              l10n.lensPermissionNext,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 14 * textScaler.scale(1).clamp(1, 2),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
              softWrap: true,
            ),
            const SizedBox(height: LingAfriqTokens.spacing24),
            FilledButton(
              onPressed: onOpenSettings,
              child: Text(l10n.rmOpenSettings),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: LingAfriqTokens.spacing8),
              OutlinedButton(
                onPressed: () => unawaited(onRetry!()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                child: Text(l10n.commonActionTryAgain),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LensDetectionOverlay extends StatelessWidget {
  const LensDetectionOverlay({
    super.key,
    required this.detections,
    required this.reducedMotion,
    this.onLabelTap,
  });

  final List<LensDetection> detections;
  final bool reducedMotion;
  final void Function(String mlKitLabel)? onLabelTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            for (final d in detections)
              Positioned(
                left: d.boundingBox.left * constraints.maxWidth,
                top: d.boundingBox.top * constraints.maxHeight,
                width: d.boundingBox.width * constraints.maxWidth,
                height: d.boundingBox.height * constraints.maxHeight,
                child: BreathingDetectionBox(
                  label: d.label,
                  animate: !reducedMotion,
                  onTap: onLabelTap == null ? null : () => onLabelTap!(d.label),
                ),
              ),
          ],
        );
      },
    );
  }
}

class BreathingDetectionBox extends StatefulWidget {
  const BreathingDetectionBox({
    super.key,
    required this.label,
    required this.animate,
    this.onTap,
  });

  final String label;
  final bool animate;
  final VoidCallback? onTap;

  @override
  State<BreathingDetectionBox> createState() => _BreathingDetectionBoxState();
}

class _BreathingDetectionBoxState extends State<BreathingDetectionBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant BreathingDetectionBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.animate) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = widget.animate
        ? Tween<double>(begin: 0.96, end: 1.04).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
          )
        : const AlwaysStoppedAnimation(1.0);

    return AnimatedBuilder(
      animation: scale,
      builder: (context, child) {
        return Transform.scale(
          scale: scale.value,
          child: child,
        );
      },
      child: Semantics(
        button: widget.onTap != null,
        label: widget.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 2,
                ),
                color: Colors.black.withValues(alpha: 0.25),
              ),
              alignment: Alignment.bottomCenter,
              padding: const EdgeInsets.all(6),
              child: Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
