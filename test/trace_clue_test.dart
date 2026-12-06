import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/alphabet_trace_screen.dart';
import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:autilearn/features/tracing/stroke_hints.dart';
import 'package:autilearn/number_trace_screen.dart';
import 'package:autilearn/shape_trace_screen.dart';

Finder cluePainter() => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is StrokeHintPainter,
);

void main() {
  test('every letter and digit has a stroke clue', () {
    for (final symbol in [
      ...'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split(''),
      '0',
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '10',
    ]) {
      final strokes = strokesFor(symbol);
      expect(strokes, isNotNull, reason: 'no clue for $symbol');
      expect(strokes!, isNotEmpty);
      for (final stroke in strokes) {
        expect(stroke.length, greaterThanOrEqualTo(2));
      }
    }
  });

  test('the number 8 clue uses two detailed rounded loops', () {
    final strokes = strokesFor('8')!;

    expect(strokes, hasLength(2));
    for (final stroke in strokes) {
      expect(stroke, hasLength(greaterThan(60)));
      expect(stroke.first, stroke.last);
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

  testWidgets('the number clue animates once and remains as dotted guidance', (
    tester,
  ) async {
    final repo = ProgressRepository(MemoryProgressStore());
    await tester.pumpWidget(
      MaterialApp(home: NumberTraceScreen(progress: repo)),
    );
    await tester.pump(const Duration(milliseconds: 2800));

    final painter =
        tester.widget<CustomPaint>(cluePainter()).painter! as StrokeHintPainter;
    expect(painter.progress, 1);
    await tester.pump(const Duration(seconds: 3));
    expect(
      (tester.widget<CustomPaint>(cluePainter()).painter! as StrokeHintPainter)
          .progress,
      1,
    );
  });

  testWidgets('the shape screen shows the animated dotted clue', (
    tester,
  ) async {
    final repo = ProgressRepository(MemoryProgressStore());
    await tester.pumpWidget(
      MaterialApp(home: ShapeTraceScreen(progress: repo)),
    );
    await tester.pump(const Duration(milliseconds: 120));

    final painter =
        tester.widget<CustomPaint>(cluePainter()).painter! as StrokeHintPainter;
    expect(painter.coordinateSize, 64);
    expect(painter.progress, greaterThan(0));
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
