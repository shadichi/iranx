// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class WalletPaymentStatusScreenRoute {
  GoRoute createWalletPaymentStatusScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        Map<String, dynamic> sourceRoute =
            state.extra as Map<String, dynamic>? ?? {};
        String factorId = DynamicConverter.toStringValue(
          state.pathParameters['factorId'],
        );

        String? targetDestination = DynamicConverter.toNullableStringValue(
          sourceRoute['targetDestination'],
        );

        return DeferredLoaderHelper.walletScreen.walletPaymentStatusScreen
            .build(
              builder: (ctor) => ctor(
                factorId: factorId,
                targetDestination: targetDestination,
              ),
              loading: const DeferredLoadingScreen(
                source: '/${RoutesName.walletScreen}',
              ),
            );
      },
      tabName: 'payment_status'.tr,
      transition: RouteHelper.topLevelSlideTransition,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: '${RoutesName.chargeWalletPaymentStatusScreen}/:factorId',
      name: RoutesName.chargeWalletPaymentStatusScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(),
    );
  }
}
