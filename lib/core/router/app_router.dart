import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/appointments/presentation/appointments_page.dart';
import '../../features/assessments/presentation/assessments_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/providers/auth_controller.dart';
import '../../features/imaging/presentation/imaging_page.dart';
import '../../features/patients/presentation/patients_page.dart';
import '../../features/spine_mapping/presentation/spine_mapping_page.dart';
import '../../features/shell/presentation/workbench_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);
  ref.listen(
    authControllerProvider.select((state) => state.isAuthenticated),
    (previous, next) => refreshNotifier.notify(),
  );

  return GoRouter(
    initialLocation: '/appointments',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isAuthenticated = ref.read(authControllerProvider).isAuthenticated;
      final isLoginLocation = state.matchedLocation == '/login';

      if (!isAuthenticated && !isLoginLocation) {
        return '/login';
      }
      if (isAuthenticated && isLoginLocation) {
        return '/appointments';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      ShellRoute(
        builder: (context, state, child) {
          return WorkbenchShell(
            currentLocation: state.matchedLocation,
            navigationShell: child,
          );
        },
        routes: [
          GoRoute(
            path: '/appointments',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const AppointmentsPage(),
            ),
          ),
          GoRoute(
            path: '/patients',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const PatientsPage(),
            ),
          ),
          GoRoute(
            path: '/assessments',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const AssessmentsPage(),
            ),
          ),
          GoRoute(
            path: '/imaging',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const ImagingPage(),
            ),
          ),
          GoRoute(
            path: '/spine-mapping',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: const SpineMappingPage(),
            ),
          ),
        ],
      ),
    ],
  );
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}
