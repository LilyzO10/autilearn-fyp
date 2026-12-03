import 'package:flutter/material.dart';

import '../controllers/buddy_controller.dart';
import 'learning_buddy_widget.dart';

/// The chosen buddy at a fixed size, kept in sync with the shared controller.
///
/// Use this anywhere a screen already has its own greeting card or speech
/// bubble. Screens without one use [BuddyPanel] instead, which adds the
/// replay and mute controls.
class BuddyAvatar extends StatelessWidget {
  final double size;
  final BuddyController? controller;

  const BuddyAvatar({super.key, this.size = 72, this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller ?? BuddyController.instance;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) => LearningBuddyView(
        kind: c.kind,
        mood: c.mood,
        talking: c.talking,
        size: size,
      ),
    );
  }
}
