import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/router/app_route_definitions.dart';
import 'package:yamt/core/router/app_route_observer.dart';
import 'package:yamt/core/router/app_router_redirect.dart';
import 'package:yamt/core/widgets/app_snack_bar_pages.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/onboarding/provider/'
    'calorie_goal_onboarding_completed_provider.dart';

part 'app_router.g.dart';

/// Provides root navigator key for app routing.
@Riverpod(keepAlive: true)
GlobalKey<NavigatorState> navigatorKey(Ref ref) {
  return GlobalKey<NavigatorState>(debugLabel: 'rootNavigator');
}

/// Provides listenable used to refresh router redirects.
@Riverpod(keepAlive: true)
Raw<AppRouterRefreshListenable> appRouterRefreshListenable(Ref ref) {
  final listenable = AppRouterRefreshListenable();
  ref
    ..onDispose(listenable.dispose)
    // The status has value equality, so only a changed status refreshes.
    ..listen(appUpdateStatusProvider, (previous, next) {
      listenable.refresh();
    })
    ..listen(authStateChangesProvider, (previous, next) {
      listenable.refresh();
    })
    ..listen(userDataKeySessionProvider, (previous, next) {
      listenable.refresh();
    })
    ..listen(calorieGoalOnboardingCompletedProvider, (previous, next) {
      listenable.refresh();
    });
  return listenable;
}

/// Provides application `GoRouter` instance.
@Riverpod(keepAlive: true)
Raw<GoRouter> appRouter(Ref ref) {
  final navigatorKey = ref.watch(navigatorKeyProvider);
  final routeObserver = ref.watch(appRouteObserverProvider);
  final refreshListenable = ref.watch(appRouterRefreshListenableProvider);
  final router = GoRouter(
    navigatorKey: navigatorKey,
    observers: [routeObserver, AppSnackBarPages()],
    initialLocation: AppRoutes.root,
    redirect: (context, state) => appRouterRedirect(ref, state),
    routes: buildAppRoutes(ref),
  );

  // A refresh makes go_router decode its open pages again, which loses the
  // `extra` of each page and the future of its `push`. So the router only
  // refreshes when the redirect leads away from the current location.
  void refreshIfRedirected() {
    final location = router.routerDelegate.currentConfiguration;
    if (location.isNotEmpty) {
      final target = appRouterRedirect(
        ref,
        router.configuration.buildTopLevelGoRouterState(location),
      );
      if (target == null || target == location.uri.toString()) return;
    }
    router.refresh();
  }

  refreshListenable.addListener(refreshIfRedirected);
  ref.onDispose(() {
    refreshListenable.removeListener(refreshIfRedirected);
    router.dispose();
  });
  return router;
}

/// Change notifier bridge used to refresh `GoRouter`.
class AppRouterRefreshListenable extends ChangeNotifier {
  /// Triggers one router refresh cycle.
  void refresh() {
    notifyListeners();
  }
}
