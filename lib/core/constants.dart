/// Central configuration for the fingerprint scanning pipeline.
///
/// All tuneable thresholds live here so they can be adjusted
/// without touching business logic.
library;

import 'dart:ui';

// ---------------------------------------------------------------------------
// MediaPipe hand‑landmark indices
// ---------------------------------------------------------------------------

/// Indices of the five finger‑tips in the 21‑point hand model.
const List<int> kFingerTipIndices = [4, 8, 12, 16, 20];

/// Indices of the DIP joints (one joint below the tip).
const List<int> kFingerDipIndices = [3, 7, 11, 15, 19];

/// Indices of the PIP joints (two joints below the tip).
const List<int> kFingerPipIndices = [2, 6, 10, 14, 18];

/// Indices of the MCP joints (base of each finger).
const List<int> kFingerMcpIndices = [1, 5, 9, 13, 17];

/// Human‑readable finger names in the same order as the index lists above.
const List<String> kFingerNames = [
  'Thumb',
  'Index',
  'Middle',
  'Ring',
  'Pinky',
];

/// Total number of landmarks MediaPipe returns per hand.
const int kLandmarkCount = 21;

// ---------------------------------------------------------------------------
// Quality‑analysis thresholds  (tuned for rear camera, 720p+)
// ---------------------------------------------------------------------------

/// Minimum Laplacian variance inside the ROI to consider the image in focus.
const double kMinFocusVariance = 80.0;

/// Acceptable brightness range for the ROI (Y‑channel mean, 0‑255).
const double kMinBrightness = 55.0;
const double kMaxBrightness = 210.0;

/// Minimum standard deviation of Y‑channel values inside the ROI.
const double kMinContrast = 22.0;

/// Maximum average landmark displacement (normalised 0‑1) between two
/// consecutive frames before we consider the hand "moving".
const double kMaxMovementDelta = 0.012;

/// Minimum normalised ROI side length — below this the hand is too far.
const double kMinRoiScale = 0.06;

/// Number of consecutive quality‑pass frames before auto‑capture triggers.
/// At ~15 fps processing rate this is roughly 1.5 s.
const int kReadyFrameCount = 22;

// ---------------------------------------------------------------------------
// ROI drawing / extraction
// ---------------------------------------------------------------------------

/// Padding (in normalised coordinates) added around each fingertip when
/// computing the crop region.
const double kRoiPadding = 0.035;

/// Extra pixel padding when extracting the high‑res fingerprint crop.
const int kExtractionPaddingPx = 24;

// ---------------------------------------------------------------------------
// UI colours
// ---------------------------------------------------------------------------

const Color kRoiColorGood = Color(0xFF4CAF50);
const Color kRoiColorBad = Color(0xFFF44336);
const Color kRoiColorWarning = Color(0xFFFFC107);
const Color kLandmarkColor = Color(0xFF2196F3);
const Color kConnectionColor = Color(0x882196F3);
