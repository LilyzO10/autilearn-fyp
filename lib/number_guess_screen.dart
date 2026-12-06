import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'buddy.dart';
import 'data/progress_repository.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';
import 'features/learning_buddy/widgets/buddy_panel.dart';

/// "How many?" - the child sees a group of fruit and picks the matching
/// numeral from three choices. No timer, no penalty for a wrong tap.
class NumberGuessScreen extends StatefulWidget {
  final ProgressRepository progress;
  const NumberGuessScreen({super.key, required this.progress});
  @override
  State<NumberGuessScreen> createState() => _NumberGuessScreenState();
}

class _NumberGuessScreenState extends State<NumberGuessScreen> {
  static const _fruits = [
    ['assets/learning_elements/64.png', 'apple', 'apples'],
    ['assets/learning_elements/68.png', 'banana', 'bananas'],
    ['assets/learning_elements/65.png', 'strawberry', 'strawberries'],
    ['assets/learning_elements/67.png', 'orange', 'oranges'],
    ['assets/learning_elements/66.png', 'grape', 'grapes'],
    ['assets/learning_elements/71.png', 'mango', 'mangoes'],
  ];
  static const _total = 5;

  final _rnd = Random();
  int _round = 0;
  int _count = 1;
  int _firstTry = 0;
  bool _solved = false;
  bool _finished = false;
  late List<String> _fruit;
  late List<int> _answers;
  final Set<int> _wrong = {};
  Timer? _introTimer;

  String get _plural => _fruit[2];
  String get _question => 'How many $_plural?';

  @override
  void initState() {
    super.initState();
    _newRound();
    Future.microtask(() => BuddyVoice.instance.say(_question));
    // Reference integration: the buddy introduces the activity after the
    // question has been read, so the two voices never overlap.
    BuddyController.instance.load();
    _introTimer = Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      BuddyController.instance.introduceLesson(
        'How Many?',
        'Count the fruit and choose the right number.',
      );
    });
  }

  @override
  void dispose() {
    _introTimer?.cancel();
    BuddyVoice.instance.stop();
    super.dispose();
  }

  void _newRound() {
    _count = 1 + _rnd.nextInt(6);
    _fruit = _fruits[_rnd.nextInt(_fruits.length)];
    _solved = false;
    _wrong.clear();
    final options = <int>{_count};
    while (options.length < 3) {
      final candidate = 1 + _rnd.nextInt(6);
      options.add(candidate);
    }
    _answers = options.toList()..shuffle(_rnd);
  }

  void _pick(int value) {
    if (_solved) return;
    if (value == _count) {
      setState(() => _solved = true);
      if (_wrong.isEmpty) _firstTry++;
      BuddyController.instance.celebrateWin('You found $_count $_plural.');
      return;
    }
    setState(() => _wrong.add(value));
    // No blame: the buddy explains the method step by step instead of saying
    // the answer is wrong.
    BuddyController.instance
        .explainStepByStep(_question, 'You chose $value.');
  }

  Future<void> _next() async {
    if (_round < _total - 1) {
      setState(() { _round++; _newRound(); });
      BuddyVoice.instance.say(_question);
      return;
    }
    setState(() => _finished = true);
    BuddyVoice.instance.say('All done!');
    await widget.progress.recordPerformanceTrial(
      ProgressRepository.numberGuessKey,
      correct: _firstTry,
      total: _total,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('How Many?',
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
                  label: 'Counting game',
                  count: _finished
                      ? 'Complete'
                      : 'Round ${_round + 1} of $_total',
                  value: _finished ? 1 : _round / _total,
                ),
                const SizedBox(height: 12),
                const BuddyPanel(),
                const SizedBox(height: 14),
                if (_finished)
                  _FinishedCard(
                    stars: _firstTry >= 4 ? 3 : (_firstTry >= 2 ? 2 : 1),
                    onAgain: () => setState(() {
                      _round = 0;
                      _firstTry = 0;
                      _finished = false;
                      _newRound();
                    }),
                    onSay: () => BuddyVoice.instance.say('All done!'),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border)),
                    child: Column(children: [
                      Text(_question,
                          style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              color: AppColors.text)),
                      const SizedBox(height: 4),
                      const Text('Count them, then choose the number.',
                          style: TextStyle(
                              fontSize: 12.5, color: AppColors.mutedText)),
                      const SizedBox(height: 14),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          _count,
                          (i) => SizedBox(
                            width: 54,
                            height: 54,
                            child:
                                Image.asset(_fruit[0], fit: BoxFit.contain),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final answer in _answers)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 5),
                              child: _AnswerButton(
                                value: answer,
                                state: _solved && answer == _count
                                    ? _AnswerState.correct
                                    : _wrong.contains(answer)
                                        ? _AnswerState.soft
                                        : _AnswerState.idle,
                                onTap: () => _pick(answer),
                              ),
                            ),
                        ],
                      ),
                      if (!_solved) ...[
                        const SizedBox(height: 4),
                        Semantics(
                          button: true,
                          label: 'Need a hint',
                          child: IconButton.filledTonal(
                            onPressed: () =>
                                BuddyController.instance.giveHint(
                              _question,
                              _wrong.length + 1,
                            ),
                            icon: const Icon(Icons.lightbulb_rounded, size: 24),
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFFFFF1CC),
                              foregroundColor: const Color(0xFF8A6A1F),
                              minimumSize: const Size(52, 52),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      if (_solved)
                        AutiButton(
                            label: _round < _total - 1
                                ? 'Next fruit'
                                : 'Finish game',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: _next)
                      else
                        AutiAudioButton(
                          label: 'Hear the question',
                          onPressed: () =>
                              BuddyVoice.instance.say(_question),
                        ),
                    ]),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _AnswerState { idle, soft, correct }

