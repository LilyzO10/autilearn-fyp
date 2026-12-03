import 'dart:async';

import 'package:autilearn/features/learning_buddy/rive_buddy_config.dart';

/// The Rive runtime loads a native text library that is not part of the
/// headless test host, so widget tests use the painted buddy fallback.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  RiveBuddyConfig.enabled = false;
  await testMain();
}
