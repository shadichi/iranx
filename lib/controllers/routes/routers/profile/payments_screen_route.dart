// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class PaymentsScreenRoute {
  GoRoute createPaymentsScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        return DeferredLoaderHelper.orderScreen.paymentScreen.build(
          builder: (ctor) => ctor(),
          loading: const DeferredLoadingScreen(
            source: '/${RoutesName.profileScreen}',
          ),
        );
      },
      tabName: 'transactions'.tr,
    );

    return GoRoute(
      path: RoutesName.paymentsScreen,
      name: RoutesName.paymentsScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: '/${RoutesName.profileScreen}',
      ),
    );
  }
}
