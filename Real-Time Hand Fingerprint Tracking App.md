# Real-Time Hand Fingerprint Tracking App
## Problem
The current app uses a button-click capture model with no real-time feedback. Need a fully real-time pipeline: camera → hand detection → quality gating → auto-capture → fingerprint display.
## Architecture
Clean layered architecture:
* **core/** – Constants (thresholds, finger names) and enums (scan states, guidance types)
* **models/** – Pure data classes: `FingerROI`, `FrameAnalysis`, `ExtractedFinger`
* **services/** – Camera lifecycle, MediaPipe hand detection wrapper
* **analysis/** – Real-time frame quality analyzer (blur, exposure, contrast, ROI, stability) + guidance engine
* **processing/** – Fingerprint region extraction from high-res capture, YUV→RGB conversion
* **ui/screens/** – Scanner screen (camera + overlay + guidance), Results screen (5 fingerprints with names)
* **ui/painters/** – CustomPainter for ROI boxes on detected fingertips
* **ui/widgets/** – Guidance banner, quality indicator bar
## Key Technical Decisions
1. **MediaPipe via `hand_landmarker`** – Already in project, wraps MediaPipe hand model via JNI (Android). Provides 21 landmarks per hand in normalized (0-1) coordinates. GPU delegate for performance.
2. **No OpenCV dependency** – The `opencv_4` Flutter package has persistent build/compatibility issues. All quality checks implemented directly on the camera Y-plane (luminance channel from YUV420), which is faster and more portable.
3. **Quality analysis on raw Y-plane** – Blur: Laplacian variance; Brightness: mean Y; Contrast: Y stddev; Stability: landmark displacement delta. All O(n) on the ROI region only.
4. **Auto-capture** – When all quality checks pass for ~1.5s continuously, stop stream → `takePicture()` → extract regions using last-known landmarks → navigate to results.
5. **Throttling** – Skip frames while previous is still processing (flag-based). Naturally adapts to device capability.
## Real-Time Data Flow
```warp-runnable-command
CameraImage (30fps YUV420)
  → [skip if busy] → HandDetectionService.detect(frame)
  → FrameQualityAnalyzer.analyze(yPlane, landmarks, previousLandmarks)
  → GuidanceEngine.evaluate(analysis) → UI update (overlay + guidance text)
  → if allPassed for 1.5s → stopStream → takePicture → FingerprintExtractor.extract
  → Navigate to FingerprintResultsScreen
```
## Guidance Messages
* No hand: "Show your hand to the camera"
* Fingers missing: "Open your hand, spread fingers"
* Too far: "Move closer"
* Too dark/bright: "Too dark" / "Too bright"
* Blurry: "Hold still"
* Low contrast: "Improve lighting"
* Moving: "Hold steady"
* All good: "Perfect! Capturing..."
## File Structure (all new files)
* `lib/core/constants.dart` – Thresholds, finger names, landmark indices
* `lib/core/enums.dart` – ScanState, GuidanceType
* `lib/models/finger_roi.dart` – ROI rect + finger name + quality
* `lib/models/frame_analysis.dart` – All quality metrics for a frame
* `lib/models/extracted_finger.dart` – Extracted fingerprint image + metadata
* `lib/services/camera_service.dart` – Camera init/stream/capture
* `lib/services/hand_detection_service.dart` – MediaPipe wrapper
* `lib/analysis/frame_quality_analyzer.dart` – Y-plane analysis
* `lib/analysis/guidance_engine.dart` – Maps analysis → guidance
* `lib/processing/fingerprint_extractor.dart` – Extracts 5 finger ROIs from high-res image
* `lib/processing/image_converter.dart` – YUV→RGB utilities
* `lib/ui/screens/scanner_screen.dart` – Main real-time screen
* `lib/ui/screens/fingerprint_results_screen.dart` – Displays 5 fingerprints
* `lib/ui/painters/hand_overlay_painter.dart` – Draws ROI boxes + landmarks
* `lib/ui/widgets/guidance_banner.dart` – Animated guidance text
* `lib/ui/widgets/quality_indicator.dart` – Quality status bar
* `lib/main.dart` – App entry
## Old Files to Remove
All files in `lib/detection/`, `lib/ml/`, `lib/network/`, `lib/storage/`, and `lib/processing/` (replaced by new architecture).