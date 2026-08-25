// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../../res/common/universal_converter.dart';
import '../../crypto/crypto_calculator_controller.dart';
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../models/route/routes_name.dart';
import '/../res/key/all_controllers_key.dart';
import '/../screens/deferred_loading_screen.dart';
import '/../screens/main/home_body.dart';
import '/../screens/main/trade_body.dart';
import '/../screens/main_screen.dart';
import 'invoice_screen_route.dart';
import 'wallet/wallet_screen_route.dart';

class MainScreenRouter {
  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  StatefulShellRoute createMainScreenShellRoute() {
    final shellNavigatorHomeKey = GlobalKey<NavigatorState>(debugLabel: 'home');
    final shellNavigatorMarketKey = GlobalKey<NavigatorState>(
      debugLabel: 'market',
    );
    final shellNavigatorTradeKey = GlobalKey<NavigatorState>(
      debugLabel: 'trade',
    );
    final shellNavigatorWalletKey = GlobalKey<NavigatorState>(
      debugLabel: 'wallet',
    );

    return StatefulShellRoute.indexedStack(
      builder: (context, state, child) {
        return MainScreen(
          currentIndex: _getIndexFromPath(state.fullPath ?? ""),
          child: child,
        );
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: shellNavigatorHomeKey,
          routes: [_createHomeRouter()],
        ),
        StatefulShellBranch(
          navigatorKey: shellNavigatorMarketKey,
          routes: [_createMarketRouter()],
        ),
        StatefulShellBranch(
          navigatorKey: shellNavigatorTradeKey,
          routes: [_createTradeRouter()],
        ),
        StatefulShellBranch(
          navigatorKey: shellNavigatorWalletKey,
          routes: [WalletScreenRoute().createWalletRouter()],
        ),
      ],
    );
  }

  // get the index of the screen from the path based on the routes name
  int _getIndexFromPath(String location) {
    // Define a mapping of route paths to their indices
    const pathIndexMap = {
      RoutesName.homeScreen: 0,
      RoutesName.marketScreen: 1,
      RoutesName.tradeScreen: 2,
      RoutesName.walletScreen: 3,
    };

    String foundedKey = '';
    //found the matched key for figuring out the index
    for (var key in pathIndexMap.keys) {
      if (location.contains(key)) {
        foundedKey = key;
      }
    }
    // Return the index based on the map, defaulting to 0 if not found
    return pathIndexMap[foundedKey] ?? 0;
  }

  GoRoute _createHomeRouter() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) => const HomeBody(),
      tabName: 'home'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.homeScreen}',
      name: RoutesName.homeScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }

  GoRoute _createMarketRouter() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        Map<String, dynamic> queryParameters = state.uri.queryParameters;
        String? sortType = DynamicConverter.toNullableStringValue(
          queryParameters['sortType'],
        );

        return DeferredLoaderHelper.otherScreen.marketBody.build(
          builder: (ctor) => ctor(key: ValueKey(sortType), sortType: sortType),
          loading: const DeferredLoadingScreen(),
        );
      },
      tabName: 'cryptos'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.marketScreen}',
      name: RoutesName.marketScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }

  GoRoute _createTradeRouter() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract parameters from the route
        final symbol =
            state.pathParameters['symbol'] ?? tradeController.defaultCrypto;

        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        final String? source = sourceRoute['source'] as String?;
        final bool isComeFromCalculator = DynamicConverter.toBoolValue(
          sourceRoute['isComeFromCalculator'],
        );

        //come from home or market
        final bool isComeFromOtherMainPages = DynamicConverter.toBoolValue(
          sourceRoute['isComeFromOtherMainPages'],
        );

        final bool? didPaymentFailed = DynamicConverter.toNullableBoolValue(
          sourceRoute['didPaymentFailed'],
        );

        // Instantiate TradeBody only for the parameterized route

        //generate value key base on data
        String valueKey = symbol;

        CryptoCalculatorController cryptoCalculatorController = Get.find(
          tag: AllControllersKey.cryptoCalculatorControllerKey,
        );
        //add possible qty Value from calculator controller if there and add to valueKey for reloading trade body
        if (cryptoCalculatorController
            .calculatorQtyController
            .text
            .isNotEmpty) {
          valueKey += cryptoCalculatorController.calculatorQtyController.text;
        }

        return TradeBody(
          key: ValueKey(valueKey),
          symbol: symbol,
          source: source,
          isComeFromCalculator: isComeFromCalculator,
          isComeFromOtherMainPages: isComeFromOtherMainPages,
          didPaymentFailed: didPaymentFailed,
        );
      },
      tabName: 'trade'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.tradeScreen}',
      name: RoutesName.tradeScreen,
      builder: (context, state) {
        // Base route does not call TradeBody; use a placeholder instead.
        return const SizedBox.shrink(); // Or some placeholder widget
      },
      routes: [
        GoRoute(
          path: ':symbol',
          name: RoutesName.tradeSymbol,
          builder: builder.$1, // Use the builder from customGoRouterBuilder
          pageBuilder:
              builder.$2, // Use the pageBuilder from customGoRouterBuilder
          routes: [InvoiceScreenRoute().createInvoiceScreenRoute()],
        ),
      ],
    );
  }
}
