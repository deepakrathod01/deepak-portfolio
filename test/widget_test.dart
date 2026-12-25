import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deepak_portfolio/main.dart';

void main() {
  testWidgets('DeepakPortfolioApp renders key sections', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const DeepakPortfolioApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Verify Astronaut Crash Intro is shown on launch, then skip it
    expect(find.text('SKIP >>'), findsOneWidget);
    await tester.tap(find.text('SKIP >>'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Deepak Rathod'), findsOneWidget);
    expect(find.text('Tech Stack & Skill Orbit'), findsOneWidget);
    expect(find.text('Trajectory & Experience'), findsOneWidget);
    expect(find.text('Stew Digital Solutions Pvt. Ltd.'), findsWidgets);
    expect(find.text('Informatia AI Pvt. Ltd.'), findsWidgets);
    expect(find.textContaining('Viva College, Virar'), findsWidgets);
    expect(find.text('IOne (Informatia One CRM)'), findsWidgets);
    expect(find.text('DermX'), findsOneWidget);
  });
}
