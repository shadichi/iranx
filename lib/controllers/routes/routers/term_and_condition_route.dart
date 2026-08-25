// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class TermAndConditionRoute {
  GoRoute createTermAndConditionRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        String? source = sourceRoute['source'];

        return DeferredLoaderHelper.profileScreen.termAndConditionScreen.build(
          builder: (ctor) => ctor(source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'privacy_policy'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.termAndConditionScreen}',
      name: RoutesName.termAndConditionScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }
}
