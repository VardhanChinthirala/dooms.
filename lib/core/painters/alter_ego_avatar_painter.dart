import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Phase 2: High-Fidelity Reactive Cyber-Brutalist Alter-Ego Avatar Vector Painter
/// - Sleek character mark with layered streetwear hair geometry and dynamic symmetry.
/// - Distinct cyberpunk visor with sharp tracking lines and HUD reticle grid.
/// - Seamless mood progression tween from Optimal/Happy (0.0) to Chaos/Over-Budget (1.0).
/// - High contrast rendering across Obsidian Void (Dark) and Acid Paper (Light) themes.
class AlterEgoAvatarPainter extends CustomPainter {
  final double moodProgression; // 0.0 (Happy / On-Track) to 1.0 (Chaos / Over-Budget)
  final double animationValue; // Continuous phase [0.0..1.0] for breathing & rotation
  final bool isDark;

  AlterEgoAvatarPainter({
    required this.moodProgression,
    required this.animationValue,
    this.isDark = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    // Active color tokens
    final Color primaryAccent = isDark
        ? Color.lerp(AppColors.neonLime, AppColors.electricViolet, moodProgression)!
        : Color.lerp(AppColors.electricViolet, AppColors.doomRed, moodProgression)!;

    final Color secondaryAccent = isDark
        ? Color.lerp(AppColors.pureWhite, AppColors.electricViolet, moodProgression)!
        : Color.lerp(AppColors.matteCharcoal, AppColors.electricViolet, moodProgression)!;

    // 1. Soft Ambient Halo Aura
    _drawAmbientHalo(canvas, center, radius, primaryAccent);

    // 2. Futuristic Segmented Orbital Tracker Ring
    _drawOrbitalTracker(canvas, center, radius, primaryAccent);

    // 3. Layered Modern Streetwear Hair & Silhouette
    _drawStreetwearHair(canvas, center, radius, primaryAccent);

    // 4. Chiseled Geometric Cybernetic Face Plate
    _drawFacePlate(canvas, center, radius, primaryAccent, secondaryAccent);

    // 5. Distinct Cyberpunk Visor with Sharp Tracking Lines
    _drawCyberpunkVisor(canvas, center, radius, primaryAccent);

    // 6. Reactive Dynamic Expression (Smirk vs Glitch Tremor)
    _drawMouthExpression(canvas, center, radius, secondaryAccent);
  }

  void _drawAmbientHalo(Canvas canvas, Offset center, double radius, Color accent) {
    final double pulse = math.sin(animationValue * 2 * math.pi) * 0.12 + 0.88;
    final double auraRadius = radius * 0.96 * pulse;

    final Paint glowPaint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        auraRadius,
        [
          accent.withOpacity(isDark ? 0.35 : 0.20),
          accent.withOpacity(isDark ? 0.10 : 0.05),
          Colors.transparent,
        ],
        [0.0, 0.60, 1.0],
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);

    canvas.drawCircle(center, auraRadius, glowPaint);
  }

