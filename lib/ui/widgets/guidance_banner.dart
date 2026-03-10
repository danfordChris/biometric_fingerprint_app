import 'package:flutter/material.dart';

import '../../core/enums.dart';

class GuidanceBanner extends StatelessWidget {
  const GuidanceBanner({super.key, required this.guidance});

  final GuidanceType guidance;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: Colors.black.withOpacity(0.64), borderRadius: BorderRadius.circular(12)),
      child: Text(
        guidance.message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }
}
