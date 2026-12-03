import 'dart:math' as math;
import 'dart:ui';

/// Side of the square grid everything is compared on. 64 x 64 is small enough
/// to stay instant on a low-end tablet and detailed enough for letters.
const int kGridSize = 64;

/// Padding inside the grid, so a tall letter and a wide letter both keep all
/// their ink visible after scaling.
const double kGridMargin = 6;

/// Scales and centres a drawing inside the 0..64 grid, keeping its aspect
/// ratio. Returns an empty list when there is nothing to normalise.
List<List<Offset>> normalizeStrokes(
  List<List<Offset>> strokes, {
  int size = kGridSize,
  double margin = kGridMargin,
}) {
  final points = [for (final stroke in strokes) ...stroke];
  if (points.isEmpty) return const [];

  var minX = double.infinity, minY = double.infinity;
  var maxX = -double.infinity, maxY = -double.infinity;
  for (final p in points) {
    minX = math.min(minX, p.dx);
    minY = math.min(minY, p.dy);
    maxX = math.max(maxX, p.dx);
    maxY = math.max(maxY, p.dy);
  }

  final width = math.max(maxX - minX, 1.0);
  final height = math.max(maxY - minY, 1.0);
  final available = size - margin * 2;
  final scale = available / math.max(width, height);

  final drawnWidth = width * scale;
  final drawnHeight = height * scale;
  final offsetX = (size - drawnWidth) / 2;
  final offsetY = (size - drawnHeight) / 2;

  return [
    for (final stroke in strokes)
      [
        for (final p in stroke)
          Offset(
            offsetX + (p.dx - minX) * scale,
            offsetY + (p.dy - minY) * scale,
          ),
      ],
  ];
}
