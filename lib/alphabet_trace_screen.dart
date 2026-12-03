import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'buddy.dart';
import 'data/progress_repository.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/widgets/buddy_panel.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';

class AlphabetTraceScreen extends StatefulWidget {
  final ProgressRepository progress;
  const AlphabetTraceScreen({super.key, required this.progress});
  @override
  State<AlphabetTraceScreen> createState() => _AlphabetTraceScreenState();
}

class _AlphabetTraceScreenState extends State<AlphabetTraceScreen> {
  int _index = 0;
  final List<Offset> _points = [];
  final List<int> _strokeStarts = [];
  late Set<String> _traced;
  String get _letter => String.fromCharCode(65 + _index);

  @override
  void dispose() {
    BuddyVoice.instance.stop();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _traced = widget.progress.tracedLetters();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BuddyController.instance.setMessage('Trace the pale letter.');
    });
  }

  void _clear() => setState(() { _points.clear(); _strokeStarts.clear(); });

  Future<void> _checkTrace() async {
    // Records a completed practice attempt; this prototype does not grade handwriting accuracy.
    if (_points.length < 12) {
      BuddyVoice.instance.say('Trace the pale letter.');
      return;
    }
    _traced.add(_letter);
    await widget.progress.markTraced(_letter);
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Lovely practice!'),
        content: Text('You practised the letter $_letter. Keep going at your own pace.'),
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
                AutiProgressBar(label: 'Letter tracing', count: '${_traced.length} / 26 practised', value: _traced.length / 26),
                const SizedBox(height: 12),
                const BuddyPanel(),
                const SizedBox(height: 14),
                const Text('Choose a letter to trace',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.text)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7, runSpacing: 7,
                  children: List.generate(26, (i) {
                    final letter = String.fromCharCode(65 + i);
                    final active = i == _index;
                    return SizedBox(
                      width: 42, height: 42,
                      child: OutlinedButton(
                        onPressed: () => setState(() { _index = i; _points.clear(); }),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: active ? AppColors.softBlue : Colors.white,
                          side: BorderSide(color: active ? AppColors.primaryDark : AppColors.border, width: active ? 2 : 1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
                        child: Text(letter, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white,
                    borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
                  child: Column(children: [
                    Text('Trace the letter $_letter',
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.text)),
                    const SizedBox(height: 5),
                    const Text('Follow the pale letter with your finger.',
                      style: TextStyle(fontSize: 13, color: AppColors.mutedText)),
                    const SizedBox(height: 12),
                    AspectRatio(
                      aspectRatio: 1,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return GestureDetector(
                            onPanStart: (d) {
                              final box = context.findRenderObject() as RenderBox;
                              setState(() { _strokeStarts.add(_points.length); _points.add(box.globalToLocal(d.globalPosition)); });
                            },
                            onPanUpdate: (d) {
                              final box = context.findRenderObject() as RenderBox;
                              setState(() => _points.add(box.globalToLocal(d.globalPosition)));
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: CustomPaint(
                                painter: _LetterTracePainter(letter: _letter, points: _points, strokeStarts: _strokeStarts),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: AutiButton(label: 'Clear', icon: Icons.refresh_rounded,
                        style: AutiButtonStyle.secondary, onPressed: _clear)),
                      const SizedBox(width: 10),
                      Expanded(child: AutiButton(label: 'Check my practice',
                        icon: Icons.check_rounded, onPressed: _checkTrace)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 12),
                AutiAudioButton(label: 'Hear the letter', onPressed: () => BuddyVoice.instance.say(_letter)),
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
  _LetterTracePainter({required this.letter, required this.points, required this.strokeStarts});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF5F7FF));
    final guide = TextPainter(
      text: TextSpan(text: letter, style: TextStyle(fontSize: size.width * .72,
        fontWeight: FontWeight.w900, color: const Color(0xFFCBD5F5))),
      textDirection: TextDirection.ltr)..layout();
    guide.paint(canvas, Offset((size.width-guide.width)/2, (size.height-guide.height)/2-5));
    final stroke = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (var s = 0; s < strokeStarts.length; s++) {
      final start = strokeStarts[s];
      final end = s + 1 < strokeStarts.length ? strokeStarts[s + 1] : points.length;
      if (end - start < 2) continue;
      final path = Path()..moveTo(points[start].dx, points[start].dy);
      for (var i = start + 1; i < end; i++) { path.lineTo(points[i].dx, points[i].dy); }
      canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _LetterTracePainter old) =>
      old.letter != letter || old.points.length != points.length || old.strokeStarts.length != strokeStarts.length;
}
