/// Possible states of the real‑time scanning pipeline.
enum ScanState {
  /// Camera and ML model are being loaded.
  initializing,

  /// Camera is running but no hand is detected.
  searching,

  /// Hand is detected but quality checks have not all passed yet.
  detected,

  /// All quality checks are passing — counting down to auto‑capture.
  ready,

  /// The camera is capturing a high‑resolution image.
  capturing,

  /// Fingerprint regions are being extracted from the captured image.
  processing,

  /// Extraction is complete — navigating to results.
  complete,

  /// An unrecoverable error occurred.
  error,
}

/// The guidance message to show the user at any given moment.
enum GuidanceType {
  /// No hand visible — prompt the user.
  showHand('Show your hand to the camera'),

  /// Not all five finger‑tips are visible.
  spreadFingers('Open your hand & spread fingers'),

  /// The hand is too far from the camera.
  moveCloser('Move closer'),

  /// The scene is too dark.
  tooDark('Too dark — find better lighting'),

  /// The scene is too bright / overexposed.
  tooBright('Too bright — reduce light'),

  /// The image is blurry (low Laplacian variance).
  holdStill('Hold still — image is blurry'),

  /// Contrast is too low to distinguish ridges.
  lowContrast('Improve lighting for better contrast'),

  /// The hand is moving too much between frames.
  holdSteady('Hold steady'),

  /// Everything looks good — auto‑capture in progress.
  capturing('Perfect! Capturing…'),

  /// Processing the captured image.
  processing('Processing fingerprints…');

  const GuidanceType(this.message);

  /// Human‑readable instruction shown in the UI.
  final String message;
}
