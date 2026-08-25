// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class AccountSecurityScreenRoute {
  GoRoute createAccountSecurityScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        return DeferredLoaderHelper.profileScreen.accountSecurityScreen.build(
          builder: (ctor) => ctor(),
          loading: const DeferredLoadingScreen(
            source: '/${RoutesName.profileScreen}',
          ),
        );
      },
      tabName: 'account_security'.tr,
    );

    return GoRoute(
      path: RoutesName.profileSecurityScreen,
      name: RoutesName.profileSecurityScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: '/${RoutesName.profileScreen}',
      ),
    );
  }
}
