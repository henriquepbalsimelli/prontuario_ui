import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_page.dart';
import '../../features/prontuario/prontuario_home_page.dart';
import '../../features/workspace/module_section_page.dart';
import '../navigation/app_module_config.dart';
import '../session/app_session_controller.dart';
import '../shell/app_shell.dart';

GoRouter createRouter(AppSessionController sessionController) {
  late final GoRouter router;

  router = GoRouter(
    initialLocation: '/loading',
    refreshListenable: sessionController,
    redirect: (context, state) {
      final isLoading = state.matchedLocation == '/loading';
      final isLogin = state.matchedLocation == '/login';
      final isPatientSelection =
          state.matchedLocation == '/selecionar-paciente';
      final isProntuarioPatientSelection =
          state.matchedLocation == prontuarioPatientSelectionRoute;
      final isReady = sessionController.isReady;
      final isAuthenticated = sessionController.isAuthenticated;
      final hasSelectedPatient = sessionController.hasSelectedPatient;
      final requiresSelectedPatient = locationRequiresSelectedPatient(
        state.matchedLocation,
      );

      if (!isReady) {
        return isLoading ? null : '/loading';
      }

      if (!isAuthenticated) {
        return isLogin ? null : '/login';
      }

      if (isPatientSelection) {
        return prontuarioPatientSelectionRoute;
      }

      if (requiresSelectedPatient && !hasSelectedPatient) {
        return isProntuarioPatientSelection
            ? null
            : prontuarioPatientSelectionRoute;
      }

      if (isLoading || isLogin) {
        final initialRoute = sessionController.initialModuleRoute;
        if (!hasSelectedPatient &&
            locationBelongsToModule(initialRoute, prontuarioModuleBaseRoute)) {
          return prontuarioPatientSelectionRoute;
        }
        return initialRoute;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        builder: (context, state) => const _RouterLoadingPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) =>
            LoginPage(sessionController: sessionController),
      ),
      GoRoute(
        path: '/selecionar-paciente',
        redirect: (context, state) => prontuarioPatientSelectionRoute,
      ),
      GoRoute(
        path: '/dashboard',
        redirect: (context, state) => sessionController.hasSelectedPatient
            ? sessionController.initialModuleRoute
            : '/selecionar-paciente',
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(
          sessionController: sessionController,
          location: state.matchedLocation,
          onNavigate: router.go,
          child: child,
        ),
        routes: [
          for (final module in appModules)
            GoRoute(
              path: module.baseRoute,
              redirect: (context, state) {
                if (state.uri.path != module.baseRoute) {
                  return null;
                }
                if (module.id == prontuarioModuleId &&
                    !sessionController.hasSelectedPatient) {
                  return prontuarioPatientSelectionRoute;
                }
                return module.defaultRoute;
              },
              routes: [
                if (module.id == prontuarioModuleId)
                  GoRoute(
                    path: prontuarioPatientSelectionPathSegment,
                    builder: (context, state) => ProntuarioHomePage(
                      sessionController: sessionController,
                    ),
                  ),
                for (final section in module.sections)
                  GoRoute(
                    path: section.pathSegment,
                    builder: (context, state) => ModuleSectionPage(
                      key: ValueKey(state.matchedLocation),
                      sessionController: sessionController,
                      module: module,
                      section: section,
                      initialEvolutionId: state.uri.queryParameters['evolutionId'],
                    ),
                  ),
              ],
            ),
        ],
      ),
    ],
  );

  return router;
}

class _RouterLoadingPage extends StatelessWidget {
  const _RouterLoadingPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
