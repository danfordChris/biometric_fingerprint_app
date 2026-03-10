import 'dart:math';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:hand_landmarker/hand_landmarker.dart';

import '../core/constants.dart';
import '../models/finger_roi.dart';
import '../models/frame_analysis.dart';

/// Analyses a single camera frame for image‑quality metrics relevant
/// to fingerprint capture.
///
/// All heavy lifting operates directly on the **Y‑plane** of the YUV420
/// camera image, avoiding the cost of a full colour conversion.
class FrameQualityAnalyzer {
  const FrameQualityAnalyzer._();

  /// Run the full quality‑analysis pipeline on one frame.
  ///
  /// [image]              – raw camera frame (YUV420).
  /// [hand]               – detected hand (may be `null` if none found).
  /// [previousLandmarks]  – landmarks from the previous frame (for stability).
  static FrameAnalysis analyze(
    CameraImage image,
    Hand? hand,
    List<Landmark>? previousLandmarks,
  ) {
    if (hand == null || hand.landmarks.length < kLandmarkCount) {
      return FrameAnalysis.empty;
    }

    final landmarks = hand.landmarks;

    // ── Build ROIs for each visible fingertip ──────────────────────────
    final rois = _buildFingerROIs(landmarks);
    final allFingersVisible = rois.length == 5;

    // ── ROI scale check (is the hand close enough?) ───────────────────
    final avgScale = rois.isEmpty
        ? 0.0
        : rois.map((r) => r.scale).reduce((a, b) => a + b) / rois.length;
    final roiScaleOk = avgScale >= kMinRoiScale;

    // ── Compute the hand bounding box on the Y‑plane ──────────────────
    final yPlane = image.planes[0].bytes;
    final w = image.width;
    final h = image.height;
    final rowStride = image.planes[0].bytesPerRow;

    final handRect = _handBoundingBox(landmarks, w, h);

    // ── Brightness (mean Y in the hand region) ────────────────────────
    final brightnessResult = _computeBrightness(yPlane, rowStride, handRect);
    final brightnessOk =
        brightnessResult >= kMinBrightness && brightnessResult <= kMaxBrightness;

    // ── Contrast (stddev of Y in the hand region) ─────────────────────
    final contrastResult =
        _computeContrast(yPlane, rowStride, handRect, brightnessResult);
    final contrastOk = contrastResult >= kMinContrast;

    // ── Focus / blur (Laplacian variance on the hand region) ──────────
    final focusResult = _computeLaplacianVariance(yPlane, rowStride, w, handRect);
    final focusOk = focusResult >= kMinFocusVariance;

    // ── Stability (landmark movement since previous frame) ────────────
    final movementDelta = _computeMovement(landmarks, previousLandmarks);
    final stableOk = movementDelta <= kMaxMovementDelta;

    return FrameAnalysis(
      handDetected: true,
      allFingersVisible: allFingersVisible,
      rois: rois,
      brightness: brightnessResult,
      contrast: contrastResult,
      focusVariance: focusResult,
      movementDelta: movementDelta,
      roiScaleOk: roiScaleOk,
      isFocused: focusOk,
      isBrightnessOk: brightnessOk,
      isContrastOk: contrastOk,
      isStable: stableOk,
    );
  }

  // ======================================================================
  // Private helpers
  // ======================================================================

  /// Build a [FingerROI] for each fingertip whose landmarks are valid.
  static List<FingerROI> _buildFingerROIs(List<Landmark> landmarks) {
    final rois = <FingerROI>[];

    for (int i = 0; i < kFingerTipIndices.length; i++) {
      final tipIdx = kFingerTipIndices[i];
      final dipIdx = kFingerDipIndices[i];

      if (tipIdx >= landmarks.length || dipIdx >= landmarks.length) continue;

      final tip = landmarks[tipIdx];
      final dip = landmarks[dipIdx];

      // ROI spans from DIP to TIP with padding.
      final minX = min(tip.x, dip.x) - kRoiPadding;
      final maxX = max(tip.x, dip.x) + kRoiPadding;
      final minY = min(tip.y, dip.y) - kRoiPadding;
      final maxY = max(tip.y, dip.y) + kRoiPadding;

      rois.add(FingerROI(
        fingerIndex: i,
        fingerName: kFingerNames[i],
        tipX: tip.x,
        tipY: tip.y,
        rect: Rect.fromLTRB(
          minX.clamp(0.0, 1.0),
          minY.clamp(0.0, 1.0),
          maxX.clamp(0.0, 1.0),
          maxY.clamp(0.0, 1.0),
        ),
      ));
    }

    return rois;
  }

