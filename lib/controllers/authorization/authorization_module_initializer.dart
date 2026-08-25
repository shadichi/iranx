// Package imports:
import 'package:authorization_cas/authorization_cas.dart' as cas;
import 'package:authorization_kyc/authorization_kyc.dart' as kyc;
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/app_version_item.dart';
import '../authentication/auth_controller.dart';
import '../iran_exchange_config_manager.dart';
import '../routes/route_controller.dart';
import '../server_controller.dart';
import '../theme_controller.dart';

// Create specific configurations using abstract implementations
class AuthorizationModuleInitializer {
  static Future<void> initialize({String? source}) async {
    ServerController serverController = Get.find(
      tag: AllControllersKey.serverControllerKey,
    );

    RouteController routeController = Get.find(
      tag: AllControllersKey.routerControllerKey,
    );

    AuthController authController = Get.find(
      tag: AllControllersKey.authControllerKey,
    );

    ThemeController themeController = Get.find(
      tag: AllControllersKey.themeControllerKey,
    );

    kyc.DefaultAuthConfig authConfig = kyc.DefaultAuthConfig(
      captchaDomain: authController.captchaDomain,
      captchaSiteKey: serverController.server.arCaptchaSiteKey,
    );

    kyc.DefaultNetworkConfig networkConfig = kyc.DefaultNetworkConfig(
      baseUrl: serverController.server.baseUrl,
      casBaseUrl: serverController.server.serverAddressCas,
    );

    kyc.DefaultRouterConfig routerConfig = kyc.DefaultRouterConfig(
      source: source,
      router: IranExchangeConfigManager.config.isSuperApp
          ? IranExchangeConfigManager.config.routerConfig.router
          : routeController.routeConfig,
      logOutFunction: authController.logout,
      isStandaloneApp: !IranExchangeConfigManager.config.isSuperApp,
    );

    kyc.DefaultUIConfig uiConfig = kyc.DefaultUIConfig(
      switchTheme: themeController.switchTheme,
      appVersionWidget: AppVersionItem(),
    );

    kyc.ModuleConfig moduleConfig = kyc.ModuleConfig(
      appName: kyc.AppName.iranexchange,
      routerConfig: routerConfig,
      authConfig: authConfig,
      networkConfig: networkConfig,
      uiConfig: uiConfig,
      deviceInfoConfig: kyc.DefaultDeviceInfoConfig(
        deviceName: '',
        deviceUniqueId: '',
      ),
    );

    kyc.ModuleConfigManager.initConfig(moduleConfig);
  }

  static void initBinding() async {
    customLogger.info('[AuthorizationModuleInitializer] initBinding called');
    kyc.ModuleConfigManager.initBinding();

    cas.CasBindings.register();
    kyc.KycBindings.register();

    customLogger.info('[AuthorizationModuleInitializer] initBinding completed');
  }
}
