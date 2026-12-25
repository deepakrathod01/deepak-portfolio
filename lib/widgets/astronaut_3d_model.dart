import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import '../theme/app_theme.dart';

/// Clean, sculpted 3D-projected Astronaut renderer (no bubbly circles).
/// Automatically switches between front/3-quarter view (for intro) and
/// true rear over-the-shoulder TPP view (for watching the portfolio).
class Astronaut3DView extends StatelessWidget {
  final double armSwing;
  final double legSwing;
  final double headYaw;
  final double rotX;
  final double rotY;
  final double rotZ;
  final vm.Vector3 offset;
  final double scale;
  final bool showFlame;

  const Astronaut3DView({
    super.key,
    this.armSwing = 0,
    this.legSwing = 0,
    this.headYaw = 0,
    this.rotX = 0,
    this.rotY = 0,
    this.rotZ = 0,
    required this.offset,
    this.scale = 1.0,
    this.showFlame = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SculptedAstronautPainter(
        armSwing: armSwing,
        legSwing: legSwing,
        headYaw: headYaw,
        rotX: rotX,
        rotY: rotY,
        rotZ: rotZ,
        offset: offset,
        scale: scale,
        showFlame: showFlame,
      ),
      size: Size.infinite,
    );
  }
}

class _SculptedAstronautPainter extends CustomPainter {
  final double armSwing;
  final double legSwing;
  final double headYaw;
  final double rotX;
  final double rotY;
  final double rotZ;
  final vm.Vector3 offset;
  final double scale;
  final bool showFlame;

