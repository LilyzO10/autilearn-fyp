import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:autilearn/shape_trace_screen.dart';

void main() {
  testWidgets('shape tracing shows the six shapes and the first prompt',
      (tester) async {
    final progress = ProgressRepository(MemoryProgressStore());
    await tester.pumpWidget(
      MaterialApp(home: ShapeTraceScreen(progress: progress)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Trace Shapes'), findsOneWidget);
    expect(find.text('0 / 6 practised'), findsOneWidget);
    expect(find.text('Trace the circle'), findsOneWidget);
    expect(find.text('Choose a shape to trace'), findsOneWidget);
  });

  testWidgets('the shape progress is stored after a successful trace',
      (tester) async {
    final progress = ProgressRepository(MemoryProgressStore());
    await progress.markTracedShape('circle');
    expect(progress.tracedShapes(), contains('circle'));
  });
}
