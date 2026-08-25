// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '/../controllers/routes/route_helper.dart';
import '/../controllers/routes/routers/main_screen_router.dart';
import '/../controllers/routes/routers/support_screen_route.dart';
import '/../controllers/version_controller.dart';
import '/../models/route/routes_name.dart';
import '/../res/enum/all_config_types.dart';
import '/../res/key/all_controllers_key.dart';
import '/../screens/splash_screen.dart';
import 'custom_navigator_observer.dart';
import 'push_navigator_route.dart';
import 'routers/faq_screen_route.dart';
import 'routers/intro_screen_route.dart';
import 'routers/mashe_screen_route.dart';
import 'routers/page_not_found_screen_route.dart';
import 'routers/profile/profile_screen_route.dart';
import 'routers/received_factor_invoice_screen_route.dart';
import 'routers/redirect_screen_route.dart';
import 'routers/swap_screen_route.dart';
import 'routers/term_and_condition_route.dart';
import 'routers/tether_gold_screen_route.dart';

class RouteController extends GetxController {
  final GlobalKey<SplashScreenState> _splashKey =
      GlobalKey<SplashScreenState>();

  VersionController versionController = Get.find(
    tag: AllControllersKey.versionControllerKey,
  );

  final RxBool _isStartApp = true.obs;

  //start route config for splash and getting config and user data
  GoRouter? _startRouteConfig;

  //main route config for main screen
  GoRouter? _routeConfig;

  RxBool get isStartApp => _isStartApp;

  GoRouter? get routeConfig => _routeConfig;

  GoRouter? get startRouteConfig => _startRouteConfig;

  //set value for startApp bool
  void setIsStartApp(bool value) => _isStartApp.value = value;

  RouteController() {
    _initRouterConfig();
    _initStartRouteConfig();
  }

  // Helper function to conditionally wrap routes
  List<RouteBase> getRoutes() {
    final routes = [
      IntroScreenRoute().createIntroScreenRoute(),
      MainScreenRouter().createMainScreenShellRoute(),
      ProfileScreenRoute().createProfileRoute(),
      SupportScreenRoute().createSupportRoute(),
      RedirectScreenRoute().createRedirectScreenRoute(),
      TermAndConditionRoute().createTermAndConditionRoute(),
      MasheScreenRoute().createMasheRoute(),
      PageNotFoundScreenRoute().createPageNotFoundScreenRoute(),
      FaqScreenRoute().createFaqScreenRoute(),
      ReceivedFactorInvoiceScreenRoute().createFactorInvoiceScreenRoute(),
      PushNavigatorRoute().createPushNavigatorRoute(),
      // DiscountCryptoScreenRoute().createDiscountCryptoRouter(),
      TetherGoldScreenRoute().createTetherGoldScreenRoute(),
      SwapScreenRoute().createSwapRoute(),
    ];

    return routes;
  }

  void _initRouterConfig() {
    // Main router controller setup
    _routeConfig = GoRouter(
      initialLocation: "/${RoutesName.introScreen}",
      navigatorKey: RouteHelper.globalNavigatorKey,
      routes: getRoutes(),
      //TODO: when coming back from gateway failed mode within iranicar app, this CustomNavigatorObserver called and return us to iranicard. Since found the proper solution, keep the code below commented
      observers: [
        //observing back click when /iranexchange is being popped
        CustomNavigatorObserver(),
      ],
      onException:
          (BuildContext context, GoRouterState state, GoRouter router) {
            List ignoredRoutes = [
              'response-bank-app', //for bank card call back
              'appRedirect', //for redirecting after payments
            ];

            if (ignoredRoutes.any((item) => state.uri.path.contains(item))) {
              //do nothing and ignore this route
            } else if (state.uri.path == "/") {
              router.goNamed(RoutesName.introScreen);
            } else {
              router.goNamed(RoutesName.pageNotFoundScreen);
            }
          },
      redirect: (context, state) {
        if (versionController.configType == ConfigTypes.mashe) {
          return "/${RoutesName.masheScreen}";
        }
        return null;
      },
    );
  }

  void _initStartRouteConfig() {
    const String splashPath = RoutesName.splashScreen;

    // Initial start route for splash
    var startRouteBuilder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) => SplashScreen(key: _splashKey),
      tabName: 'iran_exchange'.tr,
    );

    _startRouteConfig = GoRouter(
      routes: [
        GoRoute(
          path: splashPath,
          builder: startRouteBuilder.$1,
          pageBuilder: startRouteBuilder.$2,
        ),
      ],
      redirect: (context, state) {
        // Redirect to splash screen only if the user is not already there
        if (state.uri.toString() != splashPath) {
          _routeConfig?.routeInformationProvider.go(state.uri.toString());
          return splashPath;
        }
        return null;
      },
    );
  }
}
