import 'dart:typed_data';

import 'package:hand_landmarker/hand_landmarker.dart';
import 'package:image/image.dart' as img;

import '../core/constants.dart';
import '../models/extracted_finger.dart';

/// Extracts individual fingerprint ROI images from a high‑resolution
/// captured photograph using the landmark positions obtained during
/// the real‑time stream.
class FingerprintExtractor {
  const FingerprintExtractor._();

  /// Extract up to five fingerprint crops from [imageBytes] using
  /// the given [hand] landmarks.
  ///
  /// Returns an [ExtractedFinger] for each successfully cropped region,
  /// sorted by finger index (Thumb → Pinky).
  /// Transform normalised coordinates from raw sensor space to display
  /// (portrait) space, matching the orientation of the captured JPEG.
  static (double, double) _transformToDisplay(double x, double y, int sensorOrientation) {
    switch (sensorOrientation) {
      case 90:
        return (1.0 - y, x);
      case 270:
        return (y, 1.0 - x);
      case 180:
        return (1.0 - x, 1.0 - y);
      default:
        return (x, y);
    }
  }

  static Future<List<ExtractedFinger>> extract(
    Uint8List imageBytes,
    Hand hand, {
    int sensorOrientation = 0,
  }) async {
    final image = img.decodeImage(imageBytes);
    if (image == null) {
      throw Exception('Failed to decode captured image');
    }

    final w = image.width;
    final h = image.height;
    final landmarks = hand.landmarks;
    final results = <ExtractedFinger>[];

    for (int i = 0; i < kFingerTipIndices.length; i++) {
      final tipIdx = kFingerTipIndices[i];
      final dipIdx = kFingerDipIndices[i];

      if (tipIdx >= landmarks.length || dipIdx >= landmarks.length) continue;

      final tipRaw = landmarks[tipIdx];
      final dipRaw = landmarks[dipIdx];

      // Transform landmarks from sensor space to display (portrait) space
      // so they align with the captured JPEG which is already rotated.
      final (tipX, tipY) = _transformToDisplay(tipRaw.x, tipRaw.y, sensorOrientation);
      final (dipX, dipY) = _transformToDisplay(dipRaw.x, dipRaw.y, sensorOrientation);

      // Compute pixel ROI.
      final tipPx = ((tipX * w).round(), (tipY * h).round());
      final dipPx = ((dipX * w).round(), (dipY * h).round());

      final pad = kExtractionPaddingPx;
      int x0 = (_minInt(tipPx.$1, dipPx.$1) - pad).clamp(0, w - 1);
      int y0 = (_minInt(tipPx.$2, dipPx.$2) - pad).clamp(0, h - 1);
      int x1 = (_maxInt(tipPx.$1, dipPx.$1) + pad).clamp(0, w);
      int y1 = (_maxInt(tipPx.$2, dipPx.$2) + pad).clamp(0, h);

      final cropW = x1 - x0;
      final cropH = y1 - y0;
      if (cropW < 10 || cropH < 10) continue;

      try {
        final cropped = img.copyCrop(
          image,
          x: x0,
          y: y0,
          width: cropW,
          height: cropH,
        );

        // Convert to greyscale and boost contrast for better ridge visibility.
        final grey = img.grayscale(cropped);
        img.adjustColor(grey, contrast: 1.4);

        results.add(ExtractedFinger(
          fingerIndex: i,
          fingerName: kFingerNames[i],
          imageBytes: Uint8List.fromList(img.encodePng(grey)),
          width: grey.width,
          height: grey.height,
        ));
      } catch (_) {
        // Skip this finger on crop failure.
      }
    }

    results.sort((a, b) => a.fingerIndex.compareTo(b.fingerIndex));
    return results;
  }

  // ── Helpers ──────────────────────────────────────────────────────────

  static int _minInt(int a, int b) => a < b ? a : b;
  static int _maxInt(int a, int b) => a > b ? a : b;
}
