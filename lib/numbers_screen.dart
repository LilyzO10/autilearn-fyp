import 'dart:math';
import 'package:flutter/material.dart';
import 'buddy.dart';
import 'app_colors.dart';
import 'data/progress_repository.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/widgets/buddy_avatar.dart';

class NumbersScreen extends StatefulWidget {
  final ProgressRepository progress;
  const NumbersScreen({super.key, required this.progress});

  @override
  State<NumbersScreen> createState() => _NumbersScreenState();
}

enum _Status { idle, almost, done }

class _NumbersScreenState extends State<NumbersScreen> {
  static const words = [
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
  static const fruits = [
    ['assets/learning_elements/64.png', 'apple', 'apples'],
    ['assets/learning_elements/68.png', 'banana', 'bananas'],
    ['assets/learning_elements/65.png', 'strawberry', 'strawberries'],
    ['assets/learning_elements/67.png', 'orange', 'oranges'],
    ['assets/learning_elements/66.png', 'grape', 'grapes'],
    ['assets/learning_elements/71.png', 'mango', 'mangoes'],
  ];
  static const totalRounds = 5;
  static const trayCount = 10;

  final _rnd = Random();
  late List<int> _targets;
  late List<String> _fruit; // [emoji, singular, plural]
  late String _msg;
  final Set<int> _inBasket = {};
  int _round = 0;
  int _firstTry = 0;
  int _attempts = 0;
  int _stars = 0;
  bool _solved = false;
  bool _finished = false;
  late int _level;
  _Status _status = _Status.idle;

  int get _target => _targets[_round];
  String _name(int n) => n == 1 ? _fruit[1] : _fruit[2];
  String _prompt() => 'Put ${words[_target]} ${_name(_target)} in the basket.';

  @override
  void initState() {
    super.initState();
    _level = widget.progress.levelFor(ProgressRepository.countKey);
    _startGame();
    Future.microtask(() => BuddyVoice.instance.say(_prompt()));
  }

  @override
  void dispose() {
    BuddyVoice.instance.stop();
    super.dispose();
  }

  void _startGame() {
    _targets = [
      1 + _rnd.nextInt(3),
      2 + _rnd.nextInt(4),
      3 + _rnd.nextInt(4),
      4 + _rnd.nextInt(5),
      5 + _rnd.nextInt(6),
    ];
    _round = 0;
    _firstTry = 0;
    _finished = false;
    _newRound();
  }

  void _newRound() {
    _fruit = fruits[_rnd.nextInt(fruits.length)];
    _inBasket.clear();
    _attempts = 0;
    _solved = false;
    _status = _Status.idle;
    _msg = '${_prompt()} Tap a fruit or drag it in.';
  }

  void _add(int i) {
    if (_solved || _inBasket.contains(i)) return;
    setState(() {
      _inBasket.add(i);
      _status = _Status.idle;
      _msg = '${_inBasket.length} ${_name(_inBasket.length)}';
    });
    BuddyVoice.instance.say(words[_inBasket.length]);
  }

  void _remove(int i) {
    if (_solved) return;
    setState(() {
      _inBasket.remove(i);
      _status = _Status.idle;
      _msg = _inBasket.isEmpty
          ? 'The basket is empty.'
          : '${_inBasket.length} ${_name(_inBasket.length)}';
    });
    BuddyVoice.instance.say(words[_inBasket.length]);
  }

  Future<void> _check() async {
    final n = _inBasket.length;
    final t = _target;
    var spoken = '';
    setState(() {
      _attempts++;
      if (n == t) {
        _solved = true;
        _status = _Status.done;
        if (_attempts == 1) _firstTry++;
        _msg = 'Yes! ${words[n]} ${_name(n)}. Great job!';
        spoken = 'Good job!';
      } else if (n == 0) {
        _status = _Status.almost;
        _msg = 'The basket is empty. Add ${words[t]} ${_name(t)}!';
        spoken = 'The basket is empty.';
      } else if (n < t) {
        _status = _Status.almost;
        _msg =
            'Almost! We need ${words[t]}, and you have ${words[n]}. Add ${words[t - n]} more.';
        spoken = 'Almost! Try again.';
      } else {
        _status = _Status.almost;
        _msg =
            'Oops, that is too many! We need ${words[t]}. Take ${words[n - t]} out.';
        spoken = 'Too many. Take one out.';
      }
    });
    BuddyVoice.instance.say(spoken);

    await widget.progress.recordAttempt(
      ProgressRepository.countKey,
      correct: n == t,
      hintUsed: _level <= 1,
      retries: _attempts - 1,
    );
    final decision =
        await widget.progress.evaluateLevel(ProgressRepository.countKey);
    if (mounted && decision.level != _level) {
      setState(() => _level = decision.level);
    }
  }

  Future<void> _next() async {
    if (_round < totalRounds - 1) {
      setState(() {
        _round++;
        _newRound();
      });
      BuddyVoice.instance.say(_prompt());
      return;
    }
    final stars = _firstTry >= 5 ? 3 : (_firstTry >= 3 ? 2 : 1);
    setState(() {
      _stars = stars;
      _finished = true;
      _msg = 'You did it! You earned $stars ${stars == 1 ? 'star' : 'stars'}!';
    });
    BuddyVoice.instance.say('All done!');
    await widget.progress.recordPerformanceTrial(
      ProgressRepository.countKey,
      correct: _firstTry,
      total: totalRounds,
    );
    await widget.progress.awardStars(LearningModule.numbers, stars);
  }

  Widget _fruitTile(int i, {required bool inBasket, double size = 66}) {
    final tile = SizedBox(
      width: size,
      height: size,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Image.asset(_fruit[0], fit: BoxFit.contain),
      ),
    );
    if (inBasket) {
      return GestureDetector(onTap: () => _remove(i), child: tile);
    }
    return Draggable<int>(
      data: i,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 76,
          height: 76,
          child: Image.asset(_fruit[0], fit: BoxFit.contain),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: tile),
      child: GestureDetector(onTap: () => _add(i), child: tile),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Numbers'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AutiProgressBar(
                    label: 'Counting Fruits',
                    count: _finished ? 'Completed' : '${_round + 1} / $totalRounds',
                    value: _finished ? 1 : (_round + 1) / totalRounds,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const BuddyAvatar(size: 86),
                      const SizedBox(width: 12),
                      Expanded(child: SpeechBubble(text: _msg)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_finished) _resultCard() else ..._gameBody(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultCard() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border, width: 2),
          ),
          child: Column(
            children: [
              Text(
                '${List.filled(_stars, '★').join()}${List.filled(3 - _stars, '☆').join()}',
                style: const TextStyle(fontSize: 56, color: AppColors.shapesAccent),
              ),
              const SizedBox(height: 8),
              Text(
                '$_firstTry of $totalRounds right on the first try',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Every try helps you learn.',
                style: TextStyle(color: AppColors.mutedText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AutiButton(
                label: 'Play again',
                icon: Icons.replay_rounded,
                onPressed: () {
                  setState(_startGame);
                  BuddyVoice.instance.say("Let's start.");
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AutiButton(
                label: 'Home',
                icon: Icons.home_rounded,
                style: AutiButtonStyle.secondary,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _gameBody() {
    final inBasketList = _inBasket.toList()..sort();
    return [
      // Target number
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.numbersSurface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: _target <= 9
                  ? Image.asset(
                      'assets/learning_elements/${_target == 0 ? 43 : 33 + _target}.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Text(
                        '$_target',
                        style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
                      ),
                    )
                  : Text(
                      '$_target',
                      style: const TextStyle(fontSize: 58, fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    words[_target],
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _name(_target),
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            AutiAudioButton(
              compact: true,
              onPressed: () => BuddyVoice.instance.say(_prompt()),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      // Fruit tray
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: 2),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/learning_elements/72.png',
                  width: 66,
                  height: 48,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Choose your fruits',
                        style: TextStyle(fontWeight: FontWeight.w800,
                          color: AppColors.text, fontSize: 14)),
                      SizedBox(height: 2),
                      Text('Tap or drag a fruit into the basket.',
                        style: TextStyle(color: AppColors.mutedText, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var i = 0; i < trayCount; i++)
                  if (!_inBasket.contains(i))
                    _fruitTile(i, inBasket: false, size: 66),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      if (_level <= 1 && !_solved && !_finished)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _DragClue(fruitAsset: _fruit[0]),
        ),
      // Basket
      DragTarget<int>(
        onWillAcceptWithDetails: (d) => !_solved && !_inBasket.contains(d.data),
        onAcceptWithDetails: (d) => _add(d.data),
        builder: (context, candidate, rejected) {
          final border = _status == _Status.done
              ? AppColors.successText
              : AppColors.primaryDark;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 150),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _status == _Status.done
                  ? AppColors.successSurface
                  : AppColors.numbersSurface,
              border: Border.all(color: border, width: 4),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(44),
                bottomRight: Radius.circular(44),
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 178,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 0,
                        child: Image.asset('assets/learning_elements/73.png',
                          width: 190, height: 150, fit: BoxFit.contain),
                      ),
                      Positioned(
                        top: 52,
                        left: 8,
                        right: 8,
                        child: inBasketList.isEmpty
                            ? const Text('Drop fruits here',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.mutedText,
                                  fontSize: 14, fontWeight: FontWeight.w700))
                            : Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 0,
                                runSpacing: 0,
                                children: [
                                  for (final i in inBasketList)
                                    SizedBox(width: 48, height: 42,
                                      child: _fruitTile(i,
                                          inBasket: true, size: 42)),
                                ],
                              ),
                      ),
                      Positioned(
                        bottom: 0,
                        child: Text('Basket: ${_inBasket.length} / $_target',
                          style: const TextStyle(fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryDark)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      const SizedBox(height: 12),
      AutiButton(
        height: 58,
        label: _solved
            ? (_round == totalRounds - 1 ? 'See My Stars' : 'Next Activity')
            : 'Check Answer',
        icon: _solved ? Icons.arrow_forward_rounded : Icons.check_rounded,
        style: _solved ? AutiButtonStyle.yellow : AutiButtonStyle.primary,
        onPressed: _solved ? _next : _check,
      ),
    ];
  }
}


/// Gentle "drag it here" clue for the first level. A finger travels from the
/// fruit to the basket, over a dotted path, and repeats slowly.
class _DragClue extends StatefulWidget {
  final String fruitAsset;
  const _DragClue({required this.fruitAsset});

  @override
  State<_DragClue> createState() => _DragClueState();
}

class _DragClueState extends State<_DragClue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _trail = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _trail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(widget.fruitAsset, width: 30, height: 30),
              const SizedBox(width: 6),
              Expanded(
                child: SizedBox(
                  height: 26,
                  child: LayoutBuilder(
                    builder: (context, constraints) => Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _TrailPainter(progress: _trail.value),
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _trail,
                          builder: (context, _) => Positioned(
                            left: _trail.value * (constraints.maxWidth - 26),
                            top: 0,
                            child: const Icon(
                              Icons.touch_app_rounded,
                              size: 24,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.shopping_basket_rounded,
                size: 28,
                color: AppColors.numbersAccent,
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Drag a fruit into the basket.',
            style: TextStyle(fontSize: 11, color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  final double progress;
  _TrailPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final paint = Paint()
      ..color = AppColors.primaryDark.withValues(alpha: .35)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const dash = 6.0;
    const gap = 5.0;
    for (var x = 0.0; x < size.width - 8; x += dash + gap) {
      canvas.drawLine(Offset(x, y), Offset((x + dash).clamp(0, size.width), y), paint);
    }
    final tip = Offset(size.width - 4, y);
    final arrow = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - 7, tip.dy - 4)
      ..lineTo(tip.dx - 7, tip.dy + 4)
      ..close();
    canvas.drawPath(arrow, Paint()..color = AppColors.primaryDark.withValues(alpha: .55));
    canvas.drawCircle(
      Offset(progress * (size.width - 10), y),
      3,
      Paint()..color = AppColors.primaryDark,
    );
  }

  @override
  bool shouldRepaint(covariant _TrailPainter old) => old.progress != progress;
}
