import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Hand-authored letter and digit stroke order in a 0..100 box.
///
/// These are the "how to write it" clues: each inner list is one stroke, drawn
/// in order. They are hand-authored skeletons, not font outlines, so the
/// arrows can show where a stroke starts and which way it goes.
const Map<String, List<List<Offset>>> kStrokeHints = {
  'A': [
    [Offset(18, 86), Offset(50, 14)],
    [Offset(50, 14), Offset(82, 86)],
    [Offset(32, 58), Offset(68, 58)],
  ],
  'B': [
    [Offset(30, 14), Offset(30, 86)],
    [
      Offset(30, 14),
      Offset(60, 14),
      Offset(72, 26),
      Offset(60, 38),
      Offset(30, 38),
    ],
    [
      Offset(30, 38),
      Offset(64, 38),
      Offset(76, 52),
      Offset(64, 68),
      Offset(30, 68),
    ],
  ],
  'C': [
    [
      Offset(76, 24),
      Offset(64, 14),
      Offset(46, 12),
      Offset(32, 22),
      Offset(26, 40),
      Offset(26, 60),
      Offset(32, 78),
      Offset(46, 88),
      Offset(64, 86),
      Offset(76, 76),
    ],
  ],
  'D': [
    [Offset(30, 14), Offset(30, 86)],
    [
      Offset(30, 14),
      Offset(58, 16),
      Offset(74, 32),
      Offset(78, 50),
      Offset(74, 68),
      Offset(58, 84),
      Offset(30, 86),
    ],
  ],
  'E': [
    [Offset(30, 14), Offset(30, 86)],
    [Offset(30, 14), Offset(74, 14)],
    [Offset(30, 50), Offset(68, 50)],
    [Offset(30, 86), Offset(74, 86)],
  ],
  'F': [
    [Offset(30, 14), Offset(30, 86)],
    [Offset(30, 14), Offset(74, 14)],
    [Offset(30, 50), Offset(66, 50)],
  ],
  'G': [
    [
      Offset(78, 26),
      Offset(64, 14),
      Offset(46, 12),
      Offset(32, 22),
      Offset(26, 40),
      Offset(26, 60),
      Offset(32, 78),
      Offset(46, 88),
      Offset(64, 86),
      Offset(76, 76),
      Offset(76, 54),
      Offset(58, 54),
    ],
  ],
  'H': [
    [Offset(30, 14), Offset(30, 86)],
    [Offset(72, 14), Offset(72, 86)],
    [Offset(30, 50), Offset(72, 50)],
  ],
  'I': [
    [Offset(32, 14), Offset(68, 14)],
    [Offset(50, 14), Offset(50, 86)],
    [Offset(32, 86), Offset(68, 86)],
  ],
  'J': [
    [
      Offset(66, 14),
      Offset(66, 66),
      Offset(60, 80),
      Offset(48, 86),
      Offset(36, 82),
      Offset(30, 72),
    ],
  ],
  'K': [
    [Offset(30, 14), Offset(30, 86)],
    [Offset(72, 14), Offset(32, 50)],
    [Offset(44, 42), Offset(74, 86)],
  ],
  'L': [
    [Offset(32, 14), Offset(32, 86)],
    [Offset(32, 86), Offset(72, 86)],
  ],
  'M': [
    [Offset(26, 86), Offset(26, 14)],
    [Offset(26, 14), Offset(50, 54)],
    [Offset(50, 54), Offset(74, 14)],
    [Offset(74, 14), Offset(74, 86)],
  ],
  'N': [
    [Offset(28, 86), Offset(28, 14)],
    [Offset(28, 14), Offset(72, 86)],
    [Offset(72, 86), Offset(72, 14)],
  ],
  'O': [
    [
      Offset(50, 12),
      Offset(32, 20),
      Offset(24, 38),
      Offset(24, 62),
      Offset(32, 80),
      Offset(50, 88),
      Offset(68, 80),
      Offset(76, 62),
      Offset(76, 38),
      Offset(68, 20),
      Offset(50, 12),
    ],
  ],
  'P': [
    [Offset(30, 14), Offset(30, 86)],
    [
      Offset(30, 14),
      Offset(62, 14),
      Offset(76, 28),
      Offset(62, 44),
      Offset(30, 44),
    ],
  ],
  'Q': [
    [
      Offset(50, 12),
      Offset(32, 20),
      Offset(24, 38),
      Offset(24, 62),
      Offset(32, 80),
      Offset(50, 88),
      Offset(68, 80),
      Offset(76, 62),
      Offset(76, 38),
      Offset(68, 20),
      Offset(50, 12),
    ],
    [Offset(62, 70), Offset(80, 90)],
  ],
  'R': [
    [Offset(30, 14), Offset(30, 86)],
    [
      Offset(30, 14),
      Offset(62, 14),
      Offset(76, 28),
      Offset(62, 44),
      Offset(30, 44),
    ],
    [Offset(44, 44), Offset(74, 86)],
  ],
  'S': [
    [
      Offset(74, 24),
      Offset(60, 14),
      Offset(42, 14),
      Offset(30, 24),
      Offset(32, 38),
      Offset(48, 46),
      Offset(66, 52),
      Offset(76, 64),
      Offset(72, 78),
      Offset(58, 86),
      Offset(40, 86),
      Offset(28, 78),
    ],
  ],
  'T': [
    [Offset(26, 14), Offset(74, 14)],
    [Offset(50, 14), Offset(50, 86)],
  ],
  'U': [
    [
      Offset(28, 14),
      Offset(28, 62),
      Offset(34, 78),
      Offset(50, 86),
      Offset(66, 78),
      Offset(72, 62),
      Offset(72, 14),
    ],
  ],
  'V': [
    [Offset(26, 14), Offset(50, 86)],
    [Offset(50, 86), Offset(74, 14)],
  ],
  'W': [
    [Offset(22, 14), Offset(36, 86)],
    [Offset(36, 86), Offset(50, 36)],
    [Offset(50, 36), Offset(64, 86)],
    [Offset(64, 86), Offset(78, 14)],
  ],
  'X': [
    [Offset(28, 14), Offset(72, 86)],
    [Offset(72, 14), Offset(28, 86)],
  ],
  'Y': [
    [Offset(30, 14), Offset(50, 50)],
    [Offset(70, 14), Offset(50, 50)],
    [Offset(50, 50), Offset(50, 86)],
  ],
  'Z': [
    [Offset(28, 14), Offset(72, 14)],
    [Offset(72, 14), Offset(28, 86)],
    [Offset(28, 86), Offset(72, 86)],
  ],
  '0': [
    [
      Offset(50, 12),
      Offset(32, 20),
      Offset(24, 38),
      Offset(24, 62),
      Offset(32, 80),
      Offset(50, 88),
      Offset(68, 80),
      Offset(76, 62),
      Offset(76, 38),
      Offset(68, 20),
      Offset(50, 12),
    ],
  ],
  '1': [
    [Offset(38, 26), Offset(52, 14)],
    [Offset(52, 14), Offset(52, 86)],
    [Offset(34, 86), Offset(70, 86)],
  ],
  '2': [
    [
      Offset(28, 26),
      Offset(40, 14),
      Offset(58, 14),
      Offset(70, 26),
      Offset(66, 40),
      Offset(28, 86),
      Offset(72, 86),
    ],
  ],
  '3': [
    [
      Offset(28, 20),
      Offset(42, 12),
      Offset(60, 14),
      Offset(70, 26),
      Offset(62, 42),
      Offset(50, 46),
      Offset(64, 50),
      Offset(72, 64),
      Offset(64, 80),
      Offset(48, 86),
      Offset(30, 78),
    ],
  ],
  '4': [
    [Offset(64, 86), Offset(64, 14)],
    [Offset(64, 14), Offset(26, 60)],
    [Offset(26, 60), Offset(76, 60)],
  ],
  '5': [
    [Offset(72, 14), Offset(34, 14)],
    [Offset(34, 14), Offset(30, 44)],
    [
      Offset(46, 40),
      Offset(62, 42),
      Offset(72, 54),
      Offset(70, 70),
      Offset(58, 84),
      Offset(40, 86),
      Offset(28, 80),
    ],
  ],
  '6': [
    [
      Offset(66, 16),
      Offset(52, 14),
      Offset(38, 24),
      Offset(30, 44),
      Offset(30, 64),
      Offset(38, 80),
      Offset(54, 86),
      Offset(66, 78),
      Offset(70, 64),
      Offset(62, 50),
      Offset(46, 50),
      Offset(32, 62),
    ],
  ],
  '7': [
    [Offset(28, 14), Offset(74, 14)],
    [Offset(74, 14), Offset(44, 86)],
  ],
  '10': [
    [Offset(20, 26), Offset(28, 14)],
    [Offset(28, 14), Offset(28, 86)],
    [Offset(16, 86), Offset(36, 86)],
    [
      Offset(72, 14),
      Offset(60, 20),
      Offset(56, 38),
      Offset(56, 62),
      Offset(60, 80),
      Offset(72, 88),
      Offset(84, 80),
      Offset(88, 62),
      Offset(88, 38),
      Offset(84, 20),
      Offset(72, 14),
    ],
  ],
  '9': [
    [
      Offset(34, 84),
      Offset(48, 86),
      Offset(62, 76),
      Offset(70, 56),
      Offset(70, 36),
      Offset(62, 20),
      Offset(46, 14),
      Offset(34, 22),
      Offset(30, 36),
      Offset(38, 50),
      Offset(54, 50),
      Offset(68, 38),
    ],
  ],
};

