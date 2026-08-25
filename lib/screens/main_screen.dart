// Dart imports:
import 'dart:async';
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../res/iconsax.dart';
import '../controllers/assets_controller.dart';
import '../controllers/authentication/auth_controller.dart';
import '../controllers/authorization/autho_controller.dart';
import '../controllers/config_controller.dart';
import '../controllers/crypto/crypto_calculator_controller.dart';
import '../controllers/crypto/trade_controller.dart';
import '../controllers/handle_destination/incoming_url_controller.dart';
import '../controllers/handle_destination/url_destination_controller.dart';
import '../controllers/iran_exchange_config_manager.dart';
import '../controllers/landing_intro_controller.dart';
import '../controllers/profile/profile_controller.dart';
import '../controllers/profile/support_controller.dart';
import '../controllers/routes/app_navigator.dart';
import '../controllers/routes/route_controller.dart';
import '../controllers/scroll_controller_manager.dart';
import '../controllers/server_controller.dart';
import '../controllers/utils/size_controller.dart';
import '../controllers/version_controller.dart';
import '../controllers/warning/warning_controller.dart';
import '../global_configs.dart';
import '../models/route/routes_name.dart';
import '../models/scroll_back_to_top_params.dart';
import '../res/key/all_controllers_key.dart';
import '../widgets/common/custom_scaffold.dart';
import '../widgets/main_app_bar_section.dart';
import 'crypto/reset_crypto_related_values_params.dart';

class MainScreen extends StatefulWidget {
  final int currentIndex;
  final Widget child;

