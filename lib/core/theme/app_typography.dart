import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// dooms. Typography Engine
/// Emphasizes brutalist streetwear hierarchy with strict "dooms." branding
/// Completely type-safe and context-aware across Dark & Light modes.
class AppTypography {
  // Brand Identifier Constant
  static const String brandName = "dooms.";

  // ---------------------------------------------------------------------------
  // Static Typography Fallbacks (Dark Theme defaults)
  // ---------------------------------------------------------------------------

  // Display Headings (Aggressive, Heavy Grotesk)
  static TextStyle get brandDisplay => GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w900,
        letterSpacing: -1.5,
        color: AppColors.pureWhite,
      );

  static TextStyle get heroMetric => GoogleFonts.spaceMono(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -2.0,
        color: AppColors.pureWhite,
      );

  static TextStyle get titleLarge => GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: AppColors.pureWhite,
      );

  static TextStyle get titleMedium => GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: AppColors.pureWhite,
      );

  static TextStyle get titleSmall => GoogleFonts.spaceGrotesk(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: AppColors.pureWhite,
      );

  // Technical & Ledger Monospace
  static TextStyle get monoHeadline => GoogleFonts.spaceMono(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: AppColors.neonLime,
      );

  static TextStyle get monoBody => GoogleFonts.spaceMono(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.2,
        color: AppColors.mutedWhite,
      );

  static TextStyle get monoSmall => GoogleFonts.spaceMono(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: AppColors.subtleGray,
      );

  // Streetwear Action Labels (Caps, Sharp Spacing)
  static TextStyle get brutalistAction => GoogleFonts.spaceGrotesk(
        fontSize: 15,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.2,
        color: AppColors.pitchBlack,
      );

  static TextStyle get bodyRegular => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.mutedWhite,
        height: 1.4,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.subtleGray,
      );

  // ---------------------------------------------------------------------------
  // Dynamic Context-Aware Typography (Resolves correctly in Dark & Light modes)
  // ---------------------------------------------------------------------------

  static TextStyle brandDisplayOf(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppColors.of(context);
    return brandDisplay.copyWith(
      color: theme.textTheme.displayLarge?.color ?? palette.textPrimary,
    );
  }

  static TextStyle heroMetricOf(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppColors.of(context);
    return heroMetric.copyWith(
      color: theme.textTheme.displayMedium?.color ?? palette.textPrimary,
    );
  }

  static TextStyle titleLargeOf(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppColors.of(context);
    return titleLarge.copyWith(
      color: theme.textTheme.titleLarge?.color ?? palette.textPrimary,
    );
  }

  static TextStyle titleMediumOf(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppColors.of(context);
    return titleMedium.copyWith(
      color: theme.textTheme.titleMedium?.color ?? palette.textPrimary,
    );
  }

  static TextStyle titleSmallOf(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppColors.of(context);
    return titleSmall.copyWith(
      color: theme.textTheme.titleSmall?.color ?? palette.textPrimary,
    );
  }

  static TextStyle monoHeadlineOf(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return monoHeadline.copyWith(
      color: isDark ? AppColors.neonLime : AppColors.charcoalDark,
    );
  }

  static TextStyle monoBodyOf(BuildContext context) {
    final palette = AppColors.of(context);
    return monoBody.copyWith(color: palette.textMuted);
  }

  static TextStyle monoSmallOf(BuildContext context) {
    final palette = AppColors.of(context);
    return monoSmall.copyWith(color: palette.textSubtle);
  }

  static TextStyle brutalistActionOf(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return brutalistAction.copyWith(
      color: isDark ? AppColors.pitchBlack : AppColors.charcoalDark,
    );
  }

  static TextStyle bodyRegularOf(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppColors.of(context);
    return bodyRegular.copyWith(
      color: theme.textTheme.bodyMedium?.color ?? palette.textMuted,
    );
  }

  static TextStyle captionOf(BuildContext context) {
    final palette = AppColors.of(context);
    return caption.copyWith(color: palette.textSubtle);
  }
}
