import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'data/progress_repository.dart';
import 'widgets/performance_charts.dart';

class PerformanceActivity {
  const PerformanceActivity({
    required this.title,
    required this.progressKey,
    required this.description,
  });

  final String title;
  final String progressKey;
  final String description;
}

class PerformanceModule {
  const PerformanceModule({
    required this.title,
    required this.accent,
    required this.activities,
  });

  final String title;
  final Color accent;
  final List<PerformanceActivity> activities;
}

const performanceModules = [
  PerformanceModule(
    title: 'Alphabet',
    accent: AppColors.alphabetAccent,
    activities: [
      PerformanceActivity(
        title: 'Letter tracing',
        progressKey: ProgressRepository.traceLettersKey,
        description: 'First-check tracing results for selected letters.',
      ),
    ],
  ),
  PerformanceModule(
    title: 'Numbers',
    accent: AppColors.numbersAccent,
    activities: [
      PerformanceActivity(
        title: 'Counting Fruits',
        progressKey: ProgressRepository.countKey,
        description: 'Correct fruit counts on the first answer.',
      ),
      PerformanceActivity(
        title: 'How Many?',
        progressKey: ProgressRepository.numberGuessKey,
        description: 'Correct answers on the first try.',
      ),
      PerformanceActivity(
        title: 'Matching Game',
        progressKey: ProgressRepository.matchingKey,
        description: 'Number-and-fruit pairs matched on the first try.',
      ),
    ],
  ),
  PerformanceModule(
    title: 'Shapes & Colours',
    accent: AppColors.shapesAccent,
    activities: [
      PerformanceActivity(
        title: 'Shape activity',
        progressKey: ProgressRepository.shapesQuizKey,
        description: 'Shape and colour questions correct on the first try.',
      ),
      PerformanceActivity(
        title: 'Shape tracing',
        progressKey: ProgressRepository.shapeTraceKey,
        description: 'First-check tracing results for selected shapes.',
      ),
    ],
  ),
  PerformanceModule(
    title: 'Animals',
    accent: AppColors.animalsAccent,
    activities: [
      PerformanceActivity(
        title: 'Animal activity',
        progressKey: ProgressRepository.animalsQuizKey,
        description: 'Animal questions correct on the first try.',
      ),
    ],
  ),
];

class ProfilePerformanceScreen extends StatelessWidget {
  final ProgressRepository progress;

  const ProfilePerformanceScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Performance')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Choose a module',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Open a module to choose an activity report.',
            style: TextStyle(fontSize: 13, color: AppColors.mutedText),
          ),
          const SizedBox(height: 14),
          for (final module in performanceModules) ...[
            _SelectionCard(
              key: ValueKey('performance-module-${module.title}'),
              title: module.title,
              subtitle:
                  '${module.activities.length} performance ${module.activities.length == 1 ? 'area' : 'areas'}',
              accent: module.accent,
              icon: _moduleIcon(module.title),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ModulePerformanceScreen(
                    progress: progress,
                    module: module,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  IconData _moduleIcon(String title) => switch (title) {
    'Alphabet' => Icons.abc_rounded,
    'Numbers' => Icons.pin_rounded,
    'Shapes & Colours' => Icons.category_rounded,
    _ => Icons.pets_rounded,
  };
}

class ModulePerformanceScreen extends StatelessWidget {
  final ProgressRepository progress;
  final PerformanceModule module;

  const ModulePerformanceScreen({
    super.key,
    required this.progress,
    required this.module,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(module.title)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Choose an activity',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Each activity has its own trial-by-trial graph.',
            style: TextStyle(fontSize: 13, color: AppColors.mutedText),
          ),
          const SizedBox(height: 14),
          for (final activity in module.activities) ...[
            _SelectionCard(
              key: ValueKey('performance-activity-${activity.progressKey}'),
              title: activity.title,
              subtitle: 'View first-try results over time',
              accent: module.accent,
              icon: Icons.show_chart_rounded,
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ActivityPerformanceScreen(
                    progress: progress,
                    module: module,
                    activity: activity,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class ActivityPerformanceScreen extends StatelessWidget {
  final ProgressRepository progress;
  final PerformanceModule module;
  final PerformanceActivity activity;

  const ActivityPerformanceScreen({
    super.key,
    required this.progress,
    required this.module,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(activity.title)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            module.title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: module.accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            activity.description,
            style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
          ),
          const SizedBox(height: 14),
          PerformanceChartCard(
            title: 'First-try accuracy',
            trials: progress.performanceFor(activity.progressKey),
            accent: module.accent,
          ),
        ],
      ),
    );
  }
}

class _SelectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accent;
  final IconData icon;
  final VoidCallback onTap;

  const _SelectionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: .2)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: accent, size: 25),
            ],
          ),
        ),
      ),
    );
  }
}
