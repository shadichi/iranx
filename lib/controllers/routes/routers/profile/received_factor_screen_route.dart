// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '/../controllers/routes/route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class ReceivedFactorScreenRoute {
  GoRoute createReceivedFactorRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        return DeferredLoaderHelper.profileScreen.receivedFactorScreen.build(
          builder: (ctor) => ctor(),
          loading: const DeferredLoadingScreen(
            source: '/${RoutesName.profileScreen}',
          ),
        );
      },
      tabName: 'received_factors'.tr,
    );

    return GoRoute(
      path: RoutesName.receivedFactorsScreen,
      name: RoutesName.receivedFactorsScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }
}
