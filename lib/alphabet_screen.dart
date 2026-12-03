import 'package:flutter/material.dart';
import 'buddy.dart';
import 'app_colors.dart';
import 'data/progress_repository.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';
import 'features/learning_buddy/models/buddy_kind.dart';
import 'features/learning_buddy/widgets/buddy_avatar.dart';

class AlphabetScreen extends StatefulWidget {
  final ProgressRepository progress;
  const AlphabetScreen({super.key, required this.progress});

  @override
  State<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends State<AlphabetScreen> {
  static const groups = [
    LetterGroup('Lesson 01', 'Letters A – E', 'Aa', AppColors.numbersSurface, AppColors.primaryDark, 0, 5),
    LetterGroup('Lesson 02', 'Letters F – J', 'Ff', AppColors.softBlue, AppColors.primaryDark, 5, 5),
    LetterGroup('Lesson 03', 'Letters K – O', 'Kk', AppColors.shapesSurface, AppColors.shapesAccent, 10, 5),
    LetterGroup('Lesson 04', 'Letters P – T', 'Pp', AppColors.background, AppColors.primaryDark, 15, 5),
    LetterGroup('Lesson 05', 'Letters U – Z', 'Uu', AppColors.alphabetSurface, AppColors.alphabetAccent, 20, 6),
  ];

  static const items = [
    ['A', 'apple', '🍎'], ['B', 'ball', '⚽'], ['C', 'cat', '🐱'],
    ['D', 'dog', '🐶'], ['E', 'egg', '🥚'], ['F', 'fish', '🐟'],
    ['G', 'grapes', '🍇'], ['H', 'hat', '🎩'], ['I', 'ice cream', '🍦'],
    ['J', 'juice', '🧃'], ['K', 'kite', '🪁'], ['L', 'lion', '🦁'],
    ['M', 'moon', '🌙'], ['N', 'nest', '🪺'], ['O', 'orange', '🍊'],
    ['P', 'pig', '🐷'], ['Q', 'queen', '👑'], ['R', 'rabbit', '🐰'],
    ['S', 'sun', '☀️'], ['T', 'tree', '🌳'], ['U', 'umbrella', '☂️'],
    ['V', 'van', '🚐'], ['W', 'whale', '🐳'], ['X', 'x-ray', '🩻'],
    ['Y', 'yo-yo', '🪀'], ['Z', 'zebra', '🦓'],
  ];

  late Set<String> _seen;

  @override
  void initState() {
    super.initState();
    _seen = widget.progress.seen(LearningModule.alphabet);
  }

  int _seenIn(LetterGroup group) {
    return items
        .skip(group.start)
        .take(group.count)
        .where((item) => _seen.contains(item[0]))
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final completed = _seen.length.clamp(0, items.length);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Alphabet',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(
              child: Text(
                '$completed / 26',
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                const Text(
                  'Alphabet Learning',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Choose a letter group to start learning.',
                  style: TextStyle(fontSize: 14, color: AppColors.mutedText),
                ),
                const SizedBox(height: 18),
                _AlphabetGuideCard(),
                const SizedBox(height: 20),
                const Text(
                  'Your lessons',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 12),
                for (final group in groups) ...[
                  _LessonRow(
                    group: group,
                    completed: _seenIn(group),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AlphabetGroupScreen(
                            progress: widget.progress,
                            group: group,
                            items: items,
                          ),
                        ),
                      );
                      if (mounted) {
                        setState(() {
                          _seen = widget.progress.seen(LearningModule.alphabet);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 11),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LetterGroup {
  final String lesson;
  final String title;
  final String visual;
  final Color background;
  final Color accent;
  final int start;
  final int count;

  const LetterGroup(
    this.lesson,
    this.title,
    this.visual,
    this.background,
    this.accent,
    this.start,
    this.count,
  );
}

class _AlphabetGuideCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.numbersSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const BuddyAvatar(size: 72),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Let’s learn together!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF354B57),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Choose one small lesson at a time.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF627984)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  final LetterGroup group;
  final int completed;
  final VoidCallback onTap;

  const _LessonRow({
    required this.group,
    required this.completed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = completed / group.count;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 104),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEAE9EC)),
          ),
          child: Row(
            children: [
              Container(
                width: 78,
                height: 78,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: group.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  group.visual,
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.w800,
                    color: group.accent,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.lesson,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF888994),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      group.title,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 5,
                        backgroundColor: const Color(0xFFF0F0F2),
                        color: group.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed of ${group.count} letters explored',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF888994),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9A9BA3),
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AlphabetGroupScreen extends StatefulWidget {
  final ProgressRepository progress;
  final LetterGroup group;
  final List<List<String>> items;

  const AlphabetGroupScreen({
    super.key,
    required this.progress,
    required this.group,
    required this.items,
  });

  @override
  State<AlphabetGroupScreen> createState() => _AlphabetGroupScreenState();
}

class _AlphabetGroupScreenState extends State<AlphabetGroupScreen> {
  int _index = 0;
  late Set<String> _seen;
  late String _bubble;
  String _spoken = '';

  List<List<String>> get _groupItems => widget.items
      .skip(widget.group.start)
      .take(widget.group.count)
      .toList();

  List<String> get _current => _groupItems[_index];

  @override
  void initState() {
    super.initState();
    _seen = widget.progress.seen(LearningModule.alphabet);
    _bubble = 'Let’s learn ${widget.group.title.toLowerCase()}!';
    // The first letter is already on screen, so it counts as explored.
    // Without this, opening a group and pressing "Next" through it marked
    // every letter except the first one, and the module could never reach
    // 26/26 — which kept the tracing activity locked forever.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _markSeen(_current[0]);
    });
    _spoken = '${_current[0]}. ${_current[0]} is for ${_current[1]}.';
    Future.microtask(() => BuddyVoice.instance.say(_bubble));
  }

  @override
  void dispose() {
    BuddyVoice.instance.stop();
    super.dispose();
  }

  Future<void> _markSeen(String letter) async {
    if (_seen.contains(letter)) return;
    setState(() => _seen.add(letter));
    await _save();
  }

  Future<void> _save() async {
    // Stars describe the whole module (all 26 letters), and awards may only
    // raise them. Computing from widget.items.length used to downgrade a
    // child's 3 stars to 1 whenever they revisited an early letter group.
    await widget.progress.setSeen(LearningModule.alphabet, _seen);
    await widget.progress.awardStars(
      LearningModule.alphabet,
      widget.progress.starsForSeen(LearningModule.alphabet),
    );
  }

  void _showLetter(int index) {
    final item = _groupItems[index];
    final letter = item[0];
    final word = item[1];
    final isNew = !_seen.contains(letter);
    var message = '$letter. $letter is for $word.';
    var happy = false;

    setState(() {
      _index = index;
      _seen.add(letter);
      if (isNew && _seen.length % 5 == 0) {
        message += ' Great learning! You explored ${_seen.length} letters.';
        happy = true;
      }
      if (_seen.length == widget.items.length && isNew) {
        message = 'Amazing! You explored the whole alphabet!';
        happy = true;
      }
      _bubble = message;
    });
    BuddyController.instance.setMessage(
      message,
      mood: happy ? BuddyMood.celebrating : BuddyMood.idle,
    );
    _spoken = '$letter. $letter is for $word.';
    _save();
    // The praise stays in the speech bubble so every letter keeps its
    // recorded voice; appending praise used to push the line to device TTS.
    BuddyVoice.instance.say(_spoken);
  }

  @override
  Widget build(BuildContext context) {
    final item = _current;
    final letter = item[0];
    final word = item[1];
    final picture = item[2];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          widget.group.title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_index + 1}/${_groupItems.length}',
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Row(
                  children: [
                    const BuddyAvatar(size: 76),
                    const SizedBox(width: 12),
                    Expanded(child: SpeechBubble(text: _bubble)),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFEAE9EC)),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 112,
                        child: Image.asset(
                          'assets/alphabet_letters/${letter.toLowerCase()}.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Text(
                            '$letter${letter.toLowerCase()}',
                            style: TextStyle(
                              fontSize: 100,
                              height: 1.0,
                              fontWeight: FontWeight.w800,
                              color: widget.group.accent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 170,
                        height: 158,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: widget.group.background,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          picture,
                          style: const TextStyle(fontSize: 82),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        '$letter is for ${word[0].toUpperCase()}${word.substring(1)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AutiAudioButton(
                        label: 'Listen',
                        onPressed: () => BuddyVoice.instance.say(_spoken),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AutiButton(
                        label: 'Back',
                        icon: Icons.arrow_back_rounded,
                        style: AutiButtonStyle.soft,
                        onPressed: _index == 0 ? null : () => _showLetter(_index - 1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AutiButton(
                        label: _index == _groupItems.length - 1 ? 'Finish lesson' : 'Next',
                        icon: Icons.arrow_forward_rounded,
                        style: AutiButtonStyle.primary,
                        onPressed: _index == _groupItems.length - 1
                            ? () async {
                                // Finishing a lesson counts every letter in it.
                                // Two reasons: the child has been through the
                                // whole group, and the tracing activity must
                                // unlock reliably once all 26 are covered.
                                setState(() {
                                  for (final item in _groupItems) {
                                    _seen.add(item[0]);
                                  }
                                });
                                await _save();
                                if (context.mounted) Navigator.pop(context);
                              }
                            : () => _showLetter(_index + 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _groupItems.length; i++)
                      InkWell(
                        onTap: () => _showLetter(i),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _seen.contains(_groupItems[i][0])
                                ? const Color(0xFFE4F0E3)
                                : widget.group.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: i == _index
                                  ? widget.group.accent
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            _groupItems[i][0],
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: widget.group.accent,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
