import 'package:flutter/material.dart';

/// Semantic Palette definition for active theme
class AppPalette {
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceGlass;
  final Color surfaceHighlight;
  final Color border;
  final Color borderSubtle;
  final Color textPrimary;
  final Color textMuted;
  final Color textSubtle;
  final Color accentLime;
  final Color accentViolet;
  final Color shadowColor;
  final Color dockBackground;
  final Color dropPlateDefault;

  const AppPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceGlass,
    required this.surfaceHighlight,
    required this.border,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textMuted,
    required this.textSubtle,
    required this.accentLime,
    required this.accentViolet,
    required this.shadowColor,
    required this.dockBackground,
    required this.dropPlateDefault,
  });

  bool get isDark => brightness == Brightness.dark;
  Color get borderColor => border;
  Color get surfaceCard => surface;
  Color get textSecondary => textSubtle;

  static const AppPalette dark = AppPalette(
    brightness: Brightness.dark,
    background: AppColors.pitchBlack,
    surface: AppColors.charcoalDark,
    surfaceGlass: AppColors.glassSurface,
    surfaceHighlight: AppColors.glassHighlight,
    border: AppColors.glassBorder,
    borderSubtle: Color(0x1AFFFFFF),
    textPrimary: AppColors.pureWhite,
    textMuted: AppColors.mutedWhite,
    textSubtle: AppColors.subtleGray,
    accentLime: AppColors.neonLime,
    accentViolet: AppColors.electricViolet,
    shadowColor: Colors.black,
    dockBackground: Color(0xD9000000),
    dropPlateDefault: AppColors.pureWhite,
  );

  static const AppPalette light = AppPalette(
    brightness: Brightness.light,
    background: AppColors.pureWhite,
    surface: AppColors.pureWhite,
    surfaceGlass: AppColors.pureWhite, // Absolute Pure White (#FFFFFF) in Light Mode
    surfaceHighlight: Color(0xFFF5F5F5), // Crisp High-Contrast Light Grey
    border: AppColors.charcoalDark, // Matte Charcoal (#111111)
    borderSubtle: Color(0x33111111),
    textPrimary: AppColors.charcoalDark, // Matte Charcoal (#111111)
    textMuted: Color(0xFF222222),
    textSubtle: Color(0xFF444444),
    accentLime: AppColors.electricViolet, // Deep Pure Violet (#7D39EB) for extreme contrast on white
    accentViolet: AppColors.electricViolet,
    shadowColor: Colors.black,
    dockBackground: Color(0xF2FFFFFF),
    dropPlateDefault: AppColors.charcoalDark,
  );
}

/// dooms. Core Aesthetic Palette & Tokens
/// High-Fidelity "Glassy Brutalist" Design System:
/// Dark ("Obsidian Void"): Absolute Pitch Black (#000000), Screaming Neon Lime (#C6FF33), Electric Violet (#7D39EB)
/// Light ("Acid Paper Brutalism"): Pure White (#FFFFFF), Matte Charcoal (#111111), Deep Pure Violet (#7D39EB)
abstract class AppColors {
  // 1. PRIMARY BACKGROUND CORE (DARK MODE): Absolute Pitch Black (#000000)
  static const Color pitchBlack = Color(0xFF000000);
  static const Color matteCharcoal = Color(0xFF111111);
  static const Color deepVoid = Color(0xFF000000);
  static const Color charcoalDark = Color(0xFF111111);

  // 2. PRIMARY BACKGROUND CORE (LIGHT MODE): Acid Paper / Pure White (#FFFFFF)
  static const Color paperWhite = Color(0xFFFFFFFF);
  static const Color paperSurface = Color(0xFFFFFFFF);
  static const Color paperGlassSurface = Color(0x0A000000); // 0.04 opacity black
  static const Color paperBorder = Color(0xFF111111);
  static const Color paperBorderSubtle = Color(0x26111111);
  static const Color inkBlack = Color(0xFF111111);
  static const Color charcoalInk = Color(0xFF333333);
  static const Color slateSubtle = Color(0xFF666666);

  // 3. THE INSURGENCY ACCENT: Screaming Neon Lime (#C6FF33)
  static const Color neonLime = Color(0xFFC6FF33);
  static const Color neonLimeHover = Color(0xFFAEE61A);
  static const Color neonLimeDim = Color(0x33C6FF33);
  static const Color neonLimeFlash = Color(0x4DC6FF33);
  static const Color neonLimeLight = Color(0xFF9EE600);

