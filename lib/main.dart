import 'package:material_ui/material_ui.dart';

import 'sections/achievements_section.dart';
import 'sections/contact_section.dart';
import 'sections/hero_section.dart';
import 'sections/journey_section.dart';
import 'sections/projects_section.dart';
import 'sections/skill_galaxy_section.dart';
import 'theme/app_theme.dart';
import 'widgets/astronaut_crash_intro.dart';
import 'widgets/black_hole_cutscene.dart';
import 'widgets/nav_hud.dart';
import 'widgets/orbit_restored_cutscene.dart';
import 'widgets/save_orbit_game.dart';
import 'widgets/scroll_3d_reveal.dart';
import 'widgets/space_background.dart';
import 'widgets/tpp_astronaut_overlay.dart';

void main() {
  runApp(const DeepakPortfolioApp());
}

class DeepakPortfolioApp extends StatelessWidget {
  const DeepakPortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deepak Rathod — Flutter & 3D App Portfolio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const PortfolioHomePage(),
    );
  }
}

class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({super.key});

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final ScrollController _scrollController = ScrollController();
  final List<GlobalKey> _sectionKeys = List.generate(6, (_) => GlobalKey());

  double _scrollOffset = 0.0;
  double _scrollProgress = 0.0;
  int _activeIndex = 0;
  Offset _pointerNormalized = Offset.zero;
  bool _showCrashIntro = true;
  bool _tppEnabled = true;
  bool _orbitArrived = false;
  bool _blackHoleActive = false;
  double _orbitCollapse = 0.0;
  double _astronautPull = 0.0;
  double _blackHolePull = 0.0;
  Offset _blackHoleOrigin = const Offset(400, 300);
  bool _gameActive = false;
  bool _restoreActive = false;
  bool _timelineLost = false;
  int _introKey = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final max = pos.maxScrollExtent > 0 ? pos.maxScrollExtent : 1.0;

    int newActive = 0;
    for (int i = 0; i < _sectionKeys.length; i++) {
      final ctx = _sectionKeys[i].currentContext;
      if (ctx != null) {
        final box = ctx.findRenderObject() as RenderBox?;
        if (box != null && box.attached) {
          final dy = box.localToGlobal(Offset.zero).dy;
          if (dy <= 260) {
            newActive = i;
          }
        }
      }
    }

    setState(() {
      _scrollOffset = pos.pixels;
      _scrollProgress = (pos.pixels / max).clamp(0.0, 1.0);
      _activeIndex = newActive;
    });
  }

  void _scrollToSection(int index) {
    if (index < 0 || index >= _sectionKeys.length) return;
    final ctx = _sectionKeys[index].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _onIntroComplete() {
    if (!mounted) return;
    setState(() {
      _showCrashIntro = false;
      _orbitArrived = false;
    });
    // Trigger smooth post-portal arrival animation on the next frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _orbitArrived = true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isMobile = AppTheme.isMobile(context);
    // Keep TPP view active as-is during _blackHoleActive so Astronaut pulls in first, then screen
    final tppActive =
        !isMobile &&
        !_showCrashIntro &&
        _tppEnabled &&
        !_gameActive &&
        !_restoreActive &&
        !_timelineLost;
    final webpageVisible = !_showCrashIntro && _orbitArrived;
    final webpageMatrix = Matrix4.identity();
    if (tppActive) {
      webpageMatrix
        ..setEntry(3, 2, 0.00075)
        ..rotateY(isMobile ? 0.08 : 0.14);
    }
    if (!_showCrashIntro && !_orbitArrived) {
      webpageMatrix.scaleByDouble(0.76, 0.76, 1.0, 1.0);
    }

    return Scaffold(
      backgroundColor: AppTheme.voidBg,
      body: MouseRegion(
        onHover: (event) {
          if (size.width <= 0 || size.height <= 0) return;
          final nx = ((event.position.dx / size.width) * 2 - 1).clamp(
            -1.0,
            1.0,
          );
          final ny = ((event.position.dy / size.height) * 2 - 1).clamp(
            -1.0,
            1.0,
          );
          setState(() => _pointerNormalized = Offset(nx, ny));
        },
        child: Stack(
          children: [
            // Full-screen 3D real space orbit background (fades to pure black when pulled into Black Hole)
            Positioned.fill(
              child: Opacity(
                opacity:
                    (1.0 - ((_blackHolePull - 0.45) / 0.55).clamp(0.0, 1.0)),
                child: SpaceBackground(
                  scrollOffset: _scrollOffset,
                  pointerNormalized: _pointerNormalized,
                ),
              ),
            ),

            // Main scrollable portfolio journey (each section pulls into/out of Black Hole 1-by-1)
            if (!_gameActive && !_timelineLost)
              AnimatedOpacity(
                opacity: _showCrashIntro
                    ? 0.0
                    : (_restoreActive && _blackHolePull >= 0.99
                          ? 0.0
                          : (webpageVisible ? 1.0 : 0.0)),
                duration: Duration(
                  milliseconds: (_blackHoleActive || _restoreActive) ? 80 : 700,
                ),
                curve: Curves.easeOutCubic,
                child: AnimatedPadding(
                  duration: const Duration(milliseconds: 620),
                  curve: Curves.easeOutCubic,
                  padding: tppActive
                      ? EdgeInsets.only(
                          left: isMobile ? 56 : 175,
                          right: isMobile ? 12 : 28,
                          top: isMobile ? 50 : 56,
                          bottom: isMobile ? 92 : 36,
                        )
                      : EdgeInsets.zero,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 680),
                    curve: Curves.easeOutBack,
                    transform: webpageMatrix,
                    transformAlignment: Alignment.centerRight,
                    decoration: tppActive && _blackHolePull < 0.85
                        ? BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppTheme.cyan.withValues(
                                alpha:
                                    0.32 *
                                    (1.0 - _blackHolePull).clamp(0.0, 1.0),
                              ),
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.cyan.withValues(
                                  alpha:
                                      0.12 *
                                      (1.0 - _blackHolePull).clamp(0.0, 1.0),
                                ),
                                blurRadius: 42,
                                spreadRadius: 2,
                              ),
                            ],
                          )
                        : null,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(tppActive ? 24 : 0),
                      child: LayoutBuilder(
                        builder: (context, innerConstraints) {
                          final mq = MediaQuery.of(context);
                          final innerSize = Size(
                            innerConstraints.maxWidth,
                            innerConstraints.maxHeight,
                          );
                          return MediaQuery(
                            data: tppActive ? mq.copyWith(size: innerSize) : mq,
                            child: Stack(
                              children: [
                                SingleChildScrollView(
                                  controller: _scrollController,
                                  physics: const BouncingScrollPhysics(),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: tppActive
                                        ? (isMobile ? 10 : 20)
                                        : 0,
                                  ).copyWith(bottom: isMobile ? 84 : 24),
                                  child: Column(
                                    children: [
                                      _BlackHolePullItem(
                                        index: 0,
                                        total: 6,
                                        pull: _blackHolePull,
                                        origin: _blackHoleOrigin,
                                        child: KeyedSubtree(
                                          key: _sectionKeys[0],
                                          child: HeroSection(
                                            onExploreJourney: () =>
                                                _scrollToSection(2),
                                            onOpenContact: () =>
                                                _scrollToSection(5),
                                            orbitCollapse: _orbitCollapse,
                                            onTriggerBlackHole: (origin) =>
                                                setState(() {
                                                  _blackHoleOrigin = origin;
                                                  _blackHoleActive = true;
                                                  _orbitCollapse = 0.0;
                                                  _astronautPull = 0.0;
                                                  _blackHolePull = 0.0;
                                                }),
                                          ),
                                        ),
                                      ),
                                      _BlackHolePullItem(
                                        index: 1,
                                        total: 6,
                                        pull: _blackHolePull,
                                        origin: _blackHoleOrigin,
                                        child: KeyedSubtree(
                                          key: _sectionKeys[1],
                                          child: Scroll3DReveal(
                                            scrollOffset: _scrollOffset,
                                            child: const SkillGalaxySection(),
                                          ),
                                        ),
                                      ),
                                      _BlackHolePullItem(
                                        index: 2,
                                        total: 6,
                                        pull: _blackHolePull,
                                        origin: _blackHoleOrigin,
                                        child: KeyedSubtree(
                                          key: _sectionKeys[2],
                                          child: Scroll3DReveal(
                                            scrollOffset: _scrollOffset,
                                            child: const JourneySection(),
                                          ),
                                        ),
                                      ),
                                      _BlackHolePullItem(
                                        index: 3,
                                        total: 6,
                                        pull: _blackHolePull,
                                        origin: _blackHoleOrigin,
                                        child: KeyedSubtree(
                                          key: _sectionKeys[3],
                                          child: Scroll3DReveal(
                                            scrollOffset: _scrollOffset,
                                            child: const ProjectsSection(),
                                          ),
                                        ),
                                      ),
                                      _BlackHolePullItem(
                                        index: 4,
                                        total: 6,
                                        pull: _blackHolePull,
                                        origin: _blackHoleOrigin,
                                        child: KeyedSubtree(
                                          key: _sectionKeys[4],
                                          child: Scroll3DReveal(
                                            scrollOffset: _scrollOffset,
                                            child: const AchievementsSection(),
                                          ),
                                        ),
                                      ),
                                      _BlackHolePullItem(
                                        index: 5,
                                        total: 6,
                                        pull: _blackHolePull,
                                        origin: _blackHoleOrigin,
                                        child: KeyedSubtree(
                                          key: _sectionKeys[5],
                                          child: Scroll3DReveal(
                                            scrollOffset: _scrollOffset,
                                            child: const ContactSection(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // AppBar (NavHud) lives INSIDE the webpage view & gets pulled in too
                                if (_blackHolePull < 0.95)
                                  NavHud(
                                    scrollProgress: _scrollProgress,
                                    activeIndex: _activeIndex,
                                    tppEnabled: _tppEnabled,
                                    showTppToggle: !isMobile && !tppActive,
                                    pullProgress: _blackHolePull,
                                    onToggleTpp: () => setState(
                                      () => _tppEnabled = !_tppEnabled,
                                    ),
                                    onReplayIntro: () => setState(() {
                                      _introKey++;
                                      _orbitArrived = false;
                                      _showCrashIntro = true;
                                    }),
                                    onNavigate: _scrollToSection,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

            // FPP (First-Person Perspective) subtle visor corner HUD brackets
            if (!tppActive &&
                !_showCrashIntro &&
                !_blackHoleActive &&
                !_gameActive &&
                !_timelineLost)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _FppVisorHudPainter()),
                ),
              ),

            // When TPP is ON (desktop only), smoothly animate the toggle pill outside
            if (!isMobile &&
                !_gameActive &&
                !_timelineLost &&
                !_blackHoleActive)
              Positioned(
                top: 14,
                right: 22,
                child: SafeArea(
                  child: IgnorePointer(
                    ignoring: !tppActive,
                    child: AnimatedSlide(
                      offset: tppActive ? Offset.zero : const Offset(0, -0.8),
                      duration: const Duration(milliseconds: 360),
                      curve: Curves.easeOutBack,
                      child: AnimatedOpacity(
                        opacity: tppActive ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 280),
                        child: TppTogglePill(
                          tppEnabled: _tppEnabled,
                          onTap: () =>
                              setState(() => _tppEnabled = !_tppEnabled),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Third-Person Perspective (TPP) 3D Astronaut Explorer (stays visible & pulls in first)
            if (!isMobile &&
                !_showCrashIntro &&
                !_gameActive &&
                !_restoreActive &&
                !_timelineLost)
              TppAstronautOverlay(
                scrollOffset: _scrollOffset,
                pointerNormalized: _pointerNormalized,
                activeIndex: _activeIndex,
                visible: _tppEnabled && _orbitArrived,
                pullProgress: _astronautPull,
                pullTarget: _blackHoleOrigin,
              ),

            // Mobile/Tablet App-Style Bottom Dock
            if (isMobile &&
                !_showCrashIntro &&
                !_blackHoleActive &&
                !_gameActive &&
                !_timelineLost)
              MobileAppDock(
                activeIndex: _activeIndex,
                onNavigate: _scrollToSection,
              ),

            // Floating Warp-to-Top 3D Thruster Button
            if (_scrollOffset > 450 &&
                !_showCrashIntro &&
                !_blackHoleActive &&
                !_gameActive &&
                !_timelineLost)
              Positioned(
                right: 22,
                bottom: isMobile ? 96 : 26,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => _scrollToSection(0),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: AppTheme.cyanIndigoGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.cyan.withValues(alpha: 0.45),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.rocket_launch_rounded,
                        color: AppTheme.voidBg,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),

            // 10-second Black Hole Singularity Cutscene (Orbit in -> BH out -> Astro in -> Screen in)
            if (_blackHoleActive)
              Positioned.fill(
                child: BlackHoleCutscene(
                  origin: _blackHoleOrigin,
                  onOrbitCollapse: (p) {
                    if (mounted) setState(() => _orbitCollapse = p);
                  },
                  onAstronautPull: (p) {
                    if (mounted) setState(() => _astronautPull = p);
                  },
                  onScreenPull: (p) {
                    if (mounted) setState(() => _blackHolePull = p);
                  },
                  onComplete: () {
                    if (mounted) {
                      setState(() {
                        _blackHoleActive = false;
                        _orbitCollapse = 0.0;
                        _astronautPull = 0.0;
                        _gameActive = true;
                      });
                    }
                  },
                ),
              ),

            // 3-Lap Astronaut vs Aliens Shooter: Save Deepak's Orbit
            if (_gameActive)
              Positioned.fill(
                child: SaveOrbitGame(
                  onVictory: () {
                    if (mounted) {
                      setState(() {
                        _gameActive = false;
                        _restoreActive = true;
                        _blackHolePull = 1.0;
                      });
                    }
                  },
                  onAbandon: () {
                    if (mounted) {
                      setState(() {
                        _gameActive = false;
                        _blackHolePull = 0.0;
                        _timelineLost = true;
                      });
                    }
                  },
                ),
              ),

            // Victory Conversation, Cheers & 1-by-1 Component Restoration
            if (_restoreActive)
              Positioned.fill(
                child: OrbitRestoredCutscene(
                  origin: _blackHoleOrigin,
                  onRestoreProgress: (restoreP) {
                    if (mounted) {
                      setState(() {
                        _blackHolePull = (1.0 - restoreP).clamp(0.0, 1.0);
                      });
                    }
                  },
                  onComplete: () {
                    if (mounted) {
                      setState(() {
                        _restoreActive = false;
                        _blackHolePull = 0.0;
                        _orbitArrived = true;
                      });
                    }
                  },
                ),
              ),

            // Empty Space "Timeline Lost" state (until browser refresh)
            if (_timelineLost)
              Positioned.fill(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: AppTheme.glassCard(
                          borderColor: const Color(0xFFFF4D6D),
                          glowColor: const Color(0xFFFF4D6D),
                          opacity: 0.78,
                          borderRadius: 22,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'TIMELINE LOST // SECTOR ABANDONED',
                              textAlign: TextAlign.center,
                              style: AppTheme.mono(
                                size: 11,
                                color: const Color(0xFFFF4D6D),
                                weight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Deepak\'s Orbit Has Vanished',
                              textAlign: TextAlign.center,
                              style: AppTheme.heading(size: isMobile ? 22 : 28),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'You chose not to save this timeline. Only empty deep space remains here.\n\nRefresh the page to travel back to the past timeline where you visited Deepak\'s Orbit.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14.5,
                                color: AppTheme.textSecondary,
                                height: 1.65,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Game-style Astronaut Crash Intro Overlay
            if (_showCrashIntro)
              Positioned.fill(
                child: AstronautCrashIntro(
                  key: ValueKey(_introKey),
                  onComplete: _onIntroComplete,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Subtle helmet-visor corner brackets shown in FPP (First-Person) mode.
class _FppVisorHudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.cyan.withValues(alpha: 0.22)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    const len = 22.0;
    const pad = 12.0;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, pad + len)
        ..lineTo(pad, pad)
        ..lineTo(pad + len, pad),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad - len, pad)
        ..lineTo(size.width - pad, pad)
        ..lineTo(size.width - pad, pad + len),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(pad, size.height - pad - len)
        ..lineTo(pad, size.height - pad)
        ..lineTo(pad + len, size.height - pad),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad - len, size.height - pad)
        ..lineTo(size.width - pad, size.height - pad)
        ..lineTo(size.width - pad, size.height - pad - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FppVisorHudPainter oldDelegate) => false;
}

/// Staggers each section's pull into (or emergence out of) the Black Hole [origin].
class _BlackHolePullItem extends StatelessWidget {
  final int index;
  final int total;
  final double pull; // 0 = normal, 1 = fully inside black hole
  final Offset origin;
  final Widget child;

  const _BlackHolePullItem({
    required this.index,
    required this.total,
    required this.pull,
    required this.origin,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (pull <= 0.001) return child;

    // Stagger each section's window so components enter/exit one-by-one
    final stepSpan = 0.55 / total;
    final start = index * stepSpan;
    final end = (start + 0.45).clamp(0.0, 1.0);
    final localP = ((pull - start) / (end - start)).clamp(0.0, 1.0);
    final ease = Curves.easeInOutCubic.transform(localP);

    if (ease <= 0.001) return child;

    final size = MediaQuery.sizeOf(context);
    final center = Offset(size.width / 2, size.height / 2);
    final delta = origin - center;
    final scale = (1.0 - ease * 0.94).clamp(0.04, 1.0);
    final opacity = (1.0 - ease).clamp(0.0, 1.0);

    final matrix = Matrix4.identity()
      ..translateByDouble(delta.dx * ease, delta.dy * ease, 0.0, 1.0)
      ..scaleByDouble(scale, scale, 1.0, 1.0)
      ..rotateZ(ease * 1.4);

    return Opacity(
      opacity: opacity,
      child: Transform(
        transform: matrix,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
