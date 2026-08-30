import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Data Point for Historical Rescued Capital Vector Growth
class PortfolioGrowthPoint {
  final DateTime date;
  final double cumulativeRescuedCapital;

  const PortfolioGrowthPoint({
    required this.date,
    required this.cumulativeRescuedCapital,
  });
}

/// High-Contrast Custom Vector Path Painter
/// Plots sharp, mathematical trend-lines tracking the user's total rescued capital
/// across 30-day and 90-day timeline matrix boundaries.
///
/// Features:
/// - Ultra-smooth high-contrast cubic Bézier curve
/// - Fine millimeter grid lines & micro-quadrant tracking crosshairs (+)
/// - Frosted translucent coordinate markers with optical refraction core
/// - Neon volumetric glow shadow beneath active growth curves
class PortfolioGrowthPainter extends CustomPainter {
  final List<PortfolioGrowthPoint> dataPoints;
  final bool isDark;
  final int timelineDays; // 30 or 90
  final double animationProgress; // 0.0 to 1.0

  const PortfolioGrowthPainter({
    required this.dataPoints,
    required this.isDark,
    this.timelineDays = 30,
    this.animationProgress = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final primaryColor = isDark ? AppColors.neonLime : AppColors.electricViolet;
    final gridColor = isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06);
    final crosshairColor = isDark ? AppColors.neonLime.withOpacity(0.35) : AppColors.electricViolet.withOpacity(0.35);

    const double paddingLeft = 18.0;
    const double paddingRight = 18.0;
    const double paddingTop = 22.0;
    const double paddingBottom = 26.0;

    final double chartWidth = size.width - paddingLeft - paddingRight;
    final double chartHeight = size.height - paddingTop - paddingBottom;

    if (chartWidth <= 0 || chartHeight <= 0) return;

    // =========================================================================
    // 1. FINE MILLIMETER GRID LINES & SUBDIVISIONS
    // =========================================================================
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const int horizontalSteps = 4;
    for (int i = 0; i <= horizontalSteps; i++) {
      final y = paddingTop + (chartHeight / horizontalSteps) * i;
      canvas.drawLine(Offset(paddingLeft, y), Offset(size.width - paddingRight, y), gridPaint);
    }

    const int verticalSteps = 5;
    for (int i = 0; i <= verticalSteps; i++) {
      final x = paddingLeft + (chartWidth / verticalSteps) * i;
      canvas.drawLine(Offset(x, paddingTop), Offset(x, size.height - paddingBottom), gridPaint);
    }

    // =========================================================================
    // 2. MICRO-QUADRANT TRACKING CROSSHAIRS (+) AT GRID INTERSECTIONS
    // =========================================================================
    final crosshairPaint = Paint()
      ..color = crosshairColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    const double chSize = 3.5;
    for (int i = 1; i < horizontalSteps; i++) {
      final y = paddingTop + (chartHeight / horizontalSteps) * i;
      for (int j = 1; j < verticalSteps; j++) {
        final x = paddingLeft + (chartWidth / verticalSteps) * j;
        canvas.drawLine(Offset(x - chSize, y), Offset(x + chSize, y), crosshairPaint);
        canvas.drawLine(Offset(x, y - chSize), Offset(x, y + chSize), crosshairPaint);
      }
    }

    // =========================================================================
    // 3. RESOLVE EFFECTIVE POINTS & COMPUTE VALUE BOUNDARIES
    // =========================================================================
    final effectivePoints = _resolvePoints(dataPoints, timelineDays);
    if (effectivePoints.isEmpty) return;

    double maxVal = 0.0;
    double minVal = double.infinity;
    for (final pt in effectivePoints) {
      if (pt.cumulativeRescuedCapital > maxVal) maxVal = pt.cumulativeRescuedCapital;
      if (pt.cumulativeRescuedCapital < minVal) minVal = pt.cumulativeRescuedCapital;
    }

    if (maxVal == 0.0) maxVal = 1000.0;
    if (minVal == double.infinity || minVal == maxVal) minVal = 0.0;

    final double valueRange = (maxVal - minVal) > 0 ? (maxVal - minVal) : 1.0;

    // =========================================================================
    // 4. MAP DATA POINTS TO 2D VECTOR COORDINATES
    // =========================================================================
    final List<Offset> coordinates = [];
    final int count = effectivePoints.length;

    for (int i = 0; i < count; i++) {
      final double normalizedX = count > 1 ? i / (count - 1) : 0.5;
      final double x = paddingLeft + normalizedX * chartWidth;

      final double rawNormalizedY = (effectivePoints[i].cumulativeRescuedCapital - minVal) / valueRange;
      final double animatedNormalizedY = rawNormalizedY * animationProgress.clamp(0.0, 1.0);
      final double y = paddingTop + (1.0 - animatedNormalizedY) * chartHeight;

      coordinates.add(Offset(x, y));
    }

    // =========================================================================
    // 5. ULTRA-SMOOTH MATHEMATICAL BÉZIER VECTOR PATH
    // =========================================================================
    final linePath = Path();
    linePath.moveTo(coordinates.first.dx, coordinates.first.dy);

    for (int i = 0; i < coordinates.length - 1; i++) {
      final current = coordinates[i];
      final next = coordinates[i + 1];
      final controlPoint1 = Offset(current.dx + (next.dx - current.dx) / 2.0, current.dy);
      final controlPoint2 = Offset(current.dx + (next.dx - current.dx) / 2.0, next.dy);
      linePath.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        next.dx,
        next.dy,
      );
    }

