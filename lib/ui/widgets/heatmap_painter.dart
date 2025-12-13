import 'package:flutter/material.dart';

import 'dart:ui' as ui;

class HeatmapPainter extends CustomPainter {
  final List<List<double>> heatmap;

  HeatmapPainter(this.heatmap);

  @override
  void paint(Canvas canvas, Size size) {
    if (heatmap.isEmpty) return;

    final int rows = heatmap.length;
    final int cols = heatmap[0].length;

    // We need at least 2x2 to draw a mesh
    if (rows < 2 || cols < 2) return;

    final List<Offset> positions = [];
    final List<Color> colors = [];
    final List<int> indices = [];

    // 1. Generate Vertices (7x7 points map to edges of the area)
    // We treat the data points as the vertices of the mesh
    final double cellWidth = size.width / (cols - 1);
    final double cellHeight = size.height / (rows - 1);

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        // Position
        positions.add(Offset(j * cellWidth, i * cellHeight));

        // Color extraction (Similar logic to before but per-vertex)
        final double value = heatmap[i][j];
        // Smoother opacity curve
        final double opacity = (value * 0.7).clamp(0.0, 0.7);

        Color color;
        // Use a smoother gradient spectrum: Blue -> Green -> Yellow -> Red
        if (value < 0.2) {
          color = Colors.transparent; // Hide very low confidence
        } else if (value < 0.4) {
          color = Colors.blue.withValues(alpha: opacity);
        } else if (value < 0.6) {
          color = Colors.green.withValues(alpha: opacity);
        } else if (value < 0.8) {
          color = Colors.orange.withValues(alpha: opacity);
        } else {
          color = Colors.red.withValues(alpha: opacity);
        }
        colors.add(color);
      }
    }

    // 2. Generate Indices (Triangle Strip or list of triangles)
    // For a grid of R rows and C cols, we have (R-1)*(C-1) quads.
    // Each quad is 2 triangles.
    for (int i = 0; i < rows - 1; i++) {
      for (int j = 0; j < cols - 1; j++) {
        final int topLeft = i * cols + j;
        final int topRight = topLeft + 1;
        final int bottomLeft = (i + 1) * cols + j;
        final int bottomRight = bottomLeft + 1;

        // Triangle 1 (Top-Left, Top-Right, Bottom-Left)
        indices.add(topLeft);
        indices.add(topRight);
        indices.add(bottomLeft);

        // Triangle 2 (Top-Right, Bottom-Right, Bottom-Left)
        indices.add(topRight);
        indices.add(bottomRight);
        indices.add(bottomLeft);
      }
    }

    final vertices = ui.Vertices(
      ui.VertexMode.triangles,
      positions,
      colors: colors,
      indices: indices,
    );

    final paint = Paint(); // No specific style needed for vertices generally
    canvas.drawVertices(vertices, BlendMode.srcOver, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
