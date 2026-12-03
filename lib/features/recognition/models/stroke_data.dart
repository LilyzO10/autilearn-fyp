import 'dart:ui';

/// One continuous finger stroke, in the coordinate space of the tracing box.
class StrokeData {
  final List<Offset> points;
  const StrokeData(this.points);

  bool get isEmpty => points.isEmpty;
}

/// Everything the child drew in one attempt.
class DrawingData {
  final List<List<Offset>> strokes;
  const DrawingData(this.strokes);

  int get pointCount =>
      strokes.fold(0, (sum, stroke) => sum + stroke.length);

  bool get isEmpty => pointCount == 0;

  /// Flattens the strokes in the order they were drawn.
  List<Offset> get allPoints =>
      [for (final stroke in strokes) ...stroke];
}
