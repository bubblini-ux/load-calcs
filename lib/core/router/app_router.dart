import 'package:go_router/go_router.dart';
import '../../features/assessment/assessment_screen.dart';
import '../../features/capstone/capstone_validation_screen.dart';
import '../../features/labs/lab_workspace_screen.dart';
import '../../features/labs/labs_hub_screen.dart';
import '../../features/nec_lookup/nec_lookup_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/release_detail/release_detail_screen.dart';
import '../../features/roadmap/roadmap_screen.dart';
import '../../features/shell/app_shell.dart';

GoRouter createAppRouter({int? overrideReleaseStage}) {
  return GoRouter(
    initialLocation: '/roadmap',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/roadmap',
                builder: (context, state) => RoadmapScreen(
                  overrideReleaseStage: overrideReleaseStage,
                ),
                routes: [
                  GoRoute(
                    path: 'release/:releaseId',
                    builder: (context, state) => ReleaseDetailScreen(
                      releaseId: state.pathParameters['releaseId']!,
                      overrideReleaseStage: overrideReleaseStage,
                    ),
                    routes: [
                      GoRoute(
                        path: 'lab/:labId',
                        builder: (context, state) => LabWorkspaceScreen(
                          releaseId: state.pathParameters['releaseId']!,
                          labId: state.pathParameters['labId']!,
                          overrideReleaseStage: overrideReleaseStage,
                        ),
                      ),
                      GoRoute(
                        path: 'assessment',
                        builder: (context, state) => AssessmentScreen(
                          releaseId: state.pathParameters['releaseId']!,
                          overrideReleaseStage: overrideReleaseStage,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'capstone',
                    builder: (context, state) => CapstoneValidationScreen(
                      overrideReleaseStage: overrideReleaseStage,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/labs',
                builder: (context, state) => LabsHubScreen(
                  overrideReleaseStage: overrideReleaseStage,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/nec-lookup',
                builder: (context, state) => const NecLookupScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => ProgressScreen(
                  overrideReleaseStage: overrideReleaseStage,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

final GoRouter appRouter = createAppRouter();
