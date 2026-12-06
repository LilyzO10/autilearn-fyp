import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'buddy.dart';
import 'data/progress_repository.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';
import 'features/learning_buddy/widgets/buddy_panel.dart';
import 'features/recognition/models/shape_templates.dart';
import 'features/recognition/models/stroke_data.dart';
import 'features/recognition/models/trace_result.dart';
import 'features/recognition/services/trace_evaluator.dart';
import 'features/tracing/stroke_hints.dart';
import 'widgets/autilearn_components.dart';

/// Trace the six shapes. Uses the same on-device matcher as letters and
/// numbers: a template mask, a chamfer distance and gentle verdicts.
class ShapeTraceScreen extends StatefulWidget {
  final ProgressRepository progress;
  const ShapeTraceScreen({super.key, required this.progress});

  @override
  State<ShapeTraceScreen> createState() => _ShapeTraceScreenState();
}

class _ShapeTraceScreenState extends State<ShapeTraceScreen>
    with SingleTickerProviderStateMixin {
  TraceShape _shape = TraceShape.circle;
  final List<Offset> _points = [];
  final List<int> _strokeStarts = [];
  late Set<String> _traced;
  String? _feedback;
  bool _checking = false;
  bool _performanceRecorded = false;
  late final AnimationController _hint;

  @override
  void initState() {
    super.initState();
    _traced = widget.progress.tracedShapes();
    _hint = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BuddyController.instance.setMessage(
        'Trace the ${_shape.label.toLowerCase()}.',
      );
    });
  }

  @override
  void dispose() {
    _hint.dispose();
    BuddyVoice.instance.stop();
    super.dispose();
  }

  void _select(TraceShape shape) {
    setState(() {
      _shape = shape;
      _points.clear();
      _strokeStarts.clear();
      _feedback = null;
      _performanceRecorded = false;
    });
    _hint.forward(from: 0);
    BuddyController.instance.setMessage(
      'Trace the ${shape.label.toLowerCase()}.',
    );
    BuddyVoice.instance.say('Draw a line.');
  }

  void _clear() {
    setState(() {
      _points.clear();
      _strokeStarts.clear();
      _feedback = null;
    });
    _hint.forward(from: 0);
  }

  DrawingData _drawing() {
    final strokes = <List<Offset>>[];
    for (var i = 0; i < _strokeStarts.length; i++) {
      final start = _strokeStarts[i];
      final end = i + 1 < _strokeStarts.length
          ? _strokeStarts[i + 1]
          : _points.length;
      if (end > start) strokes.add(_points.sublist(start, end));
    }
    return DrawingData(strokes);
  }

  Future<void> _check() async {
    if (_checking) return;
    setState(() => _checking = true);
    final result = await Future.value(
      TraceEvaluator.instance.evaluateShape(_drawing(), _shape),
    );
    if (!mounted) return;
    setState(() => _checking = false);
    if (!_performanceRecorded) {
      _performanceRecorded = true;
      await widget.progress.recordPerformanceTrial(
        ProgressRepository.shapeTraceKey,
        correct: result.verdict == TraceVerdict.great ? 1 : 0,
        total: 1,
      );
    }

    if (result.verdict != TraceVerdict.great) {
      setState(() {
        _feedback = result.hasEnoughInk
            ? (result.verdict == TraceVerdict.close
                  ? 'Almost. Stay on the pale line.'
                  : "Let's try again. Slowly.")
            : 'Draw the whole shape first.';
      });
      BuddyVoice.instance.say(
        result.hasEnoughInk
            ? (result.verdict == TraceVerdict.close
                  ? 'Try again.'
                  : "Let's try again.")
            : 'Draw a line.',
      );
      return;
    }

    _traced.add(_shape.name);
    await widget.progress.markTracedShape(_shape.name);
    if (!mounted) return;
    setState(() => _feedback = null);
    BuddyController.instance.celebrateWin('Good job!');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Lovely practice!'),
        content: Text('You traced the ${_shape.label.toLowerCase()}.'),
        actions: [
          IconButton.filled(
            onPressed: () => Navigator.pop(dialogContext),
            icon: const Icon(Icons.check_rounded),
            tooltip: 'Continue',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Trace Shapes',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                AutiProgressBar(
                  label: 'Shape tracing',
                  count: '${_traced.length} / 6 practised',
                  value: _traced.length / 6,
                ),
                const SizedBox(height: 12),
                const BuddyPanel(),
                const SizedBox(height: 14),
                const Text(
                  'Choose a shape to trace',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final shape in TraceShape.values)
                      _ShapeChip(
                        shape: shape,
                        active: shape == _shape,
                        done: _traced.contains(shape.name),
                        onTap: () => _select(shape),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Trace the ${_shape.label.toLowerCase()}',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Follow the pale outline with your finger.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AspectRatio(
                        aspectRatio: 1,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return GestureDetector(
                              onPanStart: (d) {
                                final box =
                                    context.findRenderObject() as RenderBox;
                                setState(() {
                                  _feedback = null;
                                  _strokeStarts.add(_points.length);
                                  _points.add(
                                    box.globalToLocal(d.globalPosition),
                                  );
                                });
                              },
                              onPanUpdate: (d) {
                                final box =
                                    context.findRenderObject() as RenderBox;
                                setState(
                                  () => _points.add(
                                    box.globalToLocal(d.globalPosition),
                                  ),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CustomPaint(
                                      painter: _ShapeTracePainter(
                                        shape: _shape,
                                        points: _points,
                                        strokeStarts: _strokeStarts,
                                      ),
                                      child: const SizedBox.expand(),
                                    ),
                                    if (_points.isEmpty)
                                      IgnorePointer(
                                        child: AnimatedBuilder(
                                          animation: _hint,
                                          builder: (context, _) => CustomPaint(
                                            painter: StrokeHintPainter(
                                              strokes: shapeStroke(_shape),
                                              progress: _hint.value,
                                              coordinateSize: 64,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (_feedback != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _feedback!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: AutiButton(
                              label: 'Clear',
                              icon: Icons.refresh_rounded,
                              style: AutiButtonStyle.secondary,
                              onPressed: _clear,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AutiButton(
                              label: 'Check my practice',
                              icon: Icons.check_rounded,
                              onPressed: _check,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AutiAudioButton(
                  label: 'Hear the shape',
                  onPressed: () => BuddyVoice.instance.say('Draw a line.'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapeChip extends StatelessWidget {
  final TraceShape shape;
  final bool active;
  final bool done;
  final VoidCallback onTap;

  const _ShapeChip({
    required this.shape,
    required this.active,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: active ? AppColors.softBlue : Colors.white,
          side: BorderSide(
            color: active ? AppColors.primaryDark : AppColors.border,
            width: active ? 2 : 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(30, 30),
              painter: _MiniShapePainter(shape),
            ),
            if (done)
              const Positioned(
                right: 2,
                bottom: 2,
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 12,
                  color: AppColors.primaryDark,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniShapePainter extends CustomPainter {
  final TraceShape shape;
  _MiniShapePainter(this.shape);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 64;
    final path = Path();
    final points = shapeStroke(shape);
    for (final stroke in points) {
      if (stroke.isEmpty) continue;
      path.moveTo(stroke.first.dx * scale, stroke.first.dy * scale);
      for (final p in stroke.skip(1)) {
        path.lineTo(p.dx * scale, p.dy * scale);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primaryDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniShapePainter old) => old.shape != shape;
}

class _ShapeTracePainter extends CustomPainter {
  final TraceShape shape;
  final List<Offset> points;
  final List<int> strokeStarts;

  _ShapeTracePainter({
    required this.shape,
    required this.points,
    required this.strokeStarts,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF5F7FF),
    );
    final scale = size.shortestSide / 64;

    final guide = Path();
    for (final stroke in shapeStroke(shape)) {
      if (stroke.isEmpty) continue;
      guide.moveTo(stroke.first.dx * scale, stroke.first.dy * scale);
      for (final p in stroke.skip(1)) {
        guide.lineTo(p.dx * scale, p.dy * scale);
      }
    }
    canvas.drawPath(
      guide,
      Paint()
        ..color = const Color(0xFFCBD5F5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * 0.055
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final ink = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = size.shortestSide * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (var s = 0; s < strokeStarts.length; s++) {
      final start = strokeStarts[s];
      final end = s + 1 < strokeStarts.length
          ? strokeStarts[s + 1]
          : points.length;
      if (end - start < 2) continue;
      final path = Path()..moveTo(points[start].dx, points[start].dy);
      for (var i = start + 1; i < end; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, ink);
    }
  }

  @override
  bool shouldRepaint(covariant _ShapeTracePainter old) =>
      old.shape != shape ||
      old.points.length != points.length ||
      old.strokeStarts.length != strokeStarts.length;
}
