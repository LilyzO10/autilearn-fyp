import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/alphabet_trace_screen.dart';
import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:autilearn/features/tracing/stroke_hints.dart';

Finder cluePainter() => find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is StrokeHintPainter,
    );

void main() {
  test('every letter and digit has a stroke clue', () {
    for (final symbol in [
      ...'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split(''),
      '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10',
    ]) {
      final strokes = strokesFor(symbol);
      expect(strokes, isNotNull, reason: 'no clue for $symbol');
      expect(strokes!, isNotEmpty);
      for (final stroke in strokes) {
        expect(stroke.length, greaterThanOrEqualTo(2));
      }
    }
  });

  testWidgets('the first level shows the stroke clue', (tester) async {
    final repo = ProgressRepository(MemoryProgressStore());
    await tester.pumpWidget(
      MaterialApp(home: AlphabetTraceScreen(progress: repo)),
    );
    await tester.pump(const Duration(milliseconds: 120));

    expect(cluePainter(), findsOneWidget);
  });

  testWidgets('the higher level hides the stroke clue', (tester) async {
    final repo = ProgressRepository(MemoryProgressStore());
    await repo.setLevelFor(ProgressRepository.traceLettersKey, 2);

    await tester.pumpWidget(
      MaterialApp(home: AlphabetTraceScreen(progress: repo)),
    );
    await tester.pump(const Duration(milliseconds: 120));

    expect(cluePainter(), findsNothing);
  });
}
