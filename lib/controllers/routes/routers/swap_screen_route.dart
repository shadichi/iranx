// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class SwapScreenRoute {
  GoRoute createSwapRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        final String? source = sourceRoute['source'] as String?;

        return DeferredLoaderHelper.orderScreen.swapScreen.build(
          builder: (ctor) => ctor(source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'swap'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.swapScreen}',
      name: RoutesName.swapScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: '/${RoutesName.profileScreen}',
      ),
    );
  }
}
