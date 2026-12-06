import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'buddy.dart';
import 'data/progress_repository.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/widgets/buddy_avatar.dart';

enum DiscoveryKind { shapes, animals }

class _LearningItem {
  final String name;
  final String description;
  final String asset;
  final String? colour;
  const _LearningItem(this.name, this.description, this.asset, {this.colour});
}

class DiscoveryModuleScreen extends StatefulWidget {
  final ProgressRepository progress;
  final DiscoveryKind kind;
  final int initialStage;
  const DiscoveryModuleScreen({
    super.key,
    required this.progress,
    required this.kind,
    this.initialStage = 0,
  });

  @override
  State<DiscoveryModuleScreen> createState() => _DiscoveryModuleScreenState();
}

class _DiscoveryModuleScreenState extends State<DiscoveryModuleScreen> {
  late int _stage; // 0 intro, 1 learn, 2 practice, 3 completed
  int _learnIndex = 0;
  int _questionIndex = 0;
  int? _selected;
  bool _checked = false;
  bool _correct = false;
  int _firstTry = 0;
  int _attempts = 0;
  bool _finishing = false;
  final Set<String> _learned = {};

  bool get _isShapes => widget.kind == DiscoveryKind.shapes;
  String get _title => _isShapes ? 'Shapes & Colours' : 'Animals';
  LearningModule get _module =>
      _isShapes ? LearningModule.shapesColours : LearningModule.animals;
  Color get _surface => _isShapes ? AppColors.shapesSurface : AppColors.animalsSurface;
  List<_LearningItem> get _items => _isShapes ? _shapes : _animals;

  static const _shapes = [
    _LearningItem('Circle', 'A circle is round and purple.', 'assets/learning_elements/80.png', colour: 'Purple'),
    _LearningItem('Triangle', 'A triangle has three sides. It is pink.', 'assets/learning_elements/77.png', colour: 'Pink'),
    _LearningItem('Square', 'A square has four equal sides. It is blue.', 'assets/learning_elements/79.png', colour: 'Blue'),
    _LearningItem('Rectangle', 'A rectangle has four sides. It is green.', 'assets/learning_elements/82.png', colour: 'Green'),
    _LearningItem('Star', 'A star has five points. It is yellow.', 'assets/learning_elements/81.png', colour: 'Yellow'),
    _LearningItem('Oval', 'An oval is round and long. It is orange.', 'assets/learning_elements/78.png', colour: 'Orange'),
  ];

  static const _animals = [
    _LearningItem('Panda', 'A panda is black and white.', 'assets/learning_elements/62.png'),
    _LearningItem('Lion', 'A lion has a big mane.', 'assets/learning_elements/48.png'),
    _LearningItem('Elephant', 'An elephant has a long trunk.', 'assets/learning_elements/52.png'),
    _LearningItem('Rabbit', 'A rabbit has long ears.', 'assets/learning_elements/44.png'),
    _LearningItem('Fish', 'A fish can swim in water.', 'assets/learning_elements/56.png'),
    _LearningItem('Penguin', 'A penguin is a bird that cannot fly.', 'assets/learning_elements/60.png'),
    _LearningItem('Bear', 'A bear has thick fur and strong paws.', 'assets/learning_elements/46.png'),
  ];

  List<int> get _options {
    if (_isShapes) {
      return _questionIndex == 0 ? [0, 1, 2, 3] : [2, 3, 4, 5];
    }
    return _questionIndex == 0 ? [0, 1, 2, 3] : [4, 5, 6, 2];
  }

  int get _answer => _questionIndex == 0 ? (_isShapes ? 0 : 1) : (_isShapes ? 4 : 4);
  String get _instruction => _isShapes
      ? (_questionIndex == 0 ? 'Tap the circle.' : 'Tap the yellow star.')
      : (_questionIndex == 0 ? 'Tap the lion.' : 'Find the fish.');

