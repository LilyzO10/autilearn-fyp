import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'buddy.dart';
import 'data/progress_repository.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';
import 'features/learning_buddy/widgets/buddy_panel.dart';
import 'features/recognition/models/stroke_data.dart';
import 'features/recognition/models/trace_result.dart';
import 'features/recognition/services/trace_evaluator.dart';
import 'features/tracing/stroke_hints.dart';

/// Trace the digits 0-10. Each number is shown with the same number of
/// fruit, so the child counts what they are about to write.
class NumberTraceScreen extends StatefulWidget {
  final ProgressRepository progress;
  const NumberTraceScreen({super.key, required this.progress});
  @override
  State<NumberTraceScreen> createState() => _NumberTraceScreenState();
}

class _NumberTraceScreenState extends State<NumberTraceScreen>
    with SingleTickerProviderStateMixin {
  static const _words = [
    'zero',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
    'ten',
  ];
  static const _fruits = [
    ['assets/learning_elements/64.png', 'apple', 'apples'],
    ['assets/learning_elements/68.png', 'banana', 'bananas'],
    ['assets/learning_elements/65.png', 'strawberry', 'strawberries'],
    ['assets/learning_elements/67.png', 'orange', 'oranges'],
    ['assets/learning_elements/66.png', 'grape', 'grapes'],
    ['assets/learning_elements/71.png', 'mango', 'mangoes'],
  ];

  int _number = 1;
  final List<Offset> _points = [];
  final List<int> _strokeStarts = [];
  late Set<int> _traced;
  String? _feedback;
  bool _checking = false;
  bool _performanceRecorded = false;
  int _retries = 0;
  late int _level;
  late final AnimationController _hint;

  List<String> get _fruit => _fruits[_number % _fruits.length];
  String get _word => _words[_number];
  String _fruitName(int n) => n == 1 ? _fruit[1] : _fruit[2];

  @override
  void initState() {
    super.initState();
    _traced = widget.progress.tracedNumbers();
    _level = widget.progress.levelFor(ProgressRepository.traceNumbersKey);
    _hint = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();
    BuddyController.instance.load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BuddyController.instance.setMessage('Trace the number $_number.');
    });
    Future.microtask(() => BuddyVoice.instance.say('Trace the number $_word.'));
  }

  @override
  void dispose() {
    _hint.dispose();
    BuddyVoice.instance.stop();
    super.dispose();
  }

  void _select(int n) {
    setState(() {
      _number = n;
      _points.clear();
      _strokeStarts.clear();
      _feedback = null;
      _performanceRecorded = false;
      _retries = 0;
    });
    _hint.forward(from: 0);
    BuddyController.instance.setMessage('Trace the number $n.');
    BuddyVoice.instance.say('Trace the number ${_words[n]}.');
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
    final result = await TraceEvaluator.instance.evaluateGlyph(
      _drawing(),
      '$_number',
    );
    if (!mounted) return;
    setState(() => _checking = false);
    if (!_performanceRecorded) {
      _performanceRecorded = true;
      await widget.progress.recordPerformanceTrial(
        ProgressRepository.traceNumbersKey,
        correct: result.verdict == TraceVerdict.great ? 1 : 0,
        total: 1,
      );
    }

    await widget.progress.recordAttempt(
      ProgressRepository.traceNumbersKey,
      correct: result.verdict == TraceVerdict.great,
      hintUsed: _level <= 1,
      retries: _retries,
    );
    final decision = await widget.progress.evaluateLevel(
      ProgressRepository.traceNumbersKey,
    );
    if (mounted && decision.level != _level) {
      setState(() => _level = decision.level);
    }

    if (result.verdict != TraceVerdict.great) {
      _retries++;
      setState(() {
        _feedback = result.hasEnoughInk
            ? (result.verdict == TraceVerdict.close
                  ? 'Almost. Stay on the pale number.'
                  : "Let's try again. Slowly.")
            : 'Draw the whole number first.';
      });
      BuddyVoice.instance.say(
        result.hasEnoughInk
            ? (result.verdict == TraceVerdict.close
                  ? 'Try again.'
                  : "Let's try again.")
            : 'Count, then trace.',
      );
      return;
    }

    _retries = 0;
    _traced.add(_number);
    await widget.progress.markTracedNumber(_number);
    if (!mounted) return;
    setState(() => _feedback = null);
    BuddyController.instance.celebrateWin('Good job!');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Lovely practice!'),
        content: Text(
          'You wrote the number $_number. '
          '${_number == 1 ? 'There is 1 ${_fruit[1]}' : 'There are $_number ${_fruit[2]}'} '
          'on the card.',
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Write Numbers',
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
                  label: 'Number writing',
                  count: '${_traced.length} / 11 practised',
                  value: _traced.length / 11,
                ),
                const SizedBox(height: 12),
                const BuddyPanel(),
                const SizedBox(height: 14),
                const Text(
                  'Choose a number to write',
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
                  children: List.generate(11, (n) {
                    final active = n == _number;
                    final done = _traced.contains(n);
                    return SizedBox(
                      width: 46,
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => _select(n),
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
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              '$n',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                                color: AppColors.text,
                              ),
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
                        'Trace the number $_number',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _number == 0
                            ? 'Zero means none. Trace the number 0.'
                            : 'Count the ${_fruitName(_number)} first, then trace the number.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 260,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: 150,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFAF0),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: _FruitCount(
                                asset: _fruit[0],
                                count: _number,
                                plural: _fruitName(_number),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  return GestureDetector(
                                    onPanStart: (d) {
                                      final box =
                                          context.findRenderObject()
                                              as RenderBox;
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
                                          context.findRenderObject()
                                              as RenderBox;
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
                                            painter: _NumberTracePainter(
                                              number: _number,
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
                                                      '$_number',
                                                    );
                                                    if (strokes == null) {
                                                      return const SizedBox.shrink();
                                                    }
                                                    return CustomPaint(
                                                      painter:
                                                          StrokeHintPainter(
                                                            strokes: strokes,
                                                            progress:
                                                                _hint.value,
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
                          ],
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
                  label: 'Hear the number',
                  onPressed: () =>
                      BuddyVoice.instance.say('Trace the number $_word.'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the same number of fruit as the digit being practised.
class _FruitCount extends StatelessWidget {
  final String asset;
  final int count;
  final String plural;
  const _FruitCount({
    required this.asset,
    required this.count,
    required this.plural,
  });

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Text(
          'No fruit here - zero means none.',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.mutedText,
          ),
        ),
      );
    }
    // Larger than before: the fruit is the counting aid, so it has to be
    // easy to see and touch next to the tracing box.
    final size = count == 1
        ? 72.0
        : count == 2
        ? 62.0
        : count <= 4
        ? 44.0
        : count <= 6
        ? 42.0
        : count <= 9
        ? 32.0
        : 26.0;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 3,
      runSpacing: 3,
      children: List.generate(
        count,
        (i) => SizedBox(
          width: size,
          height: size,
          child: Image.asset(asset, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class _NumberTracePainter extends CustomPainter {
  final int number;
  final List<Offset> points;
  final List<int> strokeStarts;
  _NumberTracePainter({
    required this.number,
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
        text: '$number',
        style: TextStyle(
          fontSize: size.height * .64,
          fontWeight: FontWeight.w900,
          color: const Color(0xFFCBD5F5),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    guide.paint(
      canvas,
      Offset((size.width - guide.width) / 2, (size.height - guide.height) / 2),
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
  bool shouldRepaint(covariant _NumberTracePainter old) =>
      old.number != number ||
      old.points.length != points.length ||
      old.strokeStarts.length != strokeStarts.length;
}
