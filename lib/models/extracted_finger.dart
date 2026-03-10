import 'dart:typed_data';

/// A single extracted fingerprint image together with its metadata.
class ExtractedFinger {
  const ExtractedFinger({
    required this.fingerIndex,
    required this.fingerName,
    required this.imageBytes,
    required this.width,
    required this.height,
  });

  /// 0 = Thumb … 4 = Pinky.
  final int fingerIndex;

  /// Human‑readable name.
  final String fingerName;

  /// PNG‑encoded image data of the cropped fingerprint region.
  final Uint8List imageBytes;

  /// Pixel dimensions of the cropped image.
  final int width;
  final int height;
}