class _AnswerButton extends StatelessWidget {
  final int value;
  final _AnswerState state;
  final VoidCallback onTap;
  const _AnswerButton(
      {required this.value, required this.state, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final correct = state == _AnswerState.correct;
    final soft = state == _AnswerState.soft;
    return Semantics(
      button: true,
      label: 'Answer $value',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: correct
                ? const Color(0xFFDDF7E5)
                : soft
                    ? const Color(0xFFF2F0F6)
                    : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
                color: correct ? AppColors.primaryDark : AppColors.border,
                width: correct ? 2.4 : 1.4),
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF2E2A3B).withValues(alpha: .05),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Center(
            child: Text('$value',
                style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: soft
                        ? AppColors.mutedText
                        : AppColors.text)),
          ),
        ),
      ),
    );
  }
}

class _FinishedCard extends StatelessWidget {
  final int stars;
  final VoidCallback onAgain;
  final VoidCallback onSay;
  const _FinishedCard(
      {required this.stars, required this.onAgain, required this.onSay});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
          color: const Color(0xFFEAFBF1),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFFBFEAD2))),
      child: Column(children: [
        const Icon(Icons.emoji_events_rounded,
            size: 52, color: Color(0xFFE2B84D)),
        const SizedBox(height: 8),
        const Text('Well done!',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.text)),
        const SizedBox(height: 6),
        const Text('You counted every fruit.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: AppColors.mutedText)),
        const SizedBox(height: 10),
        Text(
          '${List.filled(stars, '★').join()}${List.filled(3 - stars, '☆').join()}',
          style: const TextStyle(fontSize: 24, color: Color(0xFFE2B84D)),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: AutiButton(
                  label: 'Play again',
                  icon: Icons.refresh_rounded,
                  style: AutiButtonStyle.secondary,
                  onPressed: onAgain)),
          const SizedBox(width: 10),
          Expanded(
              child: AutiButton(
                  label: 'Hear Bobo',
                  icon: Icons.volume_up_rounded,
                  onPressed: onSay)),
        ]),
      ]),
    );
  }
}