final List<List<Offset>> _eightStrokeHints = [
  _sampleCubicPath([
    [Offset(50, 12), Offset(36, 12), Offset(26, 20), Offset(26, 31)],
    [Offset(26, 31), Offset(26, 42), Offset(36, 50), Offset(50, 50)],
    [Offset(50, 50), Offset(64, 50), Offset(74, 42), Offset(74, 31)],
    [Offset(74, 31), Offset(74, 20), Offset(64, 12), Offset(50, 12)],
  ]),
  _sampleCubicPath([
    [Offset(50, 50), Offset(36, 50), Offset(24, 60), Offset(24, 72)],
    [Offset(24, 72), Offset(24, 84), Offset(36, 88), Offset(50, 88)],
    [Offset(50, 88), Offset(64, 88), Offset(76, 84), Offset(76, 72)],
    [Offset(76, 72), Offset(76, 60), Offset(64, 50), Offset(50, 50)],
  ]),
];

List<Offset> _sampleCubicPath(
  List<List<Offset>> curves, {
  int stepsPerCurve = 16,
}) {
  final points = <Offset>[];
  for (final curve in curves) {
    final start = curve[0];
    final control1 = curve[1];
    final control2 = curve[2];
    final end = curve[3];
    for (var step = points.isEmpty ? 0 : 1; step <= stepsPerCurve; step++) {
      final t = step / stepsPerCurve;
      final inverse = 1 - t;
      points.add(
        start * (inverse * inverse * inverse) +
            control1 * (3 * inverse * inverse * t) +
            control2 * (3 * inverse * t * t) +
            end * (t * t * t),
      );
    }
  }
  return points;
}

