import 'package:material_ui/material_ui.dart';
import '../../core/config/release_flags.dart';
import '../../core/data/curriculum_repository.dart';
import '../../core/models/curriculum_models.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';

class ProgressScreen extends StatelessWidget {
  final int? overrideReleaseStage;

  const ProgressScreen({
    super.key,
    this.overrideReleaseStage,
  });

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final activeStage = ReleaseFlags.effectiveStage(overrideReleaseStage);

    return Scaffold(
      appBar: AppBar(title: const Text('Competency Progress')),
      body: FutureBuilder<List<CurriculumRelease>>(
        future: CurriculumRepository.loadReleases(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final releases = snapshot.data!;
          final overall = progress.overallProgress(releases, activeStage);
          final deliverables = progress.savedDeliverables;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Build Stage: RELEASE_STAGE=$activeStage',
                        style: AppTypography.mono(
                          fontSize: 13,
                          color: AppColors.cyan,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(overall * 100).round()}% Overall Curriculum Progress',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: overall.clamp(0.05, 1.0),
                          minHeight: 8,
                          backgroundColor: AppColors.background,
                          valueColor:
                              const AlwaysStoppedAnimation(AppColors.passGreen),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Release Breakdown',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.amber,
                ),
              ),
              const SizedBox(height: 8),
              for (final release in releases) ...[
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(release.title),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Objectives: ${progress.completedObjectivesCount(release)}/${release.learningObjectives.length} • '
                        'Topics: ${release.totalTopicCount} • Labs: ${release.totalLabCount}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    trailing: Text(
                      ReleaseFlags.isStageUnlocked(
                        release.stage,
                        overrideStage: overrideReleaseStage,
                      )
                          ? '${(progress.releaseProgress(release) * 100).round()}%'
                          : 'LOCKED',
                      style: AppTypography.mono(
                        fontSize: 12,
                        color: ReleaseFlags.isStageUnlocked(
                          release.stage,
                          overrideStage: overrideReleaseStage,
                        )
                            ? AppColors.amber
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'Saved Lab Deliverables',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(height: 8),
              if (deliverables.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No deliverables saved yet. Open a lab worksheet and tap "Save Deliverable".',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                for (final entry in deliverables.entries)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(
                        Icons.description_outlined,
                        color: AppColors.passGreen,
                      ),
                      title: Text(
                        entry.key,
                        style: AppTypography.mono(
                          fontSize: 12,
                          color: AppColors.amber,
                        ),
                      ),
                      subtitle: Text(
                        entry.value,
                        style: AppTypography.mono(fontSize: 12),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
