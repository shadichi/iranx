// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class WalletTransactionScreenRoute {
  GoRoute createWalletTransactionScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        Map<String, dynamic> routeExtra =
            state.extra as Map<String, dynamic>? ?? {};
        Map<String, dynamic> queryParameters = state.uri.queryParameters;

        String? source = DynamicConverter.toNullableStringValue(
          routeExtra['source'],
        );

        bool? isComeFromPaymentStatus = DynamicConverter.toNullableBoolValue(
          routeExtra['isComeFromPaymentStatus'],
        );

        String? symbol = DynamicConverter.toNullableStringValue(
          queryParameters['symbol'],
        );

        return DeferredLoaderHelper.walletScreen.walletTransactionScreen.build(
          builder: (ctor) => ctor(
            key: ValueKey(isComeFromPaymentStatus),
            source: source,
            symbol: symbol,
            isComeFromPaymentStatus: isComeFromPaymentStatus,
          ),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'wallet_transactions'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: RoutesName.walletTransactionScreen,
      name: RoutesName.walletTransactionScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(),
    );
  }
}
