import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/frame_analysis.dart';

class HandOverlayPainter extends CustomPainter {
  HandOverlayPainter({required this.analysis});

  final FrameAnalysis analysis;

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
      final rect = Rect.fromLTRB(roi.rect.left * size.width, roi.rect.top * size.height, roi.rect.right * size.width, roi.rect.bottom * size.height);
      canvas.drawRect(rect, rectPaint);

      final tip = Offset(roi.tipX * size.width, roi.tipY * size.height);
      canvas.drawCircle(tip, 4, tipPaint);
    }
  }

  @override
  bool shouldRepaint(covariant HandOverlayPainter oldDelegate) {
    return oldDelegate.analysis != analysis;
  }
}
