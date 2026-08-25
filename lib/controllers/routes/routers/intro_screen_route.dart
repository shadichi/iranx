// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../iran_exchange_config_manager.dart';
import '../../landing_intro_controller.dart';
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/key/all_controllers_key.dart';
import '/../screens/deferred_loading_screen.dart';

class IntroScreenRoute {
  GoRoute createIntroScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        return DeferredLoaderHelper.otherScreen.introScreen.build(
          builder: (ctor) => ctor(),
          loading: const DeferredLoadingScreen(),
        );
      },
      tabName: 'intro'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.introScreen}',
      name: RoutesName.introScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: (context, state) {
        LandingIntroController landingIntroController = Get.find(
          tag: AllControllersKey.landingIntroControllerKey,
        );
        //navigate to home screen if intro is already seen
        if (landingIntroController.isSeenIntro ||
            IranExchangeConfigManager.config.isSuperApp) {
          return '/${RoutesName.homeScreen}';
        }
        //otherwise navigate to intro screen
        return null;
      },
    );
  }
}