/// One symbol's strokes, or null when the symbol has no clue yet.
List<List<Offset>>? strokesFor(String symbol) =>
    symbol == '8' ? _eightStrokeHints : kStrokeHints[symbol];

/// Paints a dotted "start here" clue over the pale guide.
class StrokeHintPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final double progress; // 0..1 through the whole sequence
  final Color colour;
  final double coordinateSize;

  StrokeHintPainter({
    required this.strokes,
    required this.progress,
    this.colour = const Color(0xFFF07A4F),
    this.coordinateSize = 100,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (strokes.isEmpty) return;
    canvas.save();
    canvas.scale(size.width / coordinateSize, size.height / coordinateSize);

    final perStroke = 1 / strokes.length;
    final current = ((progress / perStroke).floor()).clamp(
      0,
      strokes.length - 1,
    );
    final local = ((progress - current * perStroke) / perStroke).clamp(
      0.0,
      1.0,
    );
    final dots = Paint()..color = colour;
    const dotSpacing = 3.0;
    const dotRadius = 1.0;

    for (var i = 0; i <= current; i++) {
      final stroke = strokes[i];
      if (stroke.length < 2) continue;
      final fraction = i < current ? 1.0 : local;
      final length = _length(stroke);
      final revealed = length * fraction;
      for (var distance = 0.0; distance < revealed; distance += dotSpacing) {
        canvas.drawCircle(_pointAtDistance(stroke, distance), dotRadius, dots);
      }
      if (fraction == 1) {
        canvas.drawCircle(_pointAtDistance(stroke, revealed), dotRadius, dots);
      }
    }

    final activeStroke = strokes[current];
    if (activeStroke.length >= 2) {
      if (progress < 1) {
        final distance = _length(activeStroke) * local;
        _arrow(
          canvas,
          _pointAtDistance(activeStroke, distance),
          _pointAtDistance(activeStroke, distance + 2),
          colour,
        );
      } else {
        _arrow(canvas, activeStroke.first, activeStroke[1], colour);
      }
    }

    canvas.restore();
  }

  double _length(List<Offset> points) {
    var length = 0.0;
    for (var i = 1; i < points.length; i++) {
      length += (points[i] - points[i - 1]).distance;
    }
    return length;
  }

  Offset _pointAtDistance(List<Offset> points, double distance) {
    var remaining = distance;
    for (var i = 1; i < points.length; i++) {
      final segment = (points[i] - points[i - 1]).distance;
      if (remaining <= segment) {
        final fraction = segment == 0 ? 0.0 : remaining / segment;
        return Offset.lerp(points[i - 1], points[i], fraction)!;
      }
      remaining -= segment;
    }
    return points.last;
  }

  void _arrow(Canvas canvas, Offset tip, Offset towards, Color color) {
    final dx = towards.dx - tip.dx;
    final dy = towards.dy - tip.dy;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length < 1) return;
    final ux = dx / length;
    final uy = dy / length;
    const behind = 4.5;
    const half = 2.5;
    final base = tip - Offset(ux * behind, uy * behind);
    final left = base + Offset(-uy * half, ux * half);
    final right = base + Offset(uy * half, -ux * half);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant StrokeHintPainter old) =>
      old.progress != progress ||
      old.strokes != strokes ||
      old.colour != colour ||
      old.coordinateSize != coordinateSize;
}