    // =========================================================================
    // 6. VOLUMETRIC GRADIENT FILL UNDER BÉZIER PATH
    // =========================================================================
    final fillPath = Path.from(linePath);
    fillPath.lineTo(coordinates.last.dx, paddingTop + chartHeight);
    fillPath.lineTo(coordinates.first.dx, paddingTop + chartHeight);
    fillPath.close();

    final fillGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        primaryColor.withOpacity(isDark ? 0.30 : 0.16),
        primaryColor.withOpacity(isDark ? 0.08 : 0.04),
        Colors.transparent,
      ],
      stops: const [0.0, 0.65, 1.0],
    );

    final fillPaint = Paint()
      ..shader = fillGradient.createShader(
        Rect.fromLTWH(paddingLeft, paddingTop, chartWidth, chartHeight),
      )
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // =========================================================================
    // 7. HIGH-CONTRAST BÉZIER STROKE & NEON PHOTONIC GLOW
    // =========================================================================
    if (isDark) {
      final glowPaint = Paint()
        ..color = primaryColor.withOpacity(0.45)
        ..strokeWidth = 6.0
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);
      canvas.drawPath(linePath, glowPaint);
    }

    final strokePaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, strokePaint);

    // =========================================================================
    // 8. FROSTED TRANSLUCENT COORDINATE MARKERS & VERTEX PULSES
    // =========================================================================
    final int stepInterval = math.max(1, (count / 4).round());
    for (int i = 0; i < count; i++) {
      final bool isKeyPoint = (i == 0 || i == count - 1 || i % stepInterval == 0);
      if (!isKeyPoint) continue;

      final pt = coordinates[i];
      final bool isApex = (i == count - 1);

      // Frosted Translucent Aura
      final Paint auraPaint = Paint()
        ..color = (isDark ? AppColors.neonLime : AppColors.electricViolet).withOpacity(isApex ? 0.35 : 0.18)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pt, isApex ? 9.0 : 6.0, auraPaint);

      // Outer Milled Precision Ring
      final Paint ringPaint = Paint()
        ..color = primaryColor
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(pt, isApex ? 5.5 : 4.0, ringPaint);

      // Optical Refraction White Vertex Core
      final Paint corePaint = Paint()
        ..color = isDark ? AppColors.pureWhite : AppColors.pitchBlack
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pt, isApex ? 3.0 : 2.0, corePaint);
    }
  }

  List<PortfolioGrowthPoint> _resolvePoints(List<PortfolioGrowthPoint> source, int days) {
    if (source.length >= 2) return source;

    // Synthesize realistic timeline points based on days
    final now = DateTime.now();
    final List<PortfolioGrowthPoint> synthetic = [];
    final int steps = days == 90 ? 12 : 10;
    const double baseRescued = 12000.0;

    for (int i = 0; i <= steps; i++) {
      final dayOffset = days - ((days / steps) * i).round();
      final dt = now.subtract(Duration(days: dayOffset));
      final double progressRatio = i / steps;
      final double growth = baseRescued * math.pow(progressRatio, 1.4) + (i * 450.0);
      synthetic.add(PortfolioGrowthPoint(date: dt, cumulativeRescuedCapital: growth));
    }
    return synthetic;
  }

  @override
  bool shouldRepaint(covariant PortfolioGrowthPainter oldDelegate) {
    return oldDelegate.dataPoints != dataPoints ||
        oldDelegate.isDark != isDark ||
        oldDelegate.timelineDays != timelineDays ||
        oldDelegate.animationProgress != animationProgress;
  }
}

