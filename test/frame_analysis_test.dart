import 'package:biometric_fingerprint_app/models/frame_analysis.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('allChecksPassed is false for empty analysis', () {
    expect(FrameAnalysis.empty.allChecksPassed, isFalse);
  });

  test('allChecksPassed is true only when every flag is true', () {
    const analysis = FrameAnalysis(
      handDetected: true,
      allFingersVisible: true,
      rois: [],
      brightness: 110,
      contrast: 35,
      focusVariance: 130,
      movementDelta: 0.003,
      roiScaleOk: true,
      isFocused: true,
      isBrightnessOk: true,
      isContrastOk: true,
      isStable: true,
    );

    expect(analysis.allChecksPassed, isTrue);
  });
}
