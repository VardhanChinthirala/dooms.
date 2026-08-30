import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Official dooms. Brand Logo Widget
/// High-resolution vector-styled brand badge with Screaming Neon Lime backdrop
/// and solid brutalist glyph framing.
class DoomsBrandLogo extends StatelessWidget {
  final double size;
  final bool hasBorder;
  final bool hasShadow;
  final double borderRadius;

  const DoomsBrandLogo({
    super.key,
    this.size = 48.0,
    this.hasBorder = true,
    this.hasShadow = false,
    this.borderRadius = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    Widget imageWidget = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        'assets/images/dooms_logo.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          // Fallback brutalist typography badge if asset resolution fails
          return Container(
            width: size,
            height: size,
            color: AppColors.neonLime,
            child: Center(
              child: Text(
                'd.',
                style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: size * 0.55,
                  fontWeight: FontWeight.w900,
                  color: AppColors.pitchBlack,
                ),
              ),
            ),
          );
        },
      ),
    );

    if (!hasBorder && !hasShadow) {
      return imageWidget;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        border: hasBorder
            ? Border.all(
                color: isDark ? AppColors.pureWhite.withOpacity(0.3) : AppColors.matteCharcoal,
                width: 1.5,
              )
            : null,
        boxShadow: hasShadow
            ? AppColors.brutalistShadow(
                color: palette.shadowColor,
                offset: 3.0,
              )
            : null,
      ),
      child: imageWidget,
    );
  }
}
