import '../services/trace_matcher.dart';

/// Gentle outcomes. There is deliberately no "wrong" state.
enum TraceVerdict { great, close, tryAgain }

/// All thresholds live here so they can be tuned for a class, a device or a
/// child without touching the scoring code.
class TraceConfig {
  /// Score at or above this is a confident match.
  final double greatAt;

  /// Between [closeAt] and [greatAt] the child is on the right track.
  final double closeAt;

  /// Below this many points the attempt is treated as "not enough ink yet".
  final int minPoints;

  /// Distance where the chamfer term reaches zero.
  final double maxDistance;

  /// How near the child's ink has to be for a target cell to count as covered.
  final double coverageRadius;

  const TraceConfig({
    this.greatAt = 0.70,
    this.closeAt = 0.48,
    this.minPoints = 8,
    this.maxDistance = 14,
    this.coverageRadius = 2.5,
  });
}

class TraceResult {
  final TraceScore score;
  final TraceVerdict verdict;
  final bool hasEnoughInk;
  final int points;

  const TraceResult({
    required this.score,
    required this.verdict,
    required this.hasEnoughInk,
    required this.points,
  });
}

TraceVerdict verdictFor(TraceScore score, TraceConfig config) {
  if (score.total >= config.greatAt) return TraceVerdict.great;
  if (score.total >= config.closeAt) return TraceVerdict.close;
  return TraceVerdict.tryAgain;
}
