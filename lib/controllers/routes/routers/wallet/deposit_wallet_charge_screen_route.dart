// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class DepositWalletChargeScreenRoute {
  GoRoute createDepositWalletChargeScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        Map<String, dynamic> sourceRoute =
            state.extra as Map<String, dynamic>? ?? {};

        String? type = DynamicConverter.toNullableStringValue(
          state.uri.queryParameters['type'],
        );
        String? depositAmount = DynamicConverter.toNullableStringValue(
          sourceRoute['depositAmount'],
        );
        String? source = DynamicConverter.toNullableStringValue(
          sourceRoute['source'],
        );

        // Use in invoice screen to fill shortageWalletBalance
        // in amount text controller
        String? balance = DynamicConverter.toNullableStringValue(
          sourceRoute['balance'],
        );

        return DeferredLoaderHelper.walletScreen.depositWalletCharge.build(
          builder: (ctor) => ctor(
            type: type,
            source: source,
            balance: balance,
            depositAmount: depositAmount,
          ),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'wallet_charge'.tr,
      transition: RouteHelper.topLevelSlideTransition,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: RoutesName.depositCharge,
      name: RoutesName.depositCharge,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }
}
