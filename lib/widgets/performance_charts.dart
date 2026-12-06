import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../data/progress_repository.dart';

class PerformanceChartCard extends StatelessWidget {
  const PerformanceChartCard({
    super.key,
    required this.title,
    required this.trials,
    required this.accent,
  });

  final String title;
  final List<PerformanceTrial> trials;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final first = trials.isEmpty ? null : trials.first.accuracy;
    final latest = trials.isEmpty ? null : trials.last.accuracy;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFD),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9ECF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 126,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(double.infinity, 126),
                  painter: _PerformanceGraphPainter(
                    trials: trials,
                    color: accent,
                  ),
                ),
                if (trials.isEmpty)
                  const Text(
                    'Complete a trial to see progress',
                    style: TextStyle(fontSize: 11, color: AppColors.mutedText),
                  ),
              ],
            ),
          ),
          if (trials.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'First trial',
                  style: TextStyle(fontSize: 10, color: AppColors.mutedText),
                ),
                Text(
                  '${trials.length} ${trials.length == 1 ? 'trial' : 'trials'}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.mutedText,
                  ),
                ),
                const Text(
                  'Latest trial',
                  style: TextStyle(fontSize: 10, color: AppColors.mutedText),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              'First ${_percent(first!)}  →  Latest ${_percent(latest!)}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _percent(double value) => '${(value * 100).round()}%';
}

class _PerformanceGraphPainter extends CustomPainter {
  const _PerformanceGraphPainter({required this.trials, required this.color});

  final List<PerformanceTrial> trials;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 34.0;
    const right = 8.0;
    const top = 8.0;
    const bottom = 22.0;
    final plotRight = size.width - right;
    final plotBottom = size.height - bottom;
    final plotHeight = plotBottom - top;
    final grid = Paint()
      ..color = const Color(0xFFE3E7EF)
      ..strokeWidth = 1;

    for (final level in const [0.0, 0.5, 1.0]) {
      final y = plotBottom - plotHeight * level;
      canvas.drawLine(Offset(left, y), Offset(plotRight, y), grid);
      final label = TextPainter(
        text: TextSpan(
          text: '${(level * 100).round()}%',
          style: const TextStyle(fontSize: 9, color: AppColors.mutedText),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(left - label.width - 5, y - label.height / 2));
    }

    if (trials.isEmpty) return;

    final plotWidth = plotRight - left;
    final points = [
      for (var i = 0; i < trials.length; i++)
        Offset(
          trials.length == 1
              ? left + plotWidth / 2
              : left + plotWidth * i / (trials.length - 1),
          plotBottom - plotHeight * trials[i].accuracy,
        ),
    ];

    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (final point in points) {
      canvas.drawCircle(point, 4, Paint()..color = Colors.white);
      canvas.drawCircle(point, 2.7, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _PerformanceGraphPainter old) =>
      old.trials != trials || old.color != color;
}
