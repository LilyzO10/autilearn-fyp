import 'package:flutter_test/flutter_test.dart';

import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';

void main() {
  test('starting a new child clears every learning record', () async {
    final repo = ProgressRepository(MemoryProgressStore());
    await repo.markSeen(LearningModule.alphabet, 'A');
    await repo.awardStars(LearningModule.alphabet, 3);
    await repo.markTraced('A');
    await repo.markTracedNumber(1);
    await repo.markTracedShape('circle');
    await repo.recordAttempt(ProgressRepository.traceLettersKey,
        correct: true);

    await repo.resetProgress();

    expect(repo.seenCount(LearningModule.alphabet), 0);
    expect(repo.starsFor(LearningModule.alphabet), 0);
    expect(repo.tracedLetters(), isEmpty);
    expect(repo.tracedNumbers(), isEmpty);
    expect(repo.tracedShapes(), isEmpty);
    expect(repo.attemptsFor(ProgressRepository.traceLettersKey), isEmpty);
    expect(repo.levelFor(ProgressRepository.traceLettersKey), 1);
  });
}
