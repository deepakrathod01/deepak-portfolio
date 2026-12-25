import 'package:material_ui/material_ui.dart';

/// Cosmic Space & Orbit visual system for Deepak Rathod's portfolio.
class AppTheme {
  AppTheme._();

  // Ultra-dark deep space palette
  static const Color voidBg = Color(0xFF02040A);
  static const Color deepSpace = Color(0xFF050814);
  static const Color cardSurface = Color(0xFF070B19);
  static const Color cardBorder = Color(0xFF162040);

  // Cosmic accents
  static const Color cyan = Color(0xFF38BDF8);
  static const Color indigo = Color(0xFF818CF8);
  static const Color magenta = Color(0xFFF472B6);
  static const Color emerald = Color(0xFF34D399);
  static const Color amber = Color(0xFFFBBF24);

  // Text hierarchy
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [cyan, indigo, magenta],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyanIndigoGradient = LinearGradient(
    colors: [cyan, indigo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: voidBg,
      primaryColor: cyan,
      colorScheme: const ColorScheme.dark(
        primary: cyan,
        secondary: indigo,
        tertiary: magenta,
        surface: cardSurface,
      ),
      fontFamily: 'Plus Jakarta Sans',
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Space Grotesk',
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -1.5,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Space Grotesk',
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -1.0,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Space Grotesk',
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          color: textSecondary,
          height: 1.65,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          color: textSecondary,
          height: 1.6,
        ),
      ),
    );
  }

  static TextStyle mono({
    double size = 13,
    Color color = cyan,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 0.5,
  }) {
    return TextStyle(
      fontFamily: 'JetBrains Mono',
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle heading({
    double size = 36,
    Color color = textPrimary,
    FontWeight weight = FontWeight.w700,
    double letterSpacing = -0.8,
  }) {
    return TextStyle(
      fontFamily: 'Space Grotesk',
      fontSize: size,
      color: color,
      fontWeight: weight,
      letterSpacing: letterSpacing,
    );
  }

  static BoxDecoration glassCard({
    Color borderColor = cardBorder,
    double borderRadius = 20,
    Color? glowColor,
    double opacity = 0.82,
  }) {
    return BoxDecoration(
      color: cardSurface.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor.withValues(alpha: 0.75),
        width: 1.2,
      ),
      boxShadow: [
        if (glowColor != null)
          BoxShadow(
            color: glowColor.withValues(alpha: 0.24),
            blurRadius: 34,
            spreadRadius: -2,
            offset: const Offset(0, 12),
          ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.72),
          blurRadius: 28,
          offset: const Offset(0, 14),
        ),
      ],
    );
  }

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 760;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 760 && w < 1120;
  }

  static double contentWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w > 1240) return 1160;
    if (w > 800) return w * 0.9;
    return w * 0.92;
  }
}
