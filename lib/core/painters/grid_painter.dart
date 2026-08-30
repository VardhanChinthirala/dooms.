import 'technical_grid_painter.dart';

/// Architectural Background Grid Painter with Opacity Attenuation Guard
/// In Light Mode: forces grid opacity to <= 4%-6% (#111111 withOpacity 0.04)
/// In Dark Mode: subtle 8% opacity to prevent background contrast clutter.
class GridPainter extends TechnicalGridPainter {
  GridPainter({
    super.gridSize = 24.0,
    super.gridColor,
    super.showCrosshairs = true,
    super.isDark = true,
  });
}
