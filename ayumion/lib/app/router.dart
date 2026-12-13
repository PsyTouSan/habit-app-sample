import 'package:ayumion/app/boot_page.dart';
import 'package:ayumion/app/shell/app_shell.dart';
import 'package:ayumion/features/main_target/presentation/widgets/calendar/calendar_page.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/main_target_detail_page.dart';
import 'package:ayumion/features/main_target/presentation/widgets/home/home_page.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/create_main_target_page.dart';
import 'package:ayumion/features/scheduled_session/presentation/widgets/action_definition_edit_page.dart';
import 'package:ayumion/features/scheduled_session/presentation/widgets/action_page.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Creates the application router.
///
/// The three tabs stay mounted so switching navigation does not rebuild them.
/// Definition editing sits on the root navigator so closing it returns to the
/// tab that opened it.
GoRouter createAppRouter() {
  final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/boot',
    routes: [
      GoRoute(path: '/boot', builder: (context, state) => const BootPage()),
      GoRoute(
        path: '/setup',
        builder: (context, state) => const CreateMainTargetPage(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final int id =
                  int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              return CreateMainTargetPage(mainTargetId: id);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/action/edit/:targetId/:actionId',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final int targetId =
              int.tryParse(state.pathParameters['targetId'] ?? '') ?? 0;
          final int actionId =
              int.tryParse(state.pathParameters['actionId'] ?? '') ?? 0;
          return ActionDefinitionEditPage(
            mainTargetId: targetId,
            actionId: actionId,
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomePage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final int id =
                          int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
                      return MainTargetDetailPage(mainTargetId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/action',
                builder: (context, state) => const ActionPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                builder: (context, state) => const CalendarPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
