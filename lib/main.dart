import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'core/router/app_router.dart';
import 'core/state/progress_controller.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const NecCiWorkflowApp());
}

class NecCiWorkflowApp extends StatefulWidget {
  final int? overrideReleaseStage;
  final ProgressController? progressController;

  const NecCiWorkflowApp({
    super.key,
    this.overrideReleaseStage,
    this.progressController,
  });

  @override
  State<NecCiWorkflowApp> createState() => _NecCiWorkflowAppState();
}

class _NecCiWorkflowAppState extends State<NecCiWorkflowApp> {
  late final ProgressController _progressController;
  late final bool _ownsController;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.progressController == null;
    _progressController = widget.progressController ?? ProgressController();
    _router = widget.overrideReleaseStage == null
        ? appRouter
        : createAppRouter(overrideReleaseStage: widget.overrideReleaseStage);
  }

  @override
  void dispose() {
    if (_ownsController) {
      _progressController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProgressScope(
      controller: _progressController,
      child: MaterialApp.router(
        title: 'NEC CI Workflow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        routerConfig: _router,
      ),
    );
  }
}
