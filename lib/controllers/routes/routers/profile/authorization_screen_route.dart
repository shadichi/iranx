// Package imports:
import 'package:authorization_core/authorization_core.dart' as module_routes;
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class AuthorizationScreenRoute {
  GoRoute createAuthorizationRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        // Use this flag in CTA from order detail alerts
        // final AuthorizationSteps? authoStep = sourceRoute['step'];
        //step: authStep

        return DeferredLoaderHelper.profileScreen.authorizationScreen.build(
          builder: (ctor) => ctor(),
          loading: const DeferredLoadingScreen(),
        );
      },
      transition: RouteHelper.topLevelSlideTransition,
      tabName: 'authorization'.tr,
    );

    return GoRoute(
      path: module_routes.RoutesName.authorizationScreen,
      name: module_routes.RoutesName.authorizationScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: '/${RoutesName.profileScreen}',
      ),
    );
  }
}
