import 'dart:ui';
import 'package:flutter/material.dart';
import '../painters/dashed_border_painter.dart';
import '../theme/app_colors.dart';

/// Glassy Brutalist Card
/// Floating glass panel with 15pt Gaussian blur hardware refraction,
/// theme-aware translucent overlay, and crisp 1.5px brutalist borders.
/// Dynamically maps borders to Deep Pure Violet (#7D39EB) or Matte Charcoal (#111111) in Light Mode,
/// and Screaming Neon Lime (#C6FF33) in Dark Mode.
///
/// Features Active Mutation State: If [isMutating] is true, shifts the solid border
/// into an alternating dashed line layer using [dashPattern] to psychologically signal
/// active mutation / editing mode.
class BrutalistCard extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final double shadowOffset;
  final Color? shadowColor;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final bool isMutating;
  final List<double> dashPattern;

  const BrutalistCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.borderColor,
    this.padding = const EdgeInsets.all(16.0),
    this.shadowOffset = 0.0,
    this.shadowColor,
    this.onTap,
    this.width,
    this.height,
    this.isMutating = false,
    this.dashPattern = const [6.0, 4.0],
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    // In Light Mode, fill is Colors.black.withOpacity(0.04) and border is Matte Charcoal (#111111)
    final defaultBgColor = isDark ? AppColors.glassSurface : Colors.black.withOpacity(0.04);
    final defaultBorderColor = isDark ? palette.border : AppColors.matteCharcoal;

    Color resolveBorderColor(Color? c) {
      if (c == null) return defaultBorderColor;
      if (!isDark && (c == AppColors.neonLime || c == const Color(0xFFC6FF33))) {
        return AppColors.electricViolet; // Convert Screaming Neon Lime to Deep Pure Violet in Light Mode
      }
      return c;
    }

    final effectiveBgColor = backgroundColor ?? defaultBgColor;
    final effectiveBorderColor = resolveBorderColor(borderColor);

    Widget glassContent = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: effectiveBgColor,
        border: isMutating
            ? null
            : Border.all(
                color: effectiveBorderColor,
                width: AppColors.cardBorderWidth,
              ),
      ),
      padding: padding,
      child: child,
    );

    if (isMutating) {
      glassContent = CustomPaint(
        foregroundPainter: DashedBorderPainter(
          color: effectiveBorderColor,
          strokeWidth: AppColors.cardBorderWidth,
          dashPattern: dashPattern,
        ),
        child: glassContent,
      );
    }

    Widget glassPanel = ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppColors.glassBlurSigma,
          sigmaY: AppColors.glassBlurSigma,
        ),
        child: glassContent,
      ),
    );

    if (shadowOffset > 0) {
      glassPanel = Stack(
        clipBehavior: Clip.none,
        children: [
          // Background brutalist zero-blur drop plate
          Positioned(
            left: shadowOffset,
            top: shadowOffset,
            right: -shadowOffset,
            bottom: -shadowOffset,
            child: Container(
              decoration: BoxDecoration(
                color: shadowColor ?? palette.shadowColor,
                border: Border.all(
                  color: effectiveBorderColor,
                  width: AppColors.cardBorderWidth,
                ),
              ),
            ),
          ),
          // Foreground floating glass panel
          glassPanel,
        ],
      );
    }

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: (isDark ? AppColors.neonLime : AppColors.electricViolet).withOpacity(0.12),
          highlightColor: (isDark ? AppColors.neonLime : AppColors.electricViolet).withOpacity(0.06),
          child: glassPanel,
        ),
      );
    }

    return glassPanel;
  }
}
