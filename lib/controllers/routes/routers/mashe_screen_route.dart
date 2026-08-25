// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../deferred/deferred_loader_helper.dart';
import '/../controllers/routes/route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class MasheScreenRoute {
  GoRoute createMasheRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        return DeferredLoaderHelper.otherScreen.masheScreen.build(
          builder: (ctor) => ctor(),
          loading: const DeferredLoadingScreen(),
        );
      },
      tabName: 'update'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.masheScreen}',
      name: RoutesName.masheScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }
}
