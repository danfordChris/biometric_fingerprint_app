import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/frame_analysis.dart';

class QualityIndicator extends StatelessWidget {
  const QualityIndicator({super.key, required this.analysis, required this.readyFrames});

  final FrameAnalysis analysis;
  final int readyFrames;

  @override
  Widget build(BuildContext context) {
    final progress = (readyFrames / kReadyFrameCount).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.black.withOpacity(0.56), borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(value: progress, minHeight: 8, borderRadius: BorderRadius.circular(8)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              _statusChip('Fingers', analysis.allFingersVisible),
              _statusChip('Scale', analysis.roiScaleOk),
              _statusChip('Focus', analysis.isFocused),
              _statusChip('Light', analysis.isBrightnessOk),
              _statusChip('Contrast', analysis.isContrastOk),
              _statusChip('Stable', analysis.isStable),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, bool ok) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: ok ? Colors.green.shade600 : Colors.red.shade600, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
