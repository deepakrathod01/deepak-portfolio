import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../utils/url_helper.dart';
import '../widgets/tilt_3d_card.dart';

class HeroSection extends StatefulWidget {
  final VoidCallback onExploreJourney;
  final VoidCallback onOpenContact;
  final ValueChanged<Offset>? onTriggerBlackHole;
  final double orbitCollapse; // 0 = normal, 1 = collapsed into black hole

  const HeroSection({
    super.key,
    required this.onExploreJourney,
    required this.onOpenContact,
    this.onTriggerBlackHole,
    this.orbitCollapse = 0.0,
  });

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  int _roleIndex = 0;
  int _charCount = 0;
  bool _deleting = false;
  Timer? _typeTimer;

  final GlobalKey _orbitCoreKey = GlobalKey();
  double _dragRotX = 0.35;
  double _dragRotY = 0.4;
  int _turboStep = 1; // 1x, 2x, 3x, 4x (triggers Black Hole!)
  double _spinPhase = 0.0;
  DateTime _lastTick = DateTime.now();

  static const List<_HeroOrbitItem> _orbitItems = [
    _HeroOrbitItem(
      label: 'Informatia AI',
      badge: 'CURRENT • JUNE 2026–NOW',
      detail: 'Software Developer building Flutter & Python AI products.',
      color: AppTheme.magenta,
      ringIndex: 0,
      phase: 0.2,
    ),
    _HeroOrbitItem(
      label: 'Stew Digital',
      badge: 'EXP • NOV 2025–MAY 2026',
      detail: '6 months shipping production Flutter & React Native apps.',
      color: AppTheme.cyan,
      ringIndex: 0,
      phase: 2.3,
    ),
    _HeroOrbitItem(
      label: 'Viva B.Sc. IT',
      badge: 'EDU • VIVA COLLEGE VIRAR',
      detail: 'Bachelor of Science in Information Technology.',
      color: AppTheme.emerald,
      ringIndex: 1,
      phase: 4.1,
    ),
    _HeroOrbitItem(
      label: 'Flutter & Dart',
      badge: 'CORE STACK • 96%',
      detail: '60fps mobile, web, custom 3D Canvas & state architecture.',
      color: AppTheme.cyan,
      ringIndex: 1,
      phase: 1.1,
    ),
    _HeroOrbitItem(
      label: 'React / Next.js',
      badge: 'WEB STACK • 90%',
      detail: 'Modern full-stack web apps with JavaScript, React & Next.js.',
      color: AppTheme.amber,
      ringIndex: 2,
      phase: 3.4,
    ),
    _HeroOrbitItem(
      label: 'Python & AI',
      badge: 'BACKEND & LLM • 86%',
      detail: 'FastAPI services, automation & AI-integrated workflows.',
      color: AppTheme.indigo,
      ringIndex: 2,
      phase: 5.2,
    ),
  ];

