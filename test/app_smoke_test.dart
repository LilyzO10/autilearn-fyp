import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:autilearn/main.dart';
import 'package:autilearn/module_hub_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ProgressRepository seeded([Map<String, Object?>? extra]) => ProgressRepository(
  MemoryProgressStore({
    'child_id': 'child_1',
    'child_name': 'Mina Park',
    'avatar': '🦊',
    ...?extra,
  }),
);

/// The app opens on the animated landing screen, so every dashboard test
/// starts by pressing PLAY.
///
/// Bobo's animation repeats forever by design, so `pumpAndSettle` would never
/// return once the dashboard is on screen. Tests advance fixed durations
/// instead.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

Future<void> pumpToHome(WidgetTester tester, ProgressRepository repo) async {
  await tester.pumpWidget(AutiLearnApp(progress: repo));
  await settle(tester);
  await tester.tap(find.byIcon(Icons.play_arrow_rounded));
  await settle(tester);
  // The home tab is the brand page now; lessons live on the Learn tab.
  await tester.tap(find.text('Learn'));
  await settle(tester);
}

/// The module hub is a lazy ListView; a phone-sized test surface would leave
/// the step-02 card unbuilt. Tall viewport keeps every card in the tree.
void useTallScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(1200, 2400);
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('the home tab shows the animated AutiLearn brand page', (
    tester,
  ) async {
    await tester.pumpWidget(AutiLearnApp(progress: seeded()));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await settle(tester);

    final semantics = tester.ensureSemantics();
    expect(find.text('A little space. A bright beginning.'), findsOneWidget);
    expect(find.bySemanticsLabel('AutiLearn animated title'), findsOneWidget);
    expect(find.bySemanticsLabel('PLAY'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('home dashboard greets the saved child', (tester) async {
    await pumpToHome(tester, seeded());

    expect(find.text('Hello, Mina!'), findsOneWidget);
    expect(find.text('Choose a lesson'), findsOneWidget);
    expect(find.text('Alphabet'), findsOneWidget);
    expect(find.text('Numbers'), findsOneWidget);
    expect(find.text('Shapes & Colours'), findsOneWidget);
    expect(find.text('Animals'), findsOneWidget);
  });

  testWidgets('shows earned stars on the dashboard', (tester) async {
    await pumpToHome(tester, seeded({'stars_Alphabet': 3, 'stars_Numbers': 2}));

    expect(find.text('You have collected 5 stars.'), findsOneWidget);
    expect(find.text('3 stars'), findsOneWidget);
    expect(find.text('2 stars'), findsOneWidget);
  });

  testWidgets('tapping a lesson opens that module hub', (tester) async {
    await pumpToHome(tester, seeded());

    await tester.tap(find.text('Alphabet'));
    await settle(tester);

    expect(find.text('Your learning journey'), findsOneWidget);
    expect(find.textContaining('Learn A–Z'), findsOneWidget);
  });

  testWidgets('the number module omits the Write Numbers submodule', (
    tester,
  ) async {
    useTallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: ModuleHubScreen(progress: seeded(), kind: ModuleHubKind.numbers),
      ),
    );
    await settle(tester);

    expect(find.textContaining('Write Numbers'), findsNothing);
    expect(find.textContaining('How Many?'), findsOneWidget);
    expect(find.textContaining('Matching Game'), findsOneWidget);
  });

  testWidgets('profile performance is nested by module and activity', (
    tester,
  ) async {
    useTallScreen(tester);
    final progress = seeded();
    await progress.recordPerformanceTrial(
      ProgressRepository.countKey,
      correct: 1,
      total: 5,
    );
    await progress.recordPerformanceTrial(
      ProgressRepository.countKey,
      correct: 3,
      total: 5,
    );
    await progress.recordPerformanceTrial(
      ProgressRepository.countKey,
      correct: 4,
      total: 5,
    );
    await pumpToHome(tester, progress);
    await tester.tap(find.text('Profile'));
    await settle(tester);

    expect(
      find.byKey(const ValueKey('open-profile-performance')),
      findsOneWidget,
    );
    expect(find.text('Counting Fruits'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('open-profile-performance')));
    await settle(tester);

    expect(find.text('Choose a module'), findsOneWidget);
    expect(find.text('Counting Fruits'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('performance-module-Numbers')));
    await settle(tester);

    expect(find.text('Choose an activity'), findsOneWidget);
    expect(find.text('3 trials'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('performance-activity-count')));
    await settle(tester);

    expect(find.text('Counting Fruits'), findsOneWidget);
    expect(find.text('3 trials'), findsOneWidget);
    expect(find.text('First 20%  →  Latest 80%'), findsOneWidget);
  });

  testWidgets('practice stays locked until every lesson is seen', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToHome(tester, seeded());
    await tester.tap(find.text('Animals'));
    await settle(tester);

    expect(find.text('Complete step 01 to unlock'), findsOneWidget);
    expect(find.text('0 / 7'), findsOneWidget);
  });

  testWidgets('practice unlocks and reports progress when complete', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpToHome(
      tester,
      seeded({
        'seen_Animals': [
          'Panda',
          'Lion',
          'Elephant',
          'Fish',
          'Bird',
          'Cat',
          'Dog',
        ],
      }),
    );
    await tester.tap(find.text('Animals'));
    await settle(tester);

    expect(find.text('Ready to practise'), findsOneWidget);
    expect(find.text('7 / 7'), findsOneWidget);
  });

  testWidgets('a fresh install starts at the welcome screen', (tester) async {
    final fresh = ProgressRepository(MemoryProgressStore());
    await tester.pumpWidget(AutiLearnApp(progress: fresh));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await settle(tester);

    expect(find.text("Hello! Let's learn together."), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
