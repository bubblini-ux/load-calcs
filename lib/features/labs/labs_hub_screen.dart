import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/release_flags.dart';
import '../../core/data/curriculum_repository.dart';
import '../../core/models/curriculum_models.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';

class LabsHubScreen extends StatelessWidget {
  final int? overrideReleaseStage;

  const LabsHubScreen({
    super.key,
    this.overrideReleaseStage,
  });

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final activeStage = ReleaseFlags.effectiveStage(overrideReleaseStage);

    return Scaffold(
      appBar: AppBar(title: const Text('Interactive Labs')),
      body: FutureBuilder<List<CurriculumRelease>>(
        future: CurriculumRepository.loadReleases(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final releases = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final release in releases) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          release.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.amber,
                          ),
                        ),
                      ),
                      if (!ReleaseFlags.isStageUnlocked(
                        release.stage,
                        overrideStage: overrideReleaseStage,
                      ))
                        const Icon(
                          Icons.lock_outline,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                    ],
                  ),
                ),
                for (final lab in release.labs)
                  _LabHubTile(
                    release: release,
                    lab: lab,
                    unlocked: ReleaseFlags.isStageUnlocked(
                      release.stage,
                      overrideStage: overrideReleaseStage,
                    ),
                    completed: progress.completedLabs
                        .contains('${release.id}:${lab.id}'),
                    activeStage: activeStage,
                  ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _LabHubTile extends StatelessWidget {
  final CurriculumRelease release;
  final CurriculumLab lab;
  final bool unlocked;
  final bool completed;
  final int activeStage;

  const _LabHubTile({
    required this.release,
    required this.lab,
    required this.unlocked,
    required this.completed,
    required this.activeStage,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        leading: Icon(
          unlocked
              ? (completed ? Icons.check_circle : Icons.science_outlined)
              : Icons.lock_outline,
          color: unlocked
              ? (completed ? AppColors.passGreen : AppColors.amber)
              : AppColors.textMuted,
        ),
        title: Text(
          lab.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: unlocked ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
        subtitle: Text(
          lab.necRef,
          style: AppTypography.mono(
            fontSize: 12,
            color: unlocked ? AppColors.cyan : AppColors.textMuted,
          ),
        ),
        trailing: unlocked
            ? const Icon(Icons.chevron_right, color: AppColors.amber)
            : Text(
                'STAGE ${release.stage}',
                style: AppTypography.mono(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
        onTap: () {
          if (unlocked) {
            if (release.id == 'capstone') {
              context.go('/roadmap/capstone');
            } else {
              context.go('/roadmap/release/${release.id}/lab/${lab.id}');
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Locked in RELEASE_STAGE=$activeStage. Build with --dart-define=RELEASE_STAGE=${release.stage} to unlock.',
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
