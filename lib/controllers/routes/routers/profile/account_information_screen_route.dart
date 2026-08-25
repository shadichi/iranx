// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '/../controllers/routes/route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class AccountInformationScreenRoute {
  GoRoute createAccountInformationRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        return DeferredLoaderHelper.profileScreen.accountInformationScreen
            .build(
              builder: (ctor) => ctor(),
              loading: const DeferredLoadingScreen(
                source: '/${RoutesName.profileScreen}',
              ),
            );
      },
      tabName: 'account_information'.tr,
    );

    return GoRoute(
      path: RoutesName.accountInformationScreen,
      name: RoutesName.accountInformationScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(
        routeToNavigate: "/${RoutesName.profileScreen}",
      ),
    );
  }
}
