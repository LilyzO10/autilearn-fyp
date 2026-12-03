import 'dart:math' as math;
import 'dart:ui';

import 'stroke_normalizer.dart';

/// A binary bitmap of ink. `true` means "there is ink here".
typedef Mask = List<List<bool>>;

Mask emptyMask([int size = kGridSize]) =>
    List.generate(size, (_) => List.filled(size, false));

/// Paints a drawing (already normalised to the grid) into a mask.
/// A one-pixel cross is used per sample so small finger jitter does not
/// create gaps in the line.
Mask rasterizeDrawing(List<List<Offset>> strokes, {int size = kGridSize}) {
  final mask = emptyMask(size);
  for (final stroke in strokes) {
    for (var i = 1; i < stroke.length; i++) {
      drawSegment(mask, stroke[i - 1], stroke[i]);
    }
    if (stroke.length == 1) _plot(mask, stroke.first);
  }
  return mask;
}

void drawSegment(Mask mask, Offset a, Offset b) {
  final steps = math.max((b.dx - a.dx).abs(), (b.dy - a.dy).abs()).ceil();
  if (steps <= 0) {
    _plot(mask, a);
    return;
  }
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    _plot(mask, Offset(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t));
  }
}

void _plot(Mask mask, Offset p) {
  final x = p.dx.round();
  final y = p.dy.round();
  for (var dy = -1; dy <= 1; dy++) {
    for (var dx = -1; dx <= 1; dx++) {
      final nx = x + dx;
      final ny = y + dy;
      if (nx < 0 || ny < 0 || ny >= mask.length || nx >= mask.length) continue;
      mask[ny][nx] = true;
    }
  }
}


/// Re-scales a mask so its ink fills the grid with the same margin used for
/// the child's drawing. Without this, a template drawn small would compare
/// badly with a child's drawing that was stretched to fill the box.
Mask normalizeMask(Mask source, {int size = kGridSize, double margin = kGridMargin}) {
  var minX = size, minY = size, maxX = -1, maxY = -1;
  for (var y = 0; y < source.length; y++) {
    for (var x = 0; x < source.length; x++) {
      if (!source[y][x]) continue;
      if (x < minX) minX = x;
      if (y < minY) minY = y;
      if (x > maxX) maxX = x;
      if (y > maxY) maxY = y;
    }
  }
  if (maxX < 0) return emptyMask(size);

  final width = math.max(maxX - minX + 1, 1);
  final height = math.max(maxY - minY + 1, 1);
  final available = size - margin * 2;
  final scale = available / math.max(width, height);
  final drawnWidth = width * scale;
  final drawnHeight = height * scale;
  final offsetX = (size - drawnWidth) / 2;
  final offsetY = (size - drawnHeight) / 2;

  final result = emptyMask(size);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final sx = ((x - offsetX) / scale + minX).round();
      final sy = ((y - offsetY) / scale + minY).round();
      if (sx < 0 || sy < 0 || sy >= source.length || sx >= source.length) {
        continue;
      }
      if (source[sy][sx]) result[y][x] = true;
    }
  }
  return result;
}
