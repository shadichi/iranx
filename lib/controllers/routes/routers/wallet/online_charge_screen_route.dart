// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class OnlineChargeScreenRoute {
  GoRoute createOnlineChargeScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        Map<String, dynamic> sourceRoute =
            state.extra as Map<String, dynamic>? ?? {};

        String? source = DynamicConverter.toNullableStringValue(
          sourceRoute['source'],
        );
        // Use in invoice screen to fill shortageWalletBalance
        // in amount text controller
        String? balance = DynamicConverter.toNullableStringValue(
          sourceRoute['balance'],
        );
        // Use in invoice screen to fill shortageWalletBalance
        // in amount text controller
        String? targetUrlAfterPayment = DynamicConverter.toNullableStringValue(
          sourceRoute['targetUrlAfterPayment'],
        );

        return DeferredLoaderHelper.walletScreen.onlineCharge.build(
          builder: (ctor) => ctor(
            source: source,
            balance: balance,
            targetUrlAfterPayment: targetUrlAfterPayment,
          ),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'wallet_charge'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: '/${RoutesName.walletChargeScreen}',
      name: RoutesName.walletChargeScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(),
    );
  }
}
