import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'buddy.dart';
import 'data/progress_repository.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/widgets/buddy_panel.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';
import 'features/recognition/models/stroke_data.dart';
import 'features/recognition/models/trace_result.dart';
import 'features/recognition/services/trace_evaluator.dart';
import 'features/tracing/stroke_hints.dart';

class AlphabetTraceScreen extends StatefulWidget {
  final ProgressRepository progress;
  const AlphabetTraceScreen({super.key, required this.progress});
  @override
  State<AlphabetTraceScreen> createState() => _AlphabetTraceScreenState();
}

class _AlphabetTraceScreenState extends State<AlphabetTraceScreen>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  final List<Offset> _points = [];
  final List<int> _strokeStarts = [];
  late Set<String> _traced;
  String? _feedback;
  bool _checking = false;
  bool _performanceRecorded = false;
  int _retries = 0;
  late int _level;
  late final AnimationController _hint;
  String get _letter => String.fromCharCode(65 + _index);

  @override
  void dispose() {
    _hint.dispose();
    BuddyVoice.instance.stop();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _traced = widget.progress.tracedLetters();
    _level = widget.progress.levelFor(ProgressRepository.traceLettersKey);
    _hint = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BuddyController.instance.setMessage('Trace the pale letter.');
    });
  }

  void _clear() {
    setState(() {
      _points.clear();
      _strokeStarts.clear();
      _feedback = null;
    });
    _hint.forward(from: 0);
  }

  void _selectLetter(int i) {
    setState(() {
      _index = i;
      _points.clear();
      _strokeStarts.clear();
      _feedback = null;
      _performanceRecorded = false;
      _retries = 0;
    });
    _hint.forward(from: 0);
  }

  /// Groups the flat points back into strokes, the way they were drawn.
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

  Future<void> _checkTrace() async {
    if (_checking) return;
    setState(() => _checking = true);
    final result = await TraceEvaluator.instance.evaluateGlyph(
      _drawing(),
      _letter,
    );
    if (!mounted) return;
    setState(() => _checking = false);
    if (!_performanceRecorded) {
      _performanceRecorded = true;
      await widget.progress.recordPerformanceTrial(
        ProgressRepository.traceLettersKey,
        correct: result.verdict == TraceVerdict.great ? 1 : 0,
        total: 1,
      );
    }

    await widget.progress.recordAttempt(
      ProgressRepository.traceLettersKey,
      correct: result.verdict == TraceVerdict.great,
      hintUsed: _level <= 1,
      retries: _retries,
    );
    final decision = await widget.progress.evaluateLevel(
      ProgressRepository.traceLettersKey,
    );
    if (mounted && decision.level != _level) {
      setState(() => _level = decision.level);
    }

    if (result.verdict != TraceVerdict.great) {
      _retries++;
      setState(() {
        _feedback = result.hasEnoughInk
            ? (result.verdict == TraceVerdict.close
                  ? 'Almost. Stay on the pale line.'
                  : "Let's try again. Slowly.")
            : 'Draw the whole letter first.';
      });
      BuddyVoice.instance.say(
        result.hasEnoughInk
            ? (result.verdict == TraceVerdict.close
                  ? 'Try again.'
                  : "Let's try again.")
            : 'Trace the pale letter.',
      );
      return;
    }

    _retries = 0;
    _traced.add(_letter);
    await widget.progress.markTraced(_letter);
    if (!mounted) return;
    setState(() => _feedback = null);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Lovely practice!'),
        content: Text(
          'You practised the letter $_letter. Keep going at your own pace.',
        ),
        actions: [
          IconButton.filled(
            onPressed: () => Navigator.pop(dialogContext),
            icon: const Icon(Icons.check_rounded),
            tooltip: 'Continue',
          ),
        ],
      ),
    );
    BuddyController.instance.celebrateWin('Good job!');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Trace & Write')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                AutiProgressBar(
                  label: 'Letter tracing',
                  count: '${_traced.length} / 26 practised',
                  value: _traced.length / 26,
                ),
                const SizedBox(height: 12),
                const BuddyPanel(),
                const SizedBox(height: 14),
                const Text(
                  'Choose a letter to trace',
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
                  children: List.generate(26, (i) {
                    final letter = String.fromCharCode(65 + i);
                    final active = i == _index;
                    return SizedBox(
                      width: 42,
                      height: 42,
                      child: OutlinedButton(
                        onPressed: () => _selectLetter(i),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: active
                              ? AppColors.softBlue
                              : Colors.white,
                          side: BorderSide(
                            color: active
                                ? AppColors.primaryDark
                                : AppColors.border,
                            width: active ? 2 : 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: Text(
                          letter,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    );
                  }),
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
                        'Trace the letter $_letter',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Follow the pale letter with your finger.',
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
                                      painter: _LetterTracePainter(
                                        letter: _letter,
                                        points: _points,
                                        strokeStarts: _strokeStarts,
                                      ),
                                      child: const SizedBox.expand(),
                                    ),
                                    if (_level <= 1 && _points.isEmpty)
                                      Positioned.fill(
                                        child: IgnorePointer(
                                          child: AnimatedBuilder(
                                            animation: _hint,
                                            builder: (context, _) {
                                              final strokes = strokesFor(
                                                _letter,
                                              );
                                              if (strokes == null) {
                                                return const SizedBox.shrink();
                                              }
                                              return CustomPaint(
                                                painter: StrokeHintPainter(
                                                  strokes: strokes,
                                                  progress: _hint.value,
                                                ),
                                              );
                                            },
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
                              onPressed: _checkTrace,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AutiAudioButton(
                  label: 'Hear the letter',
                  onPressed: () => BuddyVoice.instance.say(_letter),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterTracePainter extends CustomPainter {
  final String letter;
  final List<Offset> points;
  final List<int> strokeStarts;
  _LetterTracePainter({
    required this.letter,
    required this.points,
    required this.strokeStarts,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF5F7FF),
    );
    final guide = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize: size.width * .64,
          fontWeight: FontWeight.w900,
          color: const Color(0xFFCBD5F5),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    guide.paint(
      canvas,
      Offset(
        (size.width - guide.width) / 2,
        (size.height - guide.height) / 2 - 5,
      ),
    );
    final stroke = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = 12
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
      canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _LetterTracePainter old) =>
      old.letter != letter ||
      old.points.length != points.length ||
      old.strokeStarts.length != strokeStarts.length;
}
