// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class OrderScreenRoute {
  GoRoute createOrderRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        String? source = sourceRoute['source'];

        return DeferredLoaderHelper.orderScreen.orderListScreen.build(
          builder: (ctor) => ctor(source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'orders'.tr,
    );

    return GoRoute(
      path: RoutesName.ordersScreen,
      name: RoutesName.ordersScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      routes: [_createOrderDetailsRoute()],
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: '/${RoutesName.profileScreen}',
      ),
    );
  }

  GoRoute _createOrderDetailsRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        String orderId = state.pathParameters['orderId'] ?? '';

        return DeferredLoaderHelper.orderScreen.orderDetailScreen.build(
          builder: (ctor) => ctor(orderId: orderId),
          loading: const DeferredLoadingScreen(
            source: '/${RoutesName.ordersScreen}',
          ),
        );
      },
      tabName: 'order_details'.tr,
      transition: RouteHelper.topLevelSlideTransition,
    );

    return GoRoute(
      path: '${RoutesName.orderDetailsScreen}/:orderId',
      name: RoutesName.orderDetailsScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: '/${RoutesName.profileScreen}',
      ),
    );
  }
}
