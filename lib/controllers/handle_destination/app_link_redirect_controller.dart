// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../models/route/app_link_redirect_helper.dart';
import '../../models/route/routes_name.dart';
import '../../res/enum/charge_wallet_type.dart';
import '../../res/key/all_controllers_key.dart';
import '../authentication/auth_controller.dart';
import '../authorization/autho_controller.dart';
import '../crypto/crypto_calculator_controller.dart';
import '../crypto/trade_controller.dart';
import '../profile/wallet/wallet_controller.dart';
import '../routes/app_navigator.dart';

class AppLinkRedirectController {
  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );
  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  void manageAppLinkAddress(AppLinkRedirectHelper appLinkRedirectHelper) {
    customLogger.info(
      'IRANEXCHANGE UNIVERSAL REDIRECTION -> AppLinkRedirectController: manageAppLinkAddress called',
    );

    //pop all previous routes
    _navigateToHomeScreen();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (appLinkRedirectHelper.pathParams.isNotEmpty) {
        switch (appLinkRedirectHelper.pathParams[0]) {
          case 'trade':
            _handleTrade(appLinkRedirectHelper);
            break;

          case 'cryptos':
            _handleMarket(appLinkRedirectHelper);
            break;

          case 'support':
            _handleSupport(appLinkRedirectHelper);
            break;

          case 'about':
            AppNavigator.goToDefaultRoute();

            break;

          case 'login':
          case 'register':
            AppNavigator.goToDefaultRoute();

            // SchedulerBinding.instance.addPostFrameCallback((_) {
            //   authController.navigateToAuthScreen(
            //       context: routeController
            //           .routeConfig?.routerDelegate.navigatorKey.currentContext);
            // });
            break;

          case 'profile':
            AppNavigator.goNamed(routeName: RoutesName.profileScreen);
            break;

          case 'orders':
            _handleOrders(appLinkRedirectHelper);
            break;

          case 'wallet':
            _handleWallet(appLinkRedirectHelper);
            break;

          case 'recharge-wallet':
            _handleChargeWallet(appLinkRedirectHelper);
            break;

          case 'factors':
            AppNavigator.goNamed(routeName: RoutesName.receivedFactorsScreen);
            break;

          case 'bills':
            AppNavigator.goNamed(routeName: RoutesName.paymentsScreen);
            break;

          case 'authorization':
            AuthOController().navigateToAuthorizationScreen();
            break;

          default:
            AppNavigator.goToDefaultRoute();
        }
      } else {
        AppNavigator.goToDefaultRoute();
      }
    });
  }

  void _navigateToHomeScreen() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppNavigator.goToDefaultRoute();
    });
  }

  void _handleTrade(AppLinkRedirectHelper appLinkRedirectHelper) {
    CryptoCalculatorController cryptoCalculatorController = Get.find(
      tag: AllControllersKey.cryptoCalculatorControllerKey,
    );
    //set tab based on type
    cryptoCalculatorController.setSelectedTab(
      index: appLinkRedirectHelper.queryParams['type'] == 'Buy' ? 0 : 1,
    );
    AppNavigator.go(
      route:
          '/${RoutesName.tradeScreen}/${appLinkRedirectHelper.queryParams['symbol'] ?? tradeController.defaultCrypto}',
    );
  }

  void _handleMarket(AppLinkRedirectHelper appLinkRedirectHelper) {
    Map<String, dynamic> queryParams = {};
    if (appLinkRedirectHelper.queryParams.containsKey('filterBy')) {
      switch (appLinkRedirectHelper.queryParams['filterBy']) {
        case 'all':
          queryParams['sortType'] = 'best_crypto';
          break;

        case 'mostProfitable':
          queryParams['sortType'] = 'best_seller';
          break;

        case 'createdAt':
          queryParams['sortType'] = 'newest';
          break;

        default:
          queryParams['sortType'] = 'best_crypto';
      }
    }
    AppNavigator.goNamed(
      routeName: RoutesName.marketScreen,
      queryParameters: queryParams,
    );
  }

  void _handleSupport(AppLinkRedirectHelper appLinkRedirectHelper) {
    String supportAddress = appLinkRedirectHelper.pathParams.join('/');
    switch (supportAddress) {
      case 'support/tickets':
        AppNavigator.goNamed(routeName: RoutesName.ticketsScreen);
        break;

      case 'support/tickets/new':
        AppNavigator.goNamed(routeName: RoutesName.newTicketScreen);
        break;

      case 'support/faq':
        AppNavigator.goNamed(routeName: RoutesName.faqScreen);
        break;

      default:
        //ticket details
        if (appLinkRedirectHelper.pathParams.length > 2) {
          AppNavigator.go(
            route:
                '/${RoutesName.ticketsScreen}/${RoutesName.ticketDetailsScreen}/${appLinkRedirectHelper.pathParams[2]}',
          );
          String ticketId = appLinkRedirectHelper.pathParams[2];
          AppNavigator.goNamed(
            routeName: RoutesName.ticketDetailsScreen,
            pathParameters: {'ticketId': ticketId},
          );
        } else {
          AppNavigator.go(route: '/${RoutesName.ticketsScreen}');
        }
    }
  }

  void _handleOrders(AppLinkRedirectHelper appLinkRedirectHelper) {
    if (appLinkRedirectHelper.pathParams.length > 1) {
      AppNavigator.goNamed(
        routeName: RoutesName.orderDetailsScreen,
        pathParameters: {'orderId': appLinkRedirectHelper.pathParams[1]},
      );
    } else {
      AppNavigator.goNamed(routeName: RoutesName.ordersScreen);
    }
  }

  void _handleWallet(AppLinkRedirectHelper appLinkRedirectHelper) {
    String walletAddress = appLinkRedirectHelper.pathParams.join('/');
    switch (walletAddress) {
      case 'wallet/exchange':
        String exchangeType = appLinkRedirectHelper.queryParams['type'] ?? '';
        String? symbol = appLinkRedirectHelper.queryParams['symbol'];
        switch (exchangeType) {
          case 'withdrawal':
            if (symbol == 'IRT') {
              symbol = WalletController.rialSymbol;
              //navigate to toman withdraw screen
              AppNavigator.goNamed(routeName: RoutesName.tomanWithdrawScreen);
            } else {
              //crypto deposit
              AppNavigator.goNamed(
                routeName: RoutesName.cryptoWithdrawScreen,
                queryParameters: symbol == null ? {} : {"symbol": symbol},
              );
            }
          case 'deposit':
            //crypto deposit
            AppNavigator.goNamed(
              routeName: RoutesName.cryptoDepositScreen,
              queryParameters: symbol == null ? {} : {"symbol": symbol},
            );
          default:
            AppNavigator.goNamed(routeName: RoutesName.walletScreen);
        }
        break;
      case 'wallet/transactions':
        String symbol = appLinkRedirectHelper.queryParams['symbol'] ?? '';

        //! find a better solution to handle front-end IRT symbol with ours IRR
        if (symbol == 'IRT') {
          symbol = WalletController.rialSymbol;
        }
        AppNavigator.goNamed(
          routeName: RoutesName.walletTransactionScreen,
          queryParameters: {'symbol': symbol},
        );
        break;

      default:
        AppNavigator.goNamed(routeName: RoutesName.walletScreen);
        break;
    }
  }

  void _handleChargeWallet(AppLinkRedirectHelper appLinkRedirectHelper) {
    //directFromGateway  -> online (RouteName.walletChargeScreen)
    //byDepositGateway -> RouteName.depositCharge -> type: ChargeWalletType.with_payment_id
    //byBankTransfer -> RouteName.depositCharge -> type: ChargeWalletType.without_payment_id
    String chargeType = appLinkRedirectHelper.queryParams['type'] ?? '';
    switch (chargeType) {
      case 'directFromGateway':
        AppNavigator.goNamed(routeName: RoutesName.walletChargeScreen);
        break;
      case 'byDepositGateway':
        AppNavigator.goNamed(
          routeName: RoutesName.depositCharge,
          queryParameters: {"type": ChargeWalletType.with_payment_id.name},
        );
        break;
      case 'byBankTransfer':
        AppNavigator.goNamed(
          routeName: RoutesName.depositCharge,
          queryParameters: {"type": ChargeWalletType.without_payment_id.name},
        );
        break;
    }
  }
}
