import 'dart:math' as math;

import 'progress_store.dart';
import '../features/adaptive/adaptive_engine.dart';

/// The four learning modules. [key] must stay stable: it is part of the
/// on-disk keys, so renaming one silently orphans a child's progress.
enum LearningModule {
  alphabet(key: 'Alphabet', lessonCount: 26),
  numbers(key: 'Numbers', lessonCount: 11),
  shapesColours(key: 'ShapesColours', lessonCount: 6),
  animals(key: 'Animals', lessonCount: 7);

  const LearningModule({required this.key, required this.lessonCount});

  final String key;

  /// How many items must be seen before practice unlocks.
  final int lessonCount;
}

/// The only place in the app allowed to read or write learning progress.
///
/// Keeping the rules here means: one definition of "how many stars", one
/// place where stars are allowed to rise but never fall, and a set of
/// guarantees that can be tested without a device.
class ProgressRepository {
  ProgressRepository(this._store);

  final ProgressStore _store;

  static const int maxStars = 3;

  // ---------------------------------------------------------------- stars

  /// Stars are a *ceiling of achievement*, never a current score.
  /// Replaying an activity badly must not erase what a child already earned.
  int starsFor(LearningModule module) =>
      _store.getInt(_starsKey(module), 0).clamp(0, maxStars);

  /// Raises the stored stars to [earned] if that is higher. Returns the
  /// resulting value.
  Future<int> awardStars(LearningModule module, int earned) async {
    final previous = starsFor(module);
    final next = math.max(previous, earned.clamp(0, maxStars));
    if (next != previous) {
      await _store.setInt(_starsKey(module), next);
    }
    return next;
  }

  /// Stars implied by how much of the module has been seen. Used by the
  /// "learn" screens, which reward coverage rather than accuracy.
  int starsForSeen(LearningModule module) {
    final total = module.lessonCount;
    if (total <= 0) return 0;
    final fraction = seenCount(module) / total;
    if (fraction >= 1) return 3;
    if (fraction >= 0.5) return 2;
    if (fraction > 0) return 1;
    return 0;
  }

  int get totalStars => LearningModule.values
      .fold<int>(0, (sum, module) => sum + starsFor(module));

  // ----------------------------------------------------------------- seen

  Set<String> seen(LearningModule module) =>
      _store.getStringList(_seenKey(module)).toSet();

  int seenCount(LearningModule module) =>
      seen(module).length.clamp(0, module.lessonCount);

  Future<void> markSeen(LearningModule module, String item) async {
    final current = seen(module);
    if (!current.add(item)) return;
    await _store.setStringList(_seenKey(module), current.toList());
    await _touch(module);
  }

  Future<void> setSeen(LearningModule module, Set<String> items) async {
    await _store.setStringList(_seenKey(module), items.toList());
    await _touch(module);
  }

  /// Practice unlocks once every item in the module has been introduced.
  bool isPracticeUnlocked(LearningModule module) =>
      seenCount(module) >= module.lessonCount;

  double progressFraction(LearningModule module) =>
      seenCount(module) / module.lessonCount;

  DateTime? lastUpdated(LearningModule module) {
    final raw = _store.getString(_updatedKey(module));
    return raw == null ? null : DateTime.tryParse(raw);
  }

  // ------------------------------------------------------- alphabet tracing

  Set<String> tracedLetters() =>
      _store.getStringList('traced_Alphabet').toSet();

  bool hasTraced(String letter) => tracedLetters().contains(letter);

  /// Records that a tracing attempt happened and raises alphabet stars.
  /// This deliberately does not grade shape accuracy — it only proves the
  /// child practised, which is what the reward should mean.
  Future<void> markTraced(String letter) async {
    final current = tracedLetters();
    if (!current.add(letter)) return;
    await _store.setStringList('traced_Alphabet', current.toList());
    final earned = current.length >= 26 ? 3 : (current.length >= 13 ? 2 : 1);
    await awardStars(LearningModule.alphabet, earned);
  }

