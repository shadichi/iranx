// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class CryptoWithdrawScreenRoute {
  GoRoute createCryptoWithdrawScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data
        Map<String, dynamic> sourceRoute =
            state.extra as Map<String, dynamic>? ?? {};
        Map<String, dynamic> queryParameters = state.uri.queryParameters;

        String? source = DynamicConverter.toNullableStringValue(
          sourceRoute['source'],
        );
        String? symbol = DynamicConverter.toNullableStringValue(
          queryParameters['symbol'],
        );

        return DeferredLoaderHelper.walletScreen.cryptoWithdraw.build(
          builder: (ctor) => ctor(source: source, symbol: symbol),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'withdraw'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: RoutesName.cryptoWithdrawScreen,
      name: RoutesName.cryptoWithdrawScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(),
    );
  }
}
