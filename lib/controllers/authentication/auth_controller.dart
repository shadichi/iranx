// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:authorization_cas/authorization_cas.dart' as cas;
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../../global_configs.dart';
import '../../res/env/irx_env_helper.dart';
import '../../res/env/irx_env_key.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/snack_bars.dart';
import '../authorization/autho_controller.dart';
import '../authorization/authorization_module_initializer.dart';
import '../crypto/crypto_calculator_controller.dart';
import '../iran_exchange_config_manager.dart';
import '../landing_intro_controller.dart';
import '../profile/profile_controller.dart';
import '../profile/support_controller.dart';
import '../routes/app_navigator.dart';
import '/../models/profile/order/order.dart';
import '/../models/status.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/enum/status_types.dart';
import '/../res/key/all_storages_key.dart';

class AuthController extends GetxController {
  String captchaDomain = IrxEnvHelper.get(IrxEnvKey.arCaptchaUrl) ?? '';

  cas.CasAuthController casAuthController = Get.put(
    cas.CasAuthController(),
    tag: cas.AllControllerKeys.casAuthControllerKey,
  );

  cas.User get user => casAuthController.user;

  String? get mobileNumber => casAuthController.mobileNumber;

  bool get isAuth => casAuthController.isAuth;

  RxBool get isLoggedIn => casAuthController.isLoggedIn;

  String? get token => casAuthController.token;

  String? get casToken => casAuthController.casToken;

  Future<void> initSeenOnBoarding() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Fill seen intro from local storage
    Get.find<LandingIntroController>(
      tag: AllControllersKey.landingIntroControllerKey,
    ).isSeenIntro = prefs.getBool(AllStoragesKey.seenIntroKey) ?? false;
  }

  Future<bool> tryAutoLogin() async {
    //get seen onBoarding status
    await initSeenOnBoarding();

    return casAuthController.tryAutoLogin();
  }

  Future<void> logout() async {
    customLogger.debug('IRX LOGOUT -> called');
    // Logout from super app as well!
    bool isSuccess = IranExchangeConfigManager.config.isSuperApp
        ? await IranExchangeConfigManager
              .config
              .authConfig
              .logoutFromSuperApp!()
        : await casAuthController.logout();

    if (isSuccess) {
      Get.find<AuthOController>(
        tag: AllControllersKey.authOControllerKey,
      ).resetAuthOStatus();

      // Reset number of unread tickets
      Get.find<SupportController>(
        tag: AllControllersKey.supportControllerKey,
      ).resetUnreadMessageCount();

      // Clear user identity info
      Get.find<ProfileController>(
        tag: AllControllersKey.profileControllerKey,
      ).resetIdentityInfo();

      // Clear custodial data
      // Update network and max/min crypto to default
      Get.find<CryptoCalculatorController>(
          tag: AllControllersKey.cryptoCalculatorControllerKey,
        )
        ..setHasCustodial(false)
        ..custodialChecker();

      if (casAuthController.isUserLoggedOutAutomatically.value) {
        customLogger.debug('IRX LOGOUT -> user logged out automatically');
      } else {
        customLogger.debug('IRX LOGOUT -> navigating to home screen');
        // Navigate to home screen
        AppNavigator.goToDefaultRoute();
      }
    } else {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: casAuthController.apiMessage,
      );
    }
  }

  /// Displays a modal prompting the user to update their information based on the order status.
  ///
  /// This function first checks if `order` is null and exits early if so. It then retrieves
  /// the current active status of the order. If the order is either `in_progress` or
  /// `waiting_to_pay_complete`, it triggers the `openModalUserInformation` method from
  /// `authController` to display a modal that requires the user to provide or update their
  /// information. The user cannot skip this modal (`userCanSkipModal: false`).
  void showModalUpdateInformation({
    Order? order,
    required BuildContext context,
  }) {
    if (order == null) return;

    Status orderStatus = order.statuses[order.activeStatusIndex.toInt()];

    if (orderStatus.status.name == StatusFlags.in_progress.name ||
        orderStatus.status.name == StatusFlags.waiting_to_pay_complete.name) {
      casAuthController.openModalUserInformation(
        params: cas.UserInfoModalParams(
          context: context,
          userCanSkipModal: false,
        ),
      );
    }
  }

  //function to navigate to main auth screen
  /// get final route before login as nullable string
  /// get function to do after close the getX login possible routes
  Future<void> navigateToAuthScreen({
    BuildContext? context,
    Function(Object?)? actionOnCloseLogin,
  }) async {
    if (isAuth) return;

    // Initial module
    await AuthorizationModuleInitializer.initialize();

    AppNavigator.push(
      id: cas.RoutesName.loginScreen,
      page: const cas.LoginScreen(),
      withTransition: true,
    ).then((value) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Fetch user detail from AuthOStatus
        await casAuthController.fetchUserDetails();

        if (context != null && context.mounted) {
          // If user is fresh show information modal
          casAuthController.openModalUserInformation(
            params: cas.UserInfoModalParams(
              context: context,
              // After login user can always skip modal
              userCanSkipModal: true,
            ),
          );
        }
      });

      if (actionOnCloseLogin != null) actionOnCloseLogin(value);
    });
  }
}
