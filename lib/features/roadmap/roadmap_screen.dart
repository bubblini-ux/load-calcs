import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/release_flags.dart';
import '../../core/data/curriculum_repository.dart';
import '../../core/models/curriculum_models.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';

class RoadmapScreen extends StatelessWidget {
  final int? overrideReleaseStage;

  const RoadmapScreen({
    super.key,
    this.overrideReleaseStage,
  });

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final activeStage = ReleaseFlags.effectiveStage(overrideReleaseStage);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NEC CI Workflow',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.amber),
                ),
                child: Text(
                  'Stage $activeStage/5',
                  style: AppTypography.mono(
                    fontSize: 12,
                    color: AppColors.amber,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<CurriculumRelease>>(
        future: CurriculumRepository.loadReleases(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Failed to load curriculum: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final releases = snapshot.data!;
          final overallRatio = progress.overallProgress(releases, activeStage);
          final overallPercent = (overallRatio * 100).round();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _OverallProgressBanner(
                activeStage: activeStage,
                totalStages: releases.length,
                overallRatio: overallRatio,
                overallPercent: overallPercent,
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < releases.length; i++) ...[
                _RoadmapReleaseCard(
                  release: releases[i],
                  unlocked: ReleaseFlags.isStageUnlocked(
                    releases[i].stage,
                    overrideStage: overrideReleaseStage,
                  ),
                  completedObjectives:
                      progress.completedObjectivesCount(releases[i]),
                  activeStage: activeStage,
                ),
                if (i < releases.length - 1) const _TimelineConnector(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _OverallProgressBanner extends StatelessWidget {
  final int activeStage;
  final int totalStages;
  final double overallRatio;
  final int overallPercent;

  const _OverallProgressBanner({
    required this.activeStage,
    required this.totalStages,
    required this.overallRatio,
    required this.overallPercent,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Curriculum Release Roadmap',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cyan.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'NEC 2023',
                    style: AppTypography.mono(
                      fontSize: 11,
                      color: AppColors.cyan,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Release $activeStage of $totalStages • $overallPercent% Complete',
              style: AppTypography.mono(
                fontSize: 13,
                color: AppColors.amber,
              ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: overallRatio.clamp(0.05, 1.0),
                minHeight: 8,
                backgroundColor: AppColors.background,
                valueColor: const AlwaysStoppedAnimation(AppColors.amber),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineConnector extends StatelessWidget {
  const _TimelineConnector();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 28,
      child: Center(
        child: Icon(
          Icons.arrow_downward,
          size: 20,
          color: AppColors.border,
        ),
      ),
    );
  }
}

class _RoadmapReleaseCard extends StatelessWidget {
  final CurriculumRelease release;
  final bool unlocked;
  final int completedObjectives;
  final int activeStage;

  const _RoadmapReleaseCard({
    required this.release,
    required this.unlocked,
    required this.completedObjectives,
    required this.activeStage,
  });

  @override
  Widget build(BuildContext context) {
    final isCapstone = release.id == 'capstone';
    final isCurrentActive = release.stage == activeStage;
    final totalObjectives = release.learningObjectives.length;
    final accentColor = unlocked ? AppColors.amber : AppColors.border;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isCurrentActive
              ? AppColors.amber
              : (unlocked ? AppColors.cyan.withValues(alpha: 0.45) : AppColors.border),
          width: isCurrentActive ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _handleTap(context, isCapstone),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: unlocked
                        ? accentColor
                        : AppColors.background,
                    foregroundColor:
                        unlocked ? Colors.black : AppColors.textMuted,
                    child: Icon(
                      isCapstone
                          ? Icons.emoji_events
                          : (unlocked ? Icons.bolt : Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? AppColors.amber.withValues(alpha: 0.16)
                                    : AppColors.background,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isCapstone
                                    ? 'CAPSTONE'
                                    : 'RELEASE ${release.stage}',
                                style: AppTypography.mono(
                                  fontSize: 11,
                                  color: unlocked
                                      ? AppColors.amber
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                            if (isCurrentActive) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.passGreen
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'ACTIVE',
                                  style: AppTypography.mono(
                                    fontSize: 11,
                                    color: AppColors.passGreen,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          release.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: unlocked
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          release.subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: unlocked
                                ? AppColors.textSecondary
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetricChip(
                    icon: Icons.check_circle_outline,
                    label: '$completedObjectives/$totalObjectives objectives',
                    color: unlocked ? AppColors.passGreen : AppColors.textMuted,
                  ),
                  _MetricChip(
                    icon: Icons.assignment_outlined,
                    label: '${release.totalDeliverableCount} deliverables',
                    color: unlocked ? AppColors.cyan : AppColors.textMuted,
                  ),
                  _MetricChip(
                    icon: Icons.science_outlined,
                    label: '${release.totalLabCount} labs',
                    color: unlocked ? AppColors.amber : AppColors.textMuted,
                  ),
                ],
              ),
              if (!unlocked && release.prerequisites.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Prerequisite: ${release.prerequisites.join(', ')}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: unlocked
                    ? FilledButton.icon(
                        onPressed: () => _handleTap(context, isCapstone),
                        icon: Icon(
                          isCapstone ? Icons.verified_outlined : Icons.play_arrow,
                        ),
                        label: Text(
                          isCapstone ? 'Open Validation' : 'Continue',
                        ),
                      )
                    : OutlinedButton.icon(
                        onPressed: () => _handleTap(context, isCapstone),
                        icon: const Icon(Icons.lock_outline, size: 18),
                        label: const Text('Locked'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleTap(BuildContext context, bool isCapstone) {
    if (unlocked) {
      if (isCapstone) {
        context.go('/roadmap/capstone');
      } else {
        context.go('/roadmap/release/${release.id}');
      }
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Locked in RELEASE_STAGE=$activeStage. Build with --dart-define=RELEASE_STAGE=${release.stage} to unlock.',
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetricChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }
}
