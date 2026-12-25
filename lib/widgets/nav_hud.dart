import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../utils/url_helper.dart';

class NavItem {
  final String label;
  final IconData icon;
  final int index;

  const NavItem(this.label, this.icon, this.index);
}

/// Floating glassmorphic top HUD bar with scroll warp progress.
class NavHud extends StatelessWidget {
  final double scrollProgress;
  final int activeIndex;
  final bool tppEnabled;
  final bool showTppToggle;
  final double pullProgress;
  final VoidCallback onToggleTpp;
  final VoidCallback? onReplayIntro;
  final ValueChanged<int> onNavigate;

  const NavHud({
    super.key,
    required this.scrollProgress,
    required this.activeIndex,
    required this.tppEnabled,
    this.showTppToggle = true,
    this.pullProgress = 0.0,
    required this.onToggleTpp,
    this.onReplayIntro,
    required this.onNavigate,
  });

  static const List<NavItem> items = [
    NavItem('Orbit', Icons.public_rounded, 0),
    NavItem('Skills', Icons.blur_circular_rounded, 1),
    NavItem('Journey', Icons.timeline_rounded, 2),
    NavItem('Apps', Icons.apps_rounded, 3),
    NavItem('Life', Icons.bolt_rounded, 4),
    NavItem('Terminal', Icons.terminal_rounded, 5),
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);

    return Positioned(
      top: 14,
      left: 0,
      right: 0,
      child: Opacity(
        opacity: (1.0 - pullProgress).clamp(0.0, 1.0),
        child: Transform.scale(
          scale: (1.0 - pullProgress * 0.85).clamp(0.1, 1.0),
          child: Center(
            child: SizedBox(
              width: AppTheme.contentWidth(context),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardSurface.withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppTheme.cardBorder.withValues(alpha: 0.95),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => onNavigate(0),
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          gradient: AppTheme.cyanIndigoGradient,
                                          borderRadius: BorderRadius.circular(
                                            9,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.cyan.withValues(
                                                alpha: 0.4,
                                              ),
                                              blurRadius: 10,
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            'DR',
                                            style: AppTheme.mono(
                                              size: 12,
                                              color: AppTheme.voidBg,
                                              weight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        PortfolioData.firstName.toUpperCase(),
                                        style: AppTheme.mono(
                                          size: 13.5,
                                          color: AppTheme.textPrimary,
                                          weight: FontWeight.w700,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (!isMobile) ...[
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (final item in items)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                left: 2,
                                              ),
                                              child: TextButton(
                                                onPressed: () =>
                                                    onNavigate(item.index),
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      activeIndex == item.index
                                                      ? AppTheme.cyan
                                                      : AppTheme.textSecondary,
                                                  backgroundColor:
                                                      activeIndex == item.index
                                                      ? AppTheme.cyan
                                                            .withValues(
                                                              alpha: 0.1,
                                                            )
                                                      : Colors.transparent,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 8,
                                                      ),
                                                  minimumSize: Size.zero,
                                                  tapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                  ),
                                                ),
                                                child: Text(
                                                  item.label,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ] else
                                const Spacer(),
                              if (onReplayIntro != null) ...[
                                MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: onReplayIntro,
                                    child: Tooltip(
                                      message: 'Replay Space Landing',
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.magenta.withValues(
                                            alpha: 0.14,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: AppTheme.magenta.withValues(
                                              alpha: 0.45,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.replay_rounded,
                                              size: 13,
                                              color: AppTheme.magenta,
                                            ),
                                            if (!isMobile) ...[
                                              const SizedBox(width: 5),
                                              Text(
                                                'REPLAY',
                                                style: AppTheme.mono(
                                                  size: 11,
                                                  color: AppTheme.magenta,
                                                  weight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              if (showTppToggle) ...[
                                TppTogglePill(
                                  tppEnabled: tppEnabled,
                                  onTap: onToggleTpp,
                                ),
                                const SizedBox(width: 8),
                              ],
                              ElevatedButton(
                                onPressed: () => openExternalUrl(
                                  context,
                                  PortfolioData.resumeUrl,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.cyan.withValues(
                                    alpha: 0.16,
                                  ),
                                  foregroundColor: AppTheme.cyan,
                                  elevation: 0,
                                  side: BorderSide(
                                    color: AppTheme.cyan.withValues(alpha: 0.6),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: Text(
                                  'Resume',
                                  style: AppTheme.mono(
                                    size: 12,
                                    color: AppTheme.cyan,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Scroll Warp Progress Bar
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: scrollProgress.clamp(0.02, 1.0),
                            child: Container(
                              height: 2.5,
                              decoration: const BoxDecoration(
                                gradient: AppTheme.heroGradient,
                              ),
                            ),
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
      ),
    );
  }
}

/// Reusable TPP ON / TPP OFF toggle pill (shown in AppBar when off, or outside when on).
class TppTogglePill extends StatelessWidget {
  final bool tppEnabled;
  final VoidCallback onTap;

  const TppTogglePill({
    super.key,
    required this.tppEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: tppEnabled
                ? AppTheme.emerald.withValues(alpha: 0.18)
                : AppTheme.cardSurface.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: tppEnabled
                  ? AppTheme.emerald.withValues(alpha: 0.65)
                  : AppTheme.cardBorder,
            ),
          ),
          child: Text(
            tppEnabled ? 'GO CLOSER' : 'VIEW FROM TOP',
            style: AppTheme.mono(
              size: 11,
              color: tppEnabled ? AppTheme.emerald : AppTheme.cyan,
              weight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// Mobile/tablet app-style floating bottom orbital dock.
class MobileAppDock extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int> onNavigate;

  const MobileAppDock({
    super.key,
    required this.activeIndex,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 14,
      left: 16,
      right: 16,
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.cardSurface.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppTheme.cyan.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.65),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: NavHud.items.map((item) {
                  final active = activeIndex == item.index;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onNavigate(item.index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? AppTheme.cyan.withValues(alpha: 0.18)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.icon,
                              size: 18,
                              color: active
                                  ? AppTheme.cyan
                                  : AppTheme.textSecondary,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.mono(
                                size: 8.5,
                                color: active
                                    ? AppTheme.cyan
                                    : AppTheme.textMuted,
                                weight: active
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