  int _selectedOrbitNode = 0;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..addListener(_onOrbitTick);
    _orbitController.repeat();
    _startTypewriter();
  }

  void _onOrbitTick() {
    final now = DateTime.now();
    final dt = (now.difference(_lastTick).inMicroseconds / 1000000.0).clamp(
      0.0,
      0.05,
    );
    _lastTick = now;

    // Continuous phase accumulation so changing speed never jumps or restarts!
    final speed = switch (_turboStep) {
      1 => 0.32,
      2 => 0.78,
      3 => 1.55,
      _ => 2.60,
    };
    _spinPhase += dt * speed;
  }

  void _cycleTurbo() {
    if (_turboStep < 3) {
      setState(() => _turboStep++);
    } else if (_turboStep == 3) {
      setState(() => _turboStep = 4);
      final box =
          _orbitCoreKey.currentContext?.findRenderObject() as RenderBox?;
      final origin = box != null
          ? box.localToGlobal(Offset(box.size.width / 2, box.size.height / 2))
          : const Offset(400, 300);
      widget.onTriggerBlackHole?.call(origin);
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => _turboStep = 1);
      });
    } else {
      setState(() => _turboStep = 1);
    }
  }

  void _startTypewriter() {
    _typeTimer = Timer.periodic(const Duration(milliseconds: 55), (timer) {
      if (!mounted) return;
      final current = PortfolioData.heroRoles[_roleIndex];
      setState(() {
        if (!_deleting) {
          if (_charCount < current.length) {
            _charCount++;
          } else {
            Future.delayed(const Duration(milliseconds: 1400), () {
              if (mounted) _deleting = true;
            });
          }
        } else {
          if (_charCount > 0) {
            _charCount--;
          } else {
            _deleting = false;
            _roleIndex = (_roleIndex + 1) % PortfolioData.heroRoles.length;
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final width = AppTheme.contentWidth(context);
    final currentRole = PortfolioData.heroRoles[_roleIndex];
    final visibleRole = currentRole.substring(
      0,
      _charCount.clamp(0, currentRole.length),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: isMobile ? 104 : 128,
        bottom: isMobile ? 56 : 84,
      ),
      child: Center(
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flex(
                direction: isMobile ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: isMobile
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left: Identity, typewriter role, CTA
                  Expanded(
                    flex: isMobile ? 0 : 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _LocationStatusPill(),
                        const SizedBox(height: 18),
                        // RPG Mission HUD Bar
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.cyan.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.cyan.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            'MISSION 01 // COMMANDER PROFILE  •  CLASS: FLUTTER ARCHITECT',
                            style: AppTheme.mono(
                              size: 11,
                              color: AppTheme.cyan,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Hi, I\'m',
                          style: AppTheme.mono(
                            size: isMobile ? 14 : 16,
                            color: AppTheme.cyan,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              AppTheme.heroGradient.createShader(bounds),
                          child: Text(
                            PortfolioData.fullName,
                            style: AppTheme.heading(
                              size: isMobile ? 42 : 66,
                              color: Colors.white,
                              letterSpacing: -1.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: isMobile ? 34 : 42,
                          child: Row(
                            children: [
                              Text(
                                '> ',
                                style: AppTheme.mono(
                                  size: isMobile ? 16 : 21,
                                  color: AppTheme.magenta,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  visibleRole,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.mono(
                                    size: isMobile ? 16 : 21,
                                    color: AppTheme.textPrimary,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              _BlinkingCursor(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 580),
                          child: Text(
                            PortfolioData.bio,
                            style: TextStyle(
                              fontSize: isMobile ? 15.5 : 17,
                              color: AppTheme.textSecondary,
                              height: 1.7,
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        Wrap(
                          spacing: 14,
                          runSpacing: 12,
                          children: [
                            _GlowPrimaryButton(
                              label: 'Launch Journey',
                              icon: Icons.rocket_launch_rounded,
                              onTap: widget.onExploreJourney,
                            ),
                            _GlassActionButton(
                              label: 'Resume',
                              icon: Icons.description_rounded,
                              onTap: () => openExternalUrl(
                                context,
                                PortfolioData.resumeUrl,
                              ),
                            ),
                            _GlassActionButton(
                              label: 'GitHub',
                              icon: Icons.code_rounded,
                              onTap: () => openExternalUrl(
                                context,
                                PortfolioData.githubUrl,
                              ),
                            ),
                            _GlassActionButton(
                              label: 'Hire Me',
                              icon: Icons.terminal_rounded,
                              accent: AppTheme.magenta,
                              onTap: widget.onOpenContact,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isMobile) const SizedBox(height: 44),
                  // Right: Interactive 3D Gyroscope / Icosahedron Canvas
                  Expanded(
                    flex: isMobile ? 0 : 5,
                    child: Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onPanUpdate: (details) {
                              setState(() {
                                _dragRotY += details.delta.dx * 0.012;
                                _dragRotX += details.delta.dy * 0.012;
                              });
                            },
                            child: MouseRegion(
                              cursor: SystemMouseCursors.grab,
                              child: SizedBox(
                                key: _orbitCoreKey,
                                width: isMobile ? 280 : 380,
                                height: isMobile ? 280 : 380,
                                child: AnimatedBuilder(
                                  animation: _orbitController,
                                  builder: (context, _) {
                                    final t = _spinPhase;
                                    final boxSize = isMobile ? 280.0 : 380.0;
                                    final center = Offset(
                                      boxSize / 2,
                                      boxSize / 2,
                                    );
                                    final radius = boxSize * 0.27;
                                    final rx = _dragRotX + math.sin(t) * 0.3;
                                    final ry = _dragRotY + t;
                                    final rz = t * 0.4;
                                    final collapse = widget.orbitCollapse.clamp(
                                      0.0,
                                      1.0,
                                    );
                                    final orbitScale = (1.0 - collapse).clamp(
                                      0.0,
                                      1.0,
                                    );

                                    return Opacity(
                                      opacity: orbitScale,
                                      child: Transform.scale(
                                        scale: orbitScale,
                                        child: Transform.rotate(
                                          angle: collapse * 4.0,
                                          child: Stack(
                                            clipBehavior: Clip.none,
                                            children: [
                                              CustomPaint(
                                                size: Size(boxSize, boxSize),
                                                painter: _Hero3DGyroPainter(
                                                  rotX: rx,
                                                  rotY: ry,
                                                  rotZ: rz,
                                                ),
                                              ),
                                              for (
                                                int i = 0;
                                                i < _orbitItems.length;
                                                i++
                                              )
                                                _buildOrbitNode(
                                                  i,
                                                  _orbitItems[i],
                                                  center,
                                                  radius,
                                                  rx,
                                                  ry,
                                                  t,
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Live Selected Orbit Node Inspector
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 370),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: Container(
                                key: ValueKey(_selectedOrbitNode),
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.cardSurface.withValues(
                                    alpha: 0.84,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _orbitItems[_selectedOrbitNode].color
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _orbitItems[_selectedOrbitNode].badge,
                                      style: AppTheme.mono(
                                        size: 10,
                                        color: _orbitItems[_selectedOrbitNode]
                                            .color,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      _orbitItems[_selectedOrbitNode].label,
                                      style: AppTheme.heading(size: 16),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _orbitItems[_selectedOrbitNode].detail,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            alignment: WrapAlignment.center,
                            children: [
                              Text(
                                'DRAG ORBIT  •  TAP NODES',
                                style: AppTheme.mono(
                                  size: 10.5,
                                  color: AppTheme.textMuted,
                                  letterSpacing: 1.3,
                                ),
                              ),
                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: _cycleTurbo,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _turboStep >= 3
                                          ? AppTheme.magenta.withValues(
                                              alpha: 0.22,
                                            )
                                          : AppTheme.cyan.withValues(
                                              alpha: 0.12,
                                            ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: _turboStep >= 3
                                            ? AppTheme.magenta
                                            : AppTheme.cyan.withValues(
                                                alpha: 0.5,
                                              ),
                                      ),
                                    ),
                                    child: Text(
                                      _turboStep == 4
                                          ? '4x SINGULARITY!'
                                          : 'TURBO ${_turboStep}x',
                                      style: AppTheme.mono(
                                        size: 10,
                                        color: _turboStep >= 3
                                            ? AppTheme.magenta
                                            : AppTheme.cyan,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 52),
              // Quick App Telemetry Stats Row (3D Spring Cards)
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: PortfolioData.heroStats.map((stat) {
                  return SizedBox(
                    width: isMobile ? (width - 16) / 2 : 195,
                    child: Tilt3DCard(
                      glowColor: AppTheme.cyan,
                      borderRadius: 16,
                      maxTilt: 0.14,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stat['value']!,
                            style: AppTheme.heading(
                              size: 24,
                              color: AppTheme.cyan,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stat['label']!,
                            style: AppTheme.mono(
                              size: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 36),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.keyboard_double_arrow_down_rounded,
                      size: 16,
                      color: AppTheme.cyan.withValues(alpha: 0.75),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'SCROLL TO EXPLORE SKILL GALAXY',
                      style: AppTheme.mono(
                        size: 11,
                        color: AppTheme.textMuted,
                        letterSpacing: 1.5,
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

  Widget _buildOrbitNode(
    int index,
    _HeroOrbitItem item,
    Offset center,
    double radius,
    double rx,
    double ry,
    double t,
  ) {
    final ringMult = [1.48, 1.65, 1.30][item.ringIndex];
    final ringRx = [rx + 0.6, rx - 0.9, rx + 1.4][item.ringIndex];
    final ringRy = [ry, ry * 0.7, -ry * 0.8][item.ringIndex];
    final ringR = radius * ringMult;

    final theta = item.phase + t * (item.ringIndex.isEven ? 0.45 : -0.35);
    final x = math.cos(theta) * ringR;
    final y = math.sin(theta) * ringR;

    // 3D rotation matching _Hero3DGyroPainter
    final y1 = y * math.cos(ringRx);
    final z1 = y * math.sin(ringRx);
    final x2 = x * math.cos(ringRy) + z1 * math.sin(ringRy);
    final z2 = -x * math.sin(ringRy) + z1 * math.cos(ringRy);

    final focal = ringR * 3.0;
    final persp = focal / (focal - z2);
    final px = center.dx + x2 * persp;
    final py = center.dy + y1 * persp;
    final selected = _selectedOrbitNode == index;

    return Positioned(
      left: px - 38,
      top: py - 12,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => setState(() => _selectedOrbitNode = index),
          child: Opacity(
            opacity: ((z2 + ringR) / (2 * ringR)).clamp(0.45, 1.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: selected
                    ? item.color.withValues(alpha: 0.28)
                    : AppTheme.cardSurface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected
                      ? item.color
                      : item.color.withValues(alpha: 0.5),
                  width: selected ? 1.5 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: item.color.withValues(alpha: selected ? 0.45 : 0.15),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Text(
                item.label,
                style: AppTheme.mono(
                  size: 9.5,
                  color: selected ? Colors.white : item.color,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroOrbitItem {
  final String label;
  final String badge;
  final String detail;
  final Color color;
  final int ringIndex;
  final double phase;

  const _HeroOrbitItem({
    required this.label,
    required this.badge,
    required this.detail,
    required this.color,
    required this.ringIndex,
    required this.phase,
  });
}

class _LocationStatusPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.emerald.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppTheme.emerald,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.emerald.withValues(alpha: 0.8),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              '${PortfolioData.location}  •  Informatia AI Pvt. Ltd.',
              overflow: TextOverflow.ellipsis,
              style: AppTheme.mono(size: 12, color: AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Container(
        width: 9,
        height: 20,
        margin: const EdgeInsets.only(left: 4),
        color: AppTheme.cyan,
      ),
    );
  }
}

class _GlowPrimaryButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _GlowPrimaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_GlowPrimaryButton> createState() => _GlowPrimaryButtonState();
}

class _GlowPrimaryButtonState extends State<_GlowPrimaryButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            gradient: AppTheme.cyanIndigoGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppTheme.cyan.withValues(alpha: _hovered ? 0.5 : 0.3),
                blurRadius: _hovered ? 26 : 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 18, color: AppTheme.voidBg),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  color: AppTheme.voidBg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _GlassActionButton({
    required this.label,
    required this.icon,
    this.accent = AppTheme.cyan,
    required this.onTap,
  });

  @override
  State<_GlassActionButton> createState() => _GlassActionButtonState();
}

class _GlassActionButtonState extends State<_GlassActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: _hovered
                ? widget.accent.withValues(alpha: 0.14)
                : AppTheme.cardSurface.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered ? widget.accent : AppTheme.cardBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 17, color: widget.accent),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Real-time 3D Icosahedron + Orbital Gyroscope Painter.
class _Hero3DGyroPainter extends CustomPainter {
  final double rotX;
  final double rotY;
  final double rotZ;

  _Hero3DGyroPainter({
    required this.rotX,
    required this.rotY,
    required this.rotZ,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.27;

    // Ambient core glow
    final coreGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTheme.cyan.withValues(alpha: 0.28),
          AppTheme.indigo.withValues(alpha: 0.12),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.9));
    canvas.drawCircle(center, radius * 1.9, coreGlow);

    // Build icosahedron vertices
    final phi = (1 + math.sqrt(5)) / 2;
    final rawVerts = <List<double>>[
      [-1, phi, 0],
      [1, phi, 0],
      [-1, -phi, 0],
      [1, -phi, 0],
      [0, -1, phi],
      [0, 1, phi],
      [0, -1, -phi],
      [0, 1, -phi],
      [phi, 0, -1],
      [phi, 0, 1],
      [-phi, 0, -1],
      [-phi, 0, 1],
    ];

    const edges = <List<int>>[
      [0, 11],
      [0, 5],
      [0, 1],
      [0, 7],
      [0, 10],
      [1, 5],
      [5, 11],
      [11, 10],
      [10, 7],
      [7, 1],
      [3, 9],
      [3, 4],
      [3, 2],
      [3, 6],
      [3, 8],
      [4, 9],
      [9, 8],
      [8, 6],
      [6, 2],
      [2, 4],
      [1, 9],
      [5, 4],
      [11, 2],
      [10, 6],
      [7, 8],
      [9, 5],
      [4, 11],
      [2, 10],
      [6, 7],
      [8, 1],
    ];

    final rotated = rawVerts.map((v) {
      final len = math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
      return _rotate3D(
        v[0] / len * radius,
        v[1] / len * radius,
        v[2] / len * radius,
        rotX,
        rotY,
        rotZ,
      );
    }).toList();

    // Draw 3 tilted orbital rings
    _drawOrbitalRing(
      canvas,
      center,
      radius * 1.48,
      rotX + 0.6,
      rotY,
      AppTheme.cyan,
    );
    _drawOrbitalRing(
      canvas,
      center,
      radius * 1.65,
      rotX - 0.9,
      rotY * 0.7,
      AppTheme.magenta,
    );
    _drawOrbitalRing(
      canvas,
      center,
      radius * 1.3,
      rotX + 1.4,
      -rotY * 0.8,
      AppTheme.indigo,
    );

    // Draw icosahedron edges with depth-based opacity
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final e in edges) {
      final a = rotated[e[0]];
      final b = rotated[e[1]];
      final avgZ = (a[2] + b[2]) / 2;
      final depthAlpha = ((avgZ + radius) / (2 * radius)).clamp(0.18, 0.95);

      edgePaint
        ..color = Color.lerp(
          AppTheme.indigo,
          AppTheme.cyan,
          depthAlpha,
        )!.withValues(alpha: depthAlpha)
        ..strokeWidth = 1.1 + depthAlpha * 1.4;

      canvas.drawLine(
        _project(a, center, radius * 3.2),
        _project(b, center, radius * 3.2),
        edgePaint,
      );
    }

    // Draw glowing vertices
    final nodePaint = Paint()..style = PaintingStyle.fill;
    for (final v in rotated) {
      final depth = ((v[2] + radius) / (2 * radius)).clamp(0.1, 1.0);
      final p = _project(v, center, radius * 3.2);
      nodePaint.color = AppTheme.cyan.withValues(alpha: depth);
      canvas.drawCircle(p, 2.2 + depth * 2.5, nodePaint);
    }

    // Center Flutter diamond core
    final corePaint = Paint()
      ..shader = AppTheme.cyanIndigoGradient.createShader(
        Rect.fromCircle(center: center, radius: 18),
      );
    canvas.drawCircle(center, 10, corePaint);

    // Orbiting mini-astronaut satellite around the 3D core
    final astroX = center.dx + math.cos(rotY * 1.4) * (radius * 1.55);
    final astroY = center.dy + math.sin(rotY * 1.4) * (radius * 0.52);
    canvas.save();
    canvas.translate(astroX, astroY);
    canvas.rotate(math.sin(rotY) * 0.25);
    canvas.drawCircle(
      const Offset(0, -6),
      6,
      Paint()..color = const Color(0xFFF8FAFC),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-2, -9, 7, 5),
        const Radius.circular(2),
      ),
      Paint()..color = AppTheme.cyan,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-5, 0, 10, 11),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.restore();
  }

  void _drawOrbitalRing(
    Canvas canvas,
    Offset center,
    double ringRadius,
    double rx,
    double ry,
    Color color,
  ) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    const segments = 64;
    final path = Path();
    Offset? satellite;

    for (int i = 0; i <= segments; i++) {
      final theta = (i / segments) * 2 * math.pi;
      final x = math.cos(theta) * ringRadius;
      final y = math.sin(theta) * ringRadius;
      final rotated = _rotate3D(x, y, 0, rx, ry, 0);
      final projected = _project(rotated, center, ringRadius * 3.0);
      if (i == 0) {
        path.moveTo(projected.dx, projected.dy);
      } else {
        path.lineTo(projected.dx, projected.dy);
      }
      if (i == 12) satellite = projected;
    }

    canvas.drawPath(path, paint);
    if (satellite != null) {
      canvas.drawCircle(satellite, 4.5, Paint()..color = color);
      canvas.drawCircle(
        satellite,
        9,
        Paint()..color = color.withValues(alpha: 0.25),
      );
    }
  }

  List<double> _rotate3D(
    double x,
    double y,
    double z,
    double rx,
    double ry,
    double rz,
  ) {
    // Rotate X
    final y1 = y * math.cos(rx) - z * math.sin(rx);
    final z1 = y * math.sin(rx) + z * math.cos(rx);
    // Rotate Y
    final x2 = x * math.cos(ry) + z1 * math.sin(ry);
    final z2 = -x * math.sin(ry) + z1 * math.cos(ry);
    // Rotate Z
    final x3 = x2 * math.cos(rz) - y1 * math.sin(rz);
    final y3 = x2 * math.sin(rz) + y1 * math.cos(rz);
    return [x3, y3, z2];
  }

  Offset _project(List<double> v, Offset center, double focal) {
    final scale = focal / (focal - v[2]);
    return Offset(center.dx + v[0] * scale, center.dy + v[1] * scale);
  }

  @override
  bool shouldRepaint(covariant _Hero3DGyroPainter oldDelegate) => true;
}
