import 'package:flutter/material.dart';

import 'sections/achievements_section.dart';
import 'sections/contact_section.dart';
import 'sections/hero_section.dart';
import 'sections/journey_section.dart';
import 'sections/projects_section.dart';
import 'sections/skill_galaxy_section.dart';
import 'theme/app_theme.dart';
import 'widgets/astronaut_crash_intro.dart';
import 'widgets/nav_hud.dart';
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
    final tppActive = !_showCrashIntro && _tppEnabled;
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
            // Full-screen 3D real space orbit background
            Positioned.fill(
              child: SpaceBackground(
                scrollOffset: _scrollOffset,
                pointerNormalized: _pointerNormalized,
              ),
            ),

            // Main scrollable portfolio journey (padded, shorter, 100% visible on the right)
            AnimatedOpacity(
              opacity: _showCrashIntro ? 0.0 : (webpageVisible ? 1.0 : 0.0),
              duration: const Duration(milliseconds: 700),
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
                  decoration: tppActive
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppTheme.cyan.withValues(alpha: 0.32),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.cyan.withValues(alpha: 0.12),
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
                                    KeyedSubtree(
                                      key: _sectionKeys[0],
                                      child: HeroSection(
                                        onExploreJourney: () =>
                                            _scrollToSection(2),
                                        onOpenContact: () =>
                                            _scrollToSection(5),
                                        onReplayIntro: () => setState(() {
                                          _introKey++;
                                          _orbitArrived = false;
                                          _showCrashIntro = true;
                                        }),
                                      ),
                                    ),
                                    KeyedSubtree(
                                      key: _sectionKeys[1],
                                      child: Scroll3DReveal(
                                        scrollOffset: _scrollOffset,
                                        child: const SkillGalaxySection(),
                                      ),
                                    ),
                                    KeyedSubtree(
                                      key: _sectionKeys[2],
                                      child: Scroll3DReveal(
                                        scrollOffset: _scrollOffset,
                                        child: const JourneySection(),
                                      ),
                                    ),
                                    KeyedSubtree(
                                      key: _sectionKeys[3],
                                      child: Scroll3DReveal(
                                        scrollOffset: _scrollOffset,
                                        child: const ProjectsSection(),
                                      ),
                                    ),
                                    KeyedSubtree(
                                      key: _sectionKeys[4],
                                      child: Scroll3DReveal(
                                        scrollOffset: _scrollOffset,
                                        child: const AchievementsSection(),
                                      ),
                                    ),
                                    KeyedSubtree(
                                      key: _sectionKeys[5],
                                      child: Scroll3DReveal(
                                        scrollOffset: _scrollOffset,
                                        child: const ContactSection(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // AppBar (NavHud) lives INSIDE the webpage view
                              NavHud(
                                scrollProgress: _scrollProgress,
                                activeIndex: _activeIndex,
                                tppEnabled: _tppEnabled,
                                showTppToggle: !tppActive,
                                onToggleTpp: () =>
                                    setState(() => _tppEnabled = !_tppEnabled),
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
            if (!tppActive && !_showCrashIntro)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _FppVisorHudPainter()),
                ),
              ),

            // When TPP is ON, smoothly animate the TPP/FPP toggle pill outside (top-right)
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
                        onTap: () => setState(() => _tppEnabled = !_tppEnabled),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Third-Person Perspective (TPP) 3D Astronaut Explorer (smooth fly-in/out)
            if (!_showCrashIntro)
              TppAstronautOverlay(
                scrollOffset: _scrollOffset,
                pointerNormalized: _pointerNormalized,
                activeIndex: _activeIndex,
                visible: _tppEnabled && _orbitArrived,
              ),

            // Mobile/Tablet App-Style Bottom Dock
            if (isMobile && !_showCrashIntro)
              MobileAppDock(
                activeIndex: _activeIndex,
                onNavigate: _scrollToSection,
              ),

            // Floating Warp-to-Top 3D Thruster Button
            if (_scrollOffset > 450 && !_showCrashIntro)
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
