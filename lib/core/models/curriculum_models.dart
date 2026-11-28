class CurriculumTopic {
  final String title;
  final String necRef;
  final List<String> subtopics;

  const CurriculumTopic({
    required this.title,
    required this.necRef,
    required this.subtopics,
  });

  factory CurriculumTopic.fromJson(Map<String, dynamic> json) {
    return CurriculumTopic(
      title: json['title'] as String? ?? '',
      necRef: json['nec_ref'] as String? ?? 'NEC 2023',
      subtopics: List<String>.from(json['subtopics'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'nec_ref': necRef,
      'subtopics': subtopics,
    };
  }
}

class CurriculumModule {
  final String code;
  final String title;
  final List<CurriculumTopic> topics;

  const CurriculumModule({
    required this.code,
    required this.title,
    required this.topics,
  });

  factory CurriculumModule.fromJson(Map<String, dynamic> json) {
    final rawTopics = json['topics'] as List? ?? const [];
    return CurriculumModule(
      code: json['code'] as String? ?? '',
      title: json['title'] as String? ?? '',
      topics: rawTopics
          .map((e) => CurriculumTopic.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'title': title,
      'topics': topics.map((t) => t.toJson()).toList(),
    };
  }
}

class CurriculumLab {
  final String id;
  final String title;
  final String type;
  final String necRef;

  const CurriculumLab({
    required this.id,
    required this.title,
    required this.type,
    required this.necRef,
  });

  factory CurriculumLab.fromJson(Map<String, dynamic> json) {
    return CurriculumLab(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? 'general',
      necRef: json['nec_ref'] as String? ?? 'NEC 2023',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'nec_ref': necRef,
    };
  }
}

class CurriculumRelease {
  final String id;
  final int stage;
  final String title;
  final String subtitle;
  final List<String> prerequisites;
  final List<String> learningObjectives;
  final List<String> deliverables;
  final List<CurriculumModule> modules;
  final List<CurriculumLab> labs;
  final List<String> labActivities;
  final List<String> assessments;

  const CurriculumRelease({
    required this.id,
    required this.stage,
    required this.title,
    required this.subtitle,
    required this.prerequisites,
    required this.learningObjectives,
    required this.deliverables,
    required this.modules,
    required this.labs,
    required this.labActivities,
    required this.assessments,
  });

  int get totalTopicCount =>
      modules.fold<int>(0, (sum, mod) => sum + mod.topics.length);

  int get totalLabCount =>
      labs.isNotEmpty ? labs.length : labActivities.length;

  int get totalDeliverableCount => deliverables.length;

  factory CurriculumRelease.fromJson(Map<String, dynamic> json) {
    final rawModules = json['modules'] as List? ?? const [];
    final rawLabs = json['labs'] as List? ?? const [];
    final rawLabActivities =
        List<String>.from(json['lab_activities'] as List? ?? const []);

    final parsedLabs = rawLabs.isNotEmpty
        ? rawLabs
            .map((e) => CurriculumLab.fromJson(e as Map<String, dynamic>))
            .toList()
        : rawLabActivities
            .asMap()
            .entries
            .map(
              (entry) => CurriculumLab(
                id: 'lab-${entry.key + 1}',
                title: entry.value,
                type: 'general',
                necRef: 'NEC 2023',
              ),
            )
            .toList();

    return CurriculumRelease(
      id: json['id'] as String,
      stage: json['stage'] as int,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      prerequisites:
          List<String>.from(json['prerequisites'] as List? ?? const []),
      learningObjectives:
          List<String>.from(json['learning_objectives'] as List? ?? const []),
      deliverables:
          List<String>.from(json['deliverables'] as List? ?? const []),
      modules: rawModules
          .map((e) => CurriculumModule.fromJson(e as Map<String, dynamic>))
          .toList(),
      labs: parsedLabs,
      labActivities: rawLabActivities,
      assessments:
          List<String>.from(json['assessments'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stage': stage,
      'title': title,
      'subtitle': subtitle,
      'prerequisites': prerequisites,
      'learning_objectives': learningObjectives,
      'deliverables': deliverables,
      'modules': modules.map((m) => m.toJson()).toList(),
      'labs': labs.map((l) => l.toJson()).toList(),
      'lab_activities': labActivities,
      'assessments': assessments,
    };
  }
}

class CurriculumCatalog {
  final String workflowTitle;
  final String necEdition;
  final String progression;
  final List<CurriculumRelease> releases;

  const CurriculumCatalog({
    required this.workflowTitle,
    required this.necEdition,
    required this.progression,
    required this.releases,
  });

  factory CurriculumCatalog.fromJson(Map<String, dynamic> json) {
    final rawReleases = json['releases'] as List? ?? const [];
    return CurriculumCatalog(
      workflowTitle: json['workflow_title'] as String? ?? 'NEC CI Workflow',
      necEdition: json['nec_edition'] as String? ?? 'NEC 2023',
      progression: json['progression'] as String? ?? '',
      releases: rawReleases
          .map((e) => CurriculumRelease.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workflow_title': workflowTitle,
      'nec_edition': necEdition,
      'progression': progression,
      'releases': releases.map((r) => r.toJson()).toList(),
    };
  }
}
