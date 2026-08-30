import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// dooms. Master ThemeData Configuration
/// High-Fidelity Glassy Brutalist Theme Engine (Obsidian Dark & Acid Paper Light)
class AppTheme {
  /// Dark Theme: Obsidian Void
  static ThemeData get darkTheme {
    const Color pitchBlack = Color(0xFF000000);
    const Color pureWhite = Color(0xFFFFFFFF);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: pitchBlack,
      primaryColor: AppColors.neonLime,
      canvasColor: pitchBlack,
      cardColor: AppColors.glassSurface,
      
      // Color Scheme
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neonLime,
        secondary: AppColors.electricViolet,
        onPrimary: pitchBlack,
        onSecondary: pureWhite,
        surface: pitchBlack,
        onSurface: pureWhite,
        error: AppColors.doomRed,
        onError: pureWhite,
      ),

      // Text Theme with Pure White (#FFFFFF) for Dark Canvas Readability
      textTheme: TextTheme(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.5,
          color: pureWhite,
        ),
        displayMedium: GoogleFonts.spaceGrotesk(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.0,
          color: pureWhite,
        ),
        displaySmall: GoogleFonts.spaceGrotesk(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: pureWhite,
        ),
        headlineLarge: GoogleFonts.spaceMono(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: AppColors.neonLime,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: pureWhite,
        ),
        headlineSmall: GoogleFonts.spaceGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: pureWhite,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: pureWhite,
        ),
        titleMedium: GoogleFonts.spaceGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: pureWhite,
        ),
        titleSmall: GoogleFonts.spaceGrotesk(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: pureWhite,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: pureWhite,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.mutedWhite,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.subtleGray,
        ),
        labelLarge: GoogleFonts.spaceGrotesk(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          color: pitchBlack,
        ),
        labelMedium: GoogleFonts.spaceMono(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: pureWhite,
        ),
        labelSmall: GoogleFonts.spaceMono(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.subtleGray,
        ),
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: pitchBlack,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: pureWhite),
        titleTextStyle: AppTypography.brandDisplay.copyWith(fontSize: 24, color: pureWhite),
      ),

      // Divider Theme (Strict 1.5px brutalist boundary with glass line)
      dividerTheme: const DividerThemeData(
        color: AppColors.glassBorder,
        thickness: AppColors.borderWidth,
        space: 1,
      ),

      // Elevated Button Theme (Sharp Brutalist Blocks)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.neonLime,
          foregroundColor: pitchBlack,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(
              color: pureWhite,
              width: AppColors.borderWidth,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: AppTypography.brutalistAction,
        ),
      ),

      // Text Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.glassSurface,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(
            color: AppColors.glassBorder,
            width: AppColors.inputBorderWidth,
          ),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(
            color: AppColors.glassBorder,
            width: AppColors.inputBorderWidth,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(
            color: AppColors.neonLime,
            width: AppColors.inputBorderWidth + 0.5,
          ),
        ),
        hintStyle: AppTypography.monoSmall.copyWith(color: AppColors.subtleGray),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      // Slider Theme (High contrast custom track)
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.neonLime,
        inactiveTrackColor: AppColors.glassBorder,
        thumbColor: pureWhite,
        overlayColor: AppColors.neonLime.withOpacity(0.25),
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
    );
  }

  /// Light Theme: Acid Paper / Pure White Brutalism
  static ThemeData get lightTheme {
    const Color matteCharcoal = Color(0xFF111111);
    const Color pureWhite = Color(0xFFFFFFFF);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: pureWhite,
      primaryColor: AppColors.neonLime,
      canvasColor: pureWhite,
      cardColor: pureWhite,

      // Color Scheme
      colorScheme: const ColorScheme.light(
        primary: AppColors.neonLime,
        secondary: AppColors.electricViolet,
        onPrimary: matteCharcoal,
        onSecondary: pureWhite,
        surface: pureWhite,
        onSurface: matteCharcoal,
        error: AppColors.doomRed,
        onError: pureWhite,
      ),

      // Text Theme with Matte Charcoal (#111111) for Absolute AAA-Grade Readability
      textTheme: TextTheme(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.5,
          color: matteCharcoal,
        ),
        displayMedium: GoogleFonts.spaceGrotesk(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.0,
          color: matteCharcoal,
        ),
        displaySmall: GoogleFonts.spaceGrotesk(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: matteCharcoal,
        ),
        headlineLarge: GoogleFonts.spaceMono(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: matteCharcoal,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: matteCharcoal,
        ),
        headlineSmall: GoogleFonts.spaceGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: matteCharcoal,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: matteCharcoal,
        ),
        titleMedium: GoogleFonts.spaceGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: matteCharcoal,
        ),
        titleSmall: GoogleFonts.spaceGrotesk(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: matteCharcoal,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: matteCharcoal,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: matteCharcoal,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: matteCharcoal,
        ),
        labelLarge: GoogleFonts.spaceGrotesk(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          color: matteCharcoal,
        ),
        labelMedium: GoogleFonts.spaceMono(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: matteCharcoal,
        ),
        labelSmall: GoogleFonts.spaceMono(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: matteCharcoal,
        ),
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: pureWhite,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: matteCharcoal),
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          color: matteCharcoal,
        ),
      ),

      // Divider Theme (1.5px brutalist boundary)
      dividerTheme: const DividerThemeData(
        color: Color(0x33111111),
        thickness: AppColors.borderWidth,
        space: 1,
      ),

      // Elevated Button Theme (Sharp Brutalist Blocks with Matte Charcoal Border)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.neonLime,
          foregroundColor: matteCharcoal,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(
              color: matteCharcoal,
              width: AppColors.borderWidth,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            color: matteCharcoal,
          ),
        ),
      ),

      // Text Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pureWhite,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(
            color: matteCharcoal,
            width: AppColors.inputBorderWidth,
          ),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(
            color: Color(0x33111111),
            width: AppColors.inputBorderWidth,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(
            color: matteCharcoal,
            width: AppColors.inputBorderWidth + 0.5,
          ),
        ),
        hintStyle: GoogleFonts.spaceMono(fontSize: 11, color: const Color(0xFF666666)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      // Slider Theme (Light Brutalist Track)
      sliderTheme: SliderThemeData(
        activeTrackColor: matteCharcoal,
        inactiveTrackColor: const Color(0x26111111),
        thumbColor: AppColors.neonLime,
        overlayColor: AppColors.neonLime.withOpacity(0.35),
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),
    );
  }
}
