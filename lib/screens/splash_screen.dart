// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

// Project imports:
import '../controllers/authorization/authorization_module_initializer.dart';
import '../controllers/iran_exchange_config_manager.dart';
import '../controllers/server_controller.dart';
import '../controllers/session_expired_handler.dart';
import '../controllers/utils/size_controller.dart';
import '../controllers/version_controller.dart';
import '../res/assets.dart';
import '../res/common/color_scheme.dart';
import '../res/enum/all_config_types.dart';
import '../widgets/common/custom_scaffold.dart';
import '../widgets/common/mini_custom_error_widget.dart';
import '../widgets/common/spin_kit_three_bounce.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/routes/route_controller.dart';
import '/../res/key/all_controllers_key.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  RouteController routeController = Get.find(
    tag: AllControllersKey.routerControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  VersionController versionController = Get.find(
    tag: AllControllersKey.versionControllerKey,
  );

  ConfigTypes? configType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Initialize authorization module
      await AuthorizationModuleInitializer.initialize();

      await initApiService();

      // Fetch config and auth condition
      await fetchConfigAndAuthCondition();
    });
  }

  Future<void> initApiService() async {
    // Init ApiService
    await ApiService.init(
      baseUrl: Get.find<ServerController>(
        tag: AllControllersKey.serverControllerKey,
      ).server.baseUrl,
      needToShowLog: false,
      needToLogRequests: true,
      unauthorizedStatusCode: 401,
      onUnauthorizedCallBack: handleSessionExpired,
    );
  }

  Future<void> fetchConfigAndAuthCondition() async {
    // Reset config
    setState(() => configType = null);

    configType = await versionController.getConfig();

    if (configType != ConfigTypes.error) await checkAuth();

    // Update the ui for showing error
    setState(() {});
  }

  Future<void> checkAuth() async {
    await authController.tryAutoLogin();

    //set start app to false for continue to home page
    routeController.setIsStartApp(false);
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);
    double height = SizeController().getHeightOfScreen(context);

    bool isSuperApp = IranExchangeConfigManager.config.isSuperApp;

    return CustomScaffold(
      needNoAppBar: true,
      isSafeAreaBottom: false,
      bottomSheetBackgroundColor: theme.colorScheme.surface,
      bottomSheet: isSuperApp
          ? null
          : Column(
              mainAxisSize: .min,
              children: [
                if (configType == ConfigTypes.error) ...[
                  MiniCustomErrorWidget(
                    iconSize: 18,
                    text: 'error_while_fetching_data'.tr,
                    onRetry: fetchConfigAndAuthCondition,
                  ),
                ] else ...[
                  SpinKitThreeBounce(size: 18, color: lightColorScheme.primary),
                ],
              ],
            ),
      bodyBuilder: (_) {
        return SizedBox(
          width: width,
          height: height,
          child: Center(
            child: isSuperApp
                ? SpinKitThreeBounce(size: 24, color: lightColorScheme.primary)
                : Lottie.asset(
                    Assets.of(context).animations.irx_splash_json,
                    height: 250,
                    repeat: true,
                  ),
          ),
        );
      },
    );
  }
}
