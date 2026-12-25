import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import '../theme/app_theme.dart';
import 'astronaut_3d_model.dart';

class _CheersSpark {
  final double angle;
  final double speed;
  final Color color;
  final double size;

  const _CheersSpark({
    required this.angle,
    required this.speed,
    required this.color,
    required this.size,
  });
}

/// Victory Cutscene after saving Deepak's Orbit:
/// - Manual tap-to-continue conversation (NO auto-skip, NO previous button!)
/// - Step 0: Deepak thanks the Astronaut
/// - Step 1: Astronaut replies
/// - Step 2: Both raise arms & CHEERS! -> User taps "RESTORE ORBIT ->"
/// - Phase 2: Website & components emerge out of the Black Hole onto the screen!
class OrbitRestoredCutscene extends StatefulWidget {
  final Offset origin;
  final ValueChanged<double> onRestoreProgress; // 0..1 (1 = all restored)
  final VoidCallback onComplete;

  const OrbitRestoredCutscene({
    super.key,
    required this.origin,
    required this.onRestoreProgress,
    required this.onComplete,
  });

  @override
  State<OrbitRestoredCutscene> createState() => _OrbitRestoredCutsceneState();
}

class _OrbitRestoredCutsceneState extends State<OrbitRestoredCutscene>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _restoreController;
  late final List<_CheersSpark> _sparks;

  int _step = 0; // 0, 1, 2 (conversation), then _restoring = true
  bool _restoring = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(21);
    _sparks = List.generate(36, (i) {
      final palette = [
        AppTheme.amber,
        AppTheme.cyan,
        AppTheme.emerald,
        AppTheme.magenta,
      ];
      return _CheersSpark(
        angle: (i / 36) * 2 * math.pi + rng.nextDouble() * 0.2,
        speed: 0.4 + rng.nextDouble() * 0.9,
        color: palette[i % palette.length],
        size: 2.5 + rng.nextDouble() * 3.0,
      );
    });

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _restoreController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 3200),
          )
          ..addListener(() {
            widget.onRestoreProgress(_restoreController.value);
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && !_completed) {
              _completed = true;
              widget.onComplete();
            }
          });
  }

  void _nextStep() {
    if (_restoring) return;
    if (_step < 2) {
      setState(() => _step++);
    } else {
      setState(() => _restoring = true);
      _restoreController.forward();
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    _restoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);

    return AnimatedBuilder(
      animation: Listenable.merge([_idleController, _restoreController]),
      builder: (context, _) {
        final t = _idleController.value * 2 * math.pi;
        final restoreP = _restoring ? _restoreController.value : 0.0;
        final isCheers = _step == 2 && !_restoring;

        final (speaker, line, accent, btnLabel) = switch (_step) {
          0 => (
            'COMMANDER DEEPAK',
            'You actually pulled it off... thank you for saving my Orbit!',
            AppTheme.amber,
            'NEXT →',
          ),
          1 => (
            'ASTRONAUT',
            'Couldn\'t have beaten that Alien Overlord without you, Commander!',
            AppTheme.cyan,
            'NEXT →',
          ),
          _ => (
            'DEEPAK & ASTRONAUT',
            'CHEERS TO THE ORBIT! Ready to bring the world back?',
            AppTheme.emerald,
            'RESTORE ORBIT →',
          ),
        };

        final overlayOpacity = restoreP > 0.72
            ? ((1.0 - restoreP) / 0.28).clamp(0.0, 1.0)
            : 1.0;

        return IgnorePointer(
          ignoring: _restoring,
          child: Opacity(
            opacity: overlayOpacity,
            child: Stack(
              children: [
                // Black hole & cheers sparks
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _RestorePortalPainter(
                        origin: widget.origin,
                        t: t,
                        restoreP: restoreP,
                        isCheers: isCheers,
                        sparks: _sparks,
                      ),
                    ),
                  ),
                ),

                // Deepak & Astronaut emerging out of the Black Hole (0..2)
                if (!_restoring)
                  Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.2, end: 1.0),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeOutBack,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: isMobile ? 115 : 155,
                            height: isMobile ? 145 : 190,
                            child: Astronaut3DView(
                              armSwing: isCheers ? -1.4 : math.sin(t) * 0.22,
                              legSwing: 0.1,
                              headYaw: 0.35,
                              rotX: 0.08,
                              rotY: 0.45,
                              rotZ: isCheers ? -0.08 : 0.0,
                              offset: vm.Vector3(0, isCheers ? 0.15 : 0.0, 0),
                              scale: 0.95,
                              showFlame: false,
                            ),
                          ),
                          SizedBox(width: isMobile ? 16 : 36),
                          SizedBox(
                            width: isMobile ? 130 : 175,
                            height: isMobile ? 160 : 210,
                            child: Astronaut3DView(
                              armSwing: isCheers ? 1.4 : math.cos(t) * 0.22,
                              legSwing: -0.1,
                              headYaw: -0.35,
                              rotX: 0.08,
                              rotY: -0.45,
                              rotZ: isCheers ? 0.08 : 0.0,
                              offset: vm.Vector3(0, isCheers ? 0.15 : 0.0, 0),
                              scale: 1.08,
                              showFlame: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Interactive Tap-to-Continue Dialogue Box (No Previous Button!)
                if (!_restoring)
                  Positioned(
                    bottom: 34,
                    left: 20,
                    right: 20,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: GestureDetector(
                          onTap: _nextStep,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.cardSurface.withValues(
                                  alpha: 0.92,
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.7),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.28),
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
                                        speaker,
                                        style: AppTheme.mono(
                                          size: 10.5,
                                          color: accent,
                                          weight: FontWeight.w700,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
                                      Text(
                                        '${_step + 1} / 3',
                                        style: AppTheme.mono(
                                          size: 10.5,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    line,
                                    style: AppTheme.heading(
                                      size: isMobile ? 16 : 19,
                                      color: AppTheme.textPrimary,
                                    ).copyWith(height: 1.3),
                                  ),
                                  const SizedBox(height: 14),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accent,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        btnLabel,
                                        style: AppTheme.mono(
                                          size: 11.5,
                                          color: AppTheme.voidBg,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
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
        );
      },
    );
  }
}

class _RestorePortalPainter extends CustomPainter {
  final Offset origin;
  final double t;
  final double restoreP;
  final bool isCheers;
  final List<_CheersSpark> sparks;

  _RestorePortalPainter({
    required this.origin,
    required this.t,
    required this.restoreP,
    required this.isCheers,
    required this.sparks,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bhScale = (1.0 - restoreP).clamp(0.0, 1.0);
    final bhR = math.min(size.width, size.height) * 0.18 * bhScale;

    if (bhR > 2) {
      // Glowing portal rings pulsing as the website emerges out
      for (int i = 0; i < 3; i++) {
        final ringR = bhR * (1.5 + i * 0.45 + math.sin(t + i) * 0.08);
        canvas.drawCircle(
          origin,
          ringR,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..color = (i.isEven ? AppTheme.emerald : AppTheme.cyan).withValues(
              alpha: 0.45 * bhScale,
            ),
        );
      }

      canvas.drawCircle(
        origin,
        bhR * 2.4,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.black,
              AppTheme.emerald.withValues(alpha: 0.5),
              AppTheme.cyan.withValues(alpha: 0.22),
              Colors.transparent,
            ],
            stops: const [0.22, 0.45, 0.72, 1.0],
          ).createShader(Rect.fromCircle(center: origin, radius: bhR * 2.4)),
      );
      canvas.drawCircle(origin, bhR, Paint()..color = Colors.black);
    }

    if (isCheers) {
      final center = Offset(size.width / 2, size.height / 2);
      final maxR = math.min(size.width, size.height) * 0.42;
      final p = (t / (2 * math.pi));
      for (final s in sparks) {
        final dist = ((p * 1.4 + s.speed * 0.3) % 1.0) * maxR;
        final pos =
            center + Offset(math.cos(s.angle) * dist, math.sin(s.angle) * dist);
        canvas.drawCircle(
          pos,
          s.size,
          Paint()..color = s.color.withValues(alpha: 0.85),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RestorePortalPainter oldDelegate) => true;
}
