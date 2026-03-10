import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

/// Utility for converting camera YUV420 frames to [img.Image].
///
/// Useful when a full‑colour representation is needed (e.g. for
/// saving a debug preview).  The real‑time quality pipeline does
/// **not** use this — it works directly on the Y‑plane.
class ImageConverter {
  const ImageConverter._();

  /// Convert a [CameraImage] (YUV420) to an [img.Image] in RGB.
  static img.Image cameraImageToRgb(CameraImage camera) {
    final w = camera.width;
    final h = camera.height;
    final yPlane = camera.planes[0].bytes;
    final uPlane = camera.planes[1].bytes;
    final vPlane = camera.planes[2].bytes;

    final yRowStride = camera.planes[0].bytesPerRow;
    final uvRowStride = camera.planes[1].bytesPerRow;
    final uvPixelStride = camera.planes[1].bytesPerPixel ?? 1;

    final image = img.Image(width: w, height: h);

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final yIndex = y * yRowStride + x;
        final uvIndex = (y ~/ 2) * uvRowStride + (x ~/ 2) * uvPixelStride;

        final yVal = yPlane[yIndex];
        final uVal = uPlane[uvIndex];
        final vVal = vPlane[uvIndex];

        // YUV → RGB (BT.601)
        int r = (yVal + 1.370705 * (vVal - 128)).round().clamp(0, 255);
        int g = (yVal - 0.337633 * (uVal - 128) - 0.698001 * (vVal - 128))
            .round()
            .clamp(0, 255);
        int b = (yVal + 1.732446 * (uVal - 128)).round().clamp(0, 255);

        image.setPixelRgb(x, y, r, g, b);
      }
    }

    return image;
  }

  /// Encode an [img.Image] as PNG bytes.
  static Uint8List encodePng(img.Image image) =>
      Uint8List.fromList(img.encodePng(image));
}
