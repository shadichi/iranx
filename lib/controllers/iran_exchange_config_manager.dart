// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../res/key/all_controllers_key.dart';
import 'authentication/auth_controller.dart';
import 'routes/route_controller.dart';
import 'routes/router_config.dart';
import 'server_controller.dart';
import 'version_controller.dart';

class IranExchangeConfigManager {
  static BaseIranExchangeConfig? _config;

  static void init(BaseIranExchangeConfig config) async {
    AuthController authController = Get.find(
      tag: AllControllersKey.authControllerKey,
    );

    ServerController serverController = Get.find(
      tag: AllControllersKey.serverControllerKey,
    );

    VersionController versionController = Get.find(
      tag: AllControllersKey.versionControllerKey,
    );

    // Validate the entire config
    config.validate();

    // initial required config
    _config = config;

    // Get servers
    await serverController.getServer();

    await versionController.initConfig();

    //try auto login here
    await authController.tryAutoLogin();
  }

  static BaseIranExchangeConfig get config {
    //create default config for stand alone app
    if (_config == null) {
      throw ('IranExchangeConfig is not initialized, call IranExchangeConfigManager.init() first');
    }

    return _config!;
  }

  static bool get isInitialized => _config != null;
}

abstract class BaseConfig {
  void validate() {}

  Map<String, dynamic> toMap() => {};
}

abstract class BaseIranExchangeConfig extends BaseConfig {
  bool get isSuperApp;

  DefaultRouterConfig get routerConfig;

  AuthConfig get authConfig;

  ThemeConfig get themeConfig;

  NavigationConfig get navigationConfig;

  // DefaultIncomingUrlConfig get incomingUrlConfig;

  @override
  void validate() {
    themeConfig.validate();
    navigationConfig.validate();
  }
}

class IranExchangeConfig extends BaseIranExchangeConfig {
  @override
  bool isSuperApp;

  @override
  DefaultRouterConfig routerConfig;

  @override
  AuthConfig authConfig;

  @override
  ThemeConfig themeConfig;

  @override
  NavigationConfig navigationConfig;

  IranExchangeConfig({
    required this.isSuperApp,
    required this.routerConfig,
    required this.authConfig,
    required this.themeConfig,
    required this.navigationConfig,
  });
}

class DefaultIranExchangeConfig extends BaseIranExchangeConfig {
  @override
  DefaultRouterConfig get routerConfig => DefaultRouterConfig(
    router: Get.find<RouteController>(
      tag: AllControllersKey.routerControllerKey,
    ).routeConfig,
  );

  @override
  bool get isSuperApp => false;

  @override
  ThemeConfig get themeConfig => DefaultThemeConfig();

  @override
  AuthConfig get authConfig => DefaultAuthConfig();

  @override
  NavigationConfig get navigationConfig => DefaultNavigationConfig();

  @override
  Map<String, dynamic> toMap() => {};
}