  // 4. THE VOLATILITY AXIS: Deep Electric Violet (#7D39EB)
  static const Color electricViolet = Color(0xFF7D39EB);
  static const Color electricVioletLight = Color(0xFF6D28D9);
  static const Color electricVioletDim = Color(0x337D39EB);
  static const Color electricVioletGlow = Color(0x667D39EB);
  static const Color acidViolet = Color(0xFF7D39EB);

  // 5. TYPOGRAPHY & DATA HIGHWAYS
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color mutedWhite = Color(0xFFE0E0E0);
  static const Color subtleGray = Color(0xFF8E8E93);
  static const Color darkGray = Color(0xFF333333);

  // 6. GLASS-MORPHISM TOKENS (15-point blur constants)
  static const double glassBlurSigma = 15.0;
  static const Color glassSurface = Color(0x0DFFFFFF); // 0.05 opacity white
  static const Color glassBorder = Color(0x26FFFFFF); // 0.15 opacity white
  static const Color glassHighlight = Color(0x40FFFFFF); // 0.25 opacity white
  static const Color glassSurfaceDark = Color(0x26000000); // 0.15 opacity black overlay
  
  // Legacy Aliases for structural compatibility
  static const Color charcoalSurface = Color(0x0DFFFFFF);
  static const Color charcoalCard = Color(0x0DFFFFFF);
  static const Color charcoalBorder = Color(0x26FFFFFF);

  // Semantic Accents
  static const Color doomRed = Color(0xFFFF2A4B); // Impulse / Alert
  static const Color cyberCyan = Color(0xFF00F0FF); // Side-Hustle / Tech Inflows
  static const Color electricAmber = Color(0xFFFFB800); // Warning / Dial Limit

  // Brutalist Structural Token Values
  static const double borderWidth = 1.5;
  static const double cardBorderWidth = 1.5;
  static const double inputBorderWidth = 1.5;

  // Snappy Bezier Curve (Fast, fluid dampening curve)
  static const Curve glideCurve = Cubic(0.05, 0.7, 0.1, 1.0);

  /// Helper to get current active semantic palette from context
  static AppPalette of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? AppPalette.dark : AppPalette.light;
  }

  /// Helper to check if dark mode is active in context
  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  /// High-contrast dynamic accent:
  /// Dark Mode -> Screaming Neon Lime (#C6FF33)
  /// Light Mode -> Deep Pure Violet (#7D39EB)
  static Color dynamicAccent(BuildContext context) {
    return isDark(context) ? neonLime : electricViolet;
  }

  /// High-contrast dynamic primary structural color:
  /// Dark Mode -> Screaming Neon Lime (#C6FF33)
  /// Light Mode -> Solid Matte Charcoal (#111111)
  static Color dynamicPrimary(BuildContext context) {
    return isDark(context) ? neonLime : matteCharcoal;
  }
  
  // Brutalist Hard Drop Shadow (Zero blur crisp geometric offset)
  static List<BoxShadow> brutalistShadow({
    Color color = Colors.black,
    double offset = 4.0,
  }) {
    if (offset <= 0) return const [];
    return [
      BoxShadow(
        color: color,
        offset: Offset(offset, offset),
        blurRadius: 0,
        spreadRadius: 0,
      ),
    ];
  }

  // Neon Glow for High-Priority Action Targets (expandable with ratio metrics)
  static List<BoxShadow> neonGlow({
    Color color = neonLime,
    double spread = 1.0,
    double blurRadius = 12.0,
  }) {
    return [
      BoxShadow(
        color: color.withOpacity(0.4),
        offset: const Offset(0, 0),
        blurRadius: blurRadius,
        spreadRadius: spread,
      ),
    ];
  }

  // Linear Soft Pulse Ambient Warning (Steady opacity wave 0.1 to 0.6)
  static List<BoxShadow> ambientWarningPulse({
    double pulseOpacity = 0.35,
    Color color = doomRed,
  }) {
    final cleanOpacity = pulseOpacity.clamp(0.10, 0.60);
    return [
      BoxShadow(
        color: color.withOpacity(cleanOpacity),
        offset: const Offset(0, 0),
        blurRadius: 14.0,
        spreadRadius: 2.0,
      ),
    ];
  }
}
