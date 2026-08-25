// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class ReferralsScreenRoute {
  GoRoute createReferralsScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        String? source = sourceRoute['source'];

        return DeferredLoaderHelper.profileScreen.referralScreen.build(
          builder: (ctor) => ctor(source: source),
          loading: const DeferredLoadingScreen(
            source: '/${RoutesName.profileScreen}',
          ),
        );
      },
      tabName: 'earn_money_from_iranexchange'.tr,
    );

    return GoRoute(
      path: RoutesName.referralsScreen,
      name: RoutesName.referralsScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: "/${RoutesName.profileScreen}",
      ),
    );
  }
}
