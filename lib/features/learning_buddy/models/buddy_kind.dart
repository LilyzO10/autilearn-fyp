import 'package:flutter/material.dart';

/// The two companions. The enum name is what gets stored on the device, so
/// adding a third buddy later only needs a new value and a painter.
enum BuddyKind { rexy, bleep }

extension BuddyKindInfo on BuddyKind {
  String get displayName => switch (this) {
        BuddyKind.rexy => 'Rexy',
        BuddyKind.bleep => 'Bleep',
      };

  String get role => switch (this) {
        BuddyKind.rexy => 'A calm little dinosaur',
        BuddyKind.bleep => 'A steady helper robot',
      };

  String get tagline => switch (this) {
        BuddyKind.rexy =>
          'Speaks softly, waits for you, and cheers one small step at a time.',
        BuddyKind.bleep =>
          'Gives one clear instruction at a time and says exactly what comes next.',
      };

  Color get accent => switch (this) {
        BuddyKind.rexy => const Color(0xFF3F8F6E),
        BuddyKind.bleep => const Color(0xFF4A5FA8),
      };

  Color get surface => switch (this) {
        BuddyKind.rexy => const Color(0xFFEAF6EF),
        BuddyKind.bleep => const Color(0xFFEDF1FE),
      };
}

/// Calm visual states. `speaking` is not stored here: the widget derives the
/// mouth animation from [BuddyController.talking], so a celebrating buddy can
/// also be talking at the same time.
enum BuddyMood { idle, celebrating, guiding }
