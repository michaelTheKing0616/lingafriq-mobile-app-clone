import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gal/gal.dart';
import 'package:lingafriq/services/share_progress_gallery_save.dart';

void main() {
  final pngBytes = Uint8List.fromList(const <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ]);

  test('gallery save is supported on Android and iOS, not on web or Linux', () {
    expect(
      shareProgressGallerySaveSupported(
        isWeb: false,
        platform: TargetPlatform.android,
      ),
      isTrue,
    );
    expect(
      shareProgressGallerySaveSupported(
        isWeb: false,
        platform: TargetPlatform.iOS,
      ),
      isTrue,
    );
    expect(
      shareProgressGallerySaveSupported(
        isWeb: true,
        platform: TargetPlatform.android,
      ),
      isFalse,
    );
    expect(
      shareProgressGallerySaveSupported(
        isWeb: false,
        platform: TargetPlatform.linux,
      ),
      isFalse,
    );
  });

  test('savePngBytes writes bytes through the gallery writer', () async {
    Uint8List? written;
    String? writtenName;
    final saver = ShareProgressGallerySave(
      putImageBytes: (bytes, {album, name = 'image'}) async {
        written = bytes;
        writtenName = name;
      },
    );

    final outcome = await saver.savePngBytes(
      pngBytes,
      name: 'share_progress_1',
    );

    expect(outcome, ShareProgressSaveOutcome.saved);
    expect(written, pngBytes);
    expect(writtenName, 'share_progress_1');
    expect(shareProgressSaveMessage(outcome), 'Saved to your photos.');
  });

  test('savePngBytes fails closed when the image bytes are empty', () async {
    var called = false;
    final saver = ShareProgressGallerySave(
      putImageBytes: (bytes, {album, name = 'image'}) async {
        called = true;
      },
    );

    final outcome = await saver.savePngBytes(Uint8List(0), name: 'empty');

    expect(outcome, ShareProgressSaveOutcome.failed);
    expect(called, isFalse);
  });

  test('savePngBytes maps a denied gallery permission', () async {
    final saver = ShareProgressGallerySave(
      putImageBytes: (bytes, {album, name = 'image'}) async {
        throw GalException(
          type: GalExceptionType.permissionDenied,
          platformException: PlatformException(code: 'PERMISSION_DENIED'),
          stackTrace: StackTrace.empty,
        );
      },
    );

    final outcome = await saver.savePngBytes(pngBytes, name: 'denied');

    expect(outcome, ShareProgressSaveOutcome.permissionDenied);
    expect(
      shareProgressSaveMessage(outcome),
      'Allow photo access to save this image to your gallery.',
    );
  });

  test('savePngBytes maps a full device to notEnoughSpace', () async {
    final saver = ShareProgressGallerySave(
      putImageBytes: (bytes, {album, name = 'image'}) async {
        throw GalException(
          type: GalExceptionType.notEnoughSpace,
          platformException: PlatformException(code: 'NOT_ENOUGH_SPACE'),
          stackTrace: StackTrace.empty,
        );
      },
    );

    final outcome = await saver.savePngBytes(pngBytes, name: 'full');

    expect(outcome, ShareProgressSaveOutcome.notEnoughSpace);
    expect(
      shareProgressSaveMessage(outcome),
      'Not enough storage to save this image.',
    );
  });
}
