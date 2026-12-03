import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/features/recognition/models/shape_templates.dart';
import 'package:autilearn/features/recognition/models/stroke_data.dart';
import 'package:autilearn/features/recognition/models/trace_result.dart';
import 'package:autilearn/features/recognition/services/distance_transform.dart';
import 'package:autilearn/features/recognition/services/glyph_template.dart';
import 'package:autilearn/features/recognition/services/mask.dart';
import 'package:autilearn/features/recognition/services/stroke_normalizer.dart';
import 'package:autilearn/features/recognition/services/trace_evaluator.dart';
import 'package:autilearn/features/recognition/services/trace_matcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('stroke normalizer', () {
    test('fits a drawing inside the grid and centres it', () {
      final strokes = normalizeStrokes([
        [const Offset(0, 0), const Offset(10, 10)],
      ]);
      final points = strokes.single;
      for (final p in points) {
        expect(p.dx, inInclusiveRange(kGridMargin - 0.01, kGridSize - kGridMargin + 0.01));
        expect(p.dy, inInclusiveRange(kGridMargin - 0.01, kGridSize - kGridMargin + 0.01));
      }
      // A square drawing keeps its square proportions and stays centred.
      final mid = (points.first + points.last) / 2;
      expect(mid.dx, closeTo(kGridSize / 2, 0.01));
      expect(mid.dy, closeTo(kGridSize / 2, 0.01));
    });

    test('keeps the aspect ratio of a wide drawing', () {
      final strokes = normalizeStrokes([
        [const Offset(0, 0), const Offset(40, 10)],
      ]);
      final a = strokes.first.first;
      final b = strokes.first.last;
      expect((b.dx - a.dx) / (b.dy - a.dy), closeTo(4, 0.01));
    });

    test('returns nothing for an empty drawing', () {
      expect(normalizeStrokes(const []), isEmpty);
    });
  });

  group('distance transform', () {
    test('measures chamfer distance from the nearest ink', () {
      final mask = emptyMask(8);
      mask[0][0] = true;
      final d = distanceTransform(mask);
      expect(d[0][0], 0);
      expect(d[0][1], 1);
      expect(d[1][0], 1);
      expect(d[1][1], closeTo(1.4142, 0.001));
    });
  });

  group('trace matching', () {
    late Mask circle;
    late Mask circleDrawing;

    setUp(() {
      circle = shapeMask(TraceShape.circle);
      circleDrawing = normalizeMask(rasterizeDrawing(shapeStroke(TraceShape.circle)));
    });

    test('an identical drawing scores very high', () {
      final score = compareMasks(drawing: circle, template: circle);
      expect(score.total, greaterThan(0.95));
      expect(score.coverage, 1);
    });

    test('a traced circle follows the circle template', () {
      final score = compareMasks(drawing: circleDrawing, template: circle);
      expect(score.total, greaterThan(0.70));
    });

    test('a square does not match a circle as well as a circle does', () {
      final square = normalizeMask(rasterizeDrawing(shapeStroke(TraceShape.square)));
      final circleScore = compareMasks(drawing: circleDrawing, template: circle);
      final squareScore = compareMasks(drawing: square, template: circle);
      expect(squareScore.total, lessThan(circleScore.total));
    });

    test('a scribble everywhere is penalised for distance', () {
      final scribble = emptyMask();
      for (var y = 0; y < kGridSize; y++) {
        for (var x = 0; x < kGridSize; x++) {
          scribble[y][x] = true;
        }
      }
      final score = compareMasks(drawing: scribble, template: circle);
      expect(score.coverage, 1);
      expect(score.total, lessThan(0.9));
    });

    test('an empty drawing scores zero', () {
      final score = compareMasks(drawing: emptyMask(), template: circle);
      expect(score.total, 0);
      expect(score.inkCells, 0);
    });
  });

  group('verdicts', () {
    const config = TraceConfig();
    test('high score is great, middle is close, low is try again', () {
      expect(
        verdictFor(
            const TraceScore(total: .8, inkDistance: 1, coverage: 1, inkCells: 1),
            config),
        TraceVerdict.great,
      );
      expect(
        verdictFor(
            const TraceScore(total: .55, inkDistance: 4, coverage: .8, inkCells: 1),
            config),
        TraceVerdict.close,
      );
      expect(
        verdictFor(
            const TraceScore(total: .2, inkDistance: 9, coverage: .3, inkCells: 1),
            config),
        TraceVerdict.tryAgain,
      );
    });

    test('thresholds are configurable', () {
      const strict = TraceConfig(greatAt: .95, closeAt: .7);
      const score =
          TraceScore(total: .8, inkDistance: 2, coverage: .9, inkCells: 1);
      expect(verdictFor(score, strict), TraceVerdict.close);
    });
  });

  group('evaluator', () {
    test('a traced circle is accepted', () {
      final evaluator = TraceEvaluator();
      final result = evaluator.evaluateShape(
        DrawingData(shapeStroke(TraceShape.circle)),
        TraceShape.circle,
      );
      expect(result.hasEnoughInk, isTrue);
      expect(result.verdict, TraceVerdict.great);
    });

    test('a short scribble asks the child to try again', () {
      final evaluator = TraceEvaluator();
      final result = evaluator.evaluateShape(
        const DrawingData([
          [Offset(10, 10), Offset(12, 12)],
        ]),
        TraceShape.circle,
      );
      expect(result.hasEnoughInk, isFalse);
      expect(result.verdict, TraceVerdict.tryAgain);
    });

    test('a square drawing on a circle task is not great', () {
      final evaluator = TraceEvaluator();
      final result = evaluator.evaluateShape(
        DrawingData(shapeStroke(TraceShape.square)),
        TraceShape.circle,
      );
      expect(result.verdict, isNot(TraceVerdict.great));
    });
  });

  group('glyph templates', () {
    test('rendering a letter produces ink', () async {
      final mask = await renderGlyphMask('A');
      var ink = 0;
      for (final row in mask) {
        for (final cell in row) {
          if (cell) ink++;
        }
      }
      expect(ink, greaterThan(20));
    });

    test('the cache returns the same mask twice', () async {
      final cache = TraceTemplateCache();
      final first = await cache.glyph('B');
      final second = await cache.glyph('B');
      expect(identical(first, second), isTrue);
      expect(cache.shape(TraceShape.star), isNotNull);
      // sanity: the shape mask has ink along more than one row
      final star = cache.shape(TraceShape.star);
      expect(star.any((row) => row.contains(true)), isTrue);
      expect(math.max(1, star.length), kGridSize);
    });
  });
}
