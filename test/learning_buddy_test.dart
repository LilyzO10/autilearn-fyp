import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/features/learning_buddy/controllers/buddy_controller.dart';
import 'package:autilearn/features/learning_buddy/models/buddy_kind.dart';
import 'package:autilearn/features/learning_buddy/services/buddy_ai_service.dart';
import 'package:autilearn/features/learning_buddy/widgets/buddy_panel.dart';

void main() {
  group('rule-based buddy', () {
    const ai = RuleBasedBuddyAI();

    test('celebrates in two short literal sentences', () async {
      final rexy = await ai.celebrateWin(
          buddy: BuddyKind.rexy, context: 'You found five mangoes.');
      expect(rexy, 'Good job!');
      final sentences =
          rexy.split('.').where((s) => s.trim().isNotEmpty).length;
      expect(sentences, lessThanOrEqualTo(2));

      final bleep = await ai.celebrateWin(
          buddy: BuddyKind.bleep, context: 'You found five mangoes.');
      expect(bleep, 'Well done!');
    });

    test('hints are calm and never blame the child', () async {
      final hint = await ai.giveHint(
        buddy: BuddyKind.rexy,
        questionContext: 'How many mangoes?',
        attemptCount: 2,
      );
      expect(hint.toLowerCase(), isNot(contains('wrong')));
      expect(hint.toLowerCase(), isNot(contains('no.')));
      expect(hint.toLowerCase(), contains('count'));
    });

    test('Bleep explains in numbered steps', () async {
      final steps = await ai.explainStepByStep(
        buddy: BuddyKind.bleep,
        questionContext: 'How many mangoes?',
        wrongAnswer: 'You chose two.',
      );
      expect(steps, contains('Step one'));
      expect(steps, contains('Step two'));
      expect(steps.toLowerCase(), isNot(contains('wrong')));
    });

    test('introductions name the lesson for both buddies', () async {
      final rexy = await ai.introduceLesson(
          buddy: BuddyKind.rexy,
          lessonTitle: 'How Many?',
          goal: 'Choose the number of fruit.');
      final bleep = await ai.introduceLesson(
          buddy: BuddyKind.bleep,
          lessonTitle: 'How Many?',
          goal: 'Choose the number of fruit.');
      expect(rexy, contains("Let's start"));
      expect(rexy, contains('I will help you'));
      expect(bleep, contains('One step at a time'));
      expect(bleep.split('.').where((s) => s.trim().isNotEmpty).length,
          lessThanOrEqualTo(2));
    });
  });

  group('controller', () {
    test('restores the saved buddy and mute choice', () async {
      final c = BuddyController(
        prefs: MemoryBuddyPrefs(kind: 'bleep', muted: true),
      );
      addTearDown(c.dispose);
      await c.load();
      await c.load();
      expect(c.kind, BuddyKind.bleep);
      expect(c.muted, isTrue);
    });

    test('introduceLesson fills the bubble and uses the guiding pose',
        () async {
      final c = BuddyController(prefs: MemoryBuddyPrefs(muted: true));
      addTearDown(c.dispose);
      await c.load();
      await c.introduceLesson('How Many?', 'Count the fruit.');
      expect(c.message, contains("Let's start"));
      expect(c.mood, BuddyMood.guiding);
    });

    test('selectKind speaks the new buddy and stores the choice', () async {
      final prefs = MemoryBuddyPrefs(muted: true);
      final c = BuddyController(prefs: prefs);
      addTearDown(c.dispose);
      await c.load();
      await c.selectKind(BuddyKind.bleep);
      expect(c.kind, BuddyKind.bleep);
      expect(prefs.kind, 'bleep');
      expect(c.message, contains('Bleep'));
    });

    test('celebrate and hint update the message', () async {
      final c = BuddyController(prefs: MemoryBuddyPrefs(muted: true));
      addTearDown(c.dispose);
      await c.load();
      await c.celebrateWin('You found three apples.');
      expect(c.message, 'Good job!');
      expect(c.mood, BuddyMood.celebrating);
      await c.giveHint('How many apples?', 1);
      expect(c.message.toLowerCase(), contains('count'));
      expect(c.mood, BuddyMood.guiding);
    });
  });

  group('buddy panel', () {
    testWidgets('shows the line and a working mute toggle', (tester) async {
      final c = BuddyController(prefs: MemoryBuddyPrefs(muted: true));
      await c.load();
      await c.say('Let us count the mangoes.', mood: BuddyMood.guiding);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: BuddyPanel(controller: c, allowSwitch: false)),
      ));
      await tester.pump();

      expect(find.text('Let us count the mangoes.'), findsOneWidget);
      expect(find.text('Text only'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.volume_off_rounded));
      await tester.pump();
      expect(c.muted, isFalse);

      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });

    testWidgets('falls back to a friendly line before any message',
        (tester) async {
      final c = BuddyController(prefs: MemoryBuddyPrefs(muted: true));
      await c.load();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: BuddyPanel(controller: c, allowSwitch: false)),
      ));
      await tester.pump();
      expect(find.textContaining('I am here with you'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      c.dispose();
    });
  });
}
