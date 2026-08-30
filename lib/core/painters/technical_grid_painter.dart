import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Technical Grid CustomPainter for Brutalist Launchpad Viewports
/// Features explicit light/dark theme opacity attenuation to prevent contrast clutter.
class TechnicalGridPainter extends CustomPainter {
  final double gridSize;
  final Color? gridColor;
  final bool showCrosshairs;
  final bool isDark;

  TechnicalGridPainter({
    this.gridSize = 24.0,
    this.gridColor,
    this.showCrosshairs = true,
    this.isDark = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // The Opacity Guard Rule:
    // If the active system theme is Light Mode, force background grid lines to drop down
    // to a maximum opacity threshold of 4% to 6% (Charcoal.withOpacity(0.04)).
    // In Dark Mode, grid lines drop to 8% opacity.
    final double lineOpacity = isDark ? 0.08 : 0.04;
    final Color effectiveLineColor = gridColor ??
        (isDark
            ? AppColors.pureWhite.withOpacity(lineOpacity)
            : AppColors.charcoalDark.withOpacity(lineOpacity));

    final Paint linePaint = Paint()
      ..color = (gridColor != null)
          ? gridColor!.withOpacity(isDark ? 0.08 : 0.04)
          : effectiveLineColor
      ..strokeWidth = 0.75
      ..style = PaintingStyle.stroke;

    // Vertical Lines
    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }

    // Horizontal Lines
    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Dot intersections / crosshairs
    if (showCrosshairs) {
      final double crosshairOpacity = isDark ? 0.25 : 0.04;
      final Paint dotPaint = Paint()
        ..color = (isDark ? AppColors.neonLime : AppColors.charcoalDark).withOpacity(crosshairOpacity)
        ..style = PaintingStyle.fill;

      for (double x = 0; x <= size.width; x += gridSize * 2) {
        for (double y = 0; y <= size.height; y += gridSize * 2) {
          canvas.drawRect(
            Rect.fromCenter(center: Offset(x, y), width: 1.5, height: 1.5),
            dotPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant TechnicalGridPainter oldDelegate) {
    return oldDelegate.gridSize != gridSize ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.showCrosshairs != showCrosshairs ||
        oldDelegate.isDark != isDark;
  }
}