  void _drawOrbitalTracker(Canvas canvas, Offset center, double radius, Color accent) {
    final double trackerRadius = radius * 0.90;
    final double rotation = animationValue * 2 * math.pi;

    final Paint orbitPaint = Paint()
      ..color = accent.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const int segments = 24;
    for (int i = 0; i < segments; i++) {
      if (i % 3 == 0) continue; // Digital gap
      final double angle = (i * 2 * math.pi / segments) + rotation;
      final double x1 = center.dx + trackerRadius * math.cos(angle);
      final double y1 = center.dy + trackerRadius * math.sin(angle);
      final double x2 = center.dx + (trackerRadius - (i % 6 == 0 ? 7 : 4)) * math.cos(angle);
      final double y2 = center.dy + (trackerRadius - (i % 6 == 0 ? 7 : 4)) * math.sin(angle);
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), orbitPaint);
    }
  }

  void _drawStreetwearHair(Canvas canvas, Offset center, double radius, Color accent) {
    final double breathY = math.sin(animationValue * 2 * math.pi) * 2.5;
    final Offset headCenter = Offset(center.dx, center.dy - 6 + breathY);
    final double w = radius * 0.86;
    final double h = radius * 0.96;

    // Back layered hood / hair silhouette
    final Path hairPath = Path();
    hairPath.moveTo(headCenter.dx - w * 0.60, headCenter.dy + h * 0.45);
    hairPath.lineTo(headCenter.dx - w * 0.65, headCenter.dy - h * 0.15);
    hairPath.lineTo(headCenter.dx - w * 0.40, headCenter.dy - h * 0.55);
    hairPath.lineTo(headCenter.dx - w * 0.10, headCenter.dy - h * 0.62);
    hairPath.lineTo(headCenter.dx + w * 0.20, headCenter.dy - h * 0.58);
    hairPath.lineTo(headCenter.dx + w * 0.55, headCenter.dy - h * 0.35);
    hairPath.lineTo(headCenter.dx + w * 0.65, headCenter.dy + h * 0.45);
    hairPath.lineTo(headCenter.dx + w * 0.40, headCenter.dy + h * 0.55);
    hairPath.lineTo(headCenter.dx - w * 0.40, headCenter.dy + h * 0.55);
    hairPath.close();

    final Paint hairFill = Paint()
      ..color = isDark ? const Color(0xFF141414) : const Color(0xFFE8E8E2)
      ..style = PaintingStyle.fill;
    canvas.drawPath(hairPath, hairFill);

    final Paint hairBorder = Paint()
      ..color = isDark ? AppColors.pureWhite.withOpacity(0.85) : AppColors.matteCharcoal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(hairPath, hairBorder);

    // Front streetwear bangs / geometric locks
    final Path bangsPath = Path();
    bangsPath.moveTo(headCenter.dx - w * 0.45, headCenter.dy - h * 0.30);
    bangsPath.lineTo(headCenter.dx - w * 0.20, headCenter.dy - h * 0.12);
    bangsPath.lineTo(headCenter.dx - w * 0.10, headCenter.dy - h * 0.32);
    bangsPath.lineTo(headCenter.dx + w * 0.15, headCenter.dy - h * 0.16);
    bangsPath.lineTo(headCenter.dx + w * 0.30, headCenter.dy - h * 0.30);
    bangsPath.lineTo(headCenter.dx + w * 0.48, headCenter.dy - h * 0.18);

    final Paint bangsPaint = Paint()
      ..color = isDark ? const Color(0xFF222222) : const Color(0xFFD4D4CE)
      ..style = PaintingStyle.fill;
    canvas.drawPath(bangsPath, bangsPaint);

    final Paint bangsLinePaint = Paint()
      ..color = accent.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(bangsPath, bangsLinePaint);
  }

  void _drawFacePlate(Canvas canvas, Offset center, double radius, Color accent, Color secondary) {
    final double breathY = math.sin(animationValue * 2 * math.pi) * 2.5;
    final Offset headCenter = Offset(center.dx, center.dy - 6 + breathY);
    final double fw = radius * 0.72;
    final double fh = radius * 0.76;

    // Chiseled angular jawline
    final Path jawPath = Path();
    jawPath.moveTo(headCenter.dx - fw * 0.50, headCenter.dy - fh * 0.25);
    jawPath.lineTo(headCenter.dx + fw * 0.50, headCenter.dy - fh * 0.25);
    jawPath.lineTo(headCenter.dx + fw * 0.45, headCenter.dy + fh * 0.20);
    jawPath.lineTo(headCenter.dx + fw * 0.20, headCenter.dy + fh * 0.50);
    jawPath.lineTo(headCenter.dx - fw * 0.20, headCenter.dy + fh * 0.50);
    jawPath.lineTo(headCenter.dx - fw * 0.45, headCenter.dy + fh * 0.20);
    jawPath.close();

    final Paint faceFill = Paint()
      ..color = isDark ? AppColors.pitchBlack : AppColors.pureWhite
      ..style = PaintingStyle.fill;
    canvas.drawPath(jawPath, faceFill);

    final Paint faceBorder = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(jawPath, faceBorder);

    // Cybernetic cheek seam accents
    final Paint seamPaint = Paint()
      ..color = accent.withOpacity(0.5)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(headCenter.dx - fw * 0.38, headCenter.dy + fh * 0.05),
      Offset(headCenter.dx - fw * 0.22, headCenter.dy + fh * 0.22),
      seamPaint,
    );
    canvas.drawLine(
      Offset(headCenter.dx + fw * 0.38, headCenter.dy + fh * 0.05),
      Offset(headCenter.dx + fw * 0.22, headCenter.dy + fh * 0.22),
      seamPaint,
    );
  }

  void _drawCyberpunkVisor(Canvas canvas, Offset center, double radius, Color accent) {
    final double breathY = math.sin(animationValue * 2 * math.pi) * 2.5;
    final Offset headCenter = Offset(center.dx, center.dy - 6 + breathY);
    final double vw = radius * 0.68;
    final double vh = radius * 0.24;

    final Rect visorRect = Rect.fromCenter(
      center: Offset(headCenter.dx, headCenter.dy - 8),
      width: vw,
      height: vh,
    );

    // Hexagonal cut visor plate
    final Path visorPath = Path();
    visorPath.moveTo(visorRect.left + 8, visorRect.top);
    visorPath.lineTo(visorRect.right - 8, visorRect.top);
    visorPath.lineTo(visorRect.right, visorRect.top + 8);
    visorPath.lineTo(visorRect.right - 6, visorRect.bottom);
    visorPath.lineTo(visorRect.left + 6, visorRect.bottom);
    visorPath.lineTo(visorRect.left, visorRect.top + 8);
    visorPath.close();

    final Paint visorFill = Paint()
      ..color = isDark
          ? (moodProgression > 0.5 ? const Color(0xFF2A0845) : const Color(0xFF0D2818))
          : (moodProgression > 0.5 ? const Color(0xFFF3E8FF) : const Color(0xFFF0FDF4))
      ..style = PaintingStyle.fill;
    canvas.drawPath(visorPath, visorFill);

    final Paint visorOutline = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(visorPath, visorOutline);

    // SHARP HUD TRACKING LINES & RETICLE
    final Paint hudPaint = Paint()
      ..color = accent.withOpacity(0.9)
      ..strokeWidth = 1.2;

    // Horizontal tracking scan line
    final double scanY = visorRect.top + (visorRect.height * (0.35 + 0.30 * math.sin(animationValue * 2 * math.pi)));
    canvas.drawLine(
      Offset(visorRect.left + 10, scanY),
      Offset(visorRect.right - 10, scanY),
      hudPaint,
    );

    // Vertical Reticle division marks
    canvas.drawLine(
      Offset(headCenter.dx - 18, visorRect.top + 4),
      Offset(headCenter.dx - 18, visorRect.bottom - 4),
      hudPaint..color = accent.withOpacity(0.5),
    );
    canvas.drawLine(
      Offset(headCenter.dx + 18, visorRect.top + 4),
      Offset(headCenter.dx + 18, visorRect.bottom - 4),
      hudPaint..color = accent.withOpacity(0.5),
    );

    if (moodProgression < 0.5) {
      // Confident Glint Bar
      final Paint glintPaint = Paint()
        ..color = (isDark ? AppColors.pureWhite : accent).withOpacity(0.85)
        ..strokeWidth = 2.0;
      canvas.drawLine(
        Offset(visorRect.left + 12, visorRect.bottom - 5),
        Offset(visorRect.left + 28, visorRect.top + 5),
        glintPaint,
      );
    } else {
      // Chaos Glitch Waveform Spikes
      final Path glitchPath = Path();
      glitchPath.moveTo(visorRect.left + 8, visorRect.center.dy);
      glitchPath.lineTo(headCenter.dx - 12, visorRect.center.dy - 6);
      glitchPath.lineTo(headCenter.dx - 4, visorRect.center.dy + 7);
      glitchPath.lineTo(headCenter.dx + 6, visorRect.center.dy - 7);
      glitchPath.lineTo(headCenter.dx + 14, visorRect.center.dy + 5);
      glitchPath.lineTo(visorRect.right - 8, visorRect.center.dy);

      final Paint glitchPaint = Paint()
        ..color = AppColors.doomRed
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawPath(glitchPath, glitchPaint);
    }
  }

  void _drawMouthExpression(Canvas canvas, Offset center, double radius, Color secondary) {
    final double breathY = math.sin(animationValue * 2 * math.pi) * 2.5;
    final Offset headCenter = Offset(center.dx, center.dy - 6 + breathY);

    final Paint mouthPaint = Paint()
      ..color = secondary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4;

    if (moodProgression < 0.5) {
      // Confident Cyberpunk Smirk
      final Path smirkPath = Path();
      smirkPath.moveTo(headCenter.dx - 10, headCenter.dy + 18);
      smirkPath.quadraticBezierTo(
        headCenter.dx + 2,
        headCenter.dy + 25,
        headCenter.dx + 16,
        headCenter.dy + 17,
      );
      canvas.drawPath(smirkPath, mouthPaint);

      // Micro cyber dot accent
      final Paint dotPaint = Paint()
        ..color = isDark ? AppColors.neonLime : AppColors.electricViolet
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(headCenter.dx + 19, headCenter.dy + 17), 1.8, dotPaint);
    } else {
      // Chaos Tremor Expression
      final Path tremorPath = Path();
      tremorPath.moveTo(headCenter.dx - 14, headCenter.dy + 20);
      tremorPath.quadraticBezierTo(
        headCenter.dx - 7,
        headCenter.dy + 25,
        headCenter.dx,
        headCenter.dy + 20,
      );
      tremorPath.quadraticBezierTo(
        headCenter.dx + 7,
        headCenter.dy + 15,
        headCenter.dx + 14,
        headCenter.dy + 21,
      );
      canvas.drawPath(tremorPath, mouthPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AlterEgoAvatarPainter oldDelegate) {
    return oldDelegate.moodProgression != moodProgression ||
        oldDelegate.animationValue != animationValue ||
        oldDelegate.isDark != isDark;
  }
}