  // ------------------------------------------------------- number tracing

  Set<int> tracedNumbers() => _store
      .getStringList('traced_Numbers')
      .map(int.tryParse)
      .whereType<int>()
      .toSet();

  bool hasTracedNumber(int number) => tracedNumbers().contains(number);

  Future<void> markTracedNumber(int number) async {
    final current = tracedNumbers();
    if (!current.add(number)) return;
    await _store.setStringList(
        'traced_Numbers', current.map((n) => '$n').toList());
  }

  // ------------------------------------------------------- adaptive levels

  static const String traceLettersKey = 'trace_letters';
  static const String traceNumbersKey = 'trace_numbers';
  static const String countKey = 'count';
  static const String matchingKey = 'matching';
  static const String numberGuessKey = 'number_guess';
  static const String shapesQuizKey = 'shapes_quiz';
  static const String animalsQuizKey = 'animals_quiz';
  static const String shapeTraceKey = 'trace_shapes';

  static const int maxPerformanceTrials = 20;

  List<PerformanceTrial> performanceFor(String activity) => _store
      .getStringList('performance_$activity')
      .map(PerformanceTrial.decode)
      .whereType<PerformanceTrial>()
      .toList();

  /// Stores the first-try score for one completed activity run.
  Future<void> recordPerformanceTrial(
    String activity, {
    required int correct,
    required int total,
  }) async {
    if (total <= 0 || correct < 0 || correct > total) {
      throw ArgumentError(
        'Performance score must satisfy 0 <= correct <= total and total > 0.',
      );
    }

    final trials = [..._store.getStringList('performance_$activity')];
    while (trials.length >= maxPerformanceTrials) {
      trials.removeAt(trials.length > 1 ? 1 : 0);
    }
    trials.add(
      PerformanceTrial(
        correct: correct,
        total: total,
        completedAt: DateTime.now(),
      ).encode(),
    );
    await _store.setStringList('performance_$activity', trials);
  }

  int levelFor(String activity) =>
      _store.getInt('level_$activity', 1).clamp(1, 2);

  Future<void> setLevelFor(String activity, int level) async {
    await _store.setInt('level_$activity', level.clamp(1, 2));
    await _store.setInt('since_$activity', 0);
  }

  int attemptsSinceLevel(String activity) =>
      _store.getInt('since_$activity', 0);

  List<AttemptRecord> attemptsFor(String activity) => _store
      .getStringList('attempts_$activity')
      .map(AttemptRecord.decode)
      .whereType<AttemptRecord>()
      .toList();

  /// Stores the outcome only (no drawing, no name, no time of day), keeps the
  /// last 20, and counts attempts since the last level change.
  Future<void> recordAttempt(
    String activity, {
    required bool correct,
    bool hintUsed = false,
    int retries = 0,
    int responseMs = 0,
  }) async {
    final list = [..._store.getStringList('attempts_$activity')];
    list.add(AttemptRecord(
      correct: correct,
      hintUsed: hintUsed,
      retries: retries,
      responseMs: responseMs,
    ).encode());
    while (list.length > 20) {
      list.removeAt(0);
    }
    await _store.setStringList('attempts_$activity', list);
    await _store.setInt('since_$activity', attemptsSinceLevel(activity) + 1);
  }

  /// Applies the three rules and persists a change when one is due.
  Future<AdaptiveDecision> evaluateLevel(String activity) async {
    final decision = const AdaptiveEngine().decide(
      currentLevel: levelFor(activity),
      history: attemptsFor(activity),
      attemptsSinceChange: attemptsSinceLevel(activity),
    );
    if (decision.level != levelFor(activity)) {
      await setLevelFor(activity, decision.level);
    }
    return decision;
  }

  // -------------------------------------------------------- shape tracing

  Set<String> tracedShapes() =>
      _store.getStringList('traced_Shapes').toSet();

