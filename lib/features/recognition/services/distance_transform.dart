import 'mask.dart';

/// Chamfer distance transform: for every cell, the distance to the nearest
/// ink pixel. Two passes (forward and backward) make this O(n²) per mask,
/// which is imperceptible at 64 x 64.
List<List<double>> distanceTransform(Mask mask) {
  final size = mask.length;
  const inf = 1e9;
  final d = List.generate(
    size,
    (y) => List.generate(size, (x) => mask[y][x] ? 0.0 : inf),
  );

  double at(int x, int y) {
    if (x < 0 || y < 0 || x >= size || y >= size) return inf;
    return d[y][x];
  }

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      var best = d[y][x];
      best = _min(best, at(x - 1, y) + 1);
      best = _min(best, at(x, y - 1) + 1);
      best = _min(best, at(x - 1, y - 1) + 1.4142);
      best = _min(best, at(x + 1, y - 1) + 1.4142);
      d[y][x] = best;
    }
  }

  for (var y = size - 1; y >= 0; y--) {
    for (var x = size - 1; x >= 0; x--) {
      var best = d[y][x];
      best = _min(best, at(x + 1, y) + 1);
      best = _min(best, at(x, y + 1) + 1);
      best = _min(best, at(x + 1, y + 1) + 1.4142);
      best = _min(best, at(x - 1, y + 1) + 1.4142);
      d[y][x] = best;
    }
  }
  return d;
}

double _min(double a, double b) => a < b ? a : b;
