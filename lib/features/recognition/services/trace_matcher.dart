import 'dart:math' as math;

import 'distance_transform.dart';
import 'mask.dart';

/// How closely a drawing follows a target shape.
class TraceScore {
  /// 0..1, higher is closer to the target.
  final double total;

  /// Average distance (in grid pixels) from the child's ink to the target.
  final double inkDistance;

  /// How much of the target is covered by the child's ink (0..1).
  final double coverage;

  /// Number of grid cells the child painted.
  final int inkCells;

  const TraceScore({
    required this.total,
    required this.inkDistance,
    required this.coverage,
    required this.inkCells,
  });

  static const TraceScore empty = TraceScore(
    total: 0,
    inkDistance: double.infinity,
    coverage: 0,
    inkCells: 0,
  );
}

/// Compares two masks with a chamfer distance and a coverage term.
///
/// * Chamfer term: every ink cell of the drawing is measured against the
///   nearest target cell. Scribbling far away from the shape lowers this.
/// * Coverage term: every target cell is checked for nearby ink. Stopping
///   after one letter stroke leaves the rest uncovered and lowers this.
///
/// Neither term depends on stroke order, so children may draw a letter in
/// their own order and still be recognised.
TraceScore compareMasks({
  required Mask drawing,
  required Mask template,
  double maxDistance = 14,
  double coverageRadius = 2.5,
}) {
  final templateCells = <math.Point<int>>[];
  for (var y = 0; y < template.length; y++) {
    for (var x = 0; x < template.length; x++) {
      if (template[y][x]) templateCells.add(math.Point(x, y));
    }
  }
  if (templateCells.isEmpty) return TraceScore.empty;

  final drawingCells = <math.Point<int>>[];
  for (var y = 0; y < drawing.length; y++) {
    for (var x = 0; x < drawing.length; x++) {
      if (drawing[y][x]) drawingCells.add(math.Point(x, y));
    }
  }
  if (drawingCells.isEmpty) return TraceScore.empty;

  final toTemplate = distanceTransform(template);
  var sum = 0.0;
  for (final cell in drawingCells) {
    sum += toTemplate[cell.y][cell.x];
  }
  final average = sum / drawingCells.length;

  final toDrawing = distanceTransform(drawing);
  var covered = 0;
  for (final cell in templateCells) {
    if (toDrawing[cell.y][cell.x] <= coverageRadius) covered++;
  }
  final coverage = covered / templateCells.length;

  final inkScore = 1 - (average / maxDistance).clamp(0.0, 1.0);
  final total = (inkScore * 0.6 + coverage * 0.4).clamp(0.0, 1.0);

  return TraceScore(
    total: total,
    inkDistance: average,
    coverage: coverage,
    inkCells: drawingCells.length,
  );
}
