import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import '../widgets/tilt_3d_card.dart';

/// Interactive 3D Space Flight-Path Trajectory & Mission Briefing Deck.
class JourneySection extends StatefulWidget {
  const JourneySection({super.key});

  @override
  State<JourneySection> createState() => _JourneySectionState();
}

class _JourneySectionState extends State<JourneySection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flightController;
  int _activeIndex = PortfolioData.journey.length - 1;
  double _shipProgress = 1.0; // 0.0 -> 1.0 along the curved trajectory

  @override
  void initState() {
    super.initState();
    _flightController =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..addListener(() {
            final target = _activeIndex / (PortfolioData.journey.length - 1);
            final diff = target - _shipProgress;
            if (diff.abs() > 0.001) {
              setState(() {
                _shipProgress += diff * 0.10;
              });
            } else if (mounted) {
              setState(() {});
            }
          });
    _flightController.repeat();
  }

  @override
  void dispose() {
    _flightController.dispose();
    super.dispose();
  }

  void _selectStep(int index) {
    setState(() {
      _activeIndex = index.clamp(0, PortfolioData.journey.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final width = AppTheme.contentWidth(context);
    final active = PortfolioData.journey[_activeIndex];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 36 : 56),
      child: Center(
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '03 // Space Trajectory',
                title: 'Trajectory & Experience',
                subtitle: 'Tap any planetary station to launch the rocket along the flight path.',
                accentColor: AppTheme.indigo,
              ),
              const SizedBox(height: 20),

              // 1. Interactive 3D Curved Flight-Path Map
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isMobile ? 12 : 18),
                decoration: AppTheme.glassCard(
                  borderColor: active.accentColor.withValues(alpha: 0.45),
                  glowColor: active.accentColor,
                  opacity: 0.65,
                  borderRadius: 20,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: isMobile ? 116 : 132,
                      width: double.infinity,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final mapSize = Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          );
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CustomPaint(
                                size: mapSize,
                                painter: _TrajectoryMapPainter(
                                  milestones: PortfolioData.journey,
                                  activeIndex: _activeIndex,
                                  shipProgress: _shipProgress,
                                  pulse: _flightController.value * 2 * math.pi,
                                ),
                              ),
                              for (
                                int i = 0;
                                i < PortfolioData.journey.length;
                                i++
                              )
                                _buildStationButton(
                                  i,
                                  PortfolioData.journey[i],
                                  mapSize,
                                  isMobile,
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _NavStepButton(
                          label: '← PREV',
                          enabled: _activeIndex > 0,
                          onTap: () => _selectStep(_activeIndex - 1),
                        ),
                        Text(
                          'STATION 0${_activeIndex + 1} OF 0${PortfolioData.journey.length}',
                          style: AppTheme.mono(
                            size: 11,
                            color: active.accentColor,
                            weight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                        _NavStepButton(
                          label: 'NEXT →',
                          enabled:
                              _activeIndex < PortfolioData.journey.length - 1,
                          onTap: () => _selectStep(_activeIndex + 1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 2. Animated 3D Mission Briefing Deck for the Selected Station
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) {
                  return FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.0, 0.05),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  );
                },
                child: Tilt3DCard(
                  key: ValueKey(active.stepNumber),
                  glowColor: active.accentColor,
                  maxTilt: 0.07,
                  padding: EdgeInsets.all(isMobile ? 16 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: active.accentColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: active.accentColor.withValues(
                                  alpha: 0.55,
                                ),
                              ),
                            ),
                            child: Text(
                              'STEP ${active.stepNumber}  •  ${active.badge}',
                              style: AppTheme.mono(
                                size: 10.5,
                                color: active.accentColor,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            active.period,
                            style: AppTheme.mono(
                              size: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          if (active.isCurrent)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.emerald.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppTheme.emerald.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                              child: Text(
                                'ACTIVE ORBIT',
                                style: AppTheme.mono(
                                  size: 9.5,
                                  color: AppTheme.emerald,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        active.title,
                        style: AppTheme.heading(size: isMobile ? 18 : 22),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${active.organization}  —  ${active.location}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: active.accentColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        active.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppTheme.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...active.highlights
                          .take(2)
                          .map(
                            (h) => Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: active.accentColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      h,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textPrimary,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: active.stack.map((tech) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: active.accentColor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: active.accentColor.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                            child: Text(
                              tech,
                              style: AppTheme.mono(
                                size: 11,
                                color: active.accentColor,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStationButton(
    int index,
    JourneyMilestone item,
    Size mapSize,
    bool isMobile,
  ) {
    final t = index / (PortfolioData.journey.length - 1);
    final pos = _TrajectoryMapPainter.pointOnCurve(mapSize, t);
    final selected = _activeIndex == index;

    return Positioned(
      left: pos.dx - (isMobile ? 54 : 84),
      top: pos.dy - 22,
      width: isMobile ? 108 : 168,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => _selectStep(index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: selected ? 44 : 34,
                height: selected ? 44 : 34,
                decoration: BoxDecoration(
                  color: selected
                      ? item.accentColor.withValues(alpha: 0.28)
                      : AppTheme.cardSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: item.accentColor,
                    width: selected ? 2.2 : 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: item.accentColor.withValues(
                        alpha: selected ? 0.65 : 0.2,
                      ),
                      blurRadius: selected ? 20 : 8,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    item.stepNumber,
                    style: AppTheme.mono(
                      size: selected ? 13 : 11,
                      color: selected ? Colors.white : item.accentColor,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.organization,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isMobile ? 10.5 : 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrajectoryMapPainter extends CustomPainter {
  final List<JourneyMilestone> milestones;
  final int activeIndex;
  final double shipProgress;
  final double pulse;

  _TrajectoryMapPainter({
    required this.milestones,
    required this.activeIndex,
    required this.shipProgress,
    required this.pulse,
  });

  static Offset pointOnCurve(Size size, double t) {
    final startX = size.width * 0.14;
    final endX = size.width * 0.86;
    final x = startX + (endX - startX) * t;
    final baseY = size.height * 0.42;
    final arc = math.sin(t * math.pi) * (size.height * 0.22);
    return Offset(x, baseY - arc);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Draw curved space flight path
    final path = Path();
    const steps = 60;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final pt = pointOnCurve(size, t);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..shader = const LinearGradient(
          colors: [AppTheme.emerald, AppTheme.cyan, AppTheme.magenta],
        ).createShader(Offset.zero & size),
    );

    // Launch animated rocket along the trajectory curve toward active station
    final clampedP = shipProgress.clamp(0.0, 1.0);
    final shipPos = pointOnCurve(size, clampedP);
    final targetP = activeIndex / (milestones.length - 1);
    final movingRight = targetP >= clampedP;
    final pAhead = pointOnCurve(size, (clampedP + 0.02).clamp(0.0, 1.0));
    final pBehind = pointOnCurve(size, (clampedP - 0.02).clamp(0.0, 1.0));
    final tangent = movingRight ? (pAhead - pBehind) : (pBehind - pAhead);
    final angle = math.atan2(tangent.dy, tangent.dx);

    canvas.save();
    canvas.translate(shipPos.dx, shipPos.dy);
    canvas.rotate(angle);

    // Flickering rocket thruster flame
    final flameLen = 14.0 + math.sin(pulse * 8.0).abs() * 8.0;
    final flamePath = Path()
      ..moveTo(-10, -3.5)
      ..lineTo(-10 - flameLen, 0)
      ..lineTo(-10, 3.5)
      ..close();
    canvas.drawPath(
      flamePath,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppTheme.cyan, AppTheme.magenta, Colors.transparent],
        ).createShader(Rect.fromLTWH(-10 - flameLen, -4, flameLen, 8)),
    );

    // Side fins
    final finPath = Path()
      ..moveTo(-10, -6)
      ..lineTo(-4, -3)
      ..lineTo(-10, -1)
      ..close();
    canvas.drawPath(finPath, Paint()..color = AppTheme.magenta);
    final finPath2 = Path()
      ..moveTo(-10, 6)
      ..lineTo(-4, 3)
      ..lineTo(-10, 1)
      ..close();
    canvas.drawPath(finPath2, Paint()..color = AppTheme.magenta);

    // White rocket fuselage + pointed nose
    final rocketBody = Path()
      ..moveTo(-10, -4.5)
      ..lineTo(5, -4.5)
      ..quadraticBezierTo(14, 0, 5, 4.5)
      ..lineTo(-10, 4.5)
      ..close();
    canvas.drawPath(rocketBody, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(2, 0), 2.2, Paint()..color = AppTheme.cyan);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TrajectoryMapPainter oldDelegate) => true;
}

class _NavStepButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _NavStepButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.35,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: Text(
              label,
              style: AppTheme.mono(
                size: 11,
                color: AppTheme.textPrimary,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
