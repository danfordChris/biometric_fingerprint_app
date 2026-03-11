import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/frame_analysis.dart';

class HandOverlayPainter extends CustomPainter {
  HandOverlayPainter({
    required this.analysis,
    required this.sensorOrientation,
  });

  final FrameAnalysis analysis;
  final int sensorOrientation;

  /// Transform normalised coordinates from raw sensor space to display space.
  Offset _sensorToDisplay(double x, double y) {
    switch (sensorOrientation) {
      case 90:
        return Offset(1.0 - y, x);
      case 270:
        return Offset(y, 1.0 - x);
      case 180:
        return Offset(1.0 - x, 1.0 - y);
      default:
        return Offset(x, y);
    }
  }

  /// Transform a normalised Rect from sensor space to display space.
  Rect _sensorRectToDisplay(Rect r) {
    final a = _sensorToDisplay(r.left, r.top);
    final b = _sensorToDisplay(r.right, r.bottom);
    return Rect.fromPoints(a, b);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (!analysis.handDetected || analysis.rois.isEmpty) return;

    final roiColor = analysis.allChecksPassed ? kRoiColorGood : (analysis.allFingersVisible ? kRoiColorWarning : kRoiColorBad);

    final rectPaint = Paint()
      ..style = PaintingStyle.stroke 
      ..strokeWidth = 2.0
      ..color = roiColor;

    final tipPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = kLandmarkColor;

    for (final roi in analysis.rois) {
      // Transform from sensor coordinates to display coordinates.
      final displayRect = _sensorRectToDisplay(roi.rect);
      final rect = Rect.fromLTRB(
        displayRect.left * size.width,
        displayRect.top * size.height,
        displayRect.right * size.width,
        displayRect.bottom * size.height,
      );
      canvas.drawRect(rect, rectPaint);

      final displayTip = _sensorToDisplay(roi.tipX, roi.tipY);
      final tip = Offset(displayTip.dx * size.width, displayTip.dy * size.height);
      canvas.drawCircle(tip, 4, tipPaint);
    }
  }

  @override
  bool shouldRepaint(covariant HandOverlayPainter oldDelegate) {
    return oldDelegate.analysis != analysis ||
        oldDelegate.sensorOrientation != sensorOrientation;
  }
}
