// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../res/key/all_controllers_key.dart';
import 'assets_controller.dart';
import 'authentication/auth_controller.dart';
import 'authorization/autho_controller.dart';
import 'config_controller.dart';
import 'crypto/crypto_calculator_controller.dart';
import 'crypto/crypto_search_controller.dart';
import 'crypto/trade_controller.dart';
import 'handle_destination/incoming_url_controller.dart';
import 'home/dashboard_controller.dart';
import 'home/fast_access_controller.dart';
import 'iran_exchange_config_manager.dart';
import 'landing_intro_controller.dart';
import 'profile/order_controller.dart';
import 'profile/profile_controller.dart';
import 'profile/support_controller.dart';
import 'profile/totp_controller.dart';
import 'profile/wallet/wallet_controller.dart';
import 'profile/wallet/withdraw_deposit_controller.dart';
import 'routes/route_controller.dart';
import 'server_controller.dart';
import 'theme_controller.dart';
import 'version_controller.dart';

class BindingController {
  late ServerController serverController;
  late RouteController routeController;
  late IncomingUrlController incomingUrlController;

  late AuthController authController;
  late LandingIntroController landingIntroController;

  late AccessController accessController;

  BindingController() {
    initializeBindings();
  }

  void initializeBindings() {
    Get.put(ThemeController(), tag: AllControllersKey.themeControllerKey);

    serverController = Get.put(
      ServerController(),
      tag: AllControllersKey.serverControllerKey,
    );

    Get.put(ConfigController(), tag: AllControllersKey.configControllerKey);

    Get.put(TradeController(), tag: AllControllersKey.tradeControllerKey);

    Get.put(VersionController(), tag: AllControllersKey.versionControllerKey);

    routeController = Get.put(
      RouteController(),
      tag: AllControllersKey.routerControllerKey,
    );

    landingIntroController = Get.put(
      LandingIntroController(),
      tag: AllControllersKey.landingIntroControllerKey,
    );

    authController = Get.put(
      AuthController(),
      tag: AllControllersKey.authControllerKey,
    );

    // Get.put(
    //   BookmarkController(),
    //   tag: AllControllersKey.bookmarkControllerKey,
    // );

    Get.put(
      CryptoSearchController(),
      tag: AllControllersKey.cryptoControllerKey,
    );

    Get.put(ProfileController(), tag: AllControllersKey.profileControllerKey);

    Get.put(AuthOController(), tag: AllControllersKey.authOControllerKey);

    Get.put(WalletController(), tag: AllControllersKey.walletControllerKey);

    Get.put(TotpController(), tag: AllControllersKey.totpControllerKey);

    Get.put(
      WithdrawDepositController(),
      tag: AllControllersKey.withDrawDepositControllerKey,
    );

    Get.put(SupportController(), tag: AllControllersKey.supportControllerKey);

    Get.put(
      CryptoCalculatorController(),
      tag: AllControllersKey.cryptoCalculatorControllerKey,
    );

    Get.put(OrderController(), tag: AllControllersKey.ordersControllerKey);

    incomingUrlController = Get.put(
      IncomingUrlController(),
      tag: AllControllersKey.incomingUrlControllerKey,
    );

    // init iran exchange config manager
    IranExchangeConfigManager.init(DefaultIranExchangeConfig());

    Get.put(AssetsController(), tag: AllControllersKey.assetsControllerKey);

    Get.put(
      FastAccessController(),
      tag: AllControllersKey.fastAccessControllerKey,
    );

    // Put AccessController From Api Sentinel
    accessController = Get.put(
      AccessController(),
      tag: AllControllerKeys.accessControllerKey,
    );

    Get.put(
      DashboardController(),
      tag: AllControllersKey.dashboardControllerKey,
    );
  }
}
