import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import '../theme/app_theme.dart';
import 'astronaut_3d_model.dart';
import 'nav_hud.dart';

/// True Over-the-Shoulder Third-Person Perspective (TPP) Astronaut Explorer
/// with a full-screen volumetric helmet light cone illuminating the webpage.
class TppAstronautOverlay extends StatefulWidget {
  final double scrollOffset;
  final Offset pointerNormalized;
  final int activeIndex;
  final bool visible;
  final double pullProgress; // 0..1 when pulled into Black Hole
  final Offset? pullTarget;

  const TppAstronautOverlay({
    super.key,
    required this.scrollOffset,
    required this.pointerNormalized,
    required this.activeIndex,
    this.visible = true,
    this.pullProgress = 0.0,
    this.pullTarget,
  });

  @override
  State<TppAstronautOverlay> createState() => _TppAstronautOverlayState();
}

class _TppAstronautOverlayState extends State<TppAstronautOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleController;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final sectorLabel = NavHud
        .items[widget.activeIndex.clamp(0, NavHud.items.length - 1)]
        .label
        .toUpperCase();

    final size = MediaQuery.sizeOf(context);
    final pull = widget.pullProgress.clamp(0.0, 1.0);
    final pullEase = Curves.easeInCubic.transform(pull);
    final astroBaseCenter = Offset(
      (isMobile ? 42.0 : 86.0),
      size.height - (isMobile ? 150.0 : 160.0),
    );
    final target =
        widget.pullTarget ?? Offset(size.width * 0.7, size.height * 0.4);
    final pullDelta = (target - astroBaseCenter) * pullEase;

    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: widget.visible ? (1.0 - pullEase).clamp(0.0, 1.0) : 0.0,
          duration: Duration(milliseconds: pull > 0 ? 40 : 420),
          curve: Curves.easeInOut,
          child: Stack(
            children: [
              // Full-screen volumetric helmet light cone (fades as astronaut is pulled)
              if (pull < 0.15)
                Positioned.fill(
                  child: Opacity(
                    opacity: (1.0 - pull / 0.15).clamp(0.0, 1.0),
                    child: CustomPaint(
                      painter: _HelmetBeamPainter(
                        isMobile: isMobile,
                        pointerY: widget.pointerNormalized.dy,
                      ),
                    ),
                  ),
                ),

              // Foreground Astronaut on the bottom-left (pulled into Black Hole first)
              Positioned(
                left: (isMobile ? -14 : -12) + pullDelta.dx,
                bottom: (isMobile ? 74 : 0) - pullDelta.dy,
                child: Transform.scale(
                  scale: (1.0 - pullEase * 0.85).clamp(0.1, 1.0),
                  child: Transform.rotate(
                    angle: pullEase * 4.5,
                    child: AnimatedSlide(
                      offset: widget.visible
                          ? Offset.zero
                          : const Offset(-1.25, 0.15),
                      duration: const Duration(milliseconds: 560),
                      curve: widget.visible
                          ? Curves.easeOutBack
                          : Curves.easeInCubic,
                      child: AnimatedScale(
                        scale: widget.visible ? 1.0 : 0.72,
                        duration: const Duration(milliseconds: 520),
                        curve: Curves.easeOutCubic,
                        child: AnimatedBuilder(
                          animation: _idleController,
                          builder: (context, _) {
                            final t = _idleController.value * 2 * math.pi;
                            final scrollPhase = widget.scrollOffset * 0.014;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: isMobile ? 96 : 172,
                                  height: isMobile ? 128 : 232,
                                  child: Astronaut3DView(
                                    armSwing: math.sin(t + scrollPhase) * 0.22,
                                    legSwing: math.sin(t + scrollPhase) * 0.28,
                                    headYaw: widget.pointerNormalized.dx * 0.35,
                                    rotX:
                                        0.08 -
                                        widget.pointerNormalized.dy * 0.06,
                                    rotY:
                                        math.pi -
                                        0.56 -
                                        widget.pointerNormalized.dx * 0.16,
                                    rotZ: math.sin(t) * 0.025,
                                    offset: vm.Vector3(
                                      0,
                                      math.sin(t * 2) * 0.05,
                                      0,
                                    ),
                                    scale: 1.05,
                                    showFlame: true,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: isMobile ? 14 : 24,
                                    bottom: 12,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.cardSurface.withValues(
                                        alpha: 0.88,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppTheme.cyan.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: AppTheme.emerald,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'TPP WATCHING // $sectorLabel',
                                          style: AppTheme.mono(
                                            size: isMobile ? 9 : 10.5,
                                            color: AppTheme.cyan,
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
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
  }
}

class _HelmetBeamPainter extends CustomPainter {
  final bool isMobile;
  final double pointerY;

  _HelmetBeamPainter({required this.isMobile, required this.pointerY});

  @override
  void paint(Canvas canvas, Size size) {
    // Origin at the astronaut's helmet visor
    final origin = Offset(
      isMobile ? 42.0 : 82.0,
      size.height - (isMobile ? 174.0 : 191.0),
    );

    final leftX = isMobile ? 56.0 : 175.0;
    final rightX = size.width - (isMobile ? 12.0 : 28.0);
    final topY = isMobile ? 50.0 : 56.0;
    final bottomY = size.height - (isMobile ? 92.0 : 36.0);

    // Compute exact 3D-transformed corners matching `webpageMatrix` in main.dart
    final pivot = Offset(rightX, (topY + bottomY) / 2);
    final mat = Matrix4.identity()
      ..setEntry(3, 2, 0.00075)
      ..rotateY(isMobile ? 0.08 : 0.14);

    Offset transformCorner(Offset pt) {
      final rel = pt - pivot;
      final v = vm.Vector4(rel.dx, rel.dy, 0.0, 1.0);
      final out = mat.transform(v);
      final w = out.w == 0 ? 1.0 : out.w;
      return Offset(pivot.dx + out.x / w, pivot.dy + out.y / w);
    }

    // Exact rounded-corner tangent points on the 3D-angled webpage (r = 24)
    final tlLeft = transformCorner(Offset(leftX, topY + 24));
    final tlCorner = transformCorner(Offset(leftX, topY));
    final tlTop = transformCorner(Offset(leftX + 24, topY));
    final tr = transformCorner(Offset(rightX, topY));
    final br = transformCorner(Offset(rightX, bottomY));
    final blBot = transformCorner(Offset(leftX + 24, bottomY));
    final blCorner = transformCorner(Offset(leftX, bottomY));
    final blLeft = transformCorner(Offset(leftX + 6, bottomY - 4));

    // Volumetric projection frustum following the exact rounded corners & top/bottom edges
    final beamPath = Path()
      ..moveTo(origin.dx, origin.dy - (isMobile ? 6 : 10))
      ..lineTo(tlLeft.dx, tlLeft.dy)
      ..quadraticBezierTo(tlCorner.dx, tlCorner.dy, tlTop.dx, tlTop.dy)
      ..lineTo(tr.dx, tr.dy)
      ..lineTo(br.dx, br.dy)
      ..lineTo(blBot.dx, blBot.dy)
      ..quadraticBezierTo(blCorner.dx, blCorner.dy, blLeft.dx, blLeft.dy)
      ..lineTo(origin.dx, origin.dy + (isMobile ? 6 : 10))
      ..close();

    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          AppTheme.cyan.withValues(alpha: 0.24),
          AppTheme.cyan.withValues(alpha: 0.09),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromPoints(origin, br));

    canvas.drawPath(beamPath, beamPaint);

    // Subtle 3D projector ray lines connecting helmet to the left-edge curve tangents
    final rayPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppTheme.cyan.withValues(alpha: 0.38),
          AppTheme.cyan.withValues(alpha: 0.06),
        ],
      ).createShader(Rect.fromPoints(origin, tlLeft))
      ..strokeWidth = 1.2;
    canvas.drawLine(origin, tlLeft, rayPaint);
    canvas.drawLine(origin, blLeft, rayPaint);
  }

  @override
  bool shouldRepaint(covariant _HelmetBeamPainter oldDelegate) =>
      oldDelegate.pointerY != pointerY || oldDelegate.isMobile != isMobile;
}
