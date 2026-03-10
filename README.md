# Biometric Fingerprint App

Android-first Flutter app for real-time hand/fingerprint capture:

- Camera stream -> hand landmark detection (`hand_landmarker`)
- Y-plane quality analysis (brightness, contrast, focus, stability)
- Auto-capture after sustained quality pass
- Finger ROI extraction and results display

## Project layout

- `lib/core/` constants and enums
- `lib/models/` analysis and extraction data models
- `lib/services/` camera and hand detector lifecycle wrappers
- `lib/analysis/` frame quality + guidance engine
- `lib/processing/` high-res fingerprint extraction utilities
- `lib/ui/screens/` scanner + results screens
- `lib/ui/widgets/` guidance/quality UI components
- `lib/ui/painters/` fingertip ROI overlay painter

## Quick start

```bash
flutter pub get
flutter run -d android
```

## Run tests

```bash
flutter test
```

## Notes

- Current delivery target is Android first.
- iOS camera usage description key may still need to be set before iOS runs.
