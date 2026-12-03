import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'alphabet_screen.dart';
import 'alphabet_trace_screen.dart';
import 'data/progress_repository.dart';
import 'numbers_learning_screen.dart';
import 'numbers_screen.dart';
import 'number_trace_screen.dart';
import 'number_guess_screen.dart';
import 'matching_game_screen.dart';
import 'shape_trace_screen.dart';
import 'discovery_module_screen.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/widgets/buddy_panel.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';

enum ModuleHubKind { alphabet, numbers, shapes, animals }

LearningModule moduleFor(ModuleHubKind kind) => switch (kind) {
  ModuleHubKind.alphabet => LearningModule.alphabet,
  ModuleHubKind.numbers => LearningModule.numbers,
  ModuleHubKind.shapes => LearningModule.shapesColours,
  ModuleHubKind.animals => LearningModule.animals,
};

class ModuleHubScreen extends StatefulWidget {
  final ProgressRepository progress;
  final ModuleHubKind kind;
  const ModuleHubScreen({super.key, required this.progress, required this.kind});

  @override
  State<ModuleHubScreen> createState() => _ModuleHubScreenState();
}

class _ModuleHubScreenState extends State<ModuleHubScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BuddyController.instance.setMessage('Pick one.');
    });
  }

  ProgressRepository get progress => widget.progress;
  ModuleHubKind get kind => widget.kind;
  LearningModule get _module => moduleFor(kind);

  String get title => switch (kind) {
    ModuleHubKind.alphabet => 'Alphabet',
    ModuleHubKind.numbers => 'Numbers',
    ModuleHubKind.shapes => 'Shapes & Colours',
    ModuleHubKind.animals => 'Animals',
  };
  int get _total => _module.lessonCount;
  int get _seen => progress.seenCount(_module);
  bool get _unlocked => progress.isPracticeUnlocked(_module);
  int get _stars => progress.starsFor(_module);
  Color get _accent => switch (kind) {
    ModuleHubKind.alphabet => AppColors.alphabetAccent,
    ModuleHubKind.numbers => AppColors.numbersAccent,
    ModuleHubKind.shapes => AppColors.shapesAccent,
    ModuleHubKind.animals => AppColors.animalsAccent,
  };
  Color get _surface => switch (kind) {
    ModuleHubKind.alphabet => AppColors.alphabetSurface,
    ModuleHubKind.numbers => AppColors.numbersSurface,
    ModuleHubKind.shapes => AppColors.shapesSurface,
    ModuleHubKind.animals => AppColors.animalsSurface,
  };

  Future<void> _openLearn(BuildContext context) async {
    final Widget page = switch (kind) {
      ModuleHubKind.alphabet => AlphabetScreen(progress: progress),
      ModuleHubKind.numbers => NumbersLearningScreen(progress: progress),
      ModuleHubKind.shapes => DiscoveryModuleScreen(progress: progress, kind: DiscoveryKind.shapes, initialStage: 1),
      ModuleHubKind.animals => DiscoveryModuleScreen(progress: progress, kind: DiscoveryKind.animals, initialStage: 1),
    };
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() {});
  }

  Future<void> _openPractice(BuildContext context) async {
    if (!_unlocked) return;
    final Widget page = switch (kind) {
      ModuleHubKind.alphabet => AlphabetTraceScreen(progress: progress),
      ModuleHubKind.numbers => NumbersScreen(progress: progress),
      ModuleHubKind.shapes => DiscoveryModuleScreen(progress: progress, kind: DiscoveryKind.shapes, initialStage: 2),
      ModuleHubKind.animals => DiscoveryModuleScreen(progress: progress, kind: DiscoveryKind.animals, initialStage: 2),
    };
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() {});
  }

  Future<void> _openNumberTrace(BuildContext context) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => NumberTraceScreen(progress: progress)));
    if (mounted) setState(() {});
  }

  Future<void> _openShapeTrace(BuildContext context) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => ShapeTraceScreen(progress: progress)));
    if (mounted) setState(() {});
  }

  Future<void> _openMatching(BuildContext context) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => MatchingGameScreen(progress: progress)));
    if (mounted) setState(() {});
  }

  Future<void> _openNumberGuess(BuildContext context) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => NumberGuessScreen(progress: progress)));
    if (mounted) setState(() {});
  }

  String get _learnTitle => switch (kind) {
    ModuleHubKind.alphabet => 'Learn A–Z',
    ModuleHubKind.numbers => 'Meet the Numbers',
    ModuleHubKind.shapes => 'Discover Shapes & Colours',
    ModuleHubKind.animals => 'Meet the Animals',
  };
  String get _learnText => switch (kind) {
    ModuleHubKind.alphabet => 'See each letter, hear its name and learn a word.',
    ModuleHubKind.numbers => 'Recognise numbers 0 to 10 before counting.',
    ModuleHubKind.shapes => 'Look at each shape and notice its colour.',
    ModuleHubKind.animals => 'Meet each animal and learn one simple fact.',
  };
  String get _practiceTitle => switch (kind) {
    ModuleHubKind.alphabet => 'Trace & Write',
    ModuleHubKind.numbers => 'Count Fruits',
    ModuleHubKind.shapes => 'Find & Match',
    ModuleHubKind.animals => 'Animal Challenge',
  };
  String get _practiceText => switch (kind) {
    ModuleHubKind.alphabet => 'Practise drawing letters with a visual guide.',
    ModuleHubKind.numbers => 'Move real fruit pictures into the basket.',
    ModuleHubKind.shapes => 'Find the shape or colour you have learned.',
    ModuleHubKind.animals => 'Recognise animals from their pictures.',
  };

  @override
  Widget build(BuildContext context) {
    final progressFraction = _seen / _total;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(19),
                  decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: _accent.withValues(alpha: .22))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text("Bobo's learning path",
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.text)),
                    const SizedBox(height: 6),
                    const Text('Every little step helps you grow. Learn first, then try a challenge.',
                      style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.mutedText)),
                    const SizedBox(height: 14),
                    AutiProgressBar(label: 'Learning progress', count: '$_seen / $_total', value: progressFraction),
                  ]),
                ),
                const SizedBox(height: 22),
                const Text('Your learning journey',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.text)),
                const SizedBox(height: 6),
                const Text('Take one step at a time. You can pause and come back whenever you like.',
                  style: TextStyle(fontSize: 13, color: AppColors.mutedText)),
                const SizedBox(height: 16),
                _JourneyCard(number: '01', title: _learnTitle, description: _learnText,
                  icon: Icons.menu_book_rounded, accent: _accent, surface: _surface,
                  status: _unlocked ? 'Learning complete' : 'Start here',
                  enabled: true, onTap: () => _openLearn(context)),
                Center(child: Container(width: 3, height: 24,
                  decoration: BoxDecoration(color: _accent.withValues(alpha: .35), borderRadius: BorderRadius.circular(5)))),
                _JourneyCard(number: '02', title: _practiceTitle, description: _practiceText,
                  icon: kind == ModuleHubKind.alphabet ? Icons.edit_rounded :
                    kind == ModuleHubKind.numbers ? Icons.shopping_basket_rounded : Icons.extension_rounded,
                  accent: _unlocked ? _accent : AppColors.mutedText,
                  surface: _unlocked ? _surface : const Color(0xFFF0F1F5),
                  status: _unlocked ? 'Ready to practise' : 'Complete step 01 to unlock',
                  enabled: _unlocked, onTap: () => _openPractice(context)),
                if (kind == ModuleHubKind.shapes) ...[
                  Center(child: Container(width: 3, height: 24,
                    decoration: BoxDecoration(color: _accent.withValues(alpha: .35), borderRadius: BorderRadius.circular(5)))),
                  _JourneyCard(number: '03', title: 'Trace Shapes',
                    description: 'Follow the pale outline with your finger.',
                    icon: Icons.gesture_rounded, accent: _accent, surface: _surface,
                    status: 'Six shapes to trace', enabled: true,
                    onTap: () => _openShapeTrace(context)),
                ],
                if (kind == ModuleHubKind.numbers) ...[
                  Center(child: Container(width: 3, height: 24,
                    decoration: BoxDecoration(color: _accent.withValues(alpha: .35), borderRadius: BorderRadius.circular(5)))),
                  _JourneyCard(number: '03', title: 'Write Numbers',
                    description: 'Trace 0 to 10. Each card shows the same number of fruit.',
                    icon: Icons.draw_rounded, accent: _accent, surface: _surface,
                    status: 'Practise writing', enabled: true,
                    onTap: () => _openNumberTrace(context)),
                  Center(child: Container(width: 3, height: 24,
                    decoration: BoxDecoration(color: _accent.withValues(alpha: .35), borderRadius: BorderRadius.circular(5)))),
                  _JourneyCard(number: '04', title: 'How Many?',
                    description: 'Look at the fruit and choose the right number.',
                    icon: Icons.quiz_rounded, accent: _accent, surface: _surface,
                    status: 'Three gentle choices', enabled: true,
                    onTap: () => _openNumberGuess(context)),
                  Center(child: Container(width: 3, height: 24,
                    decoration: BoxDecoration(color: _accent.withValues(alpha: .35), borderRadius: BorderRadius.circular(5)))),
                  _JourneyCard(number: '05', title: 'Matching Game',
                    description: 'Draw a line from a number to the same number of fruit.',
                    icon: Icons.gesture_rounded, accent: _accent, surface: _surface,
                    status: 'Two rounds of three pairs', enabled: true,
                    onTap: () => _openMatching(context)),
                ],
                const SizedBox(height: 14),
                const BuddyPanel(),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    const Icon(Icons.emoji_events_rounded, color: Color(0xFFE2B84D), size: 30),
                    const SizedBox(width: 11),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Your collection', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.text)),
                      Text(_stars == 0 ? 'Your first stars are waiting.' : 'You have earned $_stars stars in this module.',
                        style: const TextStyle(fontSize: 12, color: AppColors.mutedText)),
                    ])),
                    Text('${List.filled(_stars, '★').join()}${List.filled(3 - _stars, '☆').join()}',
                      style: const TextStyle(color: Color(0xFFE2B84D), fontSize: 19)),
                  ]),
                ),
                const SizedBox(height: 14),
                const Text('Your badges',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.text)),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _RewardBadge(label: 'Explorer', icon: Icons.explore_rounded, earned: _unlocked),
                    _RewardBadge(label: 'Star Learner', icon: Icons.star_rounded, earned: _stars > 0),
                    if (kind == ModuleHubKind.alphabet)
                      _RewardBadge(label: 'Letter Creator', icon: Icons.edit_rounded,
                        earned: progress.tracedLetters().isNotEmpty),
                    if (kind == ModuleHubKind.numbers)
                      _RewardBadge(label: 'Number Writer', icon: Icons.draw_rounded,
                        earned: progress.tracedNumbers().isNotEmpty),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white,
                    borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
                  child: const Row(children: [
                    Icon(Icons.favorite_rounded, color: Color(0xFFD78B9D), size: 22),
                    SizedBox(width: 9),
                    Expanded(child: Text('Show your progress to someone who cheers you on.',
                      style: TextStyle(fontSize: 12, height: 1.35, color: AppColors.mutedText))),
                  ]),
                ),
                const SizedBox(height: 12),
                const Text('No timers. No losing points. Your progress stays saved.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.mutedText)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  final String number, title, description, status;
  final IconData icon;
  final Color accent, surface;
  final bool enabled;
  final VoidCallback onTap;
  const _JourneyCard({required this.number, required this.title, required this.description,
    required this.status, required this.icon, required this.accent, required this.surface,
    required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : .66,
    child: Material(
      color: surface, borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: enabled ? onTap : null, borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: .24), width: 1.3)),
          child: Row(children: [
            Container(width: 48, height: 48,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .8), borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: accent, size: 25)),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$number  $title', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.text)),
              const SizedBox(height: 4),
              Text(description, style: const TextStyle(fontSize: 12, height: 1.3, color: AppColors.mutedText)),
              const SizedBox(height: 7),
              Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: accent)),
            ])),
            Icon(enabled ? Icons.arrow_forward_ios_rounded : Icons.lock_rounded, color: accent, size: 17),
          ]),
        ),
      ),
    ),
  );
}


class _RewardBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool earned;
  const _RewardBadge({required this.label, required this.icon, required this.earned});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(
      color: earned ? const Color(0xFFFFF4D5) : const Color(0xFFF0F1F5),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: earned ? const Color(0xFFE9D38F) : AppColors.border),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(earned ? icon : Icons.lock_outline_rounded,
        size: 16, color: earned ? const Color(0xFF987323) : AppColors.mutedText),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
        color: earned ? AppColors.text : AppColors.mutedText)),
    ]),
  );
}
