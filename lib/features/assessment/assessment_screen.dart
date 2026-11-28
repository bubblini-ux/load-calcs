import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/release_flags.dart';
import '../../core/data/curriculum_repository.dart';
import '../../core/models/curriculum_models.dart';
import '../../core/state/progress_controller.dart';
import '../../core/theme/app_theme.dart';
import '../capstone/capstone_validation_screen.dart';

class AssessmentScreen extends StatefulWidget {
  final String releaseId;
  final int? overrideReleaseStage;

  const AssessmentScreen({
    super.key,
    required this.releaseId,
    this.overrideReleaseStage,
  });

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final Map<int, int> _selectedAnswers = {};

  static const Map<String, List<_QuizQuestion>> _questionBank = {
    'release_1': [
      _QuizQuestion(
        prompt:
            'Per NEC Table 220.42, what demand factor applies to dwelling general lighting VA between 3,001 and 120,000 VA?',
        options: ['100%', '35%', '25%', '125%'],
        correctIndex: 1,
        necRef: 'NEC Table 220.42',
      ),
      _QuizQuestion(
        prompt:
            'Continuous loads operating for 3 hours or more must be factored at what percentage when sizing branch circuits and services?',
        options: ['80%', '100%', '125%', '150%'],
        correctIndex: 2,
        necRef: 'NEC 210.19 / 230.42',
      ),
    ],
    'release_2': [
      _QuizQuestion(
        prompt:
            'What is the NEC Informational Note recommended maximum voltage drop on a single feeder?',
        options: ['1%', '3%', '5%', '8%'],
        correctIndex: 1,
        necRef: 'NEC 215.2(A)(1) Info Note 2',
      ),
      _QuizQuestion(
        prompt:
            'For circuits over 100A (or conductors larger than 1 AWG), which Table 310.16 column typically governs terminations?',
        options: ['60°C', '75°C', '90°C', '110°C'],
        correctIndex: 1,
        necRef: 'NEC 110.14(C)(1)(b)',
      ),
    ],
    'release_3': [
      _QuizQuestion(
        prompt:
            'If available fault current at a panelboard is 42 kAIC, what minimum interrupting rating must the OCPD have?',
        options: ['10 kAIC', '22 kAIC', '42 kAIC or higher', '35 kAIC'],
        correctIndex: 2,
        necRef: 'NEC 110.9',
      ),
      _QuizQuestion(
        prompt:
            'Under the 25-foot feeder tap rule, the tap conductor ampacity must be at least what fraction of the feeder OCPD rating?',
        options: ['1/10 (10%)', '1/3 (33.3%)', '1/2 (50%)', '100%'],
        correctIndex: 1,
        necRef: 'NEC 240.21(B)(2)',
      ),
    ],
    'release_4': [
      _QuizQuestion(
        prompt:
            'Per NEC 250.53(A)(2), a single ground rod exceeding how many ohms requires an additional grounding electrode?',
        options: ['5 ohms', '10 ohms', '25 ohms', '50 ohms'],
        correctIndex: 2,
        necRef: 'NEC 250.53(A)(2)',
      ),
      _QuizQuestion(
        prompt:
            'Which NEC table is used to size the Equipment Grounding Conductor (EGC) based on the OCPD rating?',
        options: ['Table 250.66', 'Table 250.122', 'Table 310.16', 'Table 220.42'],
        correctIndex: 1,
        necRef: 'NEC Table 250.122',
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    if (widget.releaseId == 'capstone') {
      return CapstoneValidationScreen(
        overrideReleaseStage: widget.overrideReleaseStage,
      );
    }

    return FutureBuilder<CurriculumRelease?>(
      future: CurriculumRepository.getReleaseById(widget.releaseId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Loading Assessment...')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final release = snapshot.data!;
        final unlocked = ReleaseFlags.isStageUnlocked(
          release.stage,
          overrideStage: widget.overrideReleaseStage,
        );
        if (!unlocked) {
          return Scaffold(
            appBar: AppBar(title: Text(release.title)),
            body: Center(
              child: FilledButton(
                onPressed: () => context.go('/roadmap'),
                child: const Text('Release Locked — Back to Roadmap'),
              ),
            ),
          );
        }

        final questions = _questionBank[release.id] ?? const [];
        final progress = ProgressScope.of(context);
        final alreadyPassed =
            progress.completedAssessments.contains(release.id);

        return Scaffold(
          appBar: AppBar(
            title: Text('${release.title} — Assessment'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        alreadyPassed ? Icons.verified : Icons.quiz_outlined,
                        color: alreadyPassed
                            ? AppColors.passGreen
                            : AppColors.amber,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          alreadyPassed
                              ? 'Competency Assessment Passed'
                              : 'Answer all NEC competency questions to verify this release.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < questions.length; i++) ...[
                _QuestionCard(
                  index: i,
                  question: questions[i],
                  selectedOption: _selectedAnswers[i],
                  onSelected: (opt) => setState(() => _selectedAnswers[i] = opt),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: FilledButton(
                onPressed: () => _grade(context, release, questions, progress),
                child: const Text('Submit Assessment'),
              ),
            ),
          ),
        );
      },
    );
  }

  void _grade(
    BuildContext context,
    CurriculumRelease release,
    List<_QuizQuestion> questions,
    ProgressController progress,
  ) {
    if (questions.isEmpty) {
      progress.completeAssessment(release.id);
      return;
    }

    var correct = 0;
    for (var i = 0; i < questions.length; i++) {
      if (_selectedAnswers[i] == questions[i].correctIndex) {
        correct++;
      }
    }
    final passed = correct == questions.length;
    if (passed) {
      progress.completeAssessment(release.id);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          passed
              ? 'Passed ($correct/${questions.length})! ${release.title} verified.'
              : 'Scored $correct/${questions.length}. Review NEC references and retry.',
        ),
      ),
    );
  }
}

class _QuizQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String necRef;

  const _QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.necRef,
  });
}

class _QuestionCard extends StatelessWidget {
  final int index;
  final _QuizQuestion question;
  final int? selectedOption;
  final ValueChanged<int> onSelected;

  const _QuestionCard({
    required this.index,
    required this.question,
    required this.selectedOption,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${index + 1}',
                  style: AppTypography.mono(
                    fontSize: 12,
                    color: AppColors.amber,
                  ),
                ),
                Text(
                  question.necRef,
                  style: AppTypography.mono(
                    fontSize: 11,
                    color: AppColors.cyan,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              question.prompt,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 8),
            RadioGroup<int>(
              groupValue: selectedOption,
              onChanged: (value) {
                if (value != null) onSelected(value);
              },
              child: Column(
                children: [
                  for (var i = 0; i < question.options.length; i++)
                    RadioListTile<int>(
                      dense: true,
                      value: i,
                      activeColor: AppColors.amber,
                      title: Text(question.options[i]),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
