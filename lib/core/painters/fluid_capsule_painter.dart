import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Fluid Capsule CustomPainter for THE FUND OF FREEDOM (fof.)
/// Glassy Brutalist dual-wave harmonic fluid simulation running at 120Hz.
/// Liquid fill shifts dynamically from Screaming Neon Lime (#C6FF33) at the surface
/// down into Deep Electric Violet (#7D39EB) at the base with frosted glass edge halos.
class FluidCapsulePainter extends CustomPainter {
  final double fillPercentage; // 0.0 to 1.0+
  final double wavePhase; // 0.0 to 2*PI animated continuously
  final double monthsOfFreedom;
  final double targetMonths;
  final bool isDark;

  FluidCapsulePainter({
    required this.fillPercentage,
    required this.wavePhase,
    required this.monthsOfFreedom,
    this.targetMonths = 6.0,
    this.isDark = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    const double borderRadius = 32.0;
    final RRect capsuleRRect = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(borderRadius),
    );

    // 1. Draw Glassy Capsule Background
    final Paint bgPaint = Paint()
      ..color = isDark ? AppColors.glassSurface : const Color(0x1F000000)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(capsuleRRect, bgPaint);

    // 2. Draw Milestone Horizontal Grid Lines (e.g. 1M, 3M, 6M)
    final Paint milestonePaint = Paint()
      ..color = isDark ? AppColors.glassBorder : const Color(0x26000000)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final List<double> milestones = [0.166, 0.5, 1.0]; // 1 Month, 3 Months, 6 Months
    for (final m in milestones) {
      final double y = size.height * (1.0 - (m * 0.85 + 0.05));
      if (y > 0 && y < size.height) {
        canvas.drawLine(Offset(14, y), Offset(size.width - 14, y), milestonePaint);
      }
    }

    // Clip to Capsule boundary for liquid rendering and halos
    canvas.save();
    canvas.clipRRect(capsuleRRect);

    // 3. Compute Water Height (clamped to realistic capsule levels)
    final double clampedFill = fillPercentage.clamp(0.02, 0.98);
    final double baseWaterY = size.height * (1.0 - clampedFill);

    // Dynamic wave frequency & amplitude: contracts and alters frequency responsive to runway changes
    final double runwayFactor = (6.0 - monthsOfFreedom.clamp(0.0, 6.0));
    final double waveAmplitude = 7.0 + (runwayFactor * 0.5);
    final double waveFrequency = 0.022 + (runwayFactor * 0.002);

    // Liquid Rect for gradient scoping
    final Rect liquidRect = Rect.fromLTRB(0, baseWaterY - 10, size.width, size.height);

    // 4. Draw Back Wave (Secondary harmonic wave with deep violet/lime translucent depth)
    final Path backWavePath = Path();
    backWavePath.moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 3) {
      final double y = baseWaterY +
          math.sin((x * waveFrequency) + wavePhase + math.pi / 2) * (waveAmplitude * 0.85) +
          math.cos((x * 0.015) + (wavePhase * 0.5)) * 4.0;
      backWavePath.lineTo(x, y);
    }
    backWavePath.lineTo(size.width, size.height);
    backWavePath.close();

    final Paint backWavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.neonLime.withOpacity(0.40),
          (isDark ? AppColors.electricViolet : AppColors.electricVioletLight).withOpacity(0.55),
        ],
      ).createShader(liquidRect)
      ..style = PaintingStyle.fill;
    canvas.drawPath(backWavePath, backWavePaint);

    // 5. Draw Front Wave (Linear Translucent Gradient: Neon Lime #C6FF33 at surface -> Electric Violet #7D39EB at base)
    final Path frontWavePath = Path();
    frontWavePath.moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 3) {
      final double y = baseWaterY +
          math.sin((x * waveFrequency) + wavePhase) * waveAmplitude +
          math.sin((x * 0.04) + wavePhase * 1.5) * 3.0;
      frontWavePath.lineTo(x, y);
    }
    frontWavePath.lineTo(size.width, size.height);
    frontWavePath.close();

    final Paint frontWavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.neonLime.withOpacity(0.90),
          const Color(0xFF9E5CF7).withOpacity(0.85),
          (isDark ? AppColors.electricViolet : AppColors.electricVioletLight).withOpacity(0.80),
        ],
        stops: const [0.0, 0.50, 1.0],
      ).createShader(liquidRect)
      ..style = PaintingStyle.fill;
    canvas.drawPath(frontWavePath, frontWavePaint);

    // 6. Fluid Surface Highlight Foam Line
    final Path surfaceLinePath = Path();
    for (double x = 0; x <= size.width; x += 3) {
      final double y = baseWaterY +
          math.sin((x * waveFrequency) + wavePhase) * waveAmplitude +
          math.sin((x * 0.04) + wavePhase * 1.5) * 3.0;
      if (x == 0) {
        surfaceLinePath.moveTo(x, y);
      } else {
        surfaceLinePath.lineTo(x, y);
      }
    }
    final Paint surfaceLinePaint = Paint()
      ..color = (isDark ? AppColors.pureWhite : AppColors.inkBlack).withOpacity(0.90)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(surfaceLinePath, surfaceLinePaint);

    // 7. Frosted Glass Edge Halos (Inner edge luminance reflection)
    final Paint haloPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          (isDark ? Colors.white : Colors.black).withOpacity(0.15),
          Colors.transparent,
          (isDark ? AppColors.electricViolet : AppColors.electricVioletLight).withOpacity(0.15),
        ],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(rect)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(capsuleRRect, haloPaint);

    canvas.restore();

    // 8. Draw Brutalist 1.5px Structural Glass Border
    final Paint borderPaint = Paint()
      ..color = isDark ? AppColors.glassBorder : AppColors.paperBorder
      ..strokeWidth = AppColors.borderWidth
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(capsuleRRect, borderPaint);

    // 9. Technical Indicator Ticks on the outer side edges
    final Paint tickPaint = Paint()
      ..color = AppColors.neonLime
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final double activeTickY = baseWaterY.clamp(20.0, size.height - 20.0);
    canvas.drawLine(Offset(0, activeTickY), Offset(12, activeTickY), tickPaint);
    canvas.drawLine(Offset(size.width - 12, activeTickY), Offset(size.width, activeTickY), tickPaint);
  }

  @override
  bool shouldRepaint(covariant FluidCapsulePainter oldDelegate) {
    return oldDelegate.fillPercentage != fillPercentage ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.monthsOfFreedom != monthsOfFreedom ||
        oldDelegate.isDark != isDark;
  }
}
