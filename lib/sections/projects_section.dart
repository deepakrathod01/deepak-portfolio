import 'package:material_ui/material_ui.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../utils/url_helper.dart';
import '../widgets/responsive_chip_list.dart';
import '../widgets/section_header.dart';
import '../widgets/tilt_3d_card.dart';

/// Space-themed Orbital Hangar showcasing Deepak's deployed production apps.
class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;
  String _selectedCategory = 'All';
  int _selectedBayIndex = 0;

  static const List<String> _categories = ['All', 'Flutter', 'Web + Python'];

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  List<PortfolioProject> get _filtered {
    if (_selectedCategory == 'All') return PortfolioData.projects;
    return PortfolioData.projects
        .where((p) => p.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final width = AppTheme.contentWidth(context);
    final projects = _filtered;
    final activeIndex = _selectedBayIndex.clamp(
      0,
      (projects.length - 1).clamp(0, 99),
    );
    final activeProject = projects[activeIndex];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 44 : 72),
      child: Center(
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '04 // Orbital Hangar',
                title: 'Launched Missions & Spacecraft',
                subtitle: 'Select a docked mission bay to inspect live app telemetry, architecture, and launch directly.',
                accentColor: AppTheme.magenta,
              ),
              const SizedBox(height: 20),

              // Category Filters
              ResponsiveChipList(
                spacing: 10,
                runSpacing: 10,
                children: _categories.map((cat) {
                  final selected = _selectedCategory == cat;
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _selectedCategory = cat;
                        _selectedBayIndex = 0;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppTheme.magenta.withValues(alpha: 0.18)
                              : AppTheme.cardSurface.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected
                                ? AppTheme.magenta
                                : AppTheme.cardBorder,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: AppTheme.mono(
                            size: 12,
                            color: selected
                                ? AppTheme.magenta
                                : AppTheme.textSecondary,
                            weight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),

              // Hangar Docking Bays Selector
              Wrap(
                spacing: 14,
                runSpacing: 12,
                children: List.generate(projects.length, (i) {
                  final p = projects[i];
                  final selected = i == activeIndex;
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedBayIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? p.accentColor.withValues(alpha: 0.18)
                              : AppTheme.cardSurface.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? p.accentColor
                                : AppTheme.cardBorder,
                            width: selected ? 1.6 : 1.0,
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: p.accentColor.withValues(
                                      alpha: 0.25,
                                    ),
                                    blurRadius: 18,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(p.icon, size: 18, color: p.accentColor),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'BAY 0${i + 1}  •  ${p.category.toUpperCase()}',
                                  style: AppTheme.mono(
                                    size: 10,
                                    color: p.accentColor,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  p.title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? AppTheme.textPrimary
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 22),

              // Main Holographic Mission Hangar Deck
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                switchInCurve: Curves.easeOutCubic,
                child: Tilt3DCard(
                  key: ValueKey(activeProject.id),
                  glowColor: activeProject.accentColor,
                  maxTilt: 0.08,
                  padding: EdgeInsets.all(isMobile ? 20 : 28),
                  child: Flex(
                    direction: isMobile ? Axis.vertical : Axis.horizontal,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left: Animated Holographic Device Viewport
                      Expanded(
                        flex: isMobile ? 0 : 4,
                        child: _HologramDevicePreview(
                          project: activeProject,
                          scanAnimation: _scanController,
                        ),
                      ),
                      SizedBox(
                        width: isMobile ? 0 : 28,
                        height: isMobile ? 22 : 0,
                      ),
                      // Right: Mission Telemetry & Launch Controls
                      Expanded(
                        flex: isMobile ? 0 : 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: activeProject.accentColor.withValues(
                                      alpha: 0.16,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: activeProject.accentColor
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Text(
                                    activeProject.id == 'ione-crm'
                                        ? 'PLAY STORE LIVE'
                                        : 'LIVE WEB MISSION',
                                    style: AppTheme.mono(
                                      size: 10.5,
                                      color: activeProject.accentColor,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  activeProject.category,
                                  style: AppTheme.mono(
                                    size: 11.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              activeProject.title,
                              style: AppTheme.heading(size: isMobile ? 22 : 28),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              activeProject.tagline,
                              style: AppTheme.mono(
                                size: 13,
                                color: activeProject.accentColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              activeProject.description,
                              style: const TextStyle(
                                fontSize: 14.5,
                                color: AppTheme.textSecondary,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: activeProject.stack.map((tech) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.04),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppTheme.cardBorder,
                                    ),
                                  ),
                                  child: Text(
                                    tech,
                                    style: AppTheme.mono(
                                      size: 11,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: activeProject.accentColor,
                                    foregroundColor: AppTheme.voidBg,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 13,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () => openExternalUrl(
                                    context,
                                    activeProject.liveUrl ??
                                        activeProject.repoUrl,
                                  ),
                                  icon: const Icon(
                                    Icons.rocket_launch_rounded,
                                    size: 17,
                                  ),
                                  label: Text(
                                    activeProject.id == 'ione-crm'
                                        ? 'Open on Play Store'
                                        : 'Launch Live App',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.textPrimary,
                                    side: const BorderSide(
                                      color: AppTheme.cardBorder,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 13,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () =>
                                      _openCaseStudy(context, activeProject),
                                  icon: Icon(
                                    Icons.analytics_outlined,
                                    size: 17,
                                    color: activeProject.accentColor,
                                  ),
                                  label: const Text('Inspect Telemetry'),
                                ),
                              ],
                            ),
                          ],
                        ),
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

  void _openCaseStudy(BuildContext context, PortfolioProject project) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Mission Telemetry',
      barrierColor: Colors.black.withValues(alpha: 0.82),
      transitionDuration: const Duration(milliseconds: 320),
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        final inv = 1.0 - curved.value;
        return Opacity(
          opacity: anim.value.clamp(0.0, 1.0),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateX(0.18 * inv)
              ..scaleByDouble(
                0.86 + 0.14 * curved.value,
                0.86 + 0.14 * curved.value,
                1.0,
                1.0,
              ),
            child: child,
          ),
        );
      },
      pageBuilder: (ctx, _, _) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: AppTheme.glassCard(
              borderColor: project.accentColor,
              glowColor: project.accentColor,
              opacity: 0.96,
              borderRadius: 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: project.accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: project.accentColor.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Icon(
                          project.icon,
                          color: project.accentColor,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.category.toUpperCase(),
                              style: AppTheme.mono(
                                size: 11,
                                color: project.accentColor,
                                weight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              project.title,
                              style: AppTheme.heading(size: 24),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    project.description,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                      height: 1.65,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.voidBg.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SYSTEM ARCHITECTURE',
                          style: AppTheme.mono(
                            size: 11,
                            color: project.accentColor,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          project.architectureNote,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppTheme.textSecondary,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'KEY CAPABILITIES',
                    style: AppTheme.mono(
                      size: 11,
                      color: AppTheme.textMuted,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...project.features.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: project.accentColor,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              f,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text(
                          'Close',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: project.accentColor,
                          foregroundColor: AppTheme.voidBg,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => openExternalUrl(
                          context,
                          project.liveUrl ?? project.repoUrl,
                        ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: Text(
                          project.id == 'ione-crm'
                              ? 'Open on Play Store'
                              : 'Launch Live App',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HologramDevicePreview extends StatelessWidget {
  final PortfolioProject project;
  final Animation<double> scanAnimation;

  const _HologramDevicePreview({
    required this.project,
    required this.scanAnimation,
  });

  @override
  Widget build(BuildContext context) {
    final isMobileApp = project.id == 'ione-crm';

    return Container(
      height: 230,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: RadialGradient(
          colors: [
            project.accentColor.withValues(alpha: 0.22),
            AppTheme.voidBg.withValues(alpha: 0.95),
          ],
        ),
        border: Border.all(color: project.accentColor.withValues(alpha: 0.38)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Hologram device frame
          Container(
            width: isMobileApp ? 116 : 210,
            height: isMobileApp ? 186 : 148,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardSurface.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(isMobileApp ? 20 : 12),
              border: Border.all(
                color: project.accentColor.withValues(alpha: 0.75),
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: project.accentColor.withValues(alpha: 0.32),
                  blurRadius: 24,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: project.accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Center(
                  child: Icon(
                    project.icon,
                    size: 42,
                    color: project.accentColor,
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    project.id == 'ione-crm' ? 'IOne CRM' : 'DermX AI',
                    style: AppTheme.mono(
                      size: 11,
                      color: AppTheme.textPrimary,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  height: 6,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: project.accentColor.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),

          // Animated holographic scan beam
          AnimatedBuilder(
            animation: scanAnimation,
            builder: (context, _) {
              return Positioned(
                top: 22 + scanAnimation.value * 180,
                left: 20,
                right: 20,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        project.accentColor.withValues(alpha: 0.85),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
