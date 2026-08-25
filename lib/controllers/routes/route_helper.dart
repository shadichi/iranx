// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '/../controllers/authentication/auth_controller.dart';
import '/../res/key/all_controllers_key.dart';

class RouteHelper {
  static const bool needAnimation = true;

  static GlobalKey<NavigatorState> globalNavigatorKey = Get.key;

  //redirect logic for routes that cannot be accessed without auth
  FutureOr<String?> Function(BuildContext context, GoRouterState state)
  authRedirectAddress({String? routeToNavigate}) {
    // String targetRoute =
    //     routeToNavigate ??
    //     (IranExchangeConfigManager.config.isSuperApp
    //         // true
    //         ? '/iranexchange/${RoutesName.homeScreen}'
    //         : '/${RoutesName.homeScreen}');
    return (BuildContext context, GoRouterState state) {
      AuthController authController = Get.find(
        tag: AllControllersKey.authControllerKey,
      );
      if (!authController.isAuth) {
        return routeToNavigate;
      } else {
        return null;
      }
    };
  }

  // Function to build a custom transition page
  static CustomTransitionPage buildCustomTransitionPage({
    required ValueKey key,
    required Widget child,
    required Widget Function(
      BuildContext,
      Animation<double>,
      Animation<double>,
      Widget,
    )
    transition,
  }) {
    return CustomTransitionPage(
      key: key,
      child: child,
      transitionsBuilder: transition,
    );
  }

  // Fade transition function
  static Widget fadeTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurveTween(curve: Curves.easeInOutCirc).animate(animation),
      child: child,
    );
  }

  // Slide transition function
  static Widget slideTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ).animate(animation),
      child: child,
    );
  }

  // Top-level Slide transition function
  static Widget topLevelSlideTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Speeding up the animation using a CurvedAnimation with fastOutSlowIn curve
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.fastOutSlowIn,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.0, 1.0), // Start from the bottom (y = 1.0)
        end: Offset.zero, // End at the top (y = 0.0)
      ).animate(curvedAnimation),
      child: child,
    );
  }

  static (
    Widget Function(BuildContext, GoRouterState)?,
    Page<dynamic> Function(BuildContext, GoRouterState)?,
  )
  customGoRouterBuilder({
    required String tabName,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
    required Widget Function(GoRouterState state) screen,
  }) {
    if (needAnimation) {
      return (
        null,
        (BuildContext context, GoRouterState state) {
          setPageTitle(tabName.tr);
          return buildCustomTransitionPage(
            key: state.pageKey,
            child: screen(state),
            transition: transition ?? fadeTransition,
          );
        },
      );
    } else {
      return (
        (BuildContext context, GoRouterState state) {
          setPageTitle(tabName.tr);
          return screen(state);
        },
        null,
      );
    }
  }

  //set page title in web app chrome pages
  static void setPageTitle(String title) {
    SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(
        label: title,
        primaryColor: Colors.blueAccent.toARGB32(),
      ),
    );
  }
}
