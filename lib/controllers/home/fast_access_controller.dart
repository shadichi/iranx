// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../res/enum/fast_access_type.dart';
import '../../res/enum/wallet_action_type.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';
import '../authentication/auth_controller.dart';
import '../authorization/autho_controller.dart';
import '../routes/app_navigator.dart';
import '/../models/fast_access.dart';
import '/../models/route/routes_name.dart';

class FastAccessController extends GetxController {
  //all controllers
  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  final RxList<FastAccess> _fastAccessList = <FastAccess>[
    FastAccess(
      icon: Iconsax.arrow_3_linear,
      type: FastAccessType.reports,
      needAuth: true,
      onTap: (context) {
        AppNavigator.go(
          route: "/${RoutesName.profileScreen}/${RoutesName.ordersScreen}",
        );
      },
    ),
    FastAccess(
      icon: Iconsax.money_send_linear,
      type: FastAccessType.withdraw,
      needAuth: true,
      onTap: (context) {
        AppNavigator.goNamed(
          routeName: RoutesName.walletScreen,
          queryParameters: {'action': WalletActionType.withdrawal.name},
        );
      },
    ),
    FastAccess(
      icon: Iconsax.money_recive_linear,
      type: FastAccessType.deposit,
      onTap: (context) {
        AppNavigator.goNamed(
          routeName: RoutesName.walletScreen,
          queryParameters: {'action': WalletActionType.deposit.name},
        );
      },
    ),
    FastAccess(
      icon: Iconsax.finger_scan_linear,
      type: FastAccessType.authorization,
      needAuth: true,
      onTap: (context) {
        AuthOController().navigateToAuthorizationScreen();
      },
      checkEnable: true,
    ),

    FastAccess(
      icon: Iconsax.color_swatch_linear,
      type: FastAccessType.swap,
      needAuth: true,
      onTap: (context) {
        AppNavigator.goNamed(routeName: RoutesName.swapScreen);
      },
    ),
    FastAccess(
      icon: Iconsax.coin_linear,
      type: FastAccessType.tether_gold,
      needAuth: false,
      onTap: (context) {
        AppNavigator.go(route: '/${RoutesName.tetherGold}');
      },
    ),
  ].obs;

  //all getters
  RxList<FastAccess> get fastAccessList => _fastAccessList;

  void updateFastAccessList() {
    //if user is authenticated and authorization is completed, remove authorization from fast access
    _fastAccessList.removeWhere(
      (item) => item.type == FastAccessType.authorization,
    );

    if (!(authController.isAuth &&
        authOController.authorizationCompleted.value)) {
      _fastAccessList.insert(
        3,
        FastAccess(
          icon: Iconsax.finger_scan_linear,
          type: FastAccessType.authorization,
          needAuth: true,
          onTap: (context) {
            AuthOController().navigateToAuthorizationScreen();
          },
        ),
      );
    }
  }
}
