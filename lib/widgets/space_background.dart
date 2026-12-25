import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _Star3D {
  double x;
  double y;
  double z;
  final double size;
  final Color color;

  _Star3D({
    required this.x,
    required this.y,
    required this.z,
    required this.size,
    required this.color,
  });
}

class _Meteor {
  double x;
  double y;
  double vx;
  double vy;
  double life;
  final Color color;

  _Meteor({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.color,
  });
}

/// Real-space-orbit 3D starfield, rotating planetary rings, shooting meteors,
/// and scroll-driven warp speed engine.
class SpaceBackground extends StatefulWidget {
  final double scrollOffset;
  final Offset pointerNormalized; // -1..1

  const SpaceBackground({
    super.key,
    required this.scrollOffset,
    required this.pointerNormalized,
  });

  @override
  State<SpaceBackground> createState() => _SpaceBackgroundState();
}

class _SpaceBackgroundState extends State<SpaceBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Star3D> _stars;
  final List<_Meteor> _meteors = [];
  final math.Random _rng = math.Random(42);
  double _lastScroll = 0;
  double _scrollVelocity = 0;
  double _orbitAngle = 0;
  int _tickCount = 0;

  @override
  void initState() {
    super.initState();
    _stars = List.generate(180, (_) => _spawnStar(randomZ: true));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(_tick);
    _controller.repeat();
  }

  _Star3D _spawnStar({bool randomZ = false}) {
    final palette = [
      Colors.white,
      AppTheme.cyan,
      AppTheme.indigo,
      AppTheme.magenta.withValues(alpha: 0.85),
    ];
    return _Star3D(
      x: (_rng.nextDouble() - 0.5) * 2.5,
      y: (_rng.nextDouble() - 0.5) * 2.5,
      z: randomZ ? _rng.nextDouble() * 1.45 + 0.1 : 1.55,
      size: _rng.nextDouble() * 1.9 + 0.6,
      color: palette[_rng.nextInt(palette.length)],
    );
  }

  void _tick() {
    _tickCount++;
    _orbitAngle += 0.0028;

    final deltaScroll = (widget.scrollOffset - _lastScroll).abs();
    _lastScroll = widget.scrollOffset;
    _scrollVelocity = (_scrollVelocity * 0.88) + (deltaScroll * 0.0005);

    final speed = 0.0024 + _scrollVelocity.clamp(0.0, 0.05);
    for (final s in _stars) {
      s.z -= speed;
      if (s.z <= 0.05) {
        s.x = (_rng.nextDouble() - 0.5) * 2.5;
        s.y = (_rng.nextDouble() - 0.5) * 2.5;
        s.z = 1.55;
      }
    }

    // Spawn occasional shooting meteors
    if (_tickCount % 160 == 0 && _meteors.length < 2) {
      _meteors.add(
        _Meteor(
          x: _rng.nextDouble() * 0.8 + 0.1,
          y: _rng.nextDouble() * 0.35,
          vx: 0.011 + _rng.nextDouble() * 0.006,
          vy: 0.006 + _rng.nextDouble() * 0.004,
          life: 1.0,
          color: _rng.nextBool() ? AppTheme.cyan : AppTheme.magenta,
        ),
      );
    }
    for (int i = _meteors.length - 1; i >= 0; i--) {
      final m = _meteors[i];
      m.x += m.vx;
      m.y += m.vy;
      m.life -= 0.022;
      if (m.life <= 0) _meteors.removeAt(i);
    }

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _SpacePainter(
          stars: _stars,
          meteors: _meteors,
          pointer: widget.pointerNormalized,
          scrollOffset: widget.scrollOffset,
          warp: _scrollVelocity,
          orbitAngle: _orbitAngle,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _SpacePainter extends CustomPainter {
  final List<_Star3D> stars;
  final List<_Meteor> meteors;
  final Offset pointer;
  final double scrollOffset;
  final double warp;
  final double orbitAngle;

  _SpacePainter({
    required this.stars,
    required this.meteors,
    required this.pointer,
    required this.scrollOffset,
    required this.warp,
    required this.orbitAngle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2 + pointer.dx * 32;
    final cy = size.height / 2 + pointer.dy * 22;

    // Ultra-dark cosmic void radial base
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.0, -0.25),
        radius: 1.25,
        colors: [Color(0xFF060B1A), AppTheme.voidBg],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Subtle deep-space constellation grid
    final gridPaint = Paint()
      ..color = AppTheme.indigo.withValues(alpha: 0.035)
      ..strokeWidth = 0.8;
    const gridStep = 120.0;
    final offsetGridY = (scrollOffset * 0.15) % gridStep;
    for (double x = 0; x < size.width; x += gridStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = -gridStep + offsetGridY; y < size.height; y += gridStep) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Subtle deep-space nebula glows
    final scrollShift = (scrollOffset * 0.07) % 700;
    _drawNebula(
      canvas,
      Offset(
        size.width * 0.16 - pointer.dx * 28,
        size.height * 0.22 - scrollShift * 0.18,
      ),
      size.width * 0.34,
      AppTheme.indigo.withValues(alpha: 0.06),
    );
    _drawNebula(
      canvas,
      Offset(
        size.width * 0.84 + pointer.dx * 32,
        size.height * 0.62 - scrollShift * 0.14,
      ),
      size.width * 0.36,
      AppTheme.cyan.withValues(alpha: 0.055),
    );

    // Distant 3D Ringed Horizon Planet (top-right / parallax)
    _drawHorizonPlanet(
      canvas,
      Offset(
        size.width * 0.84 - pointer.dx * 18,
        size.height * 0.18 - (scrollOffset * 0.05).clamp(0.0, 140.0),
      ),
      math.min(size.width, size.height) * 0.12,
    );

    // Tilted 3D Orbital Trajectory Arcs across space
    _drawSpaceOrbitArc(
      canvas,
      Offset(size.width * 0.5 + pointer.dx * 14, size.height * 0.52),
      size.width * 0.55,
      size.height * 0.19,
      -0.22,
      AppTheme.cyan.withValues(alpha: 0.065),
    );
    _drawSpaceOrbitArc(
      canvas,
      Offset(size.width * 0.48 - pointer.dx * 14, size.height * 0.48),
      size.width * 0.46,
      size.height * 0.15,
      0.34,
      AppTheme.magenta.withValues(alpha: 0.05),
    );

    // 3D star projection
    final starPaint = Paint()..style = PaintingStyle.fill;
    final streakPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final scaleBase = math.max(size.width, size.height) * 0.74;

    for (final s in stars) {
      final invZ = 1.0 / s.z;
      final px = cx + s.x * invZ * scaleBase;
      final py = cy + s.y * invZ * scaleBase;

      if (px < -20 ||
          px > size.width + 20 ||
          py < -20 ||
          py > size.height + 20) {
        continue;
      }

      final alpha = ((1.55 - s.z) / 1.45).clamp(0.15, 0.95);
      final radius = (s.size * invZ * 0.55).clamp(0.7, 3.6);

      if (warp > 0.004) {
        final prevInvZ = 1.0 / (s.z + warp * 1.9);
        final prevX = cx + s.x * prevInvZ * scaleBase;
        final prevY = cy + s.y * prevInvZ * scaleBase;
        streakPaint
          ..color = s.color.withValues(alpha: alpha * 0.7)
          ..strokeWidth = radius * 0.95;
        canvas.drawLine(Offset(prevX, prevY), Offset(px, py), streakPaint);
      }

      starPaint.color = s.color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(px, py), radius, starPaint);
    }

    // Shooting meteors
    for (final m in meteors) {
      final start = Offset(m.x * size.width, m.y * size.height);
      final tail = Offset(
        (m.x - m.vx * 5.5) * size.width,
        (m.y - m.vy * 5.5) * size.height,
      );
      final meteorPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            m.color.withValues(alpha: m.life * 0.9),
            Colors.transparent,
          ],
        ).createShader(Rect.fromPoints(start, tail))
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(start, tail, meteorPaint);
    }
  }

  void _drawHorizonPlanet(Canvas canvas, Offset center, double r) {
    if (r <= 10) return;
    // Outer atmosphere halo
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [AppTheme.indigo.withValues(alpha: 0.14), Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: r * 2.1));
    canvas.drawCircle(center, r * 2.1, halo);

    // Planet eclipse sphere
    final sphere = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.45, -0.45),
        radius: 1.1,
        colors: [
          AppTheme.cyan.withValues(alpha: 0.22),
          const Color(0xFF060A18),
          AppTheme.voidBg,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, sphere);

    // Tilted planetary ring
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.32 + math.sin(orbitAngle * 0.5) * 0.04);
    final ringPaint = Paint()
      ..color = AppTheme.cyan.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 3.1, height: r * 0.62),
      ringPaint,
    );
    canvas.restore();
  }

  void _drawSpaceOrbitArc(
    Canvas canvas,
    Offset center,
    double rx,
    double ry,
    double tilt,
    Color color,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
      paint,
    );
    // Moving orbital satellite dot
    final satX = math.cos(orbitAngle + tilt * 3) * rx;
    final satY = math.sin(orbitAngle + tilt * 3) * ry;
    canvas.drawCircle(
      Offset(satX, satY),
      2.6,
      Paint()..color = color.withValues(alpha: 0.75),
    );
    canvas.restore();
  }

  void _drawNebula(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(colors: [color, Colors.transparent])
          .createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _SpacePainter oldDelegate) => true;
}
