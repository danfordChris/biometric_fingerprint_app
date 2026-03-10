import 'package:biometric_fingerprint_app/analysis/guidance_engine.dart';
import 'package:biometric_fingerprint_app/core/enums.dart';
import 'package:biometric_fingerprint_app/models/frame_analysis.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('returns showHand when hand is missing', () {
    expect(GuidanceEngine.evaluate(FrameAnalysis.empty), GuidanceType.showHand);
  });

  test('returns moveCloser when ROI scale fails', () {
    const analysis = FrameAnalysis(
      handDetected: true,
      allFingersVisible: true,
      rois: [],
      brightness: 100,
      contrast: 40,
      focusVariance: 120,
      movementDelta: 0,
      roiScaleOk: false,
      isFocused: true,
      isBrightnessOk: true,
      isContrastOk: true,
      isStable: true,
    );

    expect(GuidanceEngine.evaluate(analysis), GuidanceType.moveCloser);
  });

  test('returns capturing when all checks pass', () {
    const analysis = FrameAnalysis(
      handDetected: true,
      allFingersVisible: true,
      rois: [],
      brightness: 120,
      contrast: 40,
      focusVariance: 150,
      movementDelta: 0.001,
      roiScaleOk: true,
      isFocused: true,
      isBrightnessOk: true,
      isContrastOk: true,
      isStable: true,
    );

    expect(GuidanceEngine.evaluate(analysis), GuidanceType.capturing);
  });
}
