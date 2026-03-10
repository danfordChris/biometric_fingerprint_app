import '../core/enums.dart';
import '../models/frame_analysis.dart';

/// Determines the single most important guidance message to show the
/// user, based on the current [FrameAnalysis].
///
/// Messages are prioritised so that the most critical issue is surfaced
/// first (e.g. "no hand" overrides "hold still").
class GuidanceEngine {
  const GuidanceEngine._();

  /// Evaluate [analysis] and return the appropriate [GuidanceType].
  static GuidanceType evaluate(FrameAnalysis analysis) {
    // ── 1. No hand at all ────────────────────────────────────────────
    if (!analysis.handDetected) return GuidanceType.showHand;

    // ── 2. Not all fingers visible ───────────────────────────────────
    if (!analysis.allFingersVisible) return GuidanceType.spreadFingers;

    // ── 3. Hand too far (ROI too small) ──────────────────────────────
    if (!analysis.roiScaleOk) return GuidanceType.moveCloser;

    // ── 4. Lighting problems (highest visual impact) ─────────────────
    if (!analysis.isBrightnessOk) {
      return analysis.brightness < 55
          ? GuidanceType.tooDark
          : GuidanceType.tooBright;
    }

    // ── 5. Low contrast ──────────────────────────────────────────────
    if (!analysis.isContrastOk) return GuidanceType.lowContrast;

    // ── 6. Out of focus ──────────────────────────────────────────────
    if (!analysis.isFocused) return GuidanceType.holdStill;

    // ── 7. Hand moving ───────────────────────────────────────────────
    if (!analysis.isStable) return GuidanceType.holdSteady;

    // ── 8. Everything looks good → will trigger auto‑capture ─────────
    return GuidanceType.capturing;
  }
}
