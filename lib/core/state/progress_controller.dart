import 'package:flutter/widgets.dart';
import '../models/curriculum_models.dart';

enum CapstoneStepState {
  verified('Verified'),
  inProgress('In Progress'),
  pending('Pending');

  final String label;
  const CapstoneStepState(this.label);
}

class CapstoneStep {
  final String id;
  final int number;
  final String title;
  final String necRef;
  final String summary;
  final CapstoneStepState state;

  const CapstoneStep({
    required this.id,
    required this.number,
    required this.title,
    required this.necRef,
    required this.summary,
    required this.state,
  });

  CapstoneStep copyWith({CapstoneStepState? state}) {
    return CapstoneStep(
      id: id,
      number: number,
      title: title,
      necRef: necRef,
      summary: summary,
      state: state ?? this.state,
    );
  }
}

class ProgressController extends ChangeNotifier {
  ProgressController({bool seedDefaultProgress = true}) {
    if (seedDefaultProgress) {
      // Pre-seed 3 of 5 Release 1 objectives to reflect active field progression.
      _checkedItems.addAll({
        'release_1:obj:0',
        'release_1:obj:1',
        'release_1:obj:2',
      });
    }
  }

  final Set<String> _checkedItems = {};
  final Map<String, String> _savedDeliverables = {};
  final Set<String> _completedLabs = {};
  final Set<String> _completedAssessments = {};
  bool _capstoneValidated = false;

  final List<CapstoneStep> _capstoneSteps = [
    const CapstoneStep(
      id: 'load_calc',
      number: 1,
      title: 'Load Calculations',
      necRef: 'NEC Art. 220',
      summary: 'Connected & demand VA computed with 125% continuous load factors.',
      state: CapstoneStepState.verified,
    ),
    const CapstoneStep(
      id: 'feeder_vd',
      number: 2,
      title: 'Feeder Sizing & Voltage Drop',
      necRef: 'NEC 215.2 / 310.16',
      summary: '75°C conductor ampacity, EMT conduit fill, and <= 3% feeder VD verified.',
      state: CapstoneStepState.verified,
    ),
    const CapstoneStep(
      id: 'ocpd_aic',
      number: 3,
      title: 'OCPD & AIC Selection',
      necRef: 'NEC 110.9 / 240.4',
      summary: 'Verify breaker/fuse AIC >= 42 kAIC and check 10-ft / 25-ft tap compliance.',
      state: CapstoneStepState.inProgress,
    ),
    const CapstoneStep(
      id: 'grounding',
      number: 4,
      title: 'Grounding Electrode & GEC/EGC Sizing',
      necRef: 'NEC 250.66 / 250.122',
      summary: 'Size GEC from service conductors, EGC from OCPD, and confirm <= 25 ohm test.',
      state: CapstoneStepState.pending,
    ),
    const CapstoneStep(
      id: 'one_line',
      number: 5,
      title: 'One-Line Diagram & NEC Compliance',
      necRef: 'NEC 110.24 / 230',
      summary: 'Finalize construction-ready one-line diagram and complete NEC 2023 audit.',
      state: CapstoneStepState.pending,
    ),
  ];

  Set<String> get checkedItems => Set.unmodifiable(_checkedItems);
  Map<String, String> get savedDeliverables =>
      Map.unmodifiable(_savedDeliverables);
  Set<String> get completedLabs => Set.unmodifiable(_completedLabs);
  Set<String> get completedAssessments =>
      Set.unmodifiable(_completedAssessments);
  List<CapstoneStep> get capstoneSteps => List.unmodifiable(_capstoneSteps);
  bool get capstoneValidated => _capstoneValidated;

  bool isItemChecked(String key) => _checkedItems.contains(key);

  void toggleItem(String key) {
    if (!_checkedItems.add(key)) {
      _checkedItems.remove(key);
    }
    notifyListeners();
  }

  void setItemChecked(String key, bool value) {
    final changed =
        value ? _checkedItems.add(key) : _checkedItems.remove(key);
    if (changed) {
      notifyListeners();
    }
  }

  void saveDeliverable(String labKey, String summary) {
    _savedDeliverables[labKey] = summary;
    notifyListeners();
  }

  void completeLab(String labKey) {
    _completedLabs.add(labKey);
    notifyListeners();
  }

  void completeAssessment(String releaseId) {
    _completedAssessments.add(releaseId);
    notifyListeners();
  }

  int completedObjectivesCount(CurriculumRelease release) {
    var count = 0;
    for (var i = 0; i < release.learningObjectives.length; i++) {
      if (_checkedItems.contains('${release.id}:obj:$i')) {
        count++;
      }
    }
    return count;
  }

  double releaseProgress(CurriculumRelease release) {
    final totalUnits = release.learningObjectives.length +
        release.totalLabCount +
        release.assessments.length;
    if (totalUnits == 0) return 0;

    var done = completedObjectivesCount(release);
    for (final lab in release.labs) {
      if (_completedLabs.contains('${release.id}:${lab.id}')) {
        done++;
      }
    }
    if (_completedAssessments.contains(release.id)) {
      done += release.assessments.length;
    }
    return (done / totalUnits).clamp(0.0, 1.0);
  }

  double overallProgress(List<CurriculumRelease> releases, int unlockedStage) {
    if (releases.isEmpty) return 0;
    final total = releases.fold<double>(
      0,
      (sum, r) => sum + releaseProgress(r),
    );
    // Reflect unlocked release baseline + completed objectives/labs.
    final baseRatio = (unlockedStage - 1) / releases.length;
    final itemRatio = total / releases.length;
    return ((baseRatio * 0.4) + (itemRatio * 0.6)).clamp(0.0, 1.0);
  }

  void setCapstoneStepState(String stepId, CapstoneStepState nextState) {
    for (var i = 0; i < _capstoneSteps.length; i++) {
      if (_capstoneSteps[i].id == stepId) {
        _capstoneSteps[i] = _capstoneSteps[i].copyWith(state: nextState);
        _capstoneValidated = false;
        notifyListeners();
        return;
      }
    }
  }

  void cycleCapstoneStepState(String stepId) {
    for (var i = 0; i < _capstoneSteps.length; i++) {
      if (_capstoneSteps[i].id == stepId) {
        final current = _capstoneSteps[i].state;
        final next = switch (current) {
          CapstoneStepState.pending => CapstoneStepState.inProgress,
          CapstoneStepState.inProgress => CapstoneStepState.verified,
          CapstoneStepState.verified => CapstoneStepState.pending,
        };
        _capstoneSteps[i] = _capstoneSteps[i].copyWith(state: next);
        _capstoneValidated = false;
        notifyListeners();
        return;
      }
    }
  }

  bool get allCapstoneStepsVerified =>
      _capstoneSteps.every((s) => s.state == CapstoneStepState.verified);

  bool runFinalCapstoneValidation() {
    _capstoneValidated = allCapstoneStepsVerified;
    notifyListeners();
    return _capstoneValidated;
  }

  void markAllCapstoneVerifiedAndValidate() {
    for (var i = 0; i < _capstoneSteps.length; i++) {
      _capstoneSteps[i] =
          _capstoneSteps[i].copyWith(state: CapstoneStepState.verified);
    }
    _capstoneValidated = true;
    notifyListeners();
  }
}

class ProgressScope extends InheritedNotifier<ProgressController> {
  const ProgressScope({
    super.key,
    required ProgressController controller,
    required super.child,
  }) : super(notifier: controller);

  static ProgressController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProgressScope>();
    assert(scope != null, 'No ProgressScope found in widget tree');
    return scope!.notifier!;
  }
}
