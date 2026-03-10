import 'finger_roi.dart';

/// Immutable result of analysing a single camera frame.
///
/// Created by [FrameQualityAnalyzer] and consumed by [GuidanceEngine]
/// and the UI overlay painter.
class FrameAnalysis {
  const FrameAnalysis({
    required this.handDetected,
    required this.allFingersVisible,
    required this.rois,
    required this.brightness,
    required this.contrast,
    required this.focusVariance,
    required this.movementDelta,
    required this.roiScaleOk,
    required this.isFocused,
    required this.isBrightnessOk,
    required this.isContrastOk,
    required this.isStable,
  });

  // ── Detection ──────────────────────────────────────────────────────────

  /// Whether at least one hand was found in the frame.
  final bool handDetected;

  /// Whether all five finger‑tips are visible.
  final bool allFingersVisible;

  /// Computed ROIs for each visible fingertip.
  final List<FingerROI> rois;

  // ── Quality metrics ────────────────────────────────────────────────────

  /// Mean Y‑channel brightness (0‥255) inside the hand bounding box.
  final double brightness;

  /// Standard deviation of Y values inside the hand bounding box.
  final double contrast;

  /// Laplacian variance inside the hand bounding box (higher = sharper).
  final double focusVariance;

  /// Average normalised displacement of landmarks since the previous frame.
  final double movementDelta;

  // ── Pass / fail flags ──────────────────────────────────────────────────

  final bool roiScaleOk;
  final bool isFocused;
  final bool isBrightnessOk;
  final bool isContrastOk;
  final bool isStable;

  /// `true` when **every** quality gate passes.
  bool get allChecksPassed =>
      handDetected &&
      allFingersVisible &&
      roiScaleOk &&
      isFocused &&
      isBrightnessOk &&
      isContrastOk &&
      isStable;

  /// Convenience: an empty analysis for frames with no hand.
  static const FrameAnalysis empty = FrameAnalysis(
    handDetected: false,
    allFingersVisible: false,
    rois: [],
    brightness: 0,
    contrast: 0,
    focusVariance: 0,
    movementDelta: 0,
    roiScaleOk: false,
    isFocused: false,
    isBrightnessOk: false,
    isContrastOk: false,
    isStable: false,
  );
}
