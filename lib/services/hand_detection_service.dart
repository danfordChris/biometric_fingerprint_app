import 'package:camera/camera.dart';
import 'package:hand_landmarker/hand_landmarker.dart';

/// Thin wrapper around the `hand_landmarker` plugin.
///
/// Keeps the ML model lifecycle isolated from the rest of the app.
class HandDetectionService {
  HandLandmarkerPlugin? _landmarker;

  /// Whether the model has been loaded.
  bool get isReady => _landmarker != null;

  /// Load the MediaPipe hand-landmark model.
  ///
  /// Tries GPU first for performance, then falls back to CPU.
  Future<void> initialize({int numHands = 1, double minConfidence = 0.5}) async {
    try {
      _landmarker = HandLandmarkerPlugin.create(numHands: numHands, minHandDetectionConfidence: minConfidence, delegate: HandLandmarkerDelegate.GPU);
    } catch (_) {
      _landmarker = HandLandmarkerPlugin.create(numHands: numHands, minHandDetectionConfidence: minConfidence, delegate: HandLandmarkerDelegate.CPU);
    }
  }

  /// Run inference on a single camera frame.
  ///
  /// Returns a (possibly empty) list of detected [Hand] objects.
  List<Hand> detect(CameraImage image, int sensorOrientation) {
    final landmarker = _landmarker;
    if (landmarker == null) return const [];
    try {
      return landmarker.detect(image, sensorOrientation);
    } catch (_) {
      return const [];
    }
  }

  /// Release the underlying native model.
  void dispose() {
    _landmarker?.dispose();
    _landmarker = null;
  }
}
