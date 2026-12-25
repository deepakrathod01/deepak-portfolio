import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_chip_list.dart';
import '../widgets/section_header.dart';
import '../widgets/tilt_3d_card.dart';

class SkillGalaxySection extends StatefulWidget {
  const SkillGalaxySection({super.key});

  @override
  State<SkillGalaxySection> createState() => _SkillGalaxySectionState();
}

class _SkillGalaxySectionState extends State<SkillGalaxySection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  Timer? _autoFlowTimer;
  final math.Random _rng = math.Random();

  SkillCategory _selectedCategory = SkillCategory.all;
  SkillNode _activeSkill = PortfolioData.skills.first;

  double _rotX = 0.25;
  double _rotY = 0.0;
  double _targetRotX = 0.25;
  double _targetRotY = 0.0;
  bool _hasTarget = true;
  bool _isDragging = false;

  // Non-repeating shuffled queue of skill names for auto-flow
  List<String> _remainingQueue = [];

  @override
  void initState() {
    super.initState();
    _refillQueue(excludeName: _activeSkill.name);
    _focusSkill(_activeSkill, PortfolioData.skills);

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..addListener(_onFrame);
    _spinController.repeat();

    _startAutoFlowTimer();
  }

  void _startAutoFlowTimer() {
    _autoFlowTimer?.cancel();
    _autoFlowTimer = Timer.periodic(const Duration(milliseconds: 3400), (_) {
      if (!mounted || _isDragging) return;
      final skills = _filteredSkills;
      if (skills.length <= 1) return;

      if (_remainingQueue.isEmpty) {
        _refillQueue(excludeName: _activeSkill.name);
      }
      if (_remainingQueue.isEmpty) return;

      final nextName = _remainingQueue.removeAt(0);
      final nextSkill = skills.firstWhere(
        (s) => s.name == nextName,
        orElse: () => skills.first,
      );
      setState(() {
        _activeSkill = nextSkill;
      });
      _focusSkill(nextSkill, skills);
    });
  }

  void _refillQueue({String? excludeName}) {
    final names = _filteredSkills.map((s) => s.name).toList();
    names.shuffle(_rng);
    if (excludeName != null && names.length > 1 && names.first == excludeName) {
      final first = names.removeAt(0);
      names.add(first);
    }
    _remainingQueue = names;
  }

  void _onFrame() {
    if (!mounted || _isDragging) return;

    if (_hasTarget) {
      // Shortest angular distance so rotation never jumps or restarts
      final dy = math.atan2(
        math.sin(_targetRotY - _rotY),
        math.cos(_targetRotY - _rotY),
      );
      final dx = _targetRotX - _rotX;

      setState(() {
        _rotY += dy * 0.085;
        _rotX += dx * 0.085;
      });
    } else {
      setState(() {
        _rotY += 0.004;
      });
      _selectFrontMostSkill();
    }
  }

  /// Computes exact spherical angles to bring [skill] to front-center (0, 0, +1).
  void _focusSkill(SkillNode skill, List<SkillNode> skills) {
    final index = skills.indexWhere((s) => s.name == skill.name);
    if (index < 0) return;

    final n = skills.length;
    final goldenAngle = math.pi * (3 - math.sqrt(5));
    final y0 = n == 1 ? 0.0 : 1 - (index / (n - 1)) * 2;
    final r0 = math.sqrt((1 - y0 * y0).clamp(0.0, 1.0));
    final theta = goldenAngle * index;
    final x0 = math.cos(theta) * r0;
    final z0 = math.sin(theta) * r0;

    _targetRotY = -math.atan2(x0, z0);
    _targetRotX = math.atan2(y0, math.sqrt(x0 * x0 + z0 * z0));
    _hasTarget = true;
  }

  /// Finds whichever skill is currently closest to the front-center and selects it.
  void _selectFrontMostSkill() {
    final skills = _filteredSkills;
    if (skills.isEmpty) return;

    final n = skills.length;
    final goldenAngle = math.pi * (3 - math.sqrt(5));
    double bestZ = -999;
    SkillNode bestSkill = skills.first;

    for (int i = 0; i < n; i++) {
      final y0 = n == 1 ? 0.0 : 1 - (i / (n - 1)) * 2;
      final r0 = math.sqrt((1 - y0 * y0).clamp(0.0, 1.0));
      final theta = goldenAngle * i;
      final x0 = math.cos(theta) * r0;
      final z0 = math.sin(theta) * r0;

      final z1 = -x0 * math.sin(_rotY) + z0 * math.cos(_rotY);
      final z2 = y0 * math.sin(_rotX) + z1 * math.cos(_rotX);
      if (z2 > bestZ) {
        bestZ = z2;
        bestSkill = skills[i];
      }
    }

    if (bestSkill.name != _activeSkill.name) {
      setState(() => _activeSkill = bestSkill);
    }
  }

  void _onUserSelectSkill(SkillNode skill) {
    final skills = _filteredSkills;
    _remainingQueue.remove(skill.name);
    setState(() {
      _activeSkill = skill;
    });
    _focusSkill(skill, skills);
    _startAutoFlowTimer();
  }

  @override
  void dispose() {
    _autoFlowTimer?.cancel();
    _spinController.dispose();
    super.dispose();
  }

  List<SkillNode> get _filteredSkills {
    if (_selectedCategory == SkillCategory.all) return PortfolioData.skills;
    return PortfolioData.skills
        .where((s) => s.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final width = AppTheme.contentWidth(context);
    final skills = _filteredSkills;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 36 : 52),
      child: Center(
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '02 // Orbital Arsenal',
                title: 'Tech Stack & Skill Orbit',
                subtitle: 'Planets smoothly glide to center one-by-one in random order. Drag to explore or tap any skill to bring it front-and-center.',
                accentColor: AppTheme.cyan,
              ),
              const SizedBox(height: 20),
              // Orbit category filters
              ResponsiveChipList(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _OrbitFilterChip(
                    label: 'All Orbits',
                    selected: _selectedCategory == SkillCategory.all,
                    onTap: () => _selectCategory(SkillCategory.all),
                  ),
                  _OrbitFilterChip(
                    label: 'Mobile (Flutter / RN)',
                    selected: _selectedCategory == SkillCategory.mobile,
                    onTap: () => _selectCategory(SkillCategory.mobile),
                  ),
                  _OrbitFilterChip(
                    label: 'Web Apps (React / Next.js)',
                    selected: _selectedCategory == SkillCategory.web,
                    onTap: () => _selectCategory(SkillCategory.web),
                  ),
                  _OrbitFilterChip(
                    label: 'Databases, Python & AI',
                    selected: _selectedCategory == SkillCategory.backendAi,
                    onTap: () => _selectCategory(SkillCategory.backendAi),
                  ),
                  _OrbitFilterChip(
                    label: 'App Stores & DevOps',
                    selected: _selectedCategory == SkillCategory.tools,
                    onTap: () => _selectCategory(SkillCategory.tools),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              IntrinsicHeight(
                child: Flex(
                  direction: isMobile ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 3D Spherical Skill Galaxy
                    Expanded(
                      flex: isMobile ? 0 : 6,
                      child: GestureDetector(
                        onPanStart: (_) {
                          _isDragging = true;
                          _hasTarget = false;
                        },
                        onPanEnd: (_) {
                          _isDragging = false;
                          _selectFrontMostSkill();
                          _focusSkill(_activeSkill, skills);
                          _startAutoFlowTimer();
                        },
                        onPanCancel: () {
                          _isDragging = false;
                        },
                        onPanUpdate: (details) {
                          setState(() {
                            _rotY += details.delta.dx * 0.011;
                            _rotX = (_rotX + details.delta.dy * 0.011).clamp(
                              -1.3,
                              1.3,
                            );
                          });
                          _selectFrontMostSkill();
                        },
                        child: MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: Container(
                            height: isMobile ? 350 : 440,
                            decoration: AppTheme.glassCard(
                              borderRadius: 24,
                              opacity: 0.45,
                              glowColor: _activeSkill.color,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  return _GalaxySphereView(
                                    size: Size(
                                      constraints.maxWidth,
                                      constraints.maxHeight,
                                    ),
                                    skills: skills,
                                    activeSkill: _activeSkill,
                                    rotX: _rotX,
                                    rotY: _rotY,
                                    onSelectSkill: _onUserSelectSkill,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: isMobile ? 0 : 28,
                      height: isMobile ? 24 : 0,
                    ),
                    // Active Skill Telemetry Inspector
                    Expanded(
                      flex: isMobile ? 0 : 5,
                      child: Tilt3DCard(
                        glowColor: _activeSkill.color,
                        padding: const EdgeInsets.all(26),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _activeSkill.color.withValues(
                                      alpha: 0.16,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _activeSkill.color.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'CENTERED NODE',
                                    style: AppTheme.mono(
                                      size: 11,
                                      color: _activeSkill.color,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(_activeSkill.proficiency * 100).round()}%',
                                  style: AppTheme.mono(
                                    size: 20,
                                    color: _activeSkill.color,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              _activeSkill.name,
                              style: AppTheme.heading(size: 28),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _activeSkill.summary,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppTheme.textSecondary,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: _activeSkill.proficiency,
                                minHeight: 8,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.08,
                                ),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _activeSkill.color,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              'QUICK SWITCH ORBIT',
                              style: AppTheme.mono(
                                size: 11,
                                color: AppTheme.textMuted,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ResponsiveChipList(
                              spacing: 8,
                              runSpacing: 8,
                              children: skills.map((s) {
                                final isSel = s.name == _activeSkill.name;
                                return GestureDetector(
                                  onTap: () => _onUserSelectSkill(s),
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSel
                                            ? s.color.withValues(alpha: 0.2)
                                            : Colors.white.withValues(
                                                alpha: 0.04,
                                              ),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSel
                                              ? s.color
                                              : AppTheme.cardBorder,
                                        ),
                                      ),
                                      child: Text(
                                        s.shortLabel,
                                        style: AppTheme.mono(
                                          size: 12,
                                          color: isSel
                                              ? s.color
                                              : AppTheme.textSecondary,
                                          weight: isSel
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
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
            ],
          ),
        ),
      ),
    );
  }

  void _selectCategory(SkillCategory category) {
    setState(() {
      _selectedCategory = category;
    });
    final matching = _filteredSkills;
    if (matching.isNotEmpty) {
      _refillQueue(excludeName: matching.first.name);
      setState(() => _activeSkill = matching.first);
      _focusSkill(matching.first, matching);
      _startAutoFlowTimer();
    }
  }
}

class _ProjectedSkill {
  final SkillNode skill;
  final Offset pos;
  final double z;
  final double scale;

  _ProjectedSkill({
    required this.skill,
    required this.pos,
    required this.z,
    required this.scale,
  });
}

class _GalaxySphereView extends StatelessWidget {
  final Size size;
  final List<SkillNode> skills;
  final SkillNode activeSkill;
  final double rotX;
  final double rotY;
  final ValueChanged<SkillNode> onSelectSkill;

  const _GalaxySphereView({
    required this.size,
    required this.skills,
    required this.activeSkill,
    required this.rotX,
    required this.rotY,
    required this.onSelectSkill,
  });

  @override
  Widget build(BuildContext context) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.34;
    final n = skills.length;

    final projected = <_ProjectedSkill>[];
    final goldenAngle = math.pi * (3 - math.sqrt(5));

    for (int i = 0; i < n; i++) {
      final y = n == 1 ? 0.0 : 1 - (i / (n - 1)) * 2;
      final r = math.sqrt((1 - y * y).clamp(0.0, 1.0));
      final theta = goldenAngle * i;
      final x = math.cos(theta) * r;
      final z = math.sin(theta) * r;

      // Rotate around Y then X
      final x1 = x * math.cos(rotY) + z * math.sin(rotY);
      final z1 = -x * math.sin(rotY) + z * math.cos(rotY);
      final y2 = y * math.cos(rotX) - z1 * math.sin(rotX);
      final z2 = y * math.sin(rotX) + z1 * math.cos(rotX);

      final depthScale = (0.72 + (z2 + 1) * 0.28).clamp(0.55, 1.32);
      final px = center.dx + x1 * radius;
      final py = center.dy + y2 * radius;

      projected.add(
        _ProjectedSkill(
          skill: skills[i],
          pos: Offset(px, py),
          z: z2,
          scale: depthScale,
        ),
      );
    }

    projected.sort((a, b) => a.z.compareTo(b.z));

    return Stack(
      children: [
        CustomPaint(
          painter: _GalaxyLinesPainter(
            center: center,
            radius: radius,
            nodes: projected,
          ),
          size: size,
        ),
        for (final p in projected)
          Positioned(
            left: p.pos.dx - 46 * p.scale,
            top: p.pos.dy - 18 * p.scale,
            child: GestureDetector(
              onTap: () => onSelectSkill(p.skill),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Opacity(
                  opacity: ((p.z + 1.35) / 2.2).clamp(0.35, 1.0),
                  child: Transform.scale(
                    scale: p.scale,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: p.skill.name == activeSkill.name
                            ? p.skill.color.withValues(alpha: 0.28)
                            : AppTheme.cardSurface.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: p.skill.name == activeSkill.name
                              ? p.skill.color
                              : p.skill.color.withValues(alpha: 0.45),
                          width: p.skill.name == activeSkill.name ? 1.8 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: p.skill.color.withValues(
                              alpha: p.skill.name == activeSkill.name
                                  ? 0.5
                                  : 0.15,
                            ),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: p.skill.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            p.skill.shortLabel,
                            style: AppTheme.mono(
                              size: 12,
                              color: AppTheme.textPrimary,
                              weight: FontWeight.w600,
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
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              'DRAG TO SPIN  •  TAP ANY PLANET TO CENTER',
              style: AppTheme.mono(
                size: 10.5,
                color: AppTheme.textMuted,
                letterSpacing: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GalaxyLinesPainter extends CustomPainter {
  final Offset center;
  final double radius;
  final List<_ProjectedSkill> nodes;

  _GalaxyLinesPainter({
    required this.center,
    required this.radius,
    required this.nodes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final coreGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTheme.cyan.withValues(alpha: 0.26),
          AppTheme.indigo.withValues(alpha: 0.09),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.65));
    canvas.drawCircle(center, radius * 0.65, coreGlow);
    canvas.drawCircle(
      center,
      11,
      Paint()
        ..shader = AppTheme.cyanIndigoGradient.createShader(
          Rect.fromCircle(center: center, radius: 11),
        ),
    );

    final ringPaint = Paint()
      ..color = AppTheme.cyan.withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(center, radius * 1.14, ringPaint);
    canvas.drawCircle(center, radius * 0.72, ringPaint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.35);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 2.25,
        height: radius * 0.65,
      ),
      ringPaint..color = AppTheme.magenta.withValues(alpha: 0.12),
    );
    canvas.restore();

    final linePaint = Paint()..strokeWidth = 0.8;
    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        final dist = (nodes[i].pos - nodes[j].pos).distance;
        if (dist < radius * 0.95) {
          final alpha = (1 - dist / (radius * 0.95)) * 0.18;
          linePaint.color = AppTheme.indigo.withValues(alpha: alpha);
          canvas.drawLine(nodes[i].pos, nodes[j].pos, linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GalaxyLinesPainter oldDelegate) => true;
}

class _OrbitFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OrbitFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.cyan.withValues(alpha: 0.18)
                : AppTheme.cardSurface.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppTheme.cyan : AppTheme.cardBorder,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.mono(
              size: 12,
              color: selected ? AppTheme.cyan : AppTheme.textSecondary,
              weight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
