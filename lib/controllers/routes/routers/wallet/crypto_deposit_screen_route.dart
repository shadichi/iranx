// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class CryptoDepositScreenRoute {
  GoRoute createCryptoDepositRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        final String? source = DynamicConverter.toNullableStringValue(
          sourceRoute['source'],
        );

        Map<String, dynamic> queryParameters = state.uri.queryParameters;
        String? symbol = DynamicConverter.toNullableStringValue(
          queryParameters['symbol'],
        );

        return DeferredLoaderHelper.walletScreen.cryptoDeposit.build(
          builder: (ctor) => ctor(source: source, symbol: symbol),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'deposit'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: RoutesName.cryptoDepositScreen,
      name: RoutesName.cryptoDepositScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(),
    );
  }
}
