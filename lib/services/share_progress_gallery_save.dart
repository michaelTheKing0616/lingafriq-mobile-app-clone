import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';

/// Result of writing a progress card into the OS photo gallery.
enum ShareProgressSaveOutcome {
  saved,
  permissionDenied,
  notEnoughSpace,
  failed,
}

/// Puts PNG bytes into the device gallery.
typedef ShareProgressPutImageBytes =
    Future<void> Function(Uint8List bytes, {String? album, String name});

/// Whether this platform can write an image into the OS photo gallery.
///
/// Web and Linux have no gallery writer in this app, so Save stays hidden there.
bool shareProgressGallerySaveSupported({
  bool isWeb = kIsWeb,
  TargetPlatform? platform,
}) {
  if (isWeb) {
    return false;
  }
  switch (platform ?? defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
      return true;
    case TargetPlatform.linux:
    case TargetPlatform.fuchsia:
      return false;
  }
}

/// Honest copy for a gallery save result.
String shareProgressSaveMessage(ShareProgressSaveOutcome outcome) {
  switch (outcome) {
    case ShareProgressSaveOutcome.saved:
      return 'Saved to your photos.';
    case ShareProgressSaveOutcome.permissionDenied:
      return 'Allow photo access to save this image to your gallery.';
    case ShareProgressSaveOutcome.notEnoughSpace:
      return 'Not enough storage to save this image.';
    case ShareProgressSaveOutcome.failed:
      return 'Could not save this image to your gallery.';
  }
}

/// Shown when Save is hidden because the platform cannot write to a gallery.
const String shareProgressSaveUnsupportedMessage =
    'Saving to the gallery is not available here. Use Share to keep this image.';

/// Writes a progress-card PNG into the OS gallery.
///
/// Side effects: may show the OS photo-permission dialog and insert a gallery
/// item. Does not write into app documents.
class ShareProgressGallerySave {
  const ShareProgressGallerySave({this.putImageBytes});

  /// Optional override used by tests. Production calls [Gal.putImageBytes].
  final ShareProgressPutImageBytes? putImageBytes;

  /// Saves [bytes] under [name] in the gallery.
  ///
  /// Returns a typed outcome. Empty bytes fail without calling the platform.
  Future<ShareProgressSaveOutcome> savePngBytes(
    Uint8List bytes, {
    required String name,
  }) async {
    if (bytes.isEmpty) {
      return ShareProgressSaveOutcome.failed;
    }
    try {
      final put = putImageBytes;
      if (put != null) {
        await put(bytes, name: name);
      } else {
        await Gal.putImageBytes(bytes, name: name);
      }
      return ShareProgressSaveOutcome.saved;
    } on GalException catch (error) {
      switch (error.type) {
        case GalExceptionType.permissionDenied:
          return ShareProgressSaveOutcome.permissionDenied;
        case GalExceptionType.notEnoughSpace:
          return ShareProgressSaveOutcome.notEnoughSpace;
        case GalExceptionType.notSupportedFormat:
        case GalExceptionType.unexpected:
          return ShareProgressSaveOutcome.failed;
      }
    } catch (_) {
      return ShareProgressSaveOutcome.failed;
    }
  }
}
