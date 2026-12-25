import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import '../theme/app_theme.dart';
import 'astronaut_3d_model.dart';

/// 10-second slow, cinematic Turbo 4x sequence:
/// - 0.0-2.2s: Orbit spins fast at 4x
/// - 2.2-3.6s: Orbit goes IN (collapses) while Black Hole comes OUT at `origin`
/// - 3.4-5.0s: In TPP mode, Astronaut is pulled into the Black Hole first
/// - 4.6-7.0s: Whole webpage / sections are pulled into the Black Hole
/// - 7.0-10.0s: SpaceBackground stays as-is; Astronaut asks "What happened?!" -> "SAVE DEEPAK'S ORBIT!"
class BlackHoleCutscene extends StatefulWidget {
  final Offset origin;
  final ValueChanged<double> onOrbitCollapse;
  final ValueChanged<double> onAstronautPull;
  final ValueChanged<double> onScreenPull;
  final VoidCallback onComplete;

  const BlackHoleCutscene({
    super.key,
    required this.origin,
    required this.onOrbitCollapse,
    required this.onAstronautPull,
    required this.onScreenPull,
    required this.onComplete,
  });

  @override
  State<BlackHoleCutscene> createState() => _BlackHoleCutsceneState();
}

class _BlackHoleCutsceneState extends State<BlackHoleCutscene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 10000),
          )
          ..addListener(() {
            final sec = _controller.value * 10.0;
            final orbitCollapse = sec < 2.2
                ? 0.0
                : ((sec - 2.2) / 1.4).clamp(0.0, 1.0);
            final astroPull = sec < 3.4
                ? 0.0
                : ((sec - 3.4) / 1.6).clamp(0.0, 1.0);
            final screenPull = sec < 4.6
                ? 0.0
                : ((sec - 4.6) / 2.4).clamp(0.0, 1.0);

            widget.onOrbitCollapse(orbitCollapse);
            widget.onAstronautPull(astroPull);
            widget.onScreenPull(screenPull);
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && !_completed) {
              _completed = true;
              widget.onComplete();
            }
          });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final sec = _controller.value * 10.0;
        final bhGrow = sec < 2.2 ? 0.0 : ((sec - 2.2) / 1.6).clamp(0.0, 1.0);
        final insideVoid = sec >= 7.0;

        String line = 'TURBO 4X // ORBIT SPINNING AT MAXIMUM VELOCITY...';
        Color lineColor = AppTheme.cyan;
        if (sec >= 2.2 && sec < 4.6) {
          line = 'ORBIT COLLAPSING — BLACK HOLE EMERGING!';
          lineColor = AppTheme.magenta;
        } else if (sec >= 4.6 && sec < 7.0) {
          line = 'GRAVITY SURGE — EVERYTHING BEING PULLED IN!';
          lineColor = AppTheme.amber;
        } else if (sec >= 7.0 && sec < 8.5) {
          line = '"What happened?! Where did everything go?!"';
          lineColor = AppTheme.cyan;
        } else if (sec >= 8.5) {
          line = 'ALERT: ALIENS INVADED — SAVE DEEPAK\'S ORBIT!';
          lineColor = AppTheme.amber;
        }

        // Keep SpaceBackground visible until insideVoid, then everything turns pure black
        return IgnorePointer(
          child: Container(
            color: insideVoid ? Colors.black : Colors.transparent,
            child: Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _BlackHolePainter(
                        origin: widget.origin,
                        sec: sec,
                        bhGrow: bhGrow,
                        insideVoid: insideVoid,
                      ),
                    ),
                  ),
                ),

                // Astronaut floating in space after everything is pulled in (7.0-10.0s)
                if (insideVoid)
                  Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.25, end: 1.0),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeOutBack,
                      builder: (context, s, child) =>
                          Transform.scale(scale: s, child: child),
                      child: SizedBox(
                        width: isMobile ? 155 : 205,
                        height: isMobile ? 155 : 205,
                        child: Astronaut3DView(
                          armSwing: math.sin(sec * 3.5) * 0.55,
                          legSwing: math.cos(sec * 3.0) * 0.35,
                          headYaw: math.sin(sec * 2.2) * 0.7,
                          rotX: 0.15,
                          rotY: math.sin(sec * 1.4) * 0.5,
                          rotZ: math.sin(sec * 1.8) * 0.18,
                          offset: vm.Vector3.zero(),
                          scale: 0.95,
                          showFlame: false,
                        ),
                      ),
                    ),
                  ),

                // Story Dialogue Banner
                Positioned(
                  bottom: 38,
                  left: 20,
                  right: 20,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.cardSurface.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: lineColor.withValues(alpha: 0.7),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: lineColor.withValues(alpha: 0.3),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              insideVoid
                                  ? 'LOST IN DEEP SPACE'
                                  : 'TURBO 4X // SINGULARITY',
                              style: AppTheme.mono(
                                size: 10.5,
                                color: lineColor,
                                weight: FontWeight.w700,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              line,
                              style: AppTheme.heading(
                                size: isMobile ? 16 : 19,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BlackHolePainter extends CustomPainter {
  final Offset origin;
  final double sec;
  final double bhGrow;
  final bool insideVoid;

  _BlackHolePainter({
    required this.origin,
    required this.sec,
    required this.bhGrow,
    required this.insideVoid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (bhGrow <= 0.01) return;

    final minDim = math.min(size.width, size.height);
    final ease = Curves.easeOutBack.transform(bhGrow);
    final shrink = insideVoid
        ? (1.0 - ((sec - 7.0) / 3.0).clamp(0.0, 0.45))
        : 1.0;
    final r = minDim * 0.14 * ease * shrink;
    if (r <= 2) return;

    // 1. Soft cosmic gravitational accretion aura (blurred, no hard cartoon rings)
    canvas.drawCircle(
      origin,
      r * 2.8,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26)
        ..shader = RadialGradient(
          colors: [
            Colors.black,
            AppTheme.indigo.withValues(alpha: 0.65),
            AppTheme.cyan.withValues(alpha: 0.35),
            AppTheme.magenta.withValues(alpha: 0.18),
            Colors.transparent,
          ],
          stops: const [0.35, 0.50, 0.68, 0.84, 1.0],
        ).createShader(Rect.fromCircle(center: origin, radius: r * 2.8)),
    );

    // 2. Subtle thin swirling accretion streaks
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(-0.22 + sec * 0.4);
    for (int i = 0; i < 2; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: r * (3.2 + i * 0.6),
          height: r * (0.55 + i * 0.15),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
          ..color = (i == 0 ? AppTheme.cyan : AppTheme.magenta).withValues(
            alpha: 0.45,
          ),
      );
    }
    canvas.restore();

    // 3. Pitch-black Event Horizon sphere
    canvas.drawCircle(origin, r, Paint()..color = Colors.black);

    // 4. Razor-sharp glowing Photon Ring hugging the black sphere
    canvas.drawCircle(
      origin,
      r * 1.02,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..shader = SweepGradient(
          transform: GradientRotation(sec * 1.8),
          colors: [
            Colors.white.withValues(alpha: 0.9),
            AppTheme.cyan.withValues(alpha: 0.85),
            AppTheme.magenta.withValues(alpha: 0.7),
            Colors.white.withValues(alpha: 0.9),
          ],
        ).createShader(Rect.fromCircle(center: origin, radius: r * 1.02)),
    );

    // 5. Spiraling dust specks being pulled into the horizon
    if (!insideVoid) {
      for (int i = 0; i < 28; i++) {
        final angle = (i / 28) * 2 * math.pi + sec * 2.2;
        final dist =
            minDim * 0.55 * (1.0 - ((sec * 0.35 + (i % 6) * 0.16) % 1.0));
        final pos =
            origin + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
        canvas.drawCircle(
          pos,
          1.8,
          Paint()
            ..color = (i.isEven ? AppTheme.cyan : AppTheme.magenta).withValues(
              alpha: 0.7,
            ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BlackHolePainter oldDelegate) => true;
}
