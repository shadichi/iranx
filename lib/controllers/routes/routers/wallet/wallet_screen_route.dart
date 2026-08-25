// Flutter imports:
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../../../res/common/universal_converter.dart';
import '../../../../res/enum/wallet_action_type.dart';
import '../../../../screens/main/wallet_body.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import 'crypto_deposit_screen_route.dart';
import 'crypto_withdraw_screen_route.dart';
import 'deposit_wallet_charge_screen_route.dart';
import 'online_charge_screen_route.dart';
import 'toman_withdraw_screen_route.dart';
import 'wallet_payment_status_screen_route.dart';
import 'wallet_transaction_screen_route.dart';

class WalletScreenRoute {
  GoRoute createWalletRouter() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        Map<String, dynamic> queryParameters = state.uri.queryParameters;

        String? action = DynamicConverter.toNullableStringValue(
          queryParameters["action"],
        );

        return WalletBody(
          key: ValueKey(action),
          walletActionType: convertStringToWalletActionType(action),
        );
      },
      tabName: 'wallet'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.walletScreen}',
      name: RoutesName.walletScreen,
      builder: builder.$1,
      routes: [
        OnlineChargeScreenRoute().createOnlineChargeScreenRoute(),
        WalletPaymentStatusScreenRoute().createWalletPaymentStatusScreenRoute(),
        CryptoDepositScreenRoute().createCryptoDepositRoute(),
        TomanWithdrawScreenRoute().createTomanWithdrawRoute(),
        CryptoWithdrawScreenRoute().createCryptoWithdrawScreenRoute(),
        WalletTransactionScreenRoute().createWalletTransactionScreenRoute(),
        DepositWalletChargeScreenRoute().createDepositWalletChargeScreenRoute(),
      ],
      pageBuilder: builder.$2,
    );
  }
}