  /// Compute an axis‑aligned bounding box (in pixels) around all landmarks.
  static Rect _handBoundingBox(List<Landmark> landmarks, int w, int h) {
    double minX = 1, maxX = 0, minY = 1, maxY = 0;
    for (final lm in landmarks) {
      if (lm.x < minX) minX = lm.x;
      if (lm.x > maxX) maxX = lm.x;
      if (lm.y < minY) minY = lm.y;
      if (lm.y > maxY) maxY = lm.y;
    }
    // Expand slightly for safety.
    const pad = 0.03;
    return Rect.fromLTRB(
      ((minX - pad) * w).clamp(0, w - 1).toDouble(),
      ((minY - pad) * h).clamp(0, h - 1).toDouble(),
      ((maxX + pad) * w).clamp(0, w - 1).toDouble(),
      ((maxY + pad) * h).clamp(0, h - 1).toDouble(),
    );
  }

  /// Mean Y‑channel value inside [rect].
  static double _computeBrightness(
    List<int> yPlane,
    int rowStride,
    Rect rect,
  ) {
    int sum = 0;
    int count = 0;
    final y0 = rect.top.toInt();
    final y1 = rect.bottom.toInt();
    final x0 = rect.left.toInt();
    final x1 = rect.right.toInt();

    // Sample every other pixel for speed.
    for (int y = y0; y < y1; y += 2) {
      final rowOff = y * rowStride;
      for (int x = x0; x < x1; x += 2) {
        sum += yPlane[rowOff + x];
        count++;
      }
    }
    return count > 0 ? sum / count : 0;
  }

  /// Standard deviation of Y values inside [rect].
  static double _computeContrast(
    List<int> yPlane,
    int rowStride,
    Rect rect,
    double mean,
  ) {
    double sumSqDiff = 0;
    int count = 0;
    final y0 = rect.top.toInt();
    final y1 = rect.bottom.toInt();
    final x0 = rect.left.toInt();
    final x1 = rect.right.toInt();

    for (int y = y0; y < y1; y += 2) {
      final rowOff = y * rowStride;
      for (int x = x0; x < x1; x += 2) {
        final diff = yPlane[rowOff + x] - mean;
        sumSqDiff += diff * diff;
        count++;
      }
    }
    return count > 0 ? sqrt(sumSqDiff / count) : 0;
  }

  /// Discrete Laplacian variance — a classic focus / blur metric.
  ///
  /// High variance → sharp image; low variance → blurry.
  static double _computeLaplacianVariance(
    List<int> yPlane,
    int rowStride,
    int imageWidth,
    Rect rect,
  ) {
    double sum = 0;
    double sumSq = 0;
    int count = 0;

    final y0 = rect.top.toInt() + 1;
    final y1 = rect.bottom.toInt() - 1;
    final x0 = rect.left.toInt() + 1;
    final x1 = min(rect.right.toInt() - 1, imageWidth - 2);

    for (int y = y0; y < y1; y += 2) {
      final row = y * rowStride;
      final rowUp = (y - 1) * rowStride;
      final rowDn = (y + 1) * rowStride;

      for (int x = x0; x < x1; x += 2) {
        // Laplacian kernel: [ 0 -1  0 ]
        //                   [-1  4 -1 ]
        //                   [ 0 -1  0 ]
        final lap = 4 * yPlane[row + x] -
            yPlane[row + x - 1] -
            yPlane[row + x + 1] -
            yPlane[rowUp + x] -
            yPlane[rowDn + x];
        sum += lap;
        sumSq += lap * lap;
        count++;
      }
    }

    if (count == 0) return 0;
    final mean = sum / count;
    return (sumSq / count) - (mean * mean); // variance
  }

  /// Average normalised Euclidean displacement between current and previous
  /// landmarks.  Returns 0.0 if there is no previous frame.
  static double _computeMovement(
    List<Landmark> current,
    List<Landmark>? previous,
  ) {
    if (previous == null || previous.length != current.length) return 0.0;

    double total = 0;
    for (int i = 0; i < current.length; i++) {
      final dx = current[i].x - previous[i].x;
      final dy = current[i].y - previous[i].y;
      total += sqrt(dx * dx + dy * dy);
    }
    return total / current.length;
  }
}