  const MainScreen({
    super.key,
    required this.currentIndex,
    required this.child,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Worker? worker;

  List<MainAppBarSection?>? appBars;

  RouteController routeController = Get.find(
    tag: AllControllersKey.routerControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  ProfileController profileController = Get.find(
    tag: AllControllersKey.profileControllerKey,
  );

  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  SupportController supportController = Get.find(
    tag: AllControllersKey.supportControllerKey,
  );

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  ConfigController configController = Get.find(
    tag: AllControllersKey.configControllerKey,
  );

  ScrollControllerManager scrollControllerManager = Get.put(
    ScrollControllerManager(),
    tag: AllControllersKey.scrollControllerManagerKey,
  );

  AssetsController assetsController = Get.find(
    tag: AllControllersKey.assetsControllerKey,
  );

  LandingIntroController landingIntroController = Get.find(
    tag: AllControllersKey.landingIntroControllerKey,
  );

  IncomingUrlController incomingUrlController = Get.find(
    tag: AllControllersKey.incomingUrlControllerKey,
  );

  UrlDestinationController urlDestinationController = Get.find(
    tag: AllControllersKey.urlDestinationControllerKey,
  );

  VersionController versionController = Get.find(
    tag: AllControllersKey.versionControllerKey,
  );

  WarningController warningController = Get.put(
    WarningController(),
    tag: AllControllersKey.warningControllerKey,
  );

  void onDestinationSelected(int index) {
    switch (index) {
      case 0:
        {
          //Reset all crypto vars
          cryptoCalculatorController.resetCryptoRelatedValue();
          //1st screen is home
          AppNavigator.go(route: "/${RoutesName.homeScreen}");

          scrollControllerManager.scrollBackToTop(
            params: ScrollBackToTopParams(
              index: index,
              currentIndex: widget.currentIndex,
              key: ScrollControllerManager.homeScrollKey,
            ),
          );
        }
        break;
      case 1:
        {
          //2st screen is market
          AppNavigator.go(route: "/${RoutesName.marketScreen}");

          scrollControllerManager.scrollBackToTop(
            params: ScrollBackToTopParams(
              index: index,
              currentIndex: widget.currentIndex,
              key: ScrollControllerManager.marketScrollKey,
            ),
          );
        }
        break;
      case 2:
        {
          //3nd screen is trade
          cryptoCalculatorController.resetCryptoRelatedValue();
          AppNavigator.go(
            route:
                "/${RoutesName.tradeScreen}/${tradeController.defaultCrypto}",
          );
        }
        break;
      case 3:
        {
          //4th screen is wallet
          AppNavigator.go(route: "/${RoutesName.walletScreen}");

          scrollControllerManager.scrollBackToTop(
            params: ScrollBackToTopParams(
              index: index,
              currentIndex: widget.currentIndex,
              key: ScrollControllerManager.walletScrollKey,
            ),
          );
          break;
        }
      default:
        {
          //go to the home screen by default
          cryptoCalculatorController.resetCryptoRelatedValue(
            params: ResetCryptoRelatedValuesParams().defaultValues.copyWith(
              networkReset: true,
            ),
          );
          AppNavigator.go(route: "/${RoutesName.homeScreen}");
        }
        break;
    }
  }

  void initAppBars() {
    appBars = [
      MainAppBarSection(
        key: const ValueKey(0),
        context: context,
        needProfile: true,
        needSupport: true,
        needBackButton: IranExchangeConfigManager.config.isSuperApp,
        onTap: !IranExchangeConfigManager.config.isSuperApp
            ? null
            : () {
                //navigate to iranicard
                routeController.setIsStartApp(true);
                cryptoCalculatorController
                  ..resetCryptoRelatedValue(
                    params: ResetCryptoRelatedValuesParams().defaultValues
                        .copyWith(
                          networkReset: true,
                          needPriceReset: true,
                          orderTypeReset: true,
                          resetEnteredValues: true,
                          needResetBuyType: true,
                          needResetSellType: true,
                          needResetInitialNetwork: true,
                        ),
                  )
                  ..resetCrypto();

                IranExchangeConfigManager
                    .config
                    .navigationConfig
                    .handleBackToIraniCard
                    ?.call();
              },
      ),
      MainAppBarSection(
        key: const ValueKey(1),
        context: context,
        needProfile: true,
        needSupport: true,
        title: 'crypto_market'.tr,
        needBackButton: false,
        onTap: null,
      ),
      null, //for crypto details screen must be null
      MainAppBarSection(
        key: const ValueKey(3),
        context: context,
        needSupport: true,
        needProfile: true,
        title: 'wallet'.tr,
        needBackButton: false,
        onTap: null,
      ),
    ];
  }

  @override
  void initState() {
    initAppBars();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // NotificationPermissionController().handleNotificationPermission();

      //fetch default crypto symbol
      await _fetchDefaultCrypto();

      initNeededInfo();

      getStrapiWarnings();
    });

    worker = ever(authController.isLoggedIn, (isLoggedIn) async {
      if (isLoggedIn) await initNeededInfo();
    });

    // Listen for incoming URL events
    incomingUrlController.stream.listen((event) async {
      customLogger.debug(
        'IRANEXCHANGE UNIVERSAL REDIRECTION -> New RedirectEvent received in MainScreen: ${event.type} - ${event.uri}',
      );

      //! HINT: changing application took 1 second, when coming from a deepLink inside superApp, we should wait for another seconds to perform well as desired
      Future.delayed(const Duration(seconds: 2), () async {
        await urlDestinationController.handleDestination(event);
        // prevent replay
        incomingUrlController.clearLastRedirect();
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    worker?.dispose();
    // incomingUrlController.dispose(); // close steams in incoming url
    log('APPLINK TEST -> disposeOnClose called');
    super.dispose();
  }

  Future<void> getStrapiWarnings() async {
    await warningController.getWarningData();

    warningController.showRouteWarningIfNeeded();
  }

  Future<void> _fetchDefaultCrypto() async {
    final defaultCrypto = await tradeController.getDefaultCrypto();

    //fill crypto calculator with the upcoming default crypto value from Api
    if (defaultCrypto != null) {
      cryptoCalculatorController.setCryptoCalculator = defaultCrypto;
    }
  }

  Future<void> initNeededInfo() async {
    // show config modal if needed
    if (mounted) {
      versionController.getConfigModal(context);
    }

    if (authController.isAuth) {
      await Future.wait([
        //get auth o status for authorization levels and alerts
        authOController.getAuthOStatusRelatedVars(
          needRefresh: true,
          needToCheckForCompleteAuthO: true,
        ),
        //get profile identity info for image
        profileController.getProfileIdentityInfo(needRefresh: true),
        //get unread ticket count of the first page of user tickets
        supportController.getTickets(
          1,
          supportController.ticketsPagingController,
        ),
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);

    return CustomScaffold(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (widget.currentIndex != 0) {
            AppNavigator.goToDefaultRoute();
          } else {
            if (IranExchangeConfigManager.config.isSuperApp) {
              IranExchangeConfigManager
                  .config
                  .navigationConfig
                  .handleBackToIraniCard
                  ?.call();
            } else {
              SystemNavigator.pop();
            }
          }
        }
      },
      needNoAppBar: widget.currentIndex == 2,
      isSafeAreaBottom: false,
      appBar: appBars?[widget.currentIndex],
      bodyBuilder: (BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: widget.child,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.currentIndex,
        animationDuration: Duration.zero,
        onDestinationSelected: (int index) => onDestinationSelected(index),
        destinations: [
          NavigationDestination(
            icon: Icon(
              Iconsax.home_linear,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            selectedIcon: Icon(
              Iconsax.home_1_bold,
              color: theme.colorScheme.primary,
            ),
            label: 'home'.tr,
          ),
          NavigationDestination(
            icon: Icon(
              Iconsax.chart_square_linear,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            selectedIcon: Icon(
              Iconsax.chart_square_bold,
              color: theme.colorScheme.primary,
            ),
            label: 'cryptos'.tr,
          ),
          NavigationDestination(
            icon: Icon(
              Iconsax.bitcoin_convert_linear,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            selectedIcon: Icon(
              Iconsax.bitcoin_convert_bold,
              color: theme.colorScheme.primary,
            ),
            label: 'trade'.tr,
          ),
          NavigationDestination(
            icon: Icon(
              Iconsax.wallet_3_linear,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            selectedIcon: Icon(
              Iconsax.wallet_3_bold,
              color: theme.colorScheme.primary,
            ),
            label: 'wallet'.tr,
          ),
        ],
      ),
    );
  }
}
