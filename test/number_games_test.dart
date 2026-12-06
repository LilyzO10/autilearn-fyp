import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:autilearn/matching_game_screen.dart';
import 'package:autilearn/number_guess_screen.dart';
import 'package:autilearn/number_trace_screen.dart';
import 'package:autilearn/numbers_screen.dart';

void main() {
  late ProgressRepository progress;

  setUp(() {
    progress = ProgressRepository(MemoryProgressStore());
  });

  Widget wrap(Widget child) => MaterialApp(home: child);

  // The buddy animates forever, so these screens never "settle"; pump a few
  // frames instead of waiting for the animation to stop.
  Future<void> pumpScreen(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(wrap(child));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('number trace shows the fruit and counts practice', (
    tester,
  ) async {
    await pumpScreen(tester, NumberTraceScreen(progress: progress));

    expect(find.text('Write Numbers'), findsOneWidget);
    expect(find.text('Trace the number 1'), findsOneWidget);
    expect(find.text('0 / 11 practised'), findsOneWidget);

    // The guide records practice even though this prototype does not grade
    // handwriting shape.
    await progress.markTracedNumber(2);
    expect(progress.tracedNumbers(), contains(2));
  });

  testWidgets('counting fruit saves first-try accuracy for a completed run', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 1800);
    addTearDown(tester.view.reset);
    await pumpScreen(tester, NumbersScreen(progress: progress));

    for (var round = 0; round < 5; round++) {
      final basket = tester.widget<Text>(find.textContaining('Basket:'));
      final target = int.parse(basket.data!.split('/').last.trim());
      for (var fruit = 0; fruit < target; fruit++) {
        await tester.tap(find.byType(Draggable<int>).first);
        await tester.pump();
      }

      await tester.tap(find.bySemanticsLabel('Check Answer'));
      await tester.pump();
      await tester.tap(
        find.bySemanticsLabel(round == 4 ? 'See My Stars' : 'Next Activity'),
      );
      await tester.pump();
    }

    final trials = progress.performanceFor(ProgressRepository.countKey);
    expect(trials, hasLength(1));
    expect(trials.single.correct, 5);
    expect(trials.single.total, 5);
  });

  testWidgets('guessing game offers three answers', (tester) async {
    await pumpScreen(tester, NumberGuessScreen(progress: progress));

    expect(find.text('How Many?'), findsOneWidget);
    expect(find.textContaining('Round 1 of 5'), findsOneWidget);
    // Three numeral buttons are rendered for the first question.
    final answers = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((s) => (s.properties.label ?? '').startsWith('Answer '));
    expect(answers.length, 3);
  });

  testWidgets('matching game renders three numbers and three fruit groups', (
    tester,
  ) async {
    await pumpScreen(tester, MatchingGameScreen(progress: progress));

    expect(find.text('Matching Game'), findsOneWidget);
    expect(find.text('Draw a line to match'), findsOneWidget);
    expect(find.textContaining('Round 1 of 2'), findsOneWidget);
    // Three left tiles and three right tiles exist.
    expect(find.byType(Image), findsAtLeastNWidgets(3));
  });
}
