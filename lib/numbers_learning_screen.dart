import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'buddy.dart';
import 'data/progress_repository.dart';
import 'widgets/autilearn_components.dart';
import 'features/learning_buddy/widgets/buddy_panel.dart';
import 'features/learning_buddy/controllers/buddy_controller.dart';

class NumbersLearningScreen extends StatefulWidget {
  final ProgressRepository progress;
  const NumbersLearningScreen({super.key, required this.progress});
  @override
  State<NumbersLearningScreen> createState() => _NumbersLearningScreenState();
}

class _NumbersLearningScreenState extends State<NumbersLearningScreen> {
  int _number = 0;
  late Set<String> _seen;
  static const _words = ['zero','one','two','three','four','five','six','seven','eight','nine','ten'];
  String _digitAsset(int n) => 'assets/learning_elements/${n == 0 ? 43 : 33 + n}.png';

  @override
  void dispose() {
    BuddyVoice.instance.stop();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _seen = widget.progress.seen(LearningModule.numbers);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        BuddyController.instance.setMessage('Let’s meet the numbers.');
        BuddyVoice.instance.say("Let's meet the numbers.");
      }
    });
  }

  Future<void> _markSeen() async {
    _seen.add('$_number');
    await widget.progress.markSeen(LearningModule.numbers, '$_number');
  }

  Future<void> _next() async {
    await _markSeen();
    if (_number < 10) {
      setState(() => _number++);
      BuddyController.instance.setMessage(_words[_number]);
      BuddyVoice.instance.say(_words[_number]);
    } else {
      if (!mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Meet the Numbers')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                AutiProgressBar(label: 'Learn numbers', count: '${_seen.length} / 11 learned', value: _seen.length / 11),
                const SizedBox(height: 12),
                const BuddyPanel(),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: AppColors.numbersSurface,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0xFFF0E0B5))),
                  child: Column(children: [
                    Text(_words[_number].toUpperCase(),
                      style: const TextStyle(fontSize: 15, letterSpacing: 2,
                        fontWeight: FontWeight.w900, color: AppColors.mutedText)),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 175,
                      child: _number == 10
                          ? const Center(child: Text('10',
                              style: TextStyle(fontSize: 112, fontWeight: FontWeight.w900,
                                color: AppColors.primaryDark)))
                          : Image.asset(_digitAsset(_number), fit: BoxFit.contain),
                    ),
                    Text('$_number', style: const TextStyle(fontSize: 17,
                      fontWeight: FontWeight.w900, color: AppColors.text)),
                    const SizedBox(height: 13),
                    AutiAudioButton(label: 'Hear the number',
                      onPressed: () => BuddyVoice.instance.say(_words[_number])),
                  ]),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: Colors.white,
                    borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                  child: Column(children: [
                    Text(_number == 0 ? 'Zero means none.' : 'Let us count $_number ${_number == 1 ? 'fruit' : 'fruits'}.',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.text)),
                    const SizedBox(height: 12),
                    if (_number == 0)
                      Image.asset('assets/learning_elements/73.png', width: 120, height: 85, fit: BoxFit.contain)
                    else
                      Wrap(
                        alignment: WrapAlignment.center, spacing: 6, runSpacing: 6,
                        children: List.generate(_number, (i) => SizedBox(
                          width: 42, height: 42,
                          child: Image.asset('assets/learning_elements/${64 + (i % 6)}.png', fit: BoxFit.contain))),
                      ),
                  ]),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  if (_number > 0) ...[
                    Expanded(child: AutiButton(label: 'Previous', icon: Icons.arrow_back_rounded,
                      style: AutiButtonStyle.secondary,
                      onPressed: () {
                        setState(() => _number--);
                        BuddyVoice.instance.say(_words[_number]);
                      })),
                    const SizedBox(width: 9),
                  ],
                  Expanded(child: AutiButton(
                    label: _number == 10 ? 'Finish learning' : 'Next number',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _next)),
                ]),
                const SizedBox(height: 8),
                AutiButton(label: 'Listen again', icon: Icons.volume_up_rounded,
                  style: AutiButtonStyle.secondary,
                  onPressed: () => BuddyVoice.instance.say(_words[_number])),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
