import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/release_flags.dart';
import '../../core/data/curriculum_repository.dart';
import '../../core/models/curriculum_models.dart';
import '../../core/theme/app_theme.dart';
import '../capstone/capstone_validation_screen.dart';
import '../nec_lookup/nec_lookup_screen.dart';
import '../release_1_load_calc/load_calc_lab_screen.dart';
import '../release_2_feeders/feeder_lab_screen.dart';
import '../release_3_ocpd/ocpd_lab_screen.dart';
import '../release_4_grounding/grounding_lab_screen.dart';

class LabWorkspaceScreen extends StatelessWidget {
  final String releaseId;
  final String labId;
  final int? overrideReleaseStage;

  const LabWorkspaceScreen({
    super.key,
    required this.releaseId,
    required this.labId,
    this.overrideReleaseStage,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CurriculumRelease?>(
      future: CurriculumRepository.getReleaseById(releaseId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Scaffold(
              appBar: AppBar(title: const Text('Lab Not Found')),
              body: const Center(child: Text('Lab not found.')),
            );
          }
          return Scaffold(
            appBar: AppBar(title: const Text('Loading Lab...')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final release = snapshot.data!;
        final unlocked = ReleaseFlags.isStageUnlocked(
          release.stage,
          overrideStage: overrideReleaseStage,
        );
        if (!unlocked) {
          final activeStage =
              ReleaseFlags.effectiveStage(overrideReleaseStage);
          return Scaffold(
            appBar: AppBar(title: Text(release.title)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline,
                        size: 44, color: AppColors.amber),
                    const SizedBox(height: 12),
                    Text(
                      'Locked in RELEASE_STAGE=$activeStage. '
                      'Build with --dart-define=RELEASE_STAGE=${release.stage} to unlock.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.go('/roadmap'),
                      child: const Text('Back to Roadmap'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final lab = release.labs.firstWhere(
          (l) => l.id == labId,
          orElse: () => CurriculumLab(
            id: labId,
            title: release.title,
            type: 'general',
            necRef: 'NEC 2023',
          ),
        );

        return switch (release.id) {
          'release_1' => labId == 'nec-lookup'
              ? const NecLookupScreen()
              : LoadCalcLabScreen(
                  releaseId: release.id,
                  labId: lab.id,
                  labTitle: lab.title,
                ),
          'release_2' => FeederLabScreen(
              releaseId: release.id,
              labId: lab.id,
              labTitle: lab.title,
            ),
          'release_3' => OcpdLabScreen(
              releaseId: release.id,
              labId: lab.id,
              labTitle: lab.title,
            ),
          'release_4' => GroundingLabScreen(
              releaseId: release.id,
              labId: lab.id,
              labTitle: lab.title,
            ),
          'capstone' => CapstoneValidationScreen(
              overrideReleaseStage: overrideReleaseStage,
            ),
          _ => LoadCalcLabScreen(
              releaseId: release.id,
              labId: lab.id,
              labTitle: lab.title,
            ),
        };
      },
    );
  }
}
