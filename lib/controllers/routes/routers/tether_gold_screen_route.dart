// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class TetherGoldScreenRoute {
  GoRoute createTetherGoldScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        String? source = sourceRoute['source'];

        return DeferredLoaderHelper.orderScreen.tetherGoldScreen.build(
          builder: (ctor) => ctor(source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'tether_gold'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.tetherGold}',
      name: RoutesName.tetherGold,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }
}