  Future<void> markTracedShape(String shape) async {
    final current = tracedShapes();
    if (!current.add(shape)) return;
    await _store.setStringList('traced_Shapes', current.toList());
  }

  // -------------------------------------------------------------- profile

  ChildProfile? get profile {
    final id = _store.getString('child_id');
    if (id == null) return null;
    return ChildProfile(
      id: id,
      name: _store.getString('child_name') ?? 'Friend',
      avatar: _store.getString('avatar') ?? '🐼',
    );
  }

  bool get hasProfile => _store.getString('child_id') != null;

  Future<void> saveProfile({required String name, required String avatar}) async {
    await _store.setString(
      'child_id',
      'child_${DateTime.now().millisecondsSinceEpoch}',
    );
    await _store.setString('child_name', name);
    await _store.setString('avatar', avatar);
    await _store.setString('created_at', DateTime.now().toIso8601String());
  }

  /// Removes the profile only. Progress is intentionally kept, so a child
  /// who renames their profile does not lose their stars.
  Future<void> clearProfile() async {
    for (final key in const ['child_id', 'child_name', 'avatar', 'created_at']) {
      await _store.remove(key);
    }
  }

  /// Wipes every learning record for the child on this device. Used only when
  /// a parent explicitly starts a new child, after a confirmation.
  Future<void> resetProgress() async {
    for (final module in LearningModule.values) {
      await _store.remove(_seenKey(module));
      await _store.remove(_starsKey(module));
      await _store.remove(_updatedKey(module));
    }
    for (final key in const [
      'traced_Alphabet',
      'traced_Numbers',
      'traced_Shapes',
    ]) {
      await _store.remove(key);
    }
    for (final activity in const [
      traceLettersKey,
      traceNumbersKey,
      countKey,
      matchingKey,
      numberGuessKey,
      shapesQuizKey,
      animalsQuizKey,
      shapeTraceKey,
    ]) {
      await _store.remove('attempts_$activity');
      await _store.remove('level_$activity');
      await _store.remove('since_$activity');
      await _store.remove('performance_$activity');
    }
  }

  // ------------------------------------------------------------- settings

  bool get voiceEnabled => _store.getBool('voice_enabled', true);

  Future<void> setVoiceEnabled(bool value) =>
      _store.setBool('voice_enabled', value);

  double get speechRate => _store.getDouble('voice_rate', 0.5).clamp(0.25, 0.65);

  Future<void> setSpeechRate(double value) =>
      _store.setDouble('voice_rate', value.clamp(0.25, 0.65));

  // -------------------------------------------------------------- private

  String _starsKey(LearningModule module) => 'stars_${module.key}';
  String _seenKey(LearningModule module) => 'seen_${module.key}';
  String _updatedKey(LearningModule module) => 'updated_${module.key}';

  Future<void> _touch(LearningModule module) => _store.setString(
        _updatedKey(module),
        DateTime.now().toIso8601String(),
      );
}

class PerformanceTrial {
  const PerformanceTrial({
    required this.correct,
    required this.total,
    required this.completedAt,
  });

  final int correct;
  final int total;
  final DateTime completedAt;

  double get accuracy => correct / total;

  String encode() => '$correct|$total|${completedAt.toIso8601String()}';

  static PerformanceTrial? decode(String raw) {
    final parts = raw.split('|');
    if (parts.length != 3) return null;
    final correct = int.tryParse(parts[0]);
    final total = int.tryParse(parts[1]);
    final completedAt = DateTime.tryParse(parts[2]);
    if (correct == null ||
        total == null ||
        total <= 0 ||
        correct < 0 ||
        correct > total ||
        completedAt == null) {
      return null;
    }
    return PerformanceTrial(
      correct: correct,
      total: total,
      completedAt: completedAt,
    );
  }
}

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.avatar,
  });

  final String id;
  final String name;
  final String avatar;

  /// First word only, for greetings.
  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Friend';
    return trimmed.split(RegExp(r'\s+')).first;
  }
}
