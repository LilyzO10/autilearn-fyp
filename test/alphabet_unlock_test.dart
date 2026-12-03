import 'package:autilearn/alphabet_screen.dart';
import 'package:autilearn/buddy.dart';
import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression: the first letter of a lesson was never marked as seen, because
/// only "Next"/"Back" recorded a letter. A child who finished all five groups
/// ended at 21/26 and the tracing activity stayed locked forever.
void main() {
  testWidgets('opening a lesson counts its first letter', (tester) async {
    BuddyVoice.instance.enabled = false;
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = ProgressRepository(MemoryProgressStore());
    const items = [
      ['A', 'apple', '🍎'],
      ['B', 'ball', '⚽'],
      ['C', 'cat', '🐱'],
      ['D', 'dog', '🐶'],
      ['E', 'egg', '🥚'],
    ];
    const group = LetterGroup(
      'Lesson 01',
      'Letters A – E',
      'Aa',
      Color(0xFFEAF0FC),
      Color(0xFF4969CC),
      0,
      5,
    );

    await tester.pumpWidget(MaterialApp(
      home: AlphabetGroupScreen(progress: repo, group: group, items: items),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(repo.seen(LearningModule.alphabet), contains('A'));

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
    }

    expect(
      repo.seen(LearningModule.alphabet),
      containsAll(<String>['A', 'B', 'C', 'D', 'E']),
    );
    expect(repo.seenCount(LearningModule.alphabet), 5);
  });
}
