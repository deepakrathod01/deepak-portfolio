import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_chip_list.dart';
import '../widgets/section_header.dart';

class _RadarBlip {
  final String title;
  final String subtitle;
  final String detail;
  final IconData icon;
  final Color color;
  final double angle;
  final double radiusFactor;

  const _RadarBlip({
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.icon,
    required this.color,
    required this.angle,
    required this.radiusFactor,
  });
}

/// Interactive Orbital Radar & Life Telemetry Console (replaces static card grids).
class AchievementsSection extends StatefulWidget {
  const AchievementsSection({super.key});

  @override
  State<AchievementsSection> createState() => _AchievementsSectionState();
}

class _AchievementsSectionState extends State<AchievementsSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarController;
  bool _showHobbies = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  List<_RadarBlip> get _blips {
    if (!_showHobbies) {
      final list = PortfolioData.achievements;
      const angles = [-2.3, -0.7, 0.9, 2.4];
      const radii = [0.62, 0.78, 0.54, 0.72];
      return List.generate(list.length, (i) {
        final a = list[i];
        return _RadarBlip(
          title: a.title,
          subtitle: a.subtitle,
          detail: a.detail,
          icon: a.icon,
          color: a.color,
          angle: angles[i % angles.length],
          radiusFactor: radii[i % radii.length],
        );
      });
    } else {
      final list = PortfolioData.hobbies;
      const angles = [-2.1, -0.5, 1.1, 2.5];
      const radii = [0.66, 0.74, 0.58, 0.80];
      return List.generate(list.length, (i) {
        final h = list[i];
        return _RadarBlip(
          title: h.title,
          subtitle: 'OFF-DUTY ORBIT',
          detail: h.tagline,
          icon: h.icon,
          color: h.color,
          angle: angles[i % angles.length],
          radiusFactor: radii[i % radii.length],
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final width = AppTheme.contentWidth(context);
    final blips = _blips;
    final active = blips[_selectedIndex.clamp(0, blips.length - 1)];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 36 : 52),
      child: Center(
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '05 // Education & Life Radar',
                title: 'Credentials & Off-Duty Orbits',
                subtitle: 'Switch between Education/Milestones and Life Hobbies, or tap any radar blip to lock telemetry.',
                accentColor: AppTheme.emerald,
              ),
              const SizedBox(height: 22),

              // Mode Switcher
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _ModeTab(
                    label: 'EDU & MILESTONES',
                    icon: Icons.school_rounded,
                    selected: !_showHobbies,
                    accent: AppTheme.emerald,
                    onTap: () => setState(() {
                      _showHobbies = false;
                      _selectedIndex = 0;
                    }),
                  ),
                  _ModeTab(
                    label: 'LIFE & HOBBIES',
                    icon: Icons.sports_esports_rounded,
                    selected: _showHobbies,
                    accent: AppTheme.amber,
                    onTap: () => setState(() {
                      _showHobbies = true;
                      _selectedIndex = 0;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Interactive Radar + Live Telemetry Console
              Container(
                padding: EdgeInsets.all(isMobile ? 16 : 26),
                decoration: AppTheme.glassCard(
                  borderColor: active.color.withValues(alpha: 0.45),
                  glowColor: active.color,
                  opacity: 0.72,
                  borderRadius: 24,
                ),
                child: Flex(
                  direction: isMobile ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left: Live Sweeping Orbital Radar
                    Expanded(
                      flex: isMobile ? 0 : 5,
                      child: SizedBox(
                        height: isMobile ? 250 : 300,
                        width: double.infinity,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final rSize = Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            );
                            final center = Offset(
                              rSize.width / 2,
                              rSize.height / 2,
                            );
                            final maxR =
                                math.min(rSize.width, rSize.height) * 0.44;

                            return Stack(
                              children: [
                                AnimatedBuilder(
                                  animation: _radarController,
                                  builder: (context, _) {
                                    return CustomPaint(
                                      size: rSize,
                                      painter: _OrbitalRadarPainter(
                                        sweepAngle:
                                            _radarController.value *
                                            2 *
                                            math.pi,
                                        activeColor: active.color,
                                        selectedPos: Offset(
                                          center.dx +
                                              math.cos(active.angle) *
                                                  maxR *
                                                  active.radiusFactor,
                                          center.dy +
                                              math.sin(active.angle) *
                                                  maxR *
                                                  active.radiusFactor,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                // Interactive Blips
                                for (int i = 0; i < blips.length; i++)
                                  _buildRadarBlip(i, blips[i], center, maxR),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(
                      width: isMobile ? 0 : 28,
                      height: isMobile ? 20 : 0,
                    ),
                    // Right: Live Telemetry Readout Console
                    Expanded(
                      flex: isMobile ? 0 : 6,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        child: Column(
                          key: ValueKey('${_showHobbies}_$_selectedIndex'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: active.color.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: active.color.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                  ),
                                  child: Icon(
                                    active.icon,
                                    color: active.color,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'LOCKED SIGNAL // ${active.subtitle.toUpperCase()}',
                                        style: AppTheme.mono(
                                          size: 10.5,
                                          color: active.color,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        active.title,
                                        style: AppTheme.heading(
                                          size: isMobile ? 20 : 25,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.voidBg.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.cardBorder),
                              ),
                              child: Text(
                                active.detail,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  color: AppTheme.textPrimary,
                                  height: 1.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'LOCK TARGET NODE',
                              style: AppTheme.mono(
                                size: 10.5,
                                color: AppTheme.textMuted,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ResponsiveChipList(
                              spacing: 8,
                              runSpacing: 8,
                              children: List.generate(blips.length, (i) {
                                final b = blips[i];
                                final sel = i == _selectedIndex;
                                return MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedIndex = i),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: sel
                                            ? b.color.withValues(alpha: 0.2)
                                            : Colors.white.withValues(
                                                alpha: 0.04,
                                              ),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: sel
                                              ? b.color
                                              : AppTheme.cardBorder,
                                        ),
                                      ),
                                      child: Text(
                                        b.title,
                                        style: AppTheme.mono(
                                          size: 11.5,
                                          color: sel
                                              ? b.color
                                              : AppTheme.textSecondary,
                                          weight: sel
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadarBlip(
    int index,
    _RadarBlip blip,
    Offset center,
    double maxR,
  ) {
    final pos = Offset(
      center.dx + math.cos(blip.angle) * maxR * blip.radiusFactor,
      center.dy + math.sin(blip.angle) * maxR * blip.radiusFactor,
    );
    final selected = _selectedIndex == index;

    return Positioned(
      left: pos.dx - 20,
      top: pos.dy - 20,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => setState(() => _selectedIndex = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: selected
                  ? blip.color.withValues(alpha: 0.28)
                  : AppTheme.cardSurface.withValues(alpha: 0.9),
              shape: BoxShape.circle,
              border: Border.all(
                color: blip.color,
                width: selected ? 2.0 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: blip.color.withValues(alpha: selected ? 0.65 : 0.2),
                  blurRadius: selected ? 18 : 8,
                ),
              ],
            ),
            child: Icon(
              blip.icon,
              size: 18,
              color: selected ? Colors.white : blip.color,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitalRadarPainter extends CustomPainter {
  final double sweepAngle;
  final Color activeColor;
  final Offset selectedPos;

  _OrbitalRadarPainter({
    required this.sweepAngle,
    required this.activeColor,
    required this.selectedPos,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) * 0.44;

    final ringPaint = Paint()
      ..color = AppTheme.cardBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (final factor in [0.33, 0.66, 1.0]) {
      canvas.drawCircle(center, maxR * factor, ringPaint);
    }

    // Crosshairs
    canvas.drawLine(
      Offset(center.dx - maxR, center.dy),
      Offset(center.dx + maxR, center.dy),
      ringPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - maxR),
      Offset(center.dx, center.dy + maxR),
      ringPaint,
    );

    // Sweeping radar beam
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        transform: GradientRotation(sweepAngle),
        colors: [
          Colors.transparent,
          activeColor.withValues(alpha: 0.22),
          activeColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.22, 0.35],
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
    canvas.drawCircle(center, maxR, sweepPaint);

    // Lock-on line from center to selected blip
    canvas.drawLine(
      center,
      selectedPos,
      Paint()
        ..color = activeColor.withValues(alpha: 0.55)
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitalRadarPainter oldDelegate) => true;
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.18)
                : AppTheme.cardSurface.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? accent : AppTheme.cardBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? accent : AppTheme.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTheme.mono(
                  size: 11.5,
                  color: selected ? accent : AppTheme.textSecondary,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