  _SculptedAstronautPainter({
    required this.armSwing,
    required this.legSwing,
    required this.headYaw,
    required this.rotX,
    required this.rotY,
    required this.rotZ,
    required this.offset,
    required this.scale,
    required this.showFlame,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final unit = math.min(size.width, size.height) * 0.24 * scale;

    // Normalize rotY into [-pi, pi] to determine front vs rear TPP view
    final normY = math.atan2(math.sin(rotY), math.cos(rotY));
    final isBackView = normY.abs() > math.pi * 0.5;

    final rootMatrix = vm.Matrix4.identity()
      ..translateByDouble(offset.x, offset.y, offset.z, 1.0)
      ..rotateX(rotX)
      ..rotateY(rotY)
      ..rotateZ(rotZ);

    Offset proj(vm.Vector3 v) {
      final w = rootMatrix.transformed3(v);
      const focal = 7.0;
      final p = focal / (focal - w.z).clamp(1.5, 20.0);
      return Offset(center.dx + w.x * unit * p, center.dy - w.y * unit * p);
    }

    double projScale(vm.Vector3 v) {
      final w = rootMatrix.transformed3(v);
      const focal = 7.0;
      return (focal / (focal - w.z).clamp(1.5, 20.0)) * unit;
    }

    const suitLight = Color(0xFFF8FAFC);
    const suitMid = Color(0xFFCBD5E1);
    const suitDark = Color(0xFF64748B);
    const packBody = Color(0xFF1E293B);
    const packTrim = Color(0xFF334155);

    // Limb joint helper
    void drawCapsuleLimb(
      vm.Vector3 top,
      vm.Vector3 mid,
      vm.Vector3 end,
      double widthTop,
      double widthEnd,
      Color mainColor,
      Color cuffColor,
    ) {
      final pTop = proj(top);
      final pMid = proj(mid);
      final pEnd = proj(end);
      final s = projScale(mid);

      // Outer shadow sleeve
      canvas.drawLine(
        pTop,
        pMid,
        Paint()
          ..color = Color.lerp(mainColor, Colors.black, 0.28)!
          ..strokeWidth = widthTop * s
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        pMid,
        pEnd,
        Paint()
          ..color = mainColor
          ..strokeWidth = widthEnd * s
          ..strokeCap = StrokeCap.round,
      );
      // Joint collar
      canvas.drawCircle(
        pMid,
        widthTop * s * 0.42,
        Paint()..color = suitDark,
      );
      // Glove / Boot tip
      canvas.drawCircle(
        pEnd,
        widthEnd * s * 0.54,
        Paint()..color = cuffColor,
      );
    }

    // Compute articulated limb vectors
    final lArmMid = vm.Vector3(-0.62, 0.12 - math.sin(armSwing) * 0.08, math.sin(armSwing) * 0.25);
    final lArmEnd = vm.Vector3(-0.68, -0.22, math.sin(armSwing) * 0.48);
    final rArmMid = vm.Vector3(0.62, 0.12 + math.sin(armSwing) * 0.08, -math.sin(armSwing) * 0.25);
    final rArmEnd = vm.Vector3(0.68, -0.22, -math.sin(armSwing) * 0.48);

    final lLegMid = vm.Vector3(-0.24, -0.68, math.sin(legSwing) * 0.22);
    final lLegEnd = vm.Vector3(-0.26, -1.08, math.sin(legSwing) * 0.42);
    final rLegMid = vm.Vector3(0.24, -0.68, -math.sin(legSwing) * 0.22);
    final rLegEnd = vm.Vector3(0.26, -1.08, -math.sin(legSwing) * 0.42);

    // Draw legs first
    drawCapsuleLimb(
      vm.Vector3(-0.22, -0.32, 0),
      lLegMid,
      lLegEnd,
      0.30,
      0.26,
      suitMid,
      packBody,
    );
    drawCapsuleLimb(
      vm.Vector3(0.22, -0.32, 0),
      rLegMid,
      rLegEnd,
      0.30,
      0.26,
      suitLight,
      packBody,
    );

    // If Front view: draw jetpack behind torso first
    if (!isBackView) {
      _drawJetpack(canvas, proj, projScale, packBody, packTrim);
    }

    // Draw arms behind or beside torso
    drawCapsuleLimb(
      vm.Vector3(-0.50, 0.42, 0),
      lArmMid,
      lArmEnd,
      0.25,
      0.21,
      suitMid,
      suitDark,
    );
    drawCapsuleLimb(
      vm.Vector3(0.50, 0.42, 0),
      rArmMid,
      rArmEnd,
      0.25,
      0.21,
      suitLight,
      suitDark,
    );

    // Sculpted Torso Suit
    final torsoCenter = proj(vm.Vector3(0, 0.08, 0));
    final ts = projScale(vm.Vector3(0, 0.08, 0));
    final torsoRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: torsoCenter,
        width: 0.96 * ts,
        height: 0.96 * ts,
      ),
      topLeft: Radius.circular(0.34 * ts),
      topRight: Radius.circular(0.34 * ts),
      bottomLeft: Radius.circular(0.20 * ts),
      bottomRight: Radius.circular(0.20 * ts),
    );
    canvas.drawRRect(
      torsoRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [suitLight, suitMid, Color(0xFF94A3B8)],
        ).createShader(torsoRect.outerRect),
    );

    // Suit belt & shoulder harness lines
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(torsoCenter.dx, torsoCenter.dy + 0.34 * ts),
          width: 0.88 * ts,
          height: 0.14 * ts,
        ),
        Radius.circular(0.06 * ts),
      ),
      Paint()..color = packBody,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(torsoCenter.dx, torsoCenter.dy + 0.34 * ts),
        width: 0.22 * ts,
        height: 0.10 * ts,
      ),
      Paint()..color = AppTheme.cyan,
    );

    if (!isBackView) {
      // Front chest life-support panel
      final chestRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(torsoCenter.dx, torsoCenter.dy - 0.08 * ts),
          width: 0.44 * ts,
          height: 0.32 * ts,
        ),
        Radius.circular(0.08 * ts),
      );
      canvas.drawRRect(chestRect, Paint()..color = packBody);
      canvas.drawCircle(
        Offset(torsoCenter.dx - 0.10 * ts, torsoCenter.dy - 0.08 * ts),
        0.05 * ts,
        Paint()..color = AppTheme.cyan,
      );
      canvas.drawCircle(
        Offset(torsoCenter.dx + 0.10 * ts, torsoCenter.dy - 0.08 * ts),
        0.05 * ts,
        Paint()..color = AppTheme.magenta,
      );
    } else {
      // Rear TPP view: draw detailed Jetpack ON TOP of torso back
      _drawJetpack(canvas, proj, projScale, packBody, packTrim);
    }

    // Sculpted Helmet + Visor (rotates smoothly with headYaw)
    final headPos = vm.Vector3(0, 0.90, 0);
    final hc = proj(headPos);
    final hs = projScale(headPos);
    final helmetR = 0.46 * hs;

    // Neck ring
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(hc.dx, hc.dy + 0.38 * hs),
          width: 0.56 * hs,
          height: 0.16 * hs,
        ),
        Radius.circular(0.08 * hs),
      ),
      Paint()..color = suitDark,
    );

    // Helmet shell
    canvas.drawCircle(
      hc,
      helmetR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 1.1,
          colors: const [suitLight, suitMid, Color(0xFF64748B)],
        ).createShader(Rect.fromCircle(center: hc, radius: helmetR)),
    );

    if (!isBackView) {
      // Front/3-quarter curved cyan visor
      final visorOffsetX = math.sin(headYaw) * 0.14 * hs;
      final visorRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(hc.dx + visorOffsetX, hc.dy + 0.02 * hs),
          width: 0.62 * hs,
          height: 0.44 * hs,
        ),
        Radius.circular(0.20 * hs),
      );
      canvas.drawRRect(
        visorRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0EA5E9),
              Color(0xFF0369A1),
              Color(0xFF082F49),
            ],
          ).createShader(visorRect.outerRect),
      );
      // Visor specular highlight
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            visorRect.left + 0.08 * hs,
            visorRect.top + 0.06 * hs,
            0.22 * hs,
            0.09 * hs,
          ),
          Radius.circular(0.05 * hs),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.65),
      );
    } else {
      // Rear TPP Helmet detail: comms fin + glowing cyan telemetry strip on back of helmet
      final stripOffsetX = -math.sin(headYaw) * 0.16 * hs;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(hc.dx + stripOffsetX, hc.dy - 0.02 * hs),
            width: 0.34 * hs,
            height: 0.12 * hs,
          ),
          Radius.circular(0.06 * hs),
        ),
        Paint()..color = packBody,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(hc.dx + stripOffsetX, hc.dy - 0.02 * hs),
            width: 0.24 * hs,
            height: 0.045 * hs,
          ),
          Radius.circular(0.03 * hs),
        ),
        Paint()..color = AppTheme.cyan,
      );
    }
  }

  void _drawJetpack(
    Canvas canvas,
    Offset Function(vm.Vector3) proj,
    double Function(vm.Vector3) projScale,
    Color packBody,
    Color packTrim,
  ) {
    final pCenter = proj(vm.Vector3(0, 0.14, -0.44));
    final ps = projScale(vm.Vector3(0, 0.14, -0.44));

    final packRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: pCenter,
        width: 0.72 * ps,
        height: 0.78 * ps,
      ),
      Radius.circular(0.14 * ps),
    );
    canvas.drawRRect(packRect, Paint()..color = packBody);
    canvas.drawRRect(
      packRect,
      Paint()
        ..color = packTrim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Thruster glow bars
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(pCenter.dx, pCenter.dy - 0.14 * ps),
          width: 0.44 * ps,
          height: 0.08 * ps,
        ),
        Radius.circular(0.04 * ps),
      ),
      Paint()..color = AppTheme.cyan.withValues(alpha: 0.85),
    );

    // Twin nozzle ports + flames
    for (final side in [-0.18, 0.18]) {
      final nozzlePos = Offset(pCenter.dx + side * ps, pCenter.dy + 0.42 * ps);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: nozzlePos,
            width: 0.16 * ps,
            height: 0.12 * ps,
          ),
          Radius.circular(0.03 * ps),
        ),
        Paint()..color = packTrim,
      );

      if (showFlame) {
        final flamePath = Path()
          ..moveTo(nozzlePos.dx - 0.07 * ps, nozzlePos.dy + 0.05 * ps)
          ..quadraticBezierTo(
            nozzlePos.dx,
            nozzlePos.dy + 0.42 * ps,
            nozzlePos.dx + 0.07 * ps,
            nozzlePos.dy + 0.05 * ps,
          )
          ..close();
        canvas.drawPath(
          flamePath,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white,
                AppTheme.cyan,
                AppTheme.magenta.withValues(alpha: 0.0),
              ],
            ).createShader(
              Rect.fromLTWH(
                nozzlePos.dx - 0.1 * ps,
                nozzlePos.dy,
                0.2 * ps,
                0.45 * ps,
              ),
            ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SculptedAstronautPainter oldDelegate) => true;
}
