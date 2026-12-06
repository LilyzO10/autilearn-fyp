import 'dart:math';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'buddy.dart';
import 'data/progress_repository.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/widgets/buddy_panel.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';
import 'features/learning_buddy/models/buddy_kind.dart';

/// Matching game: join a numeral to the group with the same number of fruit
/// by drawing a line with a finger, the same gesture used when tracing.
class MatchingGameScreen extends StatefulWidget {
  final ProgressRepository progress;
  const MatchingGameScreen({super.key, required this.progress});
  @override
  State<MatchingGameScreen> createState() => _MatchingGameScreenState();
}

class _MatchingGameScreenState extends State<MatchingGameScreen> {
  static const _fruits = [
    'assets/learning_elements/64.png',
    'assets/learning_elements/68.png',
    'assets/learning_elements/65.png',
    'assets/learning_elements/67.png',
    'assets/learning_elements/66.png',
    'assets/learning_elements/71.png',
  ];
  static const _totalRounds = 2;

  final _rnd = Random();
  int _round = 0;
  late List<int> _numbers;
  late List<int> _counts;
  late String _fruit;
  final Map<int, int> _matches = {}; // left index -> right index
  int? _dragFrom;
  Offset? _dragPos;
  int? _selectedLeft;
  bool _roundDone = false;
  bool _finished = false;
  int _firstTryMatches = 0;
  final Set<int> _incorrectlyTriedPairs = {};

