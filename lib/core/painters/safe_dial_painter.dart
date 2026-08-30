import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Glassmorphic Spatial Gauge Matrix CustomPainter
/// A luxury, aerospace/automotive grade precision fintech instrument.
///
/// Features:
/// - 60-Segment Optical Prism Matrix with graded illumination and transmission
/// - Concentric Milled Bezels with dual-depth glass channels
/// - Volumetric Radial Thermal Corona (dynamically reactive to remaining buffer)
/// - Multi-layer Specular Refraction Ridges mimicking curved sapphire crystal
/// - Laser Reticle Needle with holographic vertex flare
/// - Dynamic Tactical Breach Warning containment wave
/// - Adaptive High-Contrast Dark & Light Mode color engines
class SafeDialPainter extends CustomPainter {
  final double currentSpend;
  final double dailyLimit;
  final double animationProgress; // 0.0 to 1.0
  final double pulseProgress; // 0.0 to 1.0 (ambient linear pulse wave)
  final bool isDark;

  SafeDialPainter({
    required this.currentSpend,
    required this.dailyLimit,
    this.animationProgress = 1.0,
    this.pulseProgress = 0.5,
    this.isDark = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double minDim = math.min(size.width, size.height);
    final double radius = (minDim / 2) - 18;

    // Standard 260-degree sweep (from 140 deg bottom-left to 400 deg / 40 deg bottom-right)
    const double startAngle = math.pi * 0.778; // ~140 degrees
    const double sweepTotalAngle = math.pi * 1.444; // ~260 degrees

    final bool isBreached = dailyLimit > 0 && currentSpend >= dailyLimit;
    final double rawRemainingRatio = dailyLimit > 0 ? ((dailyLimit - currentSpend) / dailyLimit) : 0.0;
    final double safeRemainingRatio = rawRemainingRatio.clamp(0.0, 1.0);
    final double activeSweep = sweepTotalAngle * safeRemainingRatio * animationProgress;

    final Rect dialRect = Rect.fromCircle(center: center, radius: radius);

    // Dynamic Color Engine based on Health State:
    final Color activePrimaryColor;
    final Color activeSecondaryColor;
    final Color glowColor;

    if (isBreached || safeRemainingRatio <= 0.15) {
      activePrimaryColor = AppColors.doomRed;
      activeSecondaryColor = const Color(0xFFFF5277);
      glowColor = AppColors.doomRed;
    } else if (safeRemainingRatio <= 0.40) {
      activePrimaryColor = AppColors.electricAmber;
      activeSecondaryColor = const Color(0xFFFFCC33);
      glowColor = AppColors.electricAmber;
    } else {
      activePrimaryColor = isDark ? AppColors.neonLime : AppColors.electricViolet;
      activeSecondaryColor = isDark ? const Color(0xFF00FF88) : const Color(0xFF9333EA);
      glowColor = isDark ? AppColors.neonLime : AppColors.electricViolet;
    }

    final Color chassisBorder = isDark ? const Color(0xFF222222) : const Color(0xFFE2E2E2);
    final Color glassTrackFill = isDark ? const Color(0x18FFFFFF) : const Color(0x0A000000);
    final Color inactiveSegmentColor = isDark ? const Color(0xFF1C1C1C) : const Color(0xFFE8E8E8);

    // =========================================================================
    // 1. TACTICAL BREACH / HAZARD CONTAINMENT WAVE (ON BREACH)
    // =========================================================================
    if (isBreached) {
      final double wave1 = (0.12 + 0.38 * pulseProgress).clamp(0.05, 0.50);
      final double wave2 = (0.10 + 0.30 * (1.0 - pulseProgress)).clamp(0.05, 0.40);

      final Paint breachWavePaint1 = Paint()
        ..color = AppColors.doomRed.withOpacity(wave1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0);

      final Paint breachWavePaint2 = Paint()
        ..color = AppColors.doomRed.withOpacity(wave2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

      canvas.drawCircle(center, radius + 16 * pulseProgress, breachWavePaint1);
      canvas.drawCircle(center, radius - 10 * pulseProgress, breachWavePaint2);
    }

    // =========================================================================
    // 2. VOLUMETRIC THERMAL CORONA (Photonic Ambient Spatial Glow)
    // =========================================================================
    if (activeSweep > 0.05) {
      final double coronaOpacity = (0.12 + 0.22 * safeRemainingRatio * animationProgress).clamp(0.08, 0.38);
      final Paint coronaPaint = Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius + 20,
          [
            glowColor.withOpacity(coronaOpacity),
            glowColor.withOpacity(coronaOpacity * 0.4),
            Colors.transparent,
          ],
          [0.65, 0.85, 1.0],
        )
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, radius + 22, coronaPaint);
    }

    // =========================================================================
    // 3. OUTER PRECISION TELEMETRY BEZEL (CNC-Machined Housing)
    // =========================================================================
    final Paint bezelPaint = Paint()
      ..color = isBreached ? AppColors.doomRed.withOpacity(0.4) : chassisBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Outer Orbit Boundary Line
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + 15),
      startAngle - 0.04,
      sweepTotalAngle + 0.08,
      false,
      bezelPaint,
    );

    // Inner Channel Boundary Line
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 15),
      startAngle - 0.04,
      sweepTotalAngle + 0.08,
      false,
      bezelPaint,
    );

    // Outer Precision Telemetry Ticks (Major & Minor Vernier Scale)
    const int outerTickCount = 48;
    final Paint outerTickPaint = Paint()..strokeCap = StrokeCap.square;

    for (int i = 0; i <= outerTickCount; i++) {
      final double t = i / outerTickCount;
      final double angle = startAngle + (sweepTotalAngle * t);
      final bool isMajor = i % 6 == 0;
      final bool isMedium = i % 3 == 0 && !isMajor;

      final double tickLen = isMajor ? 6.0 : (isMedium ? 4.0 : 2.5);
      final double startR = radius + 15.0;
      final double endR = startR + tickLen;

      final Offset p1 = Offset(center.dx + startR * math.cos(angle), center.dy + startR * math.sin(angle));
      final Offset p2 = Offset(center.dx + endR * math.cos(angle), center.dy + endR * math.sin(angle));

      final bool isLit = t <= (safeRemainingRatio * animationProgress);
      outerTickPaint
        ..strokeWidth = isMajor ? 1.4 : 0.8
        ..color = isLit
            ? activePrimaryColor.withOpacity(isMajor ? 0.9 : 0.5)
            : (isDark ? const Color(0xFF333333) : const Color(0xFFCCCCCC));

      canvas.drawLine(p1, p2, outerTickPaint);
    }

    // =========================================================================
    // 4. BACKGROUND GLASS TRACK CHANNEL
    // =========================================================================
    final Paint trackChannelPaint = Paint()
      ..color = glassTrackFill
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22.0
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(dialRect, startAngle, sweepTotalAngle, false, trackChannelPaint);

    // =========================================================================
    // 5. 60-SEGMENT OPTICAL PRISM MATRIX (Precision Light Pipes)
    // =========================================================================
    const int segmentCount = 60;
    const double gapAngle = 0.010; // Angular gap between optical prism segments
    const double segmentAngle = (sweepTotalAngle - (gapAngle * (segmentCount - 1))) / segmentCount;

    final Paint segmentPaint = Paint()..style = PaintingStyle.stroke;
    final Paint segmentGlowPaint = Paint()..style = PaintingStyle.stroke;

    for (int i = 0; i < segmentCount; i++) {
      final double segmentProgress = (i + 1) / segmentCount;
      final double segStart = startAngle + (i * (segmentAngle + gapAngle));
      final bool isSegmentActive = segmentProgress <= (safeRemainingRatio * animationProgress);

      final double currentSegRatio = i / segmentCount;
      final Color segmentColor;
      if (isSegmentActive) {
        // Interpolate gradient across active segments
        segmentColor = Color.lerp(
          activeSecondaryColor,
          activePrimaryColor,
          currentSegRatio,
        )!;
      } else {
        segmentColor = inactiveSegmentColor;
      }

      // Height modulation (slight wave for automotive gauge feel)
      final double segWidth = (i % 5 == 0) ? 18.0 : 14.0;

      // Draw active luminous optical glow
      if (isSegmentActive) {
        final double glowIntensity = (0.25 + 0.35 * (1.0 - currentSegRatio)).clamp(0.2, 0.6);
        segmentGlowPaint
          ..color = segmentColor.withOpacity(glowIntensity)
          ..strokeWidth = segWidth + 4.0
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

        canvas.drawArc(dialRect, segStart, segmentAngle, false, segmentGlowPaint);
      }

      // Draw primary segment core
      segmentPaint
        ..color = isSegmentActive ? segmentColor : inactiveSegmentColor
        ..strokeWidth = segWidth
        ..maskFilter = null;

      canvas.drawArc(dialRect, segStart, segmentAngle, false, segmentPaint);

      // Glass Top Refraction Ridge on Active Segments
      if (isSegmentActive) {
        final Paint prismSpecularPaint = Paint()
          ..color = (isDark ? AppColors.pureWhite : AppColors.pureWhite).withOpacity(0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6;

        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius + (segWidth / 2) - 1.2),
          segStart,
          segmentAngle,
          false,
          prismSpecularPaint,
        );
      }
    }

    // =========================================================================
    // 6. CONTINUOUS SWEEP LIGHT RUNNER (Curved Sapphire Crystal Highlight)
    // =========================================================================
    if (activeSweep > 0.05) {
      final Paint activeArcRunner = Paint()
        ..shader = ui.Gradient.sweep(
          center,
          [
            activeSecondaryColor.withOpacity(0.2),
            activePrimaryColor.withOpacity(0.9),
            AppColors.pureWhite.withOpacity(0.95),
          ],
          [0.0, 0.85, 1.0],
          TileMode.clamp,
          startAngle,
          startAngle + activeSweep,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 8.5),
        startAngle,
        activeSweep,
        false,
        activeArcRunner,
      );
    }

    // =========================================================================
    // 7. HIGH-PRECISION LASER RETICLE NEEDLE (Vernier Apex Pointer)
    // =========================================================================
    final double pointerAngle = startAngle + activeSweep;
    final double pointerR = radius;

    final Offset needleCenter = Offset(
      center.dx + pointerR * math.cos(pointerAngle),
      center.dy + pointerR * math.sin(pointerAngle),
    );

    // Laser Reticle Bloom
    final Paint reticleBloom = Paint()
      ..color = activePrimaryColor.withOpacity(0.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
    canvas.drawCircle(needleCenter, 7.0, reticleBloom);

    // Precision Cross-Track Marker Line
    final double markerInnerR = radius - 16.0;
    final double markerOuterR = radius + 18.0;
    final Offset markerP1 = Offset(
      center.dx + markerInnerR * math.cos(pointerAngle),
      center.dy + markerInnerR * math.sin(pointerAngle),
    );
    final Offset markerP2 = Offset(
      center.dx + markerOuterR * math.cos(pointerAngle),
      center.dy + markerOuterR * math.sin(pointerAngle),
    );

    final Paint needleLinePaint = Paint()
      ..color = isDark ? AppColors.pureWhite : activePrimaryColor
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.square;

    canvas.drawLine(markerP1, markerP2, needleLinePaint);

    // Center Diamond Laser Vertex
    final Path diamondPath = Path();
    const double dSize = 4.0;
    diamondPath.moveTo(needleCenter.dx, needleCenter.dy - dSize);
    diamondPath.lineTo(needleCenter.dx + dSize, needleCenter.dy);
    diamondPath.lineTo(needleCenter.dx, needleCenter.dy + dSize);
    diamondPath.lineTo(needleCenter.dx - dSize, needleCenter.dy);
    diamondPath.close();

    final Paint diamondFill = Paint()
      ..color = isDark ? AppColors.pureWhite : AppColors.pitchBlack
      ..style = PaintingStyle.fill;
    canvas.drawPath(diamondPath, diamondFill);

    // =========================================================================
    // 8. INNER COCKPIT HUB CONCENTRIC CROSSHAIRS & GLASS MESH
    // =========================================================================
    final double innerHubRadius = radius - 26;
    final Paint hubBorderPaint = Paint()
      ..color = isBreached ? AppColors.doomRed.withOpacity(0.25) : chassisBorder.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, innerHubRadius, hubBorderPaint);

    // Precision Quadrant Crosshairs (Micro-Engravings)
    final Paint crosshairPaint = Paint()
      ..color = isDark ? const Color(0x33FFFFFF) : const Color(0x22000000)
      ..strokeWidth = 1.0;

    final double chOffset = innerHubRadius - 10;
    // Top, Bottom, Left, Right Crosshair Ticks
    canvas.drawLine(Offset(center.dx, center.dy - chOffset), Offset(center.dx, center.dy - chOffset + 5), crosshairPaint);
    canvas.drawLine(Offset(center.dx, center.dy + chOffset - 5), Offset(center.dx, center.dy + chOffset), crosshairPaint);
    canvas.drawLine(Offset(center.dx - chOffset, center.dy), Offset(center.dx - chOffset + 5, center.dy), crosshairPaint);
    canvas.drawLine(Offset(center.dx + chOffset - 5, center.dy), Offset(center.dx + chOffset, center.dy), crosshairPaint);
  }

  @override
  bool shouldRepaint(covariant SafeDialPainter oldDelegate) {
    return oldDelegate.currentSpend != currentSpend ||
        oldDelegate.dailyLimit != dailyLimit ||
        oldDelegate.animationProgress != animationProgress ||
        oldDelegate.pulseProgress != pulseProgress ||
        oldDelegate.isDark != isDark;
  }
}
