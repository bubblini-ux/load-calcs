import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nec_ci_workflow/core/state/progress_controller.dart';
import 'package:nec_ci_workflow/features/capstone/capstone_validation_screen.dart';
import 'package:nec_ci_workflow/features/release_1_load_calc/load_calc_lab_screen.dart';
import 'package:nec_ci_workflow/features/release_detail/release_detail_screen.dart';
import 'package:nec_ci_workflow/main.dart';

void main() {
  testWidgets('Roadmap renders Release 1 active and Releases 2-5 locked at Stage 1',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NecCiWorkflowApp(overrideReleaseStage: 1));
    await tester.pumpAndSettle();

    expect(find.text('NEC CI Workflow'), findsOneWidget);
    expect(find.text('Stage 1/5'), findsOneWidget);
    expect(find.text('Release 1: Load Calculations Foundation'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Locked'), findsWidgets);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Capstone Release: Integrated Electrical System Design'),
      300,
      scrollable: scrollable,
    );
    expect(
      find.text('Capstone Release: Integrated Electrical System Design'),
      findsOneWidget,
    );
    expect(find.text('Locked'), findsWidgets);
  });

  testWidgets('Release 3 detail renders Module IX-A topics, tabs, and sticky lab CTA',
      (WidgetTester tester) async {
    final controller = ProgressController();
    await tester.pumpWidget(
      ProgressScope(
        controller: controller,
        child: const MaterialApp(
          home: ReleaseDetailScreen(
            releaseId: 'release_3',
            overrideReleaseStage: 3,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NEC 2023'), findsOneWidget);
    expect(find.text('Topics (12)'), findsOneWidget);
    expect(find.text('Labs (4)'), findsOneWidget);
    expect(find.text('Assessment'), findsOneWidget);
    expect(find.text('1. Purpose and Location of Devices'), findsOneWidget);
    expect(find.text('Start Lab: Select fuse sizes'), findsOneWidget);
  });

  testWidgets('LoadCalcLabScreen updates live output and saves deliverable',
      (WidgetTester tester) async {
    final controller = ProgressController();
    await tester.pumpWidget(
      ProgressScope(
        controller: controller,
        child: const MaterialApp(
          home: LoadCalcLabScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('LIVE NEC 220 OUTPUT'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('LIVE NEC 220 OUTPUT'), findsOneWidget);
    expect(find.text('PASS'), findsOneWidget);
    expect(find.text('110 Amps'), findsOneWidget);

    await tester.tap(find.text('Save Deliverable'));
    await tester.pumpAndSettle();

    expect(controller.savedDeliverables.containsKey('release_1:load-calc'), isTrue);
  });

  testWidgets('CapstoneValidationScreen validates all 5 steps when Stage 5 unlocked',
      (WidgetTester tester) async {
    final controller = ProgressController();
    await tester.pumpWidget(
      ProgressScope(
        controller: controller,
        child: const MaterialApp(
          home: CapstoneValidationScreen(overrideReleaseStage: 5),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('480Y/277V'), findsOneWidget);
    expect(find.text('Available Fault Current: 42 kAIC'), findsOneWidget);
    expect(find.text('1. Load Calculations'), findsOneWidget);
    expect(find.text('Run Final NEC Validation'), findsOneWidget);

    await tester.tap(find.text('Run Final NEC Validation'));
    await tester.pumpAndSettle();

    expect(find.text('Verify All & Sign Off'), findsOneWidget);
    await tester.tap(find.text('Verify All & Sign Off'));
    await tester.pumpAndSettle();

    expect(controller.capstoneValidated, isTrue);
    expect(find.text('NEC Validated'), findsOneWidget);
  });
}
