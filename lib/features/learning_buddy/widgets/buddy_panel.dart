import 'package:flutter/material.dart';

import '../../../app_colors.dart';
import '../controllers/buddy_controller.dart';
import '../models/buddy_kind.dart';
import '../screens/buddy_selection_screen.dart';
import 'learning_buddy_widget.dart';

/// The buddy plus its speech bubble. Drop this at the top of a lesson screen;
/// it sits in the normal layout, so it never floats over the activity.
///
/// Pass [controller] in tests. In the app the shared singleton is used.
class BuddyPanel extends StatelessWidget {
  final BuddyController? controller;
  final bool allowSwitch;

  const BuddyPanel({super.key, this.controller, this.allowSwitch = true});

  @override
  Widget build(BuildContext context) {
    final c = controller ?? BuddyController.instance;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final kind = c.kind;
        final text = c.message.isEmpty
            ? 'I am here with you.'
            : c.message;
        return Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
          decoration: BoxDecoration(
            color: kind.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: kind.accent.withValues(alpha: .18)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                label: allowSwitch ? 'Change buddy' : kind.displayName,
                button: allowSwitch,
                child: GestureDetector(
                  onTap: allowSwitch
                      ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BuddySelectionScreen(controller: c),
                            ),
                          )
                      : null,
                  child: LearningBuddyView(
                    kind: kind,
                    mood: c.mood,
                    talking: c.talking,
                    size: 72,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          kind.displayName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: kind.accent,
                          ),
                        ),
                        if (c.muted) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Text(
                              'Text only',
                              style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.mutedText),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _BuddyIconButton(
                    icon: Icons.volume_up_rounded,
                    label: 'Hear the buddy again',
                    enabled: !c.muted && c.message.isNotEmpty,
                    onTap: c.replay,
                  ),
                  const SizedBox(height: 2),
                  _BuddyIconButton(
                    icon: c.muted
                        ? Icons.volume_off_rounded
                        : Icons.record_voice_over_rounded,
                    label: c.muted
                        ? 'Turn buddy voice on'
                        : 'Turn buddy voice off',
                    onTap: c.toggleMuted,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BuddyIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _BuddyIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.white.withValues(alpha: enabled ? .9 : .45),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(
              icon,
              size: 17,
              color: enabled ? AppColors.text : AppColors.mutedText,
            ),
          ),
        ),
      ),
    );
  }
}
