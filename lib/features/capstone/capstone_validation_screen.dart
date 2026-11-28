import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/release_flags.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';

class CapstoneValidationScreen extends StatelessWidget {
  final int? overrideReleaseStage;

  const CapstoneValidationScreen({
    super.key,
    this.overrideReleaseStage,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = ReleaseFlags.isStageUnlocked(
      5,
      overrideStage: overrideReleaseStage,
    );
    final activeStage = ReleaseFlags.effectiveStage(overrideReleaseStage);

    if (!unlocked) {
      return Scaffold(
        appBar: AppBar(title: const Text('Capstone Validation')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events_outlined,
                      size: 44,
                      color: AppColors.amber,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Capstone Locked',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Locked in RELEASE_STAGE=$activeStage. '
                      'Build with --dart-define=RELEASE_STAGE=5 to unlock.',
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
          ),
        ),
      );
    }

    final progress = ProgressScope.of(context);
    final steps = progress.capstoneSteps;
    final allVerified = progress.allCapstoneStepsVerified;
    final validated = progress.capstoneValidated;

    final String statusLabel;
    final Color statusColor;
    if (validated && allVerified) {
      statusLabel = 'NEC Validated';
      statusColor = AppColors.passGreen;
    } else if (allVerified) {
      statusLabel = 'Ready for Validation';
      statusColor = AppColors.passGreen;
    } else {
      statusLabel = 'Ready for Validation';
      statusColor = AppColors.amber;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Capstone Validation'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: statusColor),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Capstone: Integrated Electrical System Design',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: statusColor),
                        ),
                        child: Text(
                          statusLabel,
                          style: AppTypography.mono(
                            fontSize: 11,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      _SpecPill('480Y/277V'),
                      _SpecPill('3-Phase'),
                      _SpecPill('Available Fault Current: 42 kAIC'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Field Verification Workflow',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(height: 8),
          for (final step in steps)
            _CapstoneStepCard(
              step: step,
              onTap: () => progress.cycleCapstoneStepState(step.id),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: FilledButton.icon(
            onPressed: () => _runValidation(context, progress),
            icon: const Icon(Icons.verified_outlined),
            label: const Text('Run Final NEC Validation'),
          ),
        ),
      ),
    );
  }

  void _runValidation(BuildContext context, ProgressController progress) {
    final passed = progress.runFinalCapstoneValidation();
    final remaining = progress.capstoneSteps
        .where((s) => s.state != CapstoneStepState.verified)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  passed ? Icons.verified : Icons.pending_actions,
                  color: passed ? AppColors.passGreen : AppColors.amber,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    passed
                        ? 'Final NEC 2023 Validation Passed'
                        : 'Validation Incomplete (${remaining.length} Remaining)',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (passed)
              const Text(
                'All 5 system design stages (Load Calculations, Feeders & VD, OCPD & 42 kAIC, Grounding GEC/EGC, and One-Line Diagram) are verified compliant.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else ...[
              const Text(
                'The following steps must be Verified before final sign-off:',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              for (final step in remaining)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${step.number}. ${step.title} (${step.state.label})',
                    style: AppTypography.mono(
                      fontSize: 13,
                      color: AppColors.amber,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                if (!passed)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        progress.markAllCapstoneVerifiedAndValidate();
                        Navigator.of(context).pop();
                      },
                      child: const Text('Verify All & Sign Off'),
                    ),
                  ),
                if (!passed) const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecPill extends StatelessWidget {
  final String text;
  const _SpecPill(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: AppTypography.mono(fontSize: 12, color: AppColors.cyan),
      ),
    );
  }
}

class _CapstoneStepCard extends StatelessWidget {
  final CapstoneStep step;
  final VoidCallback onTap;

  const _CapstoneStepCard({
    required this.step,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon) = switch (step.state) {
      CapstoneStepState.verified => (AppColors.passGreen, Icons.check_circle),
      CapstoneStepState.inProgress => (AppColors.amber, Icons.timelapse),
      CapstoneStepState.pending =>
        (AppColors.textMuted, Icons.radio_button_unchecked),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: step.state == CapstoneStepState.inProgress
              ? AppColors.amber
              : AppColors.border,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.16),
          foregroundColor: color,
          child: Icon(icon),
        ),
        title: Text(
          '${step.number}. ${step.title}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.summary,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                step.necRef,
                style: AppTypography.mono(fontSize: 11, color: AppColors.cyan),
              ),
            ],
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            step.state.label,
            style: AppTypography.mono(fontSize: 11, color: color),
          ),
        ),
      ),
    );
  }
}
