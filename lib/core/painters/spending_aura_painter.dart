import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Dynamic Weekly Spending Aura CustomPainter
/// High-Fidelity Glassy Brutalist smooth morphing fluid plasma canvas.
/// Blends Screaming Neon Lime (#C6FF33) and Deep Electric Violet (#7D39EB)
/// through complex trigonometric sine/cosine phase multipliers over continuous time.
class SpendingAuraPainter extends CustomPainter {
  final double animationValue; // 0.0 to 1.0 (continuous ticker)
  final double healthScore; // 0.0 (high doom spend) to 1.0 (disciplined)
  final int totalTransactions;

  SpendingAuraPainter({
    required this.animationValue,
    required this.healthScore,
    this.totalTransactions = 12,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    // 1. Deep Pitch Black Void Backdrop
    canvas.drawRect(rect, Paint()..color = AppColors.pitchBlack);

    final double t = animationValue * 2 * math.pi;

    // 2. Compute 5 Multi-Focal Plasma Nodes Driven by Trigonometric Phase Multipliers
    final Offset focal1 = Offset(
      size.width * (0.35 + 0.22 * math.sin(t * 1.0) + 0.08 * math.cos(t * 0.4)),
      size.height * (0.38 + 0.20 * math.cos(t * 1.2) + 0.08 * math.sin(t * 0.7)),
    );

    final Offset focal2 = Offset(
      size.width * (0.68 + 0.20 * math.cos(t * 0.9) - 0.10 * math.sin(t * 1.3)),
      size.height * (0.62 + 0.18 * math.sin(t * 1.1) + 0.08 * math.cos(t * 0.6)),
    );

    final Offset focal3 = Offset(
      size.width * (0.50 + 0.26 * math.sin(t * 1.4 + math.pi / 3)),
      size.height * (0.48 + 0.22 * math.cos(t * 1.3 + math.pi / 4)),
    );

    final Offset focal4 = Offset(
      size.width * (0.22 + 0.16 * math.cos(t * 0.75 + math.pi / 2)),
      size.height * (0.72 + 0.15 * math.sin(t * 0.85)),
    );

    final Offset focal5 = Offset(
      size.width * (0.78 + 0.15 * math.sin(t * 1.1 + math.pi / 6)),
      size.height * (0.28 + 0.18 * math.cos(t * 0.95)),
    );

    // 3. Palette Tokens: Screaming Neon Lime (#C6FF33) & Deep Electric Violet (#7D39EB)
    const Color limeToken = AppColors.neonLime;
    const Color violetToken = AppColors.electricViolet;
    final Color alertToken = healthScore < 0.35 ? AppColors.doomRed : AppColors.cyberCyan;

    // Node 1: Screaming Neon Lime Plasma Hub
    final Paint paintLime = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          (focal1.dx / size.width) * 2 - 1,
          (focal1.dy / size.height) * 2 - 1,
        ),
        radius: 0.95,
        colors: [
          limeToken.withOpacity(0.65),
          limeToken.withOpacity(0.20),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paintLime);

    // Node 2: Deep Electric Violet Volatility Plasma Hub
    final Paint paintViolet = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          (focal2.dx / size.width) * 2 - 1,
          (focal2.dy / size.height) * 2 - 1,
        ),
        radius: 0.90,
        colors: [
          violetToken.withOpacity(0.70),
          violetToken.withOpacity(0.25),
          Colors.transparent,
        ],
        stops: const [0.0, 0.60, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paintViolet);

    // Node 3: Harmonized Central Kinetic Energy Pulse
    final Paint paintCenter = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          (focal3.dx / size.width) * 2 - 1,
          (focal3.dy / size.height) * 2 - 1,
        ),
        radius: 0.70,
        colors: [
          (healthScore > 0.5 ? limeToken : alertToken).withOpacity(0.50),
          violetToken.withOpacity(0.30),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paintCenter);

    // Node 4: Secondary Lower Plasma Wave
    final Paint paintLower = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          (focal4.dx / size.width) * 2 - 1,
          (focal4.dy / size.height) * 2 - 1,
        ),
        radius: 0.60,
        colors: [
          violetToken.withOpacity(0.45),
          Colors.transparent,
        ],
        stops: const [0.0, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paintLower);

    // Node 5: Upper Luminous White-Lime Shimmer
    final Paint paintShimmer = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          (focal5.dx / size.width) * 2 - 1,
          (focal5.dy / size.height) * 2 - 1,
        ),
        radius: 0.50,
        colors: [
          AppColors.pureWhite.withOpacity(0.35),
          limeToken.withOpacity(0.15),
          Colors.transparent,
        ],
        stops: const [0.0, 0.40, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paintShimmer);

    // 4. Frosted Glass Overlay Wash
    final Paint frostedWash = Paint()
      ..color = AppColors.glassSurface
      ..style = PaintingStyle.fill;
    canvas.drawRect(rect, frostedWash);

    // 5. Brutalist 1.5px Boundary & Technical Corner Reticles
    final Paint borderPaint = Paint()
      ..color = AppColors.glassBorder
      ..strokeWidth = AppColors.borderWidth
      ..style = PaintingStyle.stroke;
    canvas.drawRect(rect, borderPaint);

    // Technical Corner Crosshairs
    const double crossSize = 8.0;
    final Paint crossPaint = Paint()
      ..color = AppColors.pureWhite
      ..strokeWidth = 1.5;

    // Top-Left
    canvas.drawLine(const Offset(4, 4), const Offset(4 + crossSize, 4), crossPaint);
    canvas.drawLine(const Offset(4, 4), const Offset(4, 4 + crossSize), crossPaint);
    // Top-Right
    canvas.drawLine(Offset(size.width - 4, 4), Offset(size.width - 4 - crossSize, 4), crossPaint);
    canvas.drawLine(Offset(size.width - 4, 4), Offset(size.width - 4, 4 + crossSize), crossPaint);
    // Bottom-Left
    canvas.drawLine(Offset(4, size.height - 4), Offset(4 + crossSize, size.height - 4), crossPaint);
    canvas.drawLine(Offset(4, size.height - 4), Offset(4, size.height - 4 - crossSize), crossPaint);
    // Bottom-Right
    canvas.drawLine(Offset(size.width - 4, size.height - 4), Offset(size.width - 4 - crossSize, size.height - 4), crossPaint);
    canvas.drawLine(Offset(size.width - 4, size.height - 4), Offset(size.width - 4, size.height - 4 - crossSize), crossPaint);
  }

  @override
  bool shouldRepaint(covariant SpendingAuraPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.healthScore != healthScore;
  }
}
