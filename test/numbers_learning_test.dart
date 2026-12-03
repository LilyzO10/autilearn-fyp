import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:autilearn/numbers_learning_screen.dart';

void main() {
  testWidgets('the numbers lesson advances with the arrow', (tester) async {
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = ProgressRepository(MemoryProgressStore());
    await tester.pumpWidget(
      MaterialApp(home: NumbersLearningScreen(progress: repo)),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('ZERO'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('ONE'), findsOneWidget);
    expect(repo.seenCount(LearningModule.numbers), 1);
  });
}