  @override
  void initState() {
    super.initState();
    _newRound();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BuddyController.instance.setMessage("Let's match three pairs.");
    });
    Future.microtask(() =>
        BuddyVoice.instance.say("Let's match three pairs."));
  }

  @override
  void dispose() {
    BuddyVoice.instance.stop();
    super.dispose();
  }

  void _newRound() {
    final values = <int>{};
    while (values.length < 3) {
      values.add(1 + _rnd.nextInt(6));
    }
    _numbers = values.toList()..shuffle(_rnd);
    _counts = values.toList()..shuffle(_rnd);
    _fruit = _fruits[_rnd.nextInt(_fruits.length)];
    _matches.clear();
    _dragFrom = null;
    _dragPos = null;
    _selectedLeft = null;
    _roundDone = false;
    _incorrectlyTriedPairs.clear();
  }

  void _tryMatch(int left, int right) {
    if (_roundDone || _matches.containsKey(left)) return;
    if (_numbers[left] == _counts[right]) {
      setState(() {
        _matches[left] = right;
        _selectedLeft = null;
        if (!_incorrectlyTriedPairs.contains(left)) _firstTryMatches++;
        if (_matches.length == 3) _roundDone = true;
      });
      BuddyController.instance.celebrateWin(
          _roundDone ? 'You matched them all.' : 'Good job!');
    } else {
      _incorrectlyTriedPairs.add(left);
      setState(() => _selectedLeft = null);
      BuddyController.instance.say('Try again.', mood: BuddyMood.guiding);
    }
  }

  Future<void> _next() async {
    if (_round < _totalRounds - 1) {
      setState(() { _round++; _newRound(); });
      BuddyController.instance.say("Let's match three more pairs.");
      return;
    }
    setState(() => _finished = true);
    BuddyController.instance.say('All done!', mood: BuddyMood.celebrating);
    await widget.progress.recordPerformanceTrial(
      ProgressRepository.matchingKey,
      correct: _firstTryMatches,
      total: _totalRounds * 3,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Matching Game',
            style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                AutiProgressBar(
                  label: 'Matching',
                  count: _finished
                      ? 'Complete'
                      : 'Round ${_round + 1} of $_totalRounds',
                  value: _finished ? 1 : (_round + _matches.length / 3) / _totalRounds,
                ),
                const SizedBox(height: 12),
                const BuddyPanel(),
                const SizedBox(height: 14),
                if (_finished)
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E4),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: const Color(0xFFFFD2AC))),
                    child: Column(children: [
                      const Icon(Icons.emoji_events_rounded,
                          size: 52, color: Color(0xFFE2B84D)),
                      const SizedBox(height: 8),
                      const Text('Amazing!',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.text)),
                      const SizedBox(height: 6),
                      const Text('You matched every pair.',
                          style: TextStyle(
                              fontSize: 13.5, color: AppColors.mutedText)),
                      const SizedBox(height: 14),
                      AutiButton(
                          label: 'Play again',
                          icon: Icons.refresh_rounded,
                          onPressed: () => setState(() {
                                _round = 0;
                                _firstTryMatches = 0;
                                _finished = false;
                                _newRound();
                              })),
                    ]),
                  )
                else ...[
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border)),
                    child: Column(children: [
                      const Text('Draw a line to match',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.text)),
                      const SizedBox(height: 3),
                      const Text(
                          'Start on a number, then draw a line to the fruit group.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12.5, color: AppColors.mutedText)),
                      const SizedBox(height: 10),
                      LayoutBuilder(builder: (context, constraints) {
                        const gap = 62.0;
                        const rowH = 86.0;
                        final width = constraints.maxWidth;
                        final leftW = (width - gap) / 2;
                        return SizedBox(
                          height: rowH * 3,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanStart: (d) {
                              final p = d.localPosition;
                              if (p.dx <= leftW + 12 && p.dy >= 0 && p.dy < rowH * 3) {
                                final i = (p.dy ~/ rowH).clamp(0, 2);
                                if (!_matches.containsKey(i)) {
                                  setState(() {
                                    _dragFrom = i;
                                    _dragPos = p;
                                    _selectedLeft = i;
                                  });
                                  return;
                                }
                              }
                              setState(() {
                                _dragFrom = null;
                                _dragPos = null;
                              });
                            },
                            onPanUpdate: (d) {
                              if (_dragFrom == null) return;
                              setState(() => _dragPos = d.localPosition);
                            },
                            onPanEnd: (d) {
                              if (_dragFrom == null) return;
                              final p = d.localPosition;
                              var hit = -1;
                              if (p.dx >= leftW + gap - 12 && p.dy >= 0 && p.dy < rowH * 3) {
                                hit = (p.dy ~/ rowH).clamp(0, 2);
                              }
                              final from = _dragFrom!;
                              setState(() {
                                _dragFrom = null;
                                _dragPos = null;
                              });
                              if (hit >= 0) _tryMatch(from, hit);
                            },
                            child: Stack(children: [
                              Row(children: [
                                SizedBox(
                                  width: leftW,
                                  child: Column(
                                    children: List.generate(
                                      3,
                                      (i) => SizedBox(
                                        height: rowH,
                                        child: _NumberTile(
                                          value: _numbers[i],
                                          matched: _matches.containsKey(i),
                                          selected: _selectedLeft == i,
                                          onTap: () => setState(
                                              () => _selectedLeft = i),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: gap),
                                SizedBox(
                                  width: leftW,
                                  child: Column(
                                    children: List.generate(
                                      3,
                                      (i) => SizedBox(
                                        height: rowH,
                                        child: _FruitTile(
                                          asset: _fruit,
                                          count: _counts[i],
                                          matched: _matches.containsValue(i),
                                          onTap: () {
                                            if (_selectedLeft != null) {
                                              _tryMatch(_selectedLeft!, i);
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ]),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    painter: _MatchPainter(
                                      leftW: leftW,
                                      gap: gap,
                                      rowH: rowH,
                                      matches: _matches,
                                      numbers: _numbers,
                                      counts: _counts,
                                      dragFrom: _dragFrom,
                                      dragPos: _dragPos,
                                    ),
                                  ),
                                ),
                              ),
                            ]),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: AutiAudioButton(
                            label: 'Hear the instructions',
                            onPressed: () =>
                                BuddyVoice.instance.say('Draw a line.'),
                          ),
                        ),
                      ]),
                    ]),
                  ),
                  if (_roundDone) ...[
                    const SizedBox(height: 12),
                    AutiButton(
                        label: _round < _totalRounds - 1
                            ? 'Next pairs'
                            : 'Finish game',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: _next),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberTile extends StatelessWidget {
  final int value;
  final bool matched;
  final bool selected;
  final VoidCallback onTap;
  const _NumberTile(
      {required this.value,
      required this.matched,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: matched
                ? const Color(0xFFDDF7E5)
                : selected
                    ? AppColors.softBlue
                    : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: matched || selected
                    ? AppColors.primaryDark
                    : AppColors.border,
                width: matched || selected ? 2 : 1.2),
          ),
          child: Center(
            child: Text('$value',
                style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text)),
          ),
        ),
      ),
    );
  }
}

class _FruitTile extends StatelessWidget {
  final String asset;
  final int count;
  final bool matched;
  final VoidCallback onTap;
  const _FruitTile(
      {required this.asset,
      required this.count,
      required this.matched,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: matched ? const Color(0xFFDDF7E5) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: matched ? AppColors.primaryDark : AppColors.border,
                width: matched ? 2 : 1.2),
          ),
          child: Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 2,
              runSpacing: 2,
              children: List.generate(
                count,
                (i) => SizedBox(
                  width: 21,
                  height: 21,
                  child: Image.asset(asset, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchPainter extends CustomPainter {
  final double leftW, gap, rowH;
  final Map<int, int> matches;
  final List<int> numbers, counts;
  final int? dragFrom;
  final Offset? dragPos;

  _MatchPainter({
    required this.leftW,
    required this.gap,
    required this.rowH,
    required this.matches,
    required this.numbers,
    required this.counts,
    required this.dragFrom,
    required this.dragPos,
  });

  Offset _left(int i) => Offset(leftW - 1, i * rowH + rowH / 2);
  Offset _right(int j) => Offset(leftW + gap + 1, j * rowH + rowH / 2);

  void _dot(Canvas canvas, Offset p, Color color) {
    canvas.drawCircle(p, 7, Paint()..color = Colors.white);
    canvas.drawCircle(
        p,
        7,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final entry in matches.entries) {
      line.color = const Color(0xFF2FBF71);
      canvas.drawLine(_left(entry.key), _right(entry.value), line);
    }

    if (dragFrom != null && dragPos != null) {
      line.color = AppColors.primaryDark.withValues(alpha: .7);
      canvas.drawLine(_left(dragFrom!), dragPos!, line);
    }

    for (var i = 0; i < 3; i++) {
      _dot(canvas, _left(i),
          matches.containsKey(i) ? const Color(0xFF2FBF71) : AppColors.primaryDark);
    }
    for (var j = 0; j < 3; j++) {
      _dot(canvas, _right(j),
          matches.containsValue(j) ? const Color(0xFF2FBF71) : AppColors.primaryDark);
    }
  }

  @override
  bool shouldRepaint(covariant _MatchPainter old) =>
      old.matches.length != matches.length ||
      old.dragFrom != dragFrom ||
      old.dragPos != dragPos ||
      old.numbers != numbers ||
      old.counts != counts;
}
