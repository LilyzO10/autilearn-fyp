import '../models/shape_templates.dart';
import '../models/stroke_data.dart';
import '../models/trace_result.dart';
import 'glyph_template.dart';
import 'mask.dart';
import 'stroke_normalizer.dart';
import 'trace_matcher.dart';

/// The single entry point the screens use.
///
/// ```dart
/// final result = await TraceEvaluator.instance.evaluateGlyph(drawing, 'A');
/// if (result.verdict == TraceVerdict.great) { ... }
/// ```
class TraceEvaluator {
  final TraceConfig config;
  final TraceTemplateCache templates;

  TraceEvaluator({
    this.config = const TraceConfig(),
    TraceTemplateCache? templates,
  }) : templates = templates ?? TraceTemplateCache();

  static final TraceEvaluator instance = TraceEvaluator();

  Future<TraceResult> evaluateGlyph(DrawingData drawing, String target) async {
    if (drawing.pointCount < config.minPoints) {
      return _notEnoughInk(drawing.pointCount);
    }
    final template = await templates.glyph(target);
    return _compare(drawing, template, config);
  }

  TraceResult evaluateShape(DrawingData drawing, TraceShape shape) {
    if (drawing.pointCount < config.minPoints) {
      return _notEnoughInk(drawing.pointCount);
    }
    return _compare(drawing, templates.shape(shape), config);
  }

  TraceResult _compare(
      DrawingData drawing, Mask template, TraceConfig config) {
    final normalized = normalizeStrokes(drawing.strokes);
    final ink = rasterizeDrawing(normalized);
    final score = compareMasks(
      drawing: ink,
      template: template,
      maxDistance: config.maxDistance,
      coverageRadius: config.coverageRadius,
    );
    return TraceResult(
      score: score,
      verdict: verdictFor(score, config),
      hasEnoughInk: true,
      points: drawing.pointCount,
    );
  }

  TraceResult _notEnoughInk(int points) => TraceResult(
        score: TraceScore.empty,
        verdict: TraceVerdict.tryAgain,
        hasEnoughInk: false,
        points: points,
      );
}
