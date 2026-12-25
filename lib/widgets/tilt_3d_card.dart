import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Spring-interpolated 3D perspective tilt card with Z-lift, sweeping orbital
/// border light, and dynamic cursor spotlight.
class Tilt3DCard extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final double borderRadius;
  final double maxTilt;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const Tilt3DCard({
    super.key,
    required this.child,
    this.glowColor = AppTheme.cyan,
    this.borderRadius = 20,
    this.maxTilt = 0.12,
    this.padding = const EdgeInsets.all(24),
    this.onTap,
  });

  @override
  State<Tilt3DCard> createState() => _Tilt3DCardState();
}

class _Tilt3DCardState extends State<Tilt3DCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweepController;
  Offset _targetNormalized = Offset.zero;
  Offset _currentNormalized = Offset.zero;
  bool _hovered = false;
  bool _pressed = false;
  double _hoverFactor = 0.0;
  double _pressFactor = 0.0;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..addListener(_tickSpring);
    _sweepController.repeat();
  }

  void _tickSpring() {
    // Smooth spring-lerp toward pointer target, hover lift & touch press
    const lerpSpeed = 0.18;
    final dx = _targetNormalized.dx - _currentNormalized.dx;
    final dy = _targetNormalized.dy - _currentNormalized.dy;
    final targetHover = _hovered ? 1.0 : 0.0;
    final dh = targetHover - _hoverFactor;
    final targetPress = _pressed ? 1.0 : 0.0;
    final dp = targetPress - _pressFactor;

    if (dx.abs() > 0.001 ||
        dy.abs() > 0.001 ||
        dh.abs() > 0.005 ||
        dp.abs() > 0.005 ||
        _hovered ||
        _pressed) {
      if (mounted) {
        setState(() {
          _currentNormalized = Offset(
            _currentNormalized.dx + dx * lerpSpeed,
            _currentNormalized.dy + dy * lerpSpeed,
          );
          _hoverFactor += dh * 0.16;
          _pressFactor += dp * 0.24;
        });
      }
    }
  }

  void _updatePointer(Offset localPos, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final nx = ((localPos.dx / size.width) * 2 - 1).clamp(-1.0, 1.0);
    final ny = ((localPos.dy / size.height) * 2 - 1).clamp(-1.0, 1.0);
    _targetNormalized = Offset(nx, ny);
  }

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeFactor = math.max(_hoverFactor, _pressFactor * 0.85);
    final rotX =
        -_currentNormalized.dy * widget.maxTilt * activeFactor +
        _pressFactor * 0.04;
    final rotY = _currentNormalized.dx * widget.maxTilt * activeFactor;
    final scale = 1.0 + 0.026 * _hoverFactor - 0.025 * _pressFactor;
    final liftY = -5.0 * _hoverFactor + 2.0 * _pressFactor;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0016)
      ..translateByDouble(0.0, liftY, 0.0, 1.0)
      ..scaleByDouble(scale, scale, 1.0, 1.0)
      ..rotateX(rotX)
      ..rotateY(rotY);

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onHover: (event) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) {
          _updatePointer(event.localPosition, box.size);
        }
      },
      onExit: (_) => setState(() {
        _hovered = false;
        _targetNormalized = Offset.zero;
      }),
      child: GestureDetector(
        onTapDown: (details) {
          final box = context.findRenderObject() as RenderBox?;
          if (box != null) {
            _updatePointer(details.localPosition, box.size);
          }
          setState(() => _pressed = true);
        },
        onTapUp: (_) => setState(() {
          _pressed = false;
          if (!_hovered) _targetNormalized = Offset.zero;
        }),
        onTapCancel: () => setState(() {
          _pressed = false;
          if (!_hovered) _targetNormalized = Offset.zero;
        }),
        onTap: widget.onTap,
        child: Transform(
          transform: matrix,
          alignment: Alignment.center,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              boxShadow: [
                BoxShadow(
                  color: widget.glowColor.withValues(
                    alpha: 0.08 + 0.24 * _hoverFactor,
                  ),
                  blurRadius: 18 + 22 * _hoverFactor,
                  spreadRadius: -4,
                  offset: Offset(
                    -_currentNormalized.dx * 8 * _hoverFactor,
                    12 + _currentNormalized.dy * 6 * _hoverFactor,
                  ),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.78),
                  blurRadius: 26,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: CustomPaint(
              foregroundPainter: _hoverFactor > 0.02
                  ? _OrbitalBorderPainter(
                      progress: _sweepController.value,
                      color: widget.glowColor,
                      opacity: _hoverFactor,
                      radius: widget.borderRadius,
                    )
                  : null,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardSurface.withValues(
                      alpha: 0.80 + 0.12 * _hoverFactor,
                    ),
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(
                      color: Color.lerp(
                        AppTheme.cardBorder,
                        widget.glowColor.withValues(alpha: 0.7),
                        _hoverFactor,
                      )!,
                      width: 1.2,
                    ),
                  ),
                  child: Stack(
                    children: [
                      if (_hoverFactor > 0.02)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: Alignment(
                                    _currentNormalized.dx,
                                    _currentNormalized.dy,
                                  ),
                                  radius: 1.15,
                                  colors: [
                                    widget.glowColor.withValues(
                                      alpha: 0.18 * _hoverFactor,
                                    ),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Transform.translate(
                        offset: Offset(
                          _currentNormalized.dx * 4 * _hoverFactor,
                          _currentNormalized.dy * 4 * _hoverFactor,
                        ),
                        child: Padding(
                          padding: widget.padding,
                          child: widget.child,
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
    );
  }
}

class _OrbitalBorderPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double opacity;
  final double radius;

  _OrbitalBorderPainter({
    required this.progress,
    required this.color,
    required this.opacity,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..shader = SweepGradient(
        transform: GradientRotation(progress * 2 * math.pi),
        colors: [
          Colors.transparent,
          color.withValues(alpha: 0.9 * opacity),
          Colors.white.withValues(alpha: 0.75 * opacity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.18, 0.25, 0.42],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _OrbitalBorderPainter oldDelegate) => true;
}
