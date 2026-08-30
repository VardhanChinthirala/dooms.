import 'package:flutter/material.dart';

/// Crisp Vector Painter for Alternating Dashed Borders
/// Used across cards, input fields, and calibration viewports to signal an Active Mutation State.
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final List<double> dashPattern;
  final double borderRadius;

  const DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.dashPattern = const [6.0, 4.0],
    this.borderRadius = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    final halfStroke = strokeWidth / 2.0;
    final rect = Rect.fromLTWH(
      halfStroke,
      halfStroke,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final path = Path();
    if (borderRadius > 0) {
      path.addRRect(RRect.fromRectAndRadius(rect, Radius.circular(borderRadius)));
    } else {
      path.addRect(rect);
    }

    _drawDashedPath(canvas, path, paint, dashPattern);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path sourcePath,
    Paint paint,
    List<double> pattern,
  ) {
    if (pattern.isEmpty) {
      canvas.drawPath(sourcePath, paint);
      return;
    }

    final pathMetrics = sourcePath.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0.0;
      int patternIndex = 0;
      bool draw = true;

      while (distance < metric.length) {
        final currentSegmentLength = pattern[patternIndex % pattern.length];
        final nextDistance = distance + currentSegmentLength;

        if (draw) {
          final extractLength = nextDistance > metric.length ? metric.length - distance : currentSegmentLength;
          final segment = metric.extractPath(distance, distance + extractLength);
          canvas.drawPath(segment, paint);
        }

        distance = nextDistance;
        patternIndex++;
        draw = !draw;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.dashPattern != dashPattern;
  }
}
