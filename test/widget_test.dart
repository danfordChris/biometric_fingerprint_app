import 'package:biometric_fingerprint_app/core/enums.dart';
import 'package:biometric_fingerprint_app/ui/widgets/guidance_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('GuidanceBanner shows selected guidance message', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: GuidanceBanner(guidance: GuidanceType.holdSteady)),
      ),
    );

    expect(find.text(GuidanceType.holdSteady.message), findsOneWidget);
  });
}
