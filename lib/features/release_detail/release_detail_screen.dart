import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/release_flags.dart';
import '../../core/data/curriculum_repository.dart';
import '../../core/models/curriculum_models.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';
import '../nec_lookup/nec_table_sheet.dart';

class ReleaseDetailScreen extends StatefulWidget {
  final String releaseId;
  final int? overrideReleaseStage;

  const ReleaseDetailScreen({
    super.key,
    required this.releaseId,
    this.overrideReleaseStage,
  });

  @override
  State<ReleaseDetailScreen> createState() => _ReleaseDetailScreenState();
}

class _ReleaseDetailScreenState extends State<ReleaseDetailScreen> {
  int _selectedSegment = 0;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CurriculumRelease?>(
      future: CurriculumRepository.getReleaseById(widget.releaseId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Scaffold(
              appBar: AppBar(title: const Text('Release Not Found')),
              body: const Center(child: Text('Curriculum release not found.')),
            );
          }
          return Scaffold(
            appBar: AppBar(title: const Text('Loading Release...')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final release = snapshot.data!;
        final unlocked = ReleaseFlags.isStageUnlocked(
          release.stage,
          overrideStage: widget.overrideReleaseStage,
        );

        if (!unlocked) {
          return _LockedReleaseView(
            release: release,
            activeStage:
                ReleaseFlags.effectiveStage(widget.overrideReleaseStage),
          );
        }

        final topicCount = release.totalTopicCount;
        final labCount = release.totalLabCount;
        final firstLab = release.labs.isNotEmpty ? release.labs.first : null;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              release.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cyan.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.cyan.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      'NEC 2023',
                      style: AppTypography.mono(
                        fontSize: 11,
                        color: AppColors.cyan,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      release.subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        segments: [
                          ButtonSegment<int>(
                            value: 0,
                            label: Text('Topics ($topicCount)'),
                          ),
                          ButtonSegment<int>(
                            value: 1,
                            label: Text('Labs ($labCount)'),
                          ),
                          const ButtonSegment<int>(
                            value: 2,
                            label: Text('Assessment'),
                          ),
                        ],
                        selected: {_selectedSegment},
                        onSelectionChanged: (values) {
                          setState(() => _selectedSegment = values.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: switch (_selectedSegment) {
                  0 => _TopicsAccordionTab(release: release),
                  1 => _LabsAndDeliverablesTab(release: release),
                  _ => _AssessmentTab(release: release),
                },
              ),
            ],
          ),
          bottomNavigationBar: firstLab == null
              ? null
              : SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(
                        top: BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: FilledButton.icon(
                      onPressed: () {
                        context.go(
                          '/roadmap/release/${release.id}/lab/${firstLab.id}',
                        );
                      },
                      icon: const Icon(Icons.play_circle_outline),
                      label: Text('Start Lab: ${firstLab.title}'),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _LockedReleaseView extends StatelessWidget {
  final CurriculumRelease release;
  final int activeStage;

  const _LockedReleaseView({
    required this.release,
    required this.activeStage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(release.title)),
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
                    Icons.lock_outline,
                    size: 44,
                    color: AppColors.amber,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Release ${release.stage} Locked',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Current APK build stage is RELEASE_STAGE=$activeStage. '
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
        ),
      ),
    );
  }
}

class _TopicsAccordionTab extends StatelessWidget {
  final CurriculumRelease release;

  const _TopicsAccordionTab({required this.release});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final modules = release.modules;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (release.learningObjectives.isNotEmpty) ...[
          const Text(
            'Learning Objectives',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < release.learningObjectives.length; i++)
                  CheckboxListTile(
                    value: progress.isItemChecked('${release.id}:obj:$i'),
                    onChanged: (_) =>
                        progress.toggleItem('${release.id}:obj:$i'),
                    activeColor: AppColors.passGreen,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      release.learningObjectives[i],
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        for (var mIdx = 0; mIdx < modules.length; mIdx++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${modules[mIdx].code} — ${modules[mIdx].title}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AppColors.amber,
              ),
            ),
          ),
          for (var tIdx = 0; tIdx < modules[mIdx].topics.length; tIdx++)
            _TopicAccordionCard(
              releaseId: release.id,
              moduleIndex: mIdx,
              topicIndex: tIdx,
              topic: modules[mIdx].topics[tIdx],
              initiallyExpanded: mIdx == 0 && tIdx == 0,
            ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _TopicAccordionCard extends StatelessWidget {
  final String releaseId;
  final int moduleIndex;
  final int topicIndex;
  final CurriculumTopic topic;
  final bool initiallyExpanded;

  const _TopicAccordionCard({
    required this.releaseId,
    required this.moduleIndex,
    required this.topicIndex,
    required this.topic,
    required this.initiallyExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final totalSubtopics = topic.subtopics.length;
    var doneSubtopics = 0;
    for (var s = 0; s < totalSubtopics; s++) {
      if (progress.isItemChecked('$releaseId:m$moduleIndex:t$topicIndex:s$s')) {
        doneSubtopics++;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(8, 0, 12, 12),
          title: Text(
            topic.title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          subtitle: totalSubtopics > 0
              ? Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '$doneSubtopics/$totalSubtopics completed',
                    style: AppTypography.mono(
                      fontSize: 12,
                      color: doneSubtopics == totalSubtopics
                          ? AppColors.passGreen
                          : AppColors.textSecondary,
                    ),
                  ),
                )
              : null,
          children: [
            for (var s = 0; s < topic.subtopics.length; s++)
              CheckboxListTile(
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.passGreen,
                value: progress.isItemChecked(
                  '$releaseId:m$moduleIndex:t$topicIndex:s$s',
                ),
                onChanged: (_) => progress.toggleItem(
                  '$releaseId:m$moduleIndex:t$topicIndex:s$s',
                ),
                title: Text(
                  topic.subtopics[s],
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 8, top: 4),
                child: ActionChip(
                  avatar: const Icon(
                    Icons.menu_book_outlined,
                    size: 16,
                    color: AppColors.cyan,
                  ),
                  backgroundColor: AppColors.cyan.withValues(alpha: 0.12),
                  side: BorderSide(
                    color: AppColors.cyan.withValues(alpha: 0.5),
                  ),
                  label: Text(
                    'NEC Ref: ${topic.necRef}',
                    style: AppTypography.mono(
                      fontSize: 12,
                      color: AppColors.cyan,
                    ),
                  ),
                  onPressed: () {
                    final query = topic.necRef
                        .replaceAll('NEC ', '')
                        .split('/')
                        .first
                        .trim();
                    showNecTableSheet(context, initialQuery: query);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabsAndDeliverablesTab extends StatelessWidget {
  final CurriculumRelease release;

  const _LabsAndDeliverablesTab({required this.release});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Interactive Labs',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppColors.amber,
          ),
        ),
        const SizedBox(height: 8),
        for (final lab in release.labs) ...[
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              leading: Icon(
                progress.completedLabs.contains('${release.id}:${lab.id}')
                    ? Icons.check_circle
                    : Icons.science_outlined,
                color: progress.completedLabs.contains('${release.id}:${lab.id}')
                    ? AppColors.passGreen
                    : AppColors.amber,
              ),
              title: Text(
                lab.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  lab.necRef,
                  style: AppTypography.mono(
                    fontSize: 12,
                    color: AppColors.cyan,
                  ),
                ),
              ),
              trailing: const Icon(Icons.chevron_right, color: AppColors.amber),
              onTap: () =>
                  context.go('/roadmap/release/${release.id}/lab/${lab.id}'),
            ),
          ),
        ],
        if (release.deliverables.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'Required Deliverables',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AppColors.cyan,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < release.deliverables.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.passGreen,
                value: progress.isItemChecked('${release.id}:deliv:$i'),
                onChanged: (_) => progress.toggleItem('${release.id}:deliv:$i'),
                title: Text(release.deliverables[i]),
              ),
            ),
        ],
      ],
    );
  }
}

class _AssessmentTab extends StatelessWidget {
  final CurriculumRelease release;

  const _AssessmentTab({required this.release});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final passed = progress.completedAssessments.contains(release.id);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  passed ? Icons.verified : Icons.assignment_turned_in_outlined,
                  color: passed ? AppColors.passGreen : AppColors.amber,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        passed
                            ? 'Assessment Passed'
                            : 'Competency Check Ready',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Complete all verification items and submit the release check.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < release.assessments.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.passGreen,
              value: progress.isItemChecked('${release.id}:assess:$i'),
              onChanged: (_) => progress.toggleItem('${release.id}:assess:$i'),
              title: Text(release.assessments[i]),
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () =>
              context.go('/roadmap/release/${release.id}/assessment'),
          icon: const Icon(Icons.fact_check_outlined),
          label: Text(
            release.id == 'capstone'
                ? 'Open Capstone Validation'
                : 'Open Release Assessment',
          ),
        ),
      ],
    );
  }
}
