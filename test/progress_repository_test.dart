import 'package:autilearn/data/progress_repository.dart';
import 'package:autilearn/data/progress_store.dart';
import 'package:flutter_test/flutter_test.dart';

ProgressRepository buildRepo([Map<String, Object?>? seed]) =>
    ProgressRepository(MemoryProgressStore(seed));

void main() {
  group('stars never decrease', () {
    test('awardStars raises the stored value', () async {
      final repo = buildRepo();
      expect(repo.starsFor(LearningModule.alphabet), 0);

      expect(await repo.awardStars(LearningModule.alphabet, 2), 2);
      expect(repo.starsFor(LearningModule.alphabet), 2);

      expect(await repo.awardStars(LearningModule.alphabet, 3), 3);
      expect(repo.starsFor(LearningModule.alphabet), 3);
    });

    test('awardStars ignores a lower value', () async {
      final repo = buildRepo({'stars_Alphabet': 3});
      expect(await repo.awardStars(LearningModule.alphabet, 1), 3);
      expect(repo.starsFor(LearningModule.alphabet), 3);
    });

    // Regression: the learn screen used to recompute stars from the current
    // letter group and write them unconditionally, downgrading 3 stars to 1
    // when a child revisited an early group.
    test('seen-based stars cannot overwrite tracing stars downwards', () async {
      final repo = buildRepo();
      for (var i = 0; i < 26; i++) {
        await repo.markTraced(String.fromCharCode(65 + i));
      }
      expect(repo.starsFor(LearningModule.alphabet), 3);

      await repo.setSeen(LearningModule.alphabet, {'A', 'B', 'C'});
      await repo.awardStars(
        LearningModule.alphabet,
        repo.starsForSeen(LearningModule.alphabet),
      );

      expect(repo.starsFor(LearningModule.alphabet), 3);
    });

    test('values are clamped to 0..3', () async {
      final repo = buildRepo();
      await repo.awardStars(LearningModule.numbers, 99);
      expect(repo.starsFor(LearningModule.numbers), 3);

      final junk = buildRepo({'stars_Numbers': -5});
      expect(junk.starsFor(LearningModule.numbers), 0);
    });
  });

  group('stars for seen items', () {
    test('scales with coverage of the whole module, not a group', () async {
      final repo = buildRepo();
      expect(repo.starsForSeen(LearningModule.alphabet), 0);

      await repo.setSeen(LearningModule.alphabet, {'A'});
      expect(repo.starsForSeen(LearningModule.alphabet), 1);

      await repo.setSeen(LearningModule.alphabet, {
        for (var i = 0; i < 13; i++) String.fromCharCode(65 + i),
      });
      expect(repo.starsForSeen(LearningModule.alphabet), 2);

      await repo.setSeen(LearningModule.alphabet, {
        for (var i = 0; i < 26; i++) String.fromCharCode(65 + i),
      });
      expect(repo.starsForSeen(LearningModule.alphabet), 3);
    });
  });

  group('seen and unlock', () {
    test('markSeen ignores duplicates', () async {
      final repo = buildRepo();
      await repo.markSeen(LearningModule.shapesColours, 'Circle');
      await repo.markSeen(LearningModule.shapesColours, 'Circle');
      expect(repo.seenCount(LearningModule.shapesColours), 1);
    });

    test('seen count never exceeds the module total', () async {
      final repo = buildRepo({
        'seen_Animals': ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i'],
      });
      expect(repo.seenCount(LearningModule.animals), 7);
    });

    test('practice unlocks only at full coverage', () async {
      final repo = buildRepo();
      await repo.setSeen(LearningModule.shapesColours, {
        'a',
        'b',
        'c',
        'd',
        'e',
      });
      expect(repo.isPracticeUnlocked(LearningModule.shapesColours), isFalse);

      await repo.markSeen(LearningModule.shapesColours, 'f');
      expect(repo.isPracticeUnlocked(LearningModule.shapesColours), isTrue);
    });

    test('progress fraction is 0..1', () async {
      final repo = buildRepo();
      expect(repo.progressFraction(LearningModule.numbers), 0);
      await repo.setSeen(LearningModule.numbers, {
        for (var i = 0; i <= 10; i++) '$i',
      });
      expect(repo.progressFraction(LearningModule.numbers), 1);
    });

    test('markSeen records a last-updated timestamp', () async {
      final repo = buildRepo();
      expect(repo.lastUpdated(LearningModule.alphabet), isNull);
      await repo.markSeen(LearningModule.alphabet, 'A');
      expect(repo.lastUpdated(LearningModule.alphabet), isNotNull);
    });
  });

  group('tracing', () {
    test('three stars only after all 26 letters', () async {
      final repo = buildRepo();
      for (var i = 0; i < 13; i++) {
        await repo.markTraced(String.fromCharCode(65 + i));
      }
      expect(repo.starsFor(LearningModule.alphabet), 2);
      expect(repo.tracedLetters().length, 13);

      for (var i = 13; i < 26; i++) {
        await repo.markTraced(String.fromCharCode(65 + i));
      }
      expect(repo.starsFor(LearningModule.alphabet), 3);
    });

    test('re-tracing the same letter does not duplicate', () async {
      final repo = buildRepo();
      await repo.markTraced('A');
      await repo.markTraced('A');
      expect(repo.tracedLetters(), {'A'});
    });
  });

  group('performance history', () {
    test('stores accurate first-to-latest activity trials', () async {
      final repo = buildRepo();
      await repo.recordPerformanceTrial(
        ProgressRepository.countKey,
        correct: 1,
        total: 5,
      );
      await repo.recordPerformanceTrial(
        ProgressRepository.countKey,
        correct: 4,
        total: 5,
      );

      final trials = repo.performanceFor(ProgressRepository.countKey);
      expect(trials, hasLength(2));
      expect(trials.first.accuracy, 0.2);
      expect(trials.last.accuracy, 0.8);
      expect(trials.first.completedAt, isA<DateTime>());
      expect(repo.performanceFor(ProgressRepository.matchingKey), isEmpty);
    });

    test('keeps the first and latest of bounded performance history', () async {
      final repo = buildRepo();
      for (var i = 0; i < ProgressRepository.maxPerformanceTrials + 2; i++) {
        await repo.recordPerformanceTrial(
          ProgressRepository.countKey,
          correct: i % 2,
          total: 1,
        );
      }

      final trials = repo.performanceFor(ProgressRepository.countKey);
      expect(trials, hasLength(ProgressRepository.maxPerformanceTrials));
      expect(trials.first.correct, 0);
      expect(trials.last.correct, 1);
    });

    test('rejects invalid scores and clears history with progress', () async {
      final repo = buildRepo();
      await expectLater(
        repo.recordPerformanceTrial(
          ProgressRepository.countKey,
          correct: 2,
          total: 1,
        ),
        throwsArgumentError,
      );
      await repo.recordPerformanceTrial(
        ProgressRepository.countKey,
        correct: 1,
        total: 1,
      );

      await repo.resetProgress();

      expect(repo.performanceFor(ProgressRepository.countKey), isEmpty);
    });
  });

  group('profile', () {
    test('no profile initially', () {
      final repo = buildRepo();
      expect(repo.hasProfile, isFalse);
      expect(repo.profile, isNull);
    });

    test('saving a profile stores a usable first name', () async {
      final repo = buildRepo();
      await repo.saveProfile(name: 'Mina Park', avatar: '🦊');
      expect(repo.hasProfile, isTrue);
      expect(repo.profile!.name, 'Mina Park');
      expect(repo.profile!.firstName, 'Mina');
      expect(repo.profile!.avatar, '🦊');
    });

    test('clearing the profile keeps earned stars', () async {
      final repo = buildRepo();
      await repo.saveProfile(name: 'Mina', avatar: '🦊');
      await repo.awardStars(LearningModule.alphabet, 3);

      await repo.clearProfile();

      expect(repo.hasProfile, isFalse);
      expect(repo.starsFor(LearningModule.alphabet), 3);
    });

    test('totalStars sums all modules', () async {
      final repo = buildRepo({
        'stars_Alphabet': 3,
        'stars_Numbers': 2,
        'stars_ShapesColours': 1,
        'stars_Animals': 3,
      });
      expect(repo.totalStars, 9);
    });
  });

  group('settings', () {
    test('defaults are voice on, gentle rate', () {
      final repo = buildRepo();
      expect(repo.voiceEnabled, isTrue);
      expect(repo.speechRate, 0.5);
    });

    test('speech rate is clamped to the comfortable band', () async {
      final repo = buildRepo();
      await repo.setSpeechRate(9);
      expect(repo.speechRate, 0.65);
      await repo.setSpeechRate(0);
      expect(repo.speechRate, 0.25);
    });
  });
}
