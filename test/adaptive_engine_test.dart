import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:autilearn/features/adaptive/adaptive_engine.dart';

List<AttemptRecord> attempts(int correct, int total) => [
      for (var i = 0; i < total; i++) AttemptRecord(correct: i < correct),
    ];

void main() {
  const engine = AdaptiveEngine();

  group('the three adaptive rules', () {
    test('80% or more over five attempts moves up one level', () {
      final decision = engine.decide(
        currentLevel: 1,
        history: attempts(4, 5),
        attemptsSinceChange: 5,
      );
      expect(decision.move, AdaptiveMove.up);
      expect(decision.level, 2);
      expect(decision.showHints, isFalse);
      expect(decision.accuracy, 0.8);
    });

    test('below 50% moves down and turns hints on', () {
      final decision = engine.decide(
        currentLevel: 2,
        history: attempts(2, 5),
        attemptsSinceChange: 5,
      );
      expect(decision.move, AdaptiveMove.down);
      expect(decision.level, 1);
      expect(decision.showHints, isTrue);
    });

    test('between 50% and 80% stays at the same level', () {
      final decision = engine.decide(
        currentLevel: 2,
        history: attempts(3, 5),
        attemptsSinceChange: 5,
      );
      expect(decision.move, AdaptiveMove.stay);
      expect(decision.level, 2);
    });
  });

  group('safety rules', () {
    test('nothing happens before five attempts', () {
      final decision = engine.decide(
        currentLevel: 1,
        history: attempts(4, 4),
        attemptsSinceChange: 4,
      );
      expect(decision.move, AdaptiveMove.stay);
      expect(decision.level, 1);
    });

    test('only one level change per five new attempts', () {
      final decision = engine.decide(
        currentLevel: 1,
        history: attempts(9, 10),
        attemptsSinceChange: 4,
      );
      expect(decision.move, AdaptiveMove.stay);
    });

    test('the top level does not go higher', () {
      final decision = engine.decide(
        currentLevel: 2,
        history: attempts(5, 5),
        attemptsSinceChange: 5,
      );
      expect(decision.level, 2);
      expect(decision.move, AdaptiveMove.stay);
    });

    test('the lowest level stays but keeps the hints', () {
      final decision = engine.decide(
        currentLevel: 1,
        history: attempts(0, 5),
        attemptsSinceChange: 5,
      );
      expect(decision.level, 1);
      expect(decision.move, AdaptiveMove.stay);
      expect(decision.showHints, isTrue);
    });
  });

  group('stored levels', () {
    test('five good attempts raise the saved level', () async {
      final repo = ProgressRepository(MemoryProgressStore());
      for (var i = 0; i < 5; i++) {
        await repo.recordAttempt(ProgressRepository.traceLettersKey,
            correct: i < 4);
      }
      final decision =
          await repo.evaluateLevel(ProgressRepository.traceLettersKey);
      expect(decision.move, AdaptiveMove.up);
      expect(repo.levelFor(ProgressRepository.traceLettersKey), 2);
      expect(repo.attemptsSinceLevel(ProgressRepository.traceLettersKey), 0);
    });

    test('five weak attempts lower a saved level and keep the clue on',
        () async {
      final repo = ProgressRepository(MemoryProgressStore());
      await repo.setLevelFor(ProgressRepository.traceNumbersKey, 2);
      for (var i = 0; i < 5; i++) {
        await repo.recordAttempt(ProgressRepository.traceNumbersKey,
            correct: i < 2, hintUsed: false);
      }
      await repo.evaluateLevel(ProgressRepository.traceNumbersKey);
      expect(repo.levelFor(ProgressRepository.traceNumbersKey), 1);
    });

    test('attempt records contain no personal data', () async {
      final repo = ProgressRepository(MemoryProgressStore());
      await repo.recordAttempt(ProgressRepository.countKey,
          correct: true, hintUsed: true, retries: 2, responseMs: 4200);
      final stored = repo.attemptsFor(ProgressRepository.countKey);
      expect(stored, hasLength(1));
      expect(stored.single.correct, isTrue);
      expect(stored.single.hintUsed, isTrue);
      expect(stored.single.responseMs, 4200);
      expect(stored.single.encode(), '1|1|2|4200');
    });
  });
}
