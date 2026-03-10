import 'package:flutter/material.dart';

import '../../models/extracted_finger.dart';

class FingerprintResultsScreen extends StatelessWidget {
  const FingerprintResultsScreen({super.key, required this.fingers});

  final List<ExtractedFinger> fingers;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fingerprint Results')),
      body: fingers.isEmpty
          ? const Center(child: Text('No fingerprints extracted.'))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: fingers.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (context, index) {
                final finger = fingers[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        color: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          finger.fingerName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Image.memory(finger.imageBytes, fit: BoxFit.contain, gaplessPlayback: true),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
