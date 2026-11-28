import 'package:flutter_test/flutter_test.dart';
import 'package:nec_ci_workflow/core/config/release_flags.dart';
import 'package:nec_ci_workflow/core/data/curriculum_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CurriculumRepository & ReleaseFlags', () {
    test('loads all 5 releases from curriculum_seed.json with Module IX-A and X-A..X-E',
        () async {
      CurriculumRepository.clearCache();
      final catalog = await CurriculumRepository.loadCatalog();

      expect(catalog.workflowTitle, equals('NEC CI Workflow'));
      expect(catalog.necEdition, equals('NEC 2023'));
      expect(catalog.releases.length, equals(5));

      final release3 = await CurriculumRepository.getReleaseById('release_3');
      expect(release3, isNotNull);
      expect(release3!.modules.first.code, equals('Module IX-A'));
      expect(release3.modules.first.topics.length, equals(12));
      expect(release3.labs.length, equals(4));

      final release4 = await CurriculumRepository.getReleaseById('release_4');
      expect(release4, isNotNull);
      expect(release4!.modules.length, equals(5));
      expect(release4.modules.first.code, equals('Module X-A'));
      expect(release4.modules.last.code, equals('Module X-E'));

      final capstone = await CurriculumRepository.getReleaseById('capstone');
      expect(capstone, isNotNull);
      expect(capstone!.stage, equals(5));
    });

    test('ReleaseFlags gates stages accurately', () {
      expect(ReleaseFlags.isStageUnlocked(1, overrideStage: 1), isTrue);
      expect(ReleaseFlags.isStageUnlocked(2, overrideStage: 1), isFalse);
      expect(ReleaseFlags.isStageUnlocked(3, overrideStage: 3), isTrue);
      expect(ReleaseFlags.isStageUnlocked(4, overrideStage: 3), isFalse);
      expect(ReleaseFlags.isStageUnlocked(5, overrideStage: 5), isTrue);
    });
  });
}
