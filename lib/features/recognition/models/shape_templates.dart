import 'dart:math' as math;
import 'dart:ui';

import '../services/mask.dart';
import '../services/stroke_normalizer.dart';

/// Shapes the child can trace. Every outline is generated from geometry, so
/// there is no image asset and no model to download.
enum TraceShape { circle, square, triangle, star, oval, rectangle }

extension TraceShapeInfo on TraceShape {
  String get label => switch (this) {
        TraceShape.circle => 'Circle',
        TraceShape.square => 'Square',
        TraceShape.triangle => 'Triangle',
        TraceShape.star => 'Star',
        TraceShape.oval => 'Oval',
        TraceShape.rectangle => 'Rectangle',
      };
}

Mask shapeMask(TraceShape shape, {int size = kGridSize}) {
  final mask = emptyMask(size);
  final c = size / 2;
  final r = size * 0.34;

  switch (shape) {
    case TraceShape.circle:
      _polyline(mask, [
        for (var i = 0; i <= 64; i++)
          Offset(
            c + math.cos(i / 64 * 2 * math.pi) * r,
            c + math.sin(i / 64 * 2 * math.pi) * r,
          ),
      ]);
    case TraceShape.oval:
      _polyline(mask, [
        for (var i = 0; i <= 64; i++)
          Offset(
            c + math.cos(i / 64 * 2 * math.pi) * r * 1.25,
            c + math.sin(i / 64 * 2 * math.pi) * r * 0.75,
          ),
      ]);
    case TraceShape.square:
      _polyline(mask, [
        Offset(c - r, c - r),
        Offset(c + r, c - r),
        Offset(c + r, c + r),
        Offset(c - r, c + r),
        Offset(c - r, c - r),
      ]);
    case TraceShape.rectangle:
      _polyline(mask, [
        Offset(c - r * 1.3, c - r * 0.7),
        Offset(c + r * 1.3, c - r * 0.7),
        Offset(c + r * 1.3, c + r * 0.7),
        Offset(c - r * 1.3, c + r * 0.7),
        Offset(c - r * 1.3, c - r * 0.7),
      ]);
    case TraceShape.triangle:
      _polyline(mask, [
        Offset(c, c - r * 1.15),
        Offset(c + r, c + r * 0.85),
        Offset(c - r, c + r * 0.85),
        Offset(c, c - r * 1.15),
      ]);
    case TraceShape.star:
      _polyline(mask, _starPoints(c, r, r * 0.45, 5));
  }
  return normalizeMask(mask, size: size);
}

List<Offset> _starPoints(double c, double outer, double inner, int points) {
  final list = <Offset>[];
  for (var i = 0; i <= points * 2; i++) {
    final radius = i.isEven ? outer : inner;
    final angle = -math.pi / 2 + i * math.pi / points;
    list.add(Offset(c + math.cos(angle) * radius, c + math.sin(angle) * radius));
  }
  return list;
}

void _polyline(Mask mask, List<Offset> points) {
  for (var i = 1; i < points.length; i++) {
    drawSegment(mask, points[i - 1], points[i]);
  }
}

/// A sample drawing that follows a shape, used by the tests and by the
/// "show me" hint animation.
List<List<Offset>> shapeStroke(TraceShape shape, {int size = kGridSize}) {
  final c = size / 2;
  final r = size * 0.34;
  switch (shape) {
    case TraceShape.circle:
      return [
        [
          for (var i = 0; i <= 48; i++)
            Offset(
              c + math.cos(i / 48 * 2 * math.pi) * r,
              c + math.sin(i / 48 * 2 * math.pi) * r,
            ),
        ],
      ];
    case TraceShape.oval:
      return [
        [
          for (var i = 0; i <= 48; i++)
            Offset(
              c + math.cos(i / 48 * 2 * math.pi) * r * 1.25,
              c + math.sin(i / 48 * 2 * math.pi) * r * 0.75,
            ),
        ],
      ];
    case TraceShape.square:
      return [
        [
          Offset(c - r, c - r),
          Offset(c + r, c - r),
          Offset(c + r, c + r),
          Offset(c - r, c + r),
          Offset(c - r, c - r),
        ],
      ];
    case TraceShape.rectangle:
      return [
        [
          Offset(c - r * 1.3, c - r * 0.7),
          Offset(c + r * 1.3, c - r * 0.7),
          Offset(c + r * 1.3, c + r * 0.7),
          Offset(c - r * 1.3, c + r * 0.7),
          Offset(c - r * 1.3, c - r * 0.7),
        ],
      ];
    case TraceShape.triangle:
      return [
        [
          Offset(c, c - r * 1.15),
          Offset(c + r, c + r * 0.85),
          Offset(c - r, c + r * 0.85),
          Offset(c, c - r * 1.15),
        ],
      ];
    case TraceShape.star:
      return [_starPoints(c, r, r * 0.45, 5)];
  }
}
