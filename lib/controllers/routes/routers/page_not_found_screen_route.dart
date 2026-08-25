// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../routes/route_helper.dart';
import '../deferred/deferred_loader_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class PageNotFoundScreenRoute {
  GoRoute createPageNotFoundScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        return DeferredLoaderHelper.otherScreen.notFoundScreen.build(
          builder: (ctor) => ctor(),
          loading: const DeferredLoadingScreen(),
        );
      },
      tabName: 'page_not_found'.tr,
    );

    return GoRoute(
      path: "/${RoutesName.pageNotFoundScreen}",
      name: RoutesName.pageNotFoundScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }
}
