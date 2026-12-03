import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:autilearn/numbers_screen.dart';

void main() {
  testWidgets('the counting clue appears on the first level only',
      (tester) async {
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = ProgressRepository(MemoryProgressStore());
    await tester.pumpWidget(MaterialApp(home: NumbersScreen(progress: repo)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Drag a fruit into the basket.'), findsOneWidget);

    await repo.setLevelFor(ProgressRepository.countKey, 2);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(home: NumbersScreen(progress: repo)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Drag a fruit into the basket.'), findsNothing);
  });
}
