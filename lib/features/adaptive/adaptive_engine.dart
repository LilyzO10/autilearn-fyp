/// One completed attempt at an activity. Contains no personal data: just the
/// outcome, whether a clue was shown, retries and how long it took.
class AttemptRecord {
  final bool correct;
  final bool hintUsed;
  final int retries;
  final int responseMs;

  const AttemptRecord({
    required this.correct,
    this.hintUsed = false,
    this.retries = 0,
    this.responseMs = 0,
  });

  String encode() =>
      '${correct ? 1 : 0}|${hintUsed ? 1 : 0}|$retries|$responseMs';

  static AttemptRecord? decode(String raw) {
    final parts = raw.split('|');
    if (parts.length < 4) return null;
    return AttemptRecord(
      correct: parts[0] == '1',
      hintUsed: parts[1] == '1',
      retries: int.tryParse(parts[2]) ?? 0,
      responseMs: int.tryParse(parts[3]) ?? 0,
    );
  }
}

/// Thresholds for the adaptive rules. Every value is configurable so a
/// teacher can make the app stricter or gentler without touching logic.
class AdaptiveConfig {
  /// How many recent attempts the accuracy is measured over.
  final int window;

  /// How many attempts must exist before a level can change.
  final int minAttempts;

  /// At or above this accuracy the level goes up.
  final double upAt;

  /// Below this accuracy the level goes down and hints come back.
  final double downAt;

  final int minLevel;
  final int maxLevel;

  const AdaptiveConfig({
    this.window = 5,
    this.minAttempts = 5,
    this.upAt = 0.80,
    this.downAt = 0.50,
    this.minLevel = 1,
    this.maxLevel = 2,
  });
}

enum AdaptiveMove { up, down, stay }

class AdaptiveDecision {
  final int level;
  final bool showHints;
  final AdaptiveMove move;
  final double accuracy;
  final int sample;

  const AdaptiveDecision({
    required this.level,
    required this.showHints,
    required this.move,
    required this.accuracy,
    required this.sample,
  });
}

/// Simple, explainable rules that can be defended in a viva:
///
/// * after at least [AdaptiveConfig.minAttempts] attempts, accuracy over the
///   last [AdaptiveConfig.window] attempts of 80% or more moves up one level;
/// * accuracy below 50% moves down one level and turns visual hints on;
/// * anything else stays at the current level.
///
/// A level only changes once per [AdaptiveConfig.minAttempts] new attempts,
/// so five lucky answers cannot push a child through every level in a row.
class AdaptiveEngine {
  final AdaptiveConfig config;
  const AdaptiveEngine({this.config = const AdaptiveConfig()});

  AdaptiveDecision decide({
    required int currentLevel,
    required List<AttemptRecord> history,
    required int attemptsSinceChange,
  }) {
    final level = currentLevel.clamp(config.minLevel, config.maxLevel);
    final canChange = history.length >= config.minAttempts &&
        attemptsSinceChange >= config.minAttempts;

    final window = history.length <= config.window
        ? history
        : history.sublist(history.length - config.window);
    final correct = window.where((a) => a.correct).length;
    final accuracy = window.isEmpty ? 0.0 : correct / window.length;

    if (!canChange) {
      return AdaptiveDecision(
        level: level,
        showHints: level <= config.minLevel,
        move: AdaptiveMove.stay,
        accuracy: accuracy,
        sample: window.length,
      );
    }

    if (accuracy >= config.upAt && level < config.maxLevel) {
      final next = level + 1;
      return AdaptiveDecision(
        level: next,
        showHints: next <= config.minLevel,
        move: AdaptiveMove.up,
        accuracy: accuracy,
        sample: window.length,
      );
    }

    if (accuracy < config.downAt && level > config.minLevel) {
      final next = level - 1;
      return AdaptiveDecision(
        level: next,
        showHints: true,
        move: AdaptiveMove.down,
        accuracy: accuracy,
        sample: window.length,
      );
    }

    return AdaptiveDecision(
      level: level,
      showHints: level <= config.minLevel,
      move: AdaptiveMove.stay,
      accuracy: accuracy,
      sample: window.length,
    );
  }
}
