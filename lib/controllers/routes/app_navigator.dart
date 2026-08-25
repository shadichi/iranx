// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:go_router/go_router.dart';

// Project imports:
import '../../global_configs.dart';
import '../../models/route/routes_name.dart';
import '../iran_exchange_config_manager.dart';
import 'navigation_context.dart';

/// A centralized, type-safe navigation service using GoRouter.
class AppNavigator {
  // Private constructor
  AppNavigator._();

  // Singleton instance
  static final AppNavigator _instance = AppNavigator._();

  static AppNavigator get instance => _instance;

  static NavigationContext get _ctx => NavigationContext();

  /// Internal helper to get GoRouter instance
  static GoRouter getGoRouter() {
    customLogger.debug(
      '🎯 IranExchange SuperApp ${IranExchangeConfigManager.config.isSuperApp}',
    );

    return IranExchangeConfigManager.config.routerConfig.router!;
  }

  /// Navigate to a new route, updating the URL and replacing the stack.
  /// Equivalent to GoRouter.go()
  static void go({required String route, Object? extra}) {
    final resolved = _ctx.resolvePath(route);
    debugPrint('🎯 IranExchange go("$route") → "$resolved"');

    getGoRouter().go(resolved, extra: extra);
  }

  /// Navigate using a named route with path and query parameters.
  static void goNamed({
    required String routeName,
    Object? extra,
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
  }) {
    final resolvedName = _ctx.resolveNamedRoute(routeName) ?? routeName;
    debugPrint('🎯 IranExchange goNamed("$routeName") → "$resolvedName"');

    getGoRouter().goNamed(
      resolvedName,
      extra: extra,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
    );
  }

  /// Push a new screen onto the stack (modal-like behavior).
  /// Uses a special '/push/:id' route to carry the widget as extra.
  static Future<T?> push<T>({
    required String id,
    required Widget page,
    bool withTransition = false,
  }) {
    return getGoRouter().push<T>(
      '/${RoutesName.pushNavigatorRoute}/$id',
      extra: {'widget': page, 'withTransition': withTransition},
    );
  }

  /// Push a new screen using the route `name` instead of a raw path.
  /// Uses `/pushNavigatorRoute/:id` and passes the widget in `extra`.
  static Future<T?> pushNamed<T>({
    required String id,
    required Widget page,
    bool withTransition = false,
  }) {
    return getGoRouter().pushNamed<T>(
      RoutesName.pushNavigatorRoute,
      pathParameters: {'id': id},
      extra: {'widget': page, 'withTransition': withTransition},
    );
  }

  /// Pop the current route off the stack.
  static void pop({Object? result}) {
    getGoRouter().pop(result);
  }

  /// Check if the current route can be popped.
  /// Returns true if there are routes available to pop, false otherwise.
  static bool canPop() {
    return getGoRouter().canPop();
  }

  /// Pop multiple routes or until a specific route.
  ///
  /// - If [count] is provided, pops that many routes.
  /// - If [stopAtRoute] is provided, pops until that route name is found.
  /// - If both are null, pops until the root route.
  static void closePushedRoutes({
    BuildContext? context,
    String? stopAtRoute,
    int? count,
  }) {
    final currentContext =
        (context ?? getGoRouter().routerDelegate.navigatorKey.currentContext);

    currentContext?.closePushedRoutes(stopAtRoute: stopAtRoute, count: count);
  }

  static Uri getCurrentUri() {
    return getGoRouter().routeInformationProvider.value.uri;
  }

  static String getCurrentUrl() {
    return getCurrentUri().toString();
  }

  static void goToDefaultRoute() {
    AppNavigator.goNamed(routeName: RoutesName.homeScreen);
  }
}

extension GoRouterCloseExt on BuildContext {
  void closePushedRoutes({String? stopAtRoute, int? count}) {
    final navigator = Navigator.of(this);

    // if count is not null, close that many pages
    if (count != null) {
      int popped = 0;
      while (popped < count && navigator.canPop()) {
        navigator.pop();
        popped++;
      }
      return;
    }

    navigator.popUntil((route) {
      // if stopAtRoute is not null, close until that route
      if (stopAtRoute != null) {
        //if route is a modal, only close it
        if (route.settings.name == RoutesName.customModalBottomSheet) {
          return false;
        }

        // if route is the stopAtRoute, close and not pop any more
        if (GoRouter.of(this).state.uri.toString() == stopAtRoute) {
          return true;
        }
      } else {
        // if stopAtRoute is null, close until the first go route
        if (_isGoRoute(route)) {
          return true;
        }
      }

      // If we're not at root, pop
      if (navigator.canPop()) return false;

      return true;
    });
  }

  bool _isGoRoute(Route route) {
    final isModalBottomSheet =
        route.settings.name == RoutesName.customModalBottomSheet;

    final isPushRouter = GoRouter.of(
      this,
    ).state.uri.toString().contains('/${RoutesName.pushNavigatorRoute}');

    // if route is the first route created with go
    return !isModalBottomSheet && !isPushRouter;
  }
}