  @override
  void initState() {
    super.initState();
    _stage = widget.initialStage;
    _learned.addAll(widget.progress.seen(_module));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_stage == 1) {
        _speak('${_items.first.name}. ${_items.first.description}');
      } else if (_stage == 2) {
        _speak(_instruction);
      }
    });
  }

  @override
  void dispose() {
    BuddyVoice.instance.stop();
    super.dispose();
  }

  Future<void> _speak(String text) => BuddyVoice.instance.say(text);

  void _start() {
    setState(() {
      _stage = 1;
      _learnIndex = 0;
      _questionIndex = 0;
      _selected = null;
      _checked = false;
      _attempts = 0;
      _firstTry = 0;
      _finishing = false;
    });
    _speak(_items.first.description);
  }

  Future<void> _nextLesson() async {
    _learned.add(_items[_learnIndex].name);
    await widget.progress.markSeen(_module, _items[_learnIndex].name);
    if (_learnIndex < _items.length - 1) {
      setState(() => _learnIndex++);
      _speak('${_items[_learnIndex].name}. ${_items[_learnIndex].description}');
    } else {
      setState(() {
        _stage = widget.initialStage == 1 ? 4 : 2;
        _questionIndex = 0;
        _selected = null;
        _checked = false;
      });
      if (_stage == 2) {
        _speak(_instruction);
      } else {
        _speak('All done!');
      }
    }
  }

  void _check() {
    if (_selected == null) return;
    setState(() {
      _attempts++;
      _checked = true;
      _correct = _selected == _answer;
      if (_correct && _attempts == 1) _firstTry++;
    });
    _speak(_correct ? 'Good job!' : 'Try again.');
  }

  void _continueQuestion() {
    if (_questionIndex == 0) {
      setState(() {
        _questionIndex = 1;
        _selected = null;
        _checked = false;
        _attempts = 0;
      });
      _speak(_instruction);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    final stars = _firstTry >= 2 ? 3 : (_firstTry == 1 ? 2 : 1);
    await widget.progress.recordPerformanceTrial(
      _isShapes
          ? ProgressRepository.shapesQuizKey
          : ProgressRepository.animalsQuizKey,
      correct: _firstTry,
      total: 2,
    );
    await widget.progress.awardStars(_module, stars);
    if (!mounted) return;
    setState(() => _stage = 3);
    _speak('All done!');
  }

  void _retry() {
    setState(() {
      _selected = null;
      _checked = false;
    });
    _speak(_instruction);
  }

  @override
  Widget build(BuildContext context) {
    final progress = switch (_stage) { 0 => 0.0, 1 => (_learnIndex + 1) / _items.length * .55, 2 => .65 + (_questionIndex + 1) * .15, _ => 1.0 };
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: AutiAudioButton(
              compact: true,
              onPressed: () => _speak(
                _stage == 1
                    ? _items[_learnIndex].description
                    : _stage == 2 ? _instruction : 'Let us learn together.',
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AutiProgressBar(
                  label: _stage == 0 ? _title : _stage == 1
                      ? 'Learn ${_isShapes ? 'Shapes' : 'Animals'}'
                      : _stage == 2
                          ? (_isShapes ? 'Match Shapes' : 'Animal Activity')
                          : 'Completed',
                  value: progress,
                  count: _stage == 0 ? 'Ready' : _stage == 1
                      ? '${_learnIndex + 1} / ${_items.length}'
                      : _stage == 2 ? '${_questionIndex + 1} / 2' : '2 / 2',
                ),
                const SizedBox(height: 18),
                if (_stage == 0) _intro(),
                if (_stage == 1) _learn(),
                if (_stage == 2) _activity(),
                if (_stage == 3) _result(),
                if (_stage == 4) _learnComplete(),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _intro() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 16, 18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_surface, Colors.white],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_title, style: const TextStyle(
                        fontSize: 25, height: 1.1,
                        fontWeight: FontWeight.w800, color: AppColors.text)),
                      const SizedBox(height: 7),
                      Text(
                        _isShapes
                            ? 'Let’s explore shapes and colours.'
                            : 'Let’s discover different animals.',
                        style: const TextStyle(
                          fontSize: 14, height: 1.4,
                          color: AppColors.mutedText),
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        Icon(Icons.auto_awesome_rounded,
                            size: 16, color: _isShapes
                                ? AppColors.shapesAccent : AppColors.animalsAccent),
                        const SizedBox(width: 6),
                        Text('${_items.length} things to discover',
                          style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w800,
                            color: AppColors.mutedText)),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const BuddyAvatar(size: 84),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('Let’s look first',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800,
              color: AppColors.text)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.sizeOf(context).width > 520 ? 3 : 2,
              mainAxisSpacing: 11,
              crossAxisSpacing: 11,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, i) => _previewTile(_items[i], i),
          ),
          const SizedBox(height: 20),
          AutiButton(
            label: _isShapes ? 'Start Exploring' : 'Explore Animals',
            icon: Icons.play_arrow_rounded,
            onPressed: _start,
          ),
          const SizedBox(height: 10),
          AutiAudioButton(
            label: 'Listen to instructions',
            onPressed: () => _speak(_isShapes
                ? 'Let us explore shapes and colours.'
                : 'Let us discover different animals.'),
          ),
        ],
      );

  Widget _previewTile(_LearningItem item, int index) {
    final tints = _isShapes
        ? [AppColors.numbersSurface, AppColors.shapesSurface, AppColors.softBlue]
        : [AppColors.animalsSurface, AppColors.alphabetSurface, AppColors.numbersSurface];
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: tints[index % tints.length],
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x0A29344D), blurRadius: 9, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Image.asset(item.asset, fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.auto_awesome_rounded,
                color: AppColors.primaryDark, size: 42)),
          ),
          const SizedBox(height: 5),
          Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800,
              color: AppColors.text)),
        ],
      ),
    );
  }

  Widget _learn() {
    final item = _items[_learnIndex];
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(color: Color(0x0D29344D), blurRadius: 14, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Container(
                height: 220,
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Image.asset(item.asset, fit: BoxFit.contain),
              ),
              const SizedBox(height: 16),
              Text(item.name, style: const TextStyle(
                fontSize: 29, fontWeight: FontWeight.w800, color: AppColors.text)),
              const SizedBox(height: 7),
              Text(item.description, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, height: 1.4,
                  color: AppColors.mutedText)),
              const SizedBox(height: 16),
              AutiAudioButton(
                label: 'Listen Again',
                onPressed: () => _speak('${item.name}. ${item.description}'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        AutiStepDots(count: _items.length, activeIndex: _learnIndex),
        const SizedBox(height: 18),
        AutiButton(
          label: _learnIndex == _items.length - 1 ? 'Start Activity' : 'Next',
          icon: Icons.arrow_forward_rounded,
          onPressed: _nextLesson,
        ),
      ],
    );
  }

  Widget _learnComplete() => Column(
        children: [
          AutiFeedbackCard(
            title: 'Learning complete!',
            message: 'You have explored all the ${_isShapes ? 'shapes and colours' : 'animals'}. You can practise whenever you are ready.',
            positive: true,
            icon: Icons.auto_awesome_rounded,
          ),
          const SizedBox(height: 16),
          AutiButton(
            label: 'Back to learning path',
            icon: Icons.arrow_back_rounded,
            style: AutiButtonStyle.primary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );

  Widget _activity() => Column(
        children: [
          Row(
            children: [
              const BuddyAvatar(size: 72),
              const SizedBox(width: 9),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(13, 12, 12, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      AutiAudioButton(
                        compact: true,
                        onPressed: () => _speak(_instruction),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_instruction,
                          style: const TextStyle(fontSize: 16,
                            fontWeight: FontWeight.w800, color: AppColors.text)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _options.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.12,
            ),
            itemBuilder: (context, i) {
              final index = _options[i];
              final item = _items[index];
              final selected = _selected == index;
              final right = index == _answer;
              return AutiChoiceCard(
                label: item.name,
                selected: selected,
                enabled: !_checked,
                correct: _checked && selected ? right : null,
                onTap: () {
                  setState(() => _selected = index);
                  _speak(item.name);
                },
                child: Image.asset(item.asset, fit: BoxFit.contain),
              );
            },
          ),
          const SizedBox(height: 16),
          if (_checked)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AutiFeedbackCard(
                title: _correct ? 'Great job!' : 'Let’s try again',
                message: _correct
                    ? 'You found the right answer.'
                    : 'That is okay. Have another try.',
                positive: _correct,
                icon: _correct ? Icons.star_rounded : Icons.refresh_rounded,
              ),
            ),
          if (!_checked)
            AutiButton(
              label: 'Check Answer',
              icon: Icons.check_rounded,
              onPressed: _selected == null ? null : _check,
            )
          else if (_correct)
            AutiButton(
              label: _questionIndex == 0 ? 'Next Activity' : 'Finish',
              icon: Icons.arrow_forward_rounded,
              onPressed: _continueQuestion,
            )
          else
            AutiButton(
              label: 'Try Again',
              icon: Icons.refresh_rounded,
              style: AutiButtonStyle.secondary,
              onPressed: _retry,
            ),
        ],
      );

  Widget _result() {
    final stars = _firstTry >= 2 ? 3 : (_firstTry == 1 ? 2 : 1);
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7D9),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: const Color(0xFFF1E3A9)),
          ),
          child: Column(
            children: [
              const Text('⭐', style: TextStyle(fontSize: 62)),
              const Text('Amazing work!',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800,
                  color: AppColors.text)),
              const SizedBox(height: 6),
              Text('You finished $_title.',
                style: const TextStyle(fontSize: 15, color: AppColors.mutedText)),
              const SizedBox(height: 10),
              Text('${List.filled(stars, '★').join()}${List.filled(3 - stars, '☆').join()}',
                style: const TextStyle(fontSize: 34, color: AppColors.primaryDark)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        AutiButton(label: 'Play Again', icon: Icons.replay_rounded, onPressed: _start),
        const SizedBox(height: 10),
        AutiButton(label: 'Back to Home', icon: Icons.home_rounded,
          style: AutiButtonStyle.secondary, onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}

