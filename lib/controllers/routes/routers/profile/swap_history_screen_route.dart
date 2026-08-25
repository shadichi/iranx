// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class SwapHistoryScreenRoute {
  GoRoute createSwapHistoryRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        final routeExtra = state.extra as Map<String, dynamic>? ?? {};
        final String? source = DynamicConverter.toNullableStringValue(
          routeExtra['source'],
        );

        return DeferredLoaderHelper.profileScreen.swapHistoryScreen.build(
          builder: (ctor) => ctor(source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'swap_history'.tr,
    );

    return GoRoute(
      path: RoutesName.swapHistoryScreen,
      name: RoutesName.swapHistoryScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: '/${RoutesName.profileScreen}',
      ),
      routes: [createSwapHistoryDetailsRoute()],
    );
  }

  GoRoute createSwapHistoryDetailsRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        String id = state.pathParameters['id'] ?? '';

        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        final String? source = sourceRoute['source'] as String?;

        return DeferredLoaderHelper.profileScreen.swapHistoryDetailScreen.build(
          builder: (ctor) => ctor(source: source, id: id),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'swap_details'.tr,
      transition: RouteHelper.topLevelSlideTransition,
    );

    return GoRoute(
      path: '${RoutesName.swapHistoryDetailsScreen}/:id',
      name: RoutesName.swapHistoryDetailsScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: '/${RoutesName.profileScreen}',
      ),
    );
  }
}
