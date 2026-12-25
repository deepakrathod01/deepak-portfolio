import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import '../theme/app_theme.dart';
import 'astronaut_3d_model.dart';

class _DustParticle {
  final double dirX;
  final double dirY;
  final double speed;
  final double size;
  final double phaseOffset;

  const _DustParticle({
    required this.dirX,
    required this.dirY,
    required this.speed,
    required this.size,
    required this.phaseOffset,
  });
}

/// 14-second interactive storytelling intro:
/// 0-5s:    Rocket descends through starry sky with flickering flames, decelerating
/// 5-6s:    Lands on legs, dust clouds spread, subtle screen shake
/// 6-8.5s:  Hatch opens, Astronaut3DView hops onto curved planet ground
/// 8.5-11s: Astronaut looks left/right and says "Where am I...?"
/// 11-12s:  Glowing portal appears; astronaut says "What is that?"
/// 12-14s:  Astronaut walks into portal; portal expands, fades out -> onComplete()
class AstronautCrashIntro extends StatefulWidget {
  final VoidCallback onComplete;

  const AstronautCrashIntro({super.key, required this.onComplete});

  @override
  State<AstronautCrashIntro> createState() => _AstronautCrashIntroState();
}

class _AstronautCrashIntroState extends State<AstronautCrashIntro>
    with SingleTickerProviderStateMixin {
  static const int _totalMs = 18000;
  static const double _totalSec = 18.0;

  late final AnimationController _controller;
  late final List<_DustParticle> _dust;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(19);
    _dust = List.generate(26, (i) {
      final side = i.isEven ? 1.0 : -1.0;
      return _DustParticle(
        dirX: side * (0.4 + rng.nextDouble() * 0.9),
        dirY: -(0.08 + rng.nextDouble() * 0.35),
        speed: 0.55 + rng.nextDouble() * 0.75,
        size: 8.0 + rng.nextDouble() * 14.0,
        phaseOffset: rng.nextDouble() * 0.15,
      );
    });

    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: _totalMs),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _finishOnce();
          }
        });
    _controller.forward();
  }

  void _finishOnce() {
    if (_completed) return;
    _completed = true;
    widget.onComplete();
  }

  void _skip() {
    if (_completed) return;
    _controller.stop();
    _finishOnce();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final size = MediaQuery.sizeOf(context);
    final isMobile = AppTheme.isMobile(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final sec = t * _totalSec;

        // Ground & Rocket anchor geometry (responsive for phone & desktop)
        final groundSurfaceY = size.height * 0.76;
        final rocketLandCenterX = size.width * (isMobile ? 0.34 : 0.38);
        final rocketLandCenterY = groundSurfaceY - (isMobile ? 54.0 : 66.0);
        final portalX = size.width * (isMobile ? 0.78 : 0.72);
        final portalY = groundSurfaceY - (isMobile ? 56.0 : 70.0);

        // 1. Rocket descent (0-4.5s) with smooth deceleration
        final descentT = (sec / 4.5).clamp(0.0, 1.0);
        final descentEase = Curves.easeOutCubic.transform(descentT);
        final startY = -120.0;
        final rocketY = startY + (rocketLandCenterY - startY) * descentEase;

        // 2. Landing shake (4.5-5.4s), disabled if reducedMotion is enabled
        double shakeX = 0.0;
        double shakeY = 0.0;
        if (!reducedMotion && sec >= 4.5 && sec <= 5.4) {
          final shakeP = (sec - 4.5) / 0.9;
          final damping = (1.0 - shakeP) * (1.0 - shakeP);
          shakeX = math.sin(sec * 58.0) * 7.5 * damping;
          shakeY = math.cos(sec * 71.0) * 5.5 * damping;
        }

        // 3. Hatch opening (6.8-7.7s)
        final hatchOpen = ((sec - 6.8) / 0.9).clamp(0.0, 1.0);
        final hatchEase = Curves.easeInOutCubic.transform(hatchOpen);

        // 4. Astronaut position & pose (7.0-18.0s)
        final showAstronaut = sec >= 7.0;
        final astroStandX = rocketLandCenterX + (isMobile ? 58.0 : 84.0);
        final astroStandY = groundSurfaceY - (isMobile ? 36.0 : 46.0);

        double astroX = rocketLandCenterX;
        double astroY = rocketLandCenterY;
        double armSwing = 0.0;
        double legSwing = 0.0;
        double headYaw = 0.0;
        double rotY = 0.25;
        double astroScale = isMobile ? 0.62 : 0.82;
        double astroOpacity = 1.0;

        if (sec >= 7.0 && sec < 9.5) {
          // Hop out of rocket hatch onto the ground, then pause slightly
          final hopP = ((sec - 7.0) / 2.0).clamp(0.0, 1.0);
          final hopEase = Curves.easeInOutCubic.transform(hopP);
          astroX =
              rocketLandCenterX + (astroStandX - rocketLandCenterX) * hopEase;
          final baseLineY =
              rocketLandCenterY + (astroStandY - rocketLandCenterY) * hopEase;
          final arc = math.sin(hopP * math.pi) * (isMobile ? 42.0 : 58.0);
          astroY = baseLineY - arc;
          armSwing = math.sin(hopP * math.pi) * 0.7;
          legSwing = math.sin(hopP * math.pi) * 0.5;
          rotY = 0.35 * (1.0 - hopEase);
          astroScale *= (0.55 + 0.45 * hopEase);
        } else if (sec >= 9.5 && sec < 15.0) {
          // Standing on ground: looks left/right (9.5-12.5s), then pauses noticing portal
          astroX = astroStandX;
          astroY = astroStandY;
          if (sec < 12.5) {
            final lookP = ((sec - 9.5) / 2.5).clamp(0.0, 1.0);
            headYaw = math.sin(lookP * math.pi * 2.0) * 0.75;
            rotY = math.sin(lookP * math.pi * 2.0) * 0.22;
          } else {
            headYaw = 0.35;
            rotY = 0.32;
          }
          armSwing = math.sin(sec * 2.0) * 0.06;
        } else if (sec >= 15.0) {
          // Walking into the glowing portal (15.0-16.6s)
          final walkP = ((sec - 15.0) / 1.6).clamp(0.0, 1.0);
          final walkEase = Curves.easeInOutQuad.transform(walkP);
          astroX = astroStandX + (portalX - astroStandX) * walkEase;
          astroY =
              astroStandY +
              (portalY - astroStandY) * walkEase -
              math.sin(walkP * math.pi * 6).abs() * 4.0;
          armSwing = math.sin(walkP * math.pi * 6) * 0.55;
          legSwing = math.sin(walkP * math.pi * 6) * 0.6;
          rotY = 0.55;
          headYaw = 0.15;
          astroScale *= (1.0 - 0.55 * walkEase);
          astroOpacity = (1.0 - ((walkP - 0.65) / 0.35).clamp(0.0, 1.0));
        }

        // 5. Portal appearance (12.5s) & expansion/fade-out (16.4-18.0s)
        final portalAppear = Curves.easeOutBack.transform(
          ((sec - 12.5) / 0.95).clamp(0.0, 1.0),
        );
        final portalExpand = Curves.easeInExpo.transform(
          ((sec - 16.4) / 1.4).clamp(0.0, 1.0),
        );
        final fadeOut = sec >= 17.1
            ? ((18.0 - sec) / 0.9).clamp(0.0, 1.0)
            : 1.0;

        // 6. Dialogue & typewriter effect
        final dialogueInfo = _dialogueForTime(sec);

        final astroBoxSize = isMobile ? 112.0 : 148.0;

        return Opacity(
          opacity: fadeOut,
          child: Transform.translate(
            offset: Offset(shakeX, shakeY),
            child: Container(
              color: AppTheme.voidBg,
              child: Stack(
                children: [
                  // Starry sky, ringed planet, ground, craters, rocket, dust & portal
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _StoryScenePainter(
                        sec: sec,
                        rocketX: rocketLandCenterX,
                        rocketY: rocketY,
                        groundSurfaceY: groundSurfaceY,
                        hatchOpen: hatchEase,
                        dust: _dust,
                        portalX: portalX,
                        portalY: portalY,
                        portalAppear: portalAppear,
                        portalExpand: portalExpand,
                        isMobile: isMobile,
                      ),
                    ),
                  ),

                  // Existing 3D Astronaut model reused from astronaut_3d_model.dart
                  if (showAstronaut && astroOpacity > 0.01)
                    Positioned(
                      left: astroX - astroBoxSize / 2,
                      top: astroY - astroBoxSize / 2,
                      width: astroBoxSize,
                      height: astroBoxSize,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: astroOpacity,
                          child: Astronaut3DView(
                            armSwing: armSwing,
                            legSwing: legSwing,
                            headYaw: headYaw,
                            rotX: 0.06,
                            rotY: rotY,
                            rotZ: 0.0,
                            offset: vm.Vector3.zero(),
                            scale: astroScale,
                            showFlame: false,
                          ),
                        ),
                      ),
                    ),

                  // Bottom Dialogue Box with Typewriter + Progress Bar
                  Positioned(
                    bottom: isMobile ? 22 : 34,
                    left: 18,
                    right: 18,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 660),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 16 : 22,
                            vertical: isMobile ? 14 : 16,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.cardSurface.withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: dialogueInfo.color.withValues(alpha: 0.6),
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: dialogueInfo.color.withValues(
                                  alpha: 0.22,
                                ),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    dialogueInfo.speaker,
                                    style: AppTheme.mono(
                                      size: 10.5,
                                      color: dialogueInfo.color,
                                      weight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  Text(
                                    '${sec.toStringAsFixed(1)}s / 18.0s',
                                    style: AppTheme.mono(
                                      size: 10.5,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: isMobile ? 52 : 56,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    dialogueInfo.typedText,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.heading(
                                      size: isMobile ? 15.5 : 18.5,
                                      color: AppTheme.textPrimary,
                                    ).copyWith(height: 1.3),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: t.clamp(0.0, 1.0),
                                  minHeight: 4,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    dialogueInfo.color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Top-Right SKIP Button
                  Positioned(
                    top: 22,
                    right: 22,
                    child: SafeArea(
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: _skip,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.cardSurface.withValues(
                                alpha: 0.88,
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppTheme.cardBorder),
                            ),
                            child: Text(
                              'SKIP >>',
                              style: AppTheme.mono(
                                size: 11.5,
                                color: AppTheme.textPrimary,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  _DialogueState _dialogueForTime(double sec) {
    if (sec < 4.5) {
      return _DialogueState(
        speaker: 'SHIP TELEMETRY',
        typedText: _typewriter(
          'Approaching uncharted planet... engaging landing thrusters.',
          sec / 1.8,
        ),
        color: AppTheme.cyan,
      );
    }
    if (sec < 6.8) {
      return _DialogueState(
        speaker: 'LANDING GEAR',
        typedText: _typewriter(
          'Touchdown confirmed! Dust settling on the surface.',
          (sec - 4.5) / 1.0,
        ),
        color: AppTheme.amber,
      );
    }
    if (sec < 9.5) {
      return _DialogueState(
        speaker: 'AIRLOCK HATCH',
        typedText: _typewriter(
          'Hatch open... stepping out onto the surface.',
          (sec - 6.8) / 1.2,
        ),
        color: AppTheme.indigo,
      );
    }
    if (sec < 12.5) {
      return _DialogueState(
        speaker: 'ASTRONAUT',
        typedText: _typewriter('Where am I...?', (sec - 9.5) / 0.9),
        color: AppTheme.cyan,
      );
    }
    if (sec < 15.0) {
      return _DialogueState(
        speaker: 'ASTRONAUT',
        typedText: _typewriter('What is that?', (sec - 12.5) / 0.7),
        color: AppTheme.magenta,
      );
    }
    return _DialogueState(
      speaker: 'PORTAL DETECTED',
      typedText: _typewriter(
        'Entering Deepak Rathod\'s Orbit...',
        (sec - 15.0) / 1.1,
      ),
      color: AppTheme.emerald,
    );
  }

  String _typewriter(String full, double progress) {
    final p = progress.clamp(0.0, 1.0);
    final count = (full.length * p).round().clamp(0, full.length);
    return full.substring(0, count);
  }
}

class _DialogueState {
  final String speaker;
  final String typedText;
  final Color color;

  const _DialogueState({
    required this.speaker,
    required this.typedText,
    required this.color,
  });
}

class _StoryScenePainter extends CustomPainter {
  final double sec;
  final double rocketX;
  final double rocketY;
  final double groundSurfaceY;
  final double hatchOpen;
  final List<_DustParticle> dust;
  final double portalX;
  final double portalY;
  final double portalAppear;
  final double portalExpand;
  final bool isMobile;

  _StoryScenePainter({
    required this.sec,
    required this.rocketX,
    required this.rocketY,
    required this.groundSurfaceY,
    required this.hatchOpen,
    required this.dust,
    required this.portalX,
    required this.portalY,
    required this.portalAppear,
    required this.portalExpand,
    required this.isMobile,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Dark space sky gradient
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppTheme.voidBg, AppTheme.deepSpace, Color(0xFF0A1228)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, skyPaint);

    // 2. Twinkling stars
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 65; i++) {
      final sx = (((i * 97 + 13) % 1000) / 1000.0) * size.width;
      final sy = (((i * 53 + 29) % 1000) / 1000.0) * (groundSurfaceY * 0.92);
      final twinkle = 0.35 + 0.6 * math.sin(sec * 2.5 + i).abs();
      final r = (i % 3 == 0) ? 2.0 : 1.2;
      starPaint.color = (i % 7 == 0 ? AppTheme.cyan : Colors.white).withValues(
        alpha: twinkle * 0.85,
      );
      canvas.drawCircle(Offset(sx, sy), r, starPaint);
    }

    // 3. Ringed planet in the sky
    _drawRingedPlanet(
      canvas,
      Offset(size.width * 0.78, size.height * 0.22),
      isMobile ? 38.0 : 58.0,
    );

    // 4. Curved planet ground & craters
    _drawCurvedGround(canvas, size);

    // 5. Rocket (with flickering engine flames during 0-5s, landing legs, hatch)
    _drawRocket(canvas);

    // 6. Landing dust clouds (4.5-6.9s)
    if (sec >= 4.5 && sec <= 6.9) {
      _drawDust(canvas);
    }

    // 7. Glowing portal (11.0-14.0s)
    if (portalAppear > 0.01) {
      _drawPortal(canvas, size);
    }
  }

  void _drawRingedPlanet(Canvas canvas, Offset center, double r) {
    // Halo
    canvas.drawCircle(
      center,
      r * 1.9,
      Paint()
        ..shader = RadialGradient(
          colors: [AppTheme.indigo.withValues(alpha: 0.22), Colors.transparent],
        ).createShader(Rect.fromCircle(center: center, radius: r * 1.9)),
    );

    // Planet body
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          radius: 1.1,
          colors: [
            AppTheme.cyan.withValues(alpha: 0.55),
            AppTheme.indigo.withValues(alpha: 0.45),
            const Color(0xFF070B19),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    // Tilted ring
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.32);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 3.0, height: r * 0.62),
      Paint()
        ..color = AppTheme.cyan.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 2.55, height: r * 0.48),
      Paint()
        ..color = AppTheme.magenta.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.restore();
  }

  void _drawCurvedGround(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, groundSurfaceY + 26)
      ..quadraticBezierTo(
        size.width * 0.5,
        groundSurfaceY - 22,
        size.width,
        groundSurfaceY + 26,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final groundPaint = Paint()
      ..shader =
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF17203A), Color(0xFF0A0F20), AppTheme.voidBg],
          ).createShader(
            Rect.fromLTWH(0, groundSurfaceY - 25, size.width, size.height),
          );
    canvas.drawPath(path, groundPaint);

    // Horizon rim glow
    final rimPath = Path()
      ..moveTo(0, groundSurfaceY + 26)
      ..quadraticBezierTo(
        size.width * 0.5,
        groundSurfaceY - 22,
        size.width,
        groundSurfaceY + 26,
      );
    canvas.drawPath(
      rimPath,
      Paint()
        ..color = AppTheme.cyan.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Craters
    _drawCrater(
      canvas,
      Offset(size.width * 0.16, groundSurfaceY + 38),
      isMobile ? 22 : 34,
    );
    _drawCrater(
      canvas,
      Offset(size.width * 0.56, groundSurfaceY + 30),
      isMobile ? 16 : 24,
    );
    _drawCrater(
      canvas,
      Offset(size.width * 0.86, groundSurfaceY + 46),
      isMobile ? 20 : 30,
    );
  }

  void _drawCrater(Canvas canvas, Offset center, double rx) {
    final rect = Rect.fromCenter(
      center: center,
      width: rx * 2,
      height: rx * 0.55,
    );
    canvas.drawOval(rect, Paint()..color = const Color(0xFF070B19));
    canvas.drawOval(
      rect,
      Paint()
        ..color = AppTheme.indigo.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _drawRocket(Canvas canvas) {
    final scale = isMobile ? 0.84 : 1.0;
    canvas.save();
    canvas.translate(rocketX, rocketY);
    canvas.scale(scale);

    // Engine flames (flickering during 0-4.5s, fading out right at 4.5-4.8s)
    if (sec < 4.8) {
      final flameStrength = sec < 4.5
          ? 1.0
          : (1.0 - (sec - 4.5) / 0.3).clamp(0.0, 1.0);
      final flicker = 0.82 + 0.32 * math.sin(sec * 42.0).abs();
      final flameLen = 58.0 * flicker * flameStrength;

      final outerFlame = Path()
        ..moveTo(-14, 42)
        ..quadraticBezierTo(0, 42 + flameLen * 1.25, 14, 42)
        ..close();
      canvas.drawPath(
        outerFlame,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.magenta, AppTheme.amber, Colors.transparent],
          ).createShader(Rect.fromLTWH(-16, 42, 32, flameLen * 1.3)),
      );

      final innerFlame = Path()
        ..moveTo(-8, 42)
        ..quadraticBezierTo(0, 42 + flameLen * 0.85, 8, 42)
        ..close();
      canvas.drawPath(
        innerFlame,
        Paint()..color = AppTheme.cyan.withValues(alpha: 0.9 * flameStrength),
      );
    }

    // Two landing legs
    final legPaint = Paint()
      ..color = AppTheme.textSecondary
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-18, 34), const Offset(-32, 62), legPaint);
    canvas.drawLine(const Offset(18, 34), const Offset(32, 62), legPaint);
    canvas.drawCircle(
      const Offset(-32, 62),
      3.5,
      Paint()..color = AppTheme.cyan,
    );
    canvas.drawCircle(
      const Offset(32, 62),
      3.5,
      Paint()..color = AppTheme.cyan,
    );

    // Two side fins (magenta & cyan accent)
    final leftFin = Path()
      ..moveTo(-22, 12)
      ..lineTo(-40, 38)
      ..lineTo(-20, 36)
      ..close();
    final rightFin = Path()
      ..moveTo(22, 12)
      ..lineTo(40, 38)
      ..lineTo(20, 36)
      ..close();
    canvas.drawPath(leftFin, Paint()..color = AppTheme.magenta);
    canvas.drawPath(rightFin, Paint()..color = AppTheme.magenta);

    // White rocket body with rounded nose
    final bodyPath = Path()
      ..moveTo(-22, 38)
      ..lineTo(-22, -16)
      ..quadraticBezierTo(-22, -56, 0, -68)
      ..quadraticBezierTo(22, -56, 22, -16)
      ..lineTo(22, 38)
      ..close();
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFE2E8F0), Color(0xFFF8FAFC), Color(0xFFCBD5E1)],
        ).createShader(const Rect.fromLTWH(-22, -68, 44, 108)),
    );

    // Cyan nose & belly accent stripes
    canvas.drawRect(
      const Rect.fromLTWH(-22, 26, 44, 7),
      Paint()..color = AppTheme.cyan,
    );
    canvas.drawCircle(
      const Offset(0, -52),
      4.5,
      Paint()..color = AppTheme.cyan,
    );

    // Round window
    canvas.drawCircle(
      const Offset(0, -22),
      11.5,
      Paint()..color = AppTheme.cardSurface,
    );
    canvas.drawCircle(
      const Offset(0, -22),
      8.5,
      Paint()..color = AppTheme.cyan.withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      const Offset(-3, -25),
      2.5,
      Paint()..color = Colors.white.withValues(alpha: 0.8),
    );

    // Hatch on right side of hull (opens when hatchOpen > 0)
    final hatchRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(2, -2, 16, 24),
      const Radius.circular(4),
    );
    canvas.drawRRect(hatchRect, Paint()..color = AppTheme.voidBg);
    canvas.save();
    canvas.translate(18, 10);
    canvas.rotate(-hatchOpen * 1.45);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, -12, 16, 24),
        const Radius.circular(4),
      ),
      Paint()..color = AppTheme.indigo,
    );
    canvas.restore();

    canvas.restore();
  }

  void _drawDust(Canvas canvas) {
    final p = ((sec - 4.5) / 2.4).clamp(0.0, 1.0);
    final groundY = rocketY + (isMobile ? 54.0 : 64.0);
    final dustPaint = Paint()..style = PaintingStyle.fill;

    for (final d in dust) {
      final localP = (p - d.phaseOffset).clamp(0.0, 1.0);
      if (localP <= 0) continue;
      final ease = Curves.easeOut.transform(localP);
      final dx = rocketX + d.dirX * ease * 95.0 * d.speed;
      final dy = groundY + d.dirY * ease * 42.0;
      final alpha = (1.0 - localP) * 0.42;
      dustPaint.color = const Color(0xFF94A3B8).withValues(alpha: alpha);
      canvas.drawCircle(Offset(dx, dy), d.size * (0.6 + ease * 0.9), dustPaint);
    }
  }

  void _drawPortal(Canvas canvas, Size size) {
    final center = Offset(portalX, portalY);
    final maxExpand = math.max(size.width, size.height) * 1.15;
    final baseR = (isMobile ? 46.0 : 60.0) * portalAppear;
    final r = baseR + portalExpand * maxExpand;

    // 1. Bright outer cosmic aura
    canvas.drawCircle(
      center,
      r * 1.85,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppTheme.cyan.withValues(alpha: 0.50),
            AppTheme.indigo.withValues(alpha: 0.28),
            AppTheme.magenta.withValues(alpha: 0.16),
            Colors.transparent,
          ],
          stops: const [0.0, 0.38, 0.70, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r * 1.85)),
    );

    // 2. Blazing luminous portal vortex core (white -> cyan -> indigo -> magenta)
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.96),
            AppTheme.cyan,
            AppTheme.indigo,
            AppTheme.magenta.withValues(alpha: 0.85),
          ],
          stops: const [0.0, 0.36, 0.72, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    // 3. Soft pulsing inner energy rings
    final pulse = 0.85 + 0.15 * math.sin(sec * 5.0);
    canvas.drawCircle(
      center,
      r * 0.62 * pulse,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = Colors.white.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      center,
      r * 0.85,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = AppTheme.cyan.withValues(alpha: 0.6),
    );

    // 4. Three 3D tilted orbital rings with glowing satellites
    final ringSpecs = [
      (
        tilt: sec * 1.1,
        rx: r * 1.38,
        ry: r * 0.44,
        color: AppTheme.cyan,
        phase: sec * 2.4,
      ),
      (
        tilt: 1.05 - sec * 0.8,
        rx: r * 1.24,
        ry: r * 0.38,
        color: AppTheme.magenta,
        phase: -sec * 2.8,
      ),
      (
        tilt: -0.65 + sec * 0.5,
        rx: r * 1.52,
        ry: r * 0.48,
        color: AppTheme.indigo,
        phase: sec * 1.9,
      ),
    ];

    for (final spec in ringSpecs) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(spec.tilt);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: spec.rx * 2,
          height: spec.ry * 2,
        ),
        Paint()
          ..color = spec.color.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      final satPos = Offset(
        math.cos(spec.phase) * spec.rx,
        math.sin(spec.phase) * spec.ry,
      );
      canvas.drawCircle(
        satPos,
        7.0,
        Paint()..color = spec.color.withValues(alpha: 0.38),
      );
      canvas.drawCircle(satPos, 3.5, Paint()..color = Colors.white);
      canvas.restore();
    }

    // 5. Orbiting star-dust particles around the rim
    for (int i = 0; i < 14; i++) {
      final angle = (i / 14) * 2 * math.pi + sec * (i.isEven ? 1.2 : -0.9);
      final dist = r * (0.95 + (i % 3) * 0.18);
      final pt =
          center + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      canvas.drawCircle(
        pt,
        (i % 2 == 0) ? 2.2 : 1.4,
        Paint()
          ..color = (i % 3 == 0 ? AppTheme.magenta : AppTheme.cyan).withValues(
            alpha: 0.8,
          ),
      );
    }

    // 6. Warp speed lines radiating out during portal expansion (12.6-14s)
    if (portalExpand > 0.02) {
      final linePaint = Paint()
        ..color = AppTheme.cyan.withValues(
          alpha: 0.55 * (1.0 - portalExpand * 0.5),
        )
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 24; i++) {
        final angle = (i / 24) * 2 * math.pi + sec * 0.4;
        final inner = r * 0.45;
        final outer = r * (0.95 + (i % 3) * 0.2);
        canvas.drawLine(
          center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
          center + Offset(math.cos(angle) * outer, math.sin(angle) * outer),
          linePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StoryScenePainter oldDelegate) => true;
}
