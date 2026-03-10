import 'dart:ui';

/// A rectangular region of interest around a single fingertip,
/// expressed in **normalised** coordinates (0‥1 relative to the frame).
class FingerROI {
  const FingerROI({
    required this.fingerIndex,
    required this.fingerName,
    required this.tipX,
    required this.tipY,
    required this.rect,
  });

  /// 0 = Thumb, 1 = Index, 2 = Middle, 3 = Ring, 4 = Pinky.
  final int fingerIndex;

  /// Human‑readable name ("Thumb", "Index", …).
  final String fingerName;

  /// Normalised tip position (landmark point).
  final double tipX;
  final double tipY;

  /// Normalised bounding rectangle around the fingertip.
  final Rect rect;

  /// Width of the ROI in normalised coordinates.
  double get scale => rect.width;

  /// Convert normalised rect → pixel rect for an image of [width]×[height].
  Rect toPixelRect(int width, int height) {
    return Rect.fromLTRB(
      (rect.left * width).roundToDouble(),
      (rect.top * height).roundToDouble(),
      (rect.right * width).roundToDouble(),
      (rect.bottom * height).roundToDouble(),
    );
  }
}
