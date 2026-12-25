import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deepak_portfolio/main.dart';

void main() {
  testWidgets('Full desktop user journey & interactive flows', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const DeepakPortfolioApp());
    await tester.pump(const Duration(milliseconds: 200));

    // 1. Intro renders & SKIP >> works
    expect(find.text('SKIP >>'), findsOneWidget);
    await tester.tap(find.text('SKIP >>'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    // 2. Hero & TPP mode ("GO CLOSER" visible on desktop)
    expect(find.text('Deepak Rathod'), findsOneWidget);
    expect(find.text('GO CLOSER'), findsOneWidget);
    await tester.tap(find.text('GO CLOSER'));
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('VIEW FROM TOP'), findsWidgets);

    // 3. Skill Galaxy filters
    expect(find.text('Tech Stack & Skill Orbit'), findsOneWidget);
    await tester.ensureVisible(find.text('Databases, Python & AI'));
    await tester.tap(find.text('Databases, Python & AI'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('MySQL'), findsWidgets);

    // 4. Trajectory stations
    expect(find.text('Trajectory & Experience'), findsOneWidget);
    await tester.ensureVisible(find.text('← PREV'));
    await tester.tap(find.text('← PREV'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('STATION 02 OF 03'), findsOneWidget);

    // 5. Orbital Hangar (IOne & DermX)
    expect(find.text('Launched Missions & Spacecraft'), findsOneWidget);
    expect(find.text('IOne (Informatia One CRM)'), findsWidgets);
    expect(find.text('DermX'), findsOneWidget);

    // 6. Education & Life Radar
    await tester.ensureVisible(find.text('LIFE & HOBBIES'));
    await tester.tap(find.text('LIFE & HOBBIES'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Coding'), findsWidgets);
    expect(find.text('Bike Riding'), findsWidgets);

    // 7. Contact Terminal & Strict Email Validation
    await tester.ensureVisible(find.text('Send Directly to Mail'));
    await tester.tap(find.text('Send Directly to Mail'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.textContaining('ERR // INVALID COMMS FREQUENCY'),
      findsOneWidget,
    );

    await tester.tap(find.text('Auto-Generate Mail'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.text('Flutter App Development Inquiry'),
      findsOneWidget,
    );

    // 8. Turbo 4x -> Black Hole -> Space Shooter -> Abandon Timeline Lost
    await tester.ensureVisible(find.text('TURBO 1x'));
    await tester.tap(find.text('TURBO 1x'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('TURBO 2x'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('TURBO 3x'));
    await tester.pump(const Duration(milliseconds: 100));
    // Trigger 4x Black Hole (10s)
    await tester.pump(const Duration(seconds: 11));

    // Space Shooter should now be active
    expect(find.text('EXIT GAME'), findsOneWidget);
    await tester.tap(find.text('EXIT GAME'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Don\'t Save'), findsOneWidget);
    await tester.tap(find.text('Don\'t Save'));
    await tester.pump(const Duration(milliseconds: 300));

    // Timeline Lost empty space state
    expect(find.text('Deepak\'s Orbit Has Vanished'), findsOneWidget);
  });

  testWidgets('Mobile viewport (390x844) renders cleanly without TPP toggle',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const DeepakPortfolioApp());
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('SKIP >>'));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Deepak Rathod'), findsOneWidget);
    expect(find.text('GO CLOSER'), findsNothing);
    expect(find.text('VIEW FROM TOP'), findsNothing);
  });
}
