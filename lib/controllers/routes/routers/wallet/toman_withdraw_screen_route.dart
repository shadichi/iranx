// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class TomanWithdrawScreenRoute {
  GoRoute createTomanWithdrawRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data
        Map<String, dynamic> sourceRoute =
            state.extra as Map<String, dynamic>? ?? {};
        String? source = DynamicConverter.toNullableStringValue(
          sourceRoute['source'],
        );

        return DeferredLoaderHelper.walletScreen.tomanWithdraw.build(
          builder: (ctor) => ctor(source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'withdraw_from_the_wallet'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: RoutesName.tomanWithdrawScreen,
      name: RoutesName.tomanWithdrawScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(),
    );
  }
}
