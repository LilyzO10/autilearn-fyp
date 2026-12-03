import 'package:flutter/material.dart';

import '../../../app_colors.dart';
import '../controllers/buddy_controller.dart';
import '../models/buddy_kind.dart';
import '../widgets/learning_buddy_widget.dart';

/// Pick the companion. Reachable from Learning preferences and from the buddy
/// panel itself, so a parent can change it without leaving the lesson.
class BuddySelectionScreen extends StatefulWidget {
  final BuddyController? controller;
  const BuddySelectionScreen({super.key, this.controller});

  @override
  State<BuddySelectionScreen> createState() => _BuddySelectionScreenState();
}

class _BuddySelectionScreenState extends State<BuddySelectionScreen> {
  @override
  void initState() {
    super.initState();
    (widget.controller ?? BuddyController.instance).load();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller ?? BuddyController.instance;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Choose your buddy',
            style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AnimatedBuilder(
              animation: c,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
                children: [
                  const Text('A friend for learning',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.text)),
                  const SizedBox(height: 6),
                  const Text(
                    'Both friends speak calmly and give one step at a time. '
                    'Pick the one that feels right. You can change this later.',
                    style: TextStyle(
                        fontSize: 13, height: 1.4, color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 18),
                  for (final kind in BuddyKind.values) ...[
                    _BuddyCard(
                      kind: kind,
                      selected: c.kind == kind,
                      onTap: () async {
                        final navigator = Navigator.of(context);
                        await c.selectKind(kind);
                        navigator.pop();
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 6),
                  const Row(
                    children: [
                      Icon(Icons.lock_outline_rounded,
                          size: 15, color: AppColors.mutedText),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'No timers and no lost points. The buddy only helps.',
                          style: TextStyle(
                              fontSize: 11.5, color: AppColors.mutedText),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BuddyCard extends StatelessWidget {
  final BuddyKind kind;
  final bool selected;
  final VoidCallback onTap;

  const _BuddyCard({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? kind.surface : Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
                color: selected ? kind.accent : AppColors.border,
                width: selected ? 2 : 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              LearningBuddyView(kind: kind, size: 96),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(kind.displayName,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.text)),
                        const SizedBox(width: 8),
                        if (selected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: kind.accent),
                            ),
                            child: Text('Selected',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: kind.accent)),
                          ),
                      ],
                    ),
                    Text(kind.role,
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: kind.accent)),
                    const SizedBox(height: 5),
                    Text(kind.tagline,
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: AppColors.mutedText)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.touch_app_rounded,
                          size: 16,
                          color: kind.accent,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          selected ? 'Your buddy now' : 'Tap to choose',
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: kind.accent),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small entry point used by Learning preferences.
Future<void> openBuddySelection(BuildContext context) {
  return Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const BuddySelectionScreen()),
  );
}
