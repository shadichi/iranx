// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../models/route/deep_link_redirect_helper.dart';
import '../../models/route/notification_redirect_helper.dart';
import '../authentication/auth_controller.dart';
import '../crypto/trade_controller.dart';
import '../routes/app_navigator.dart';
import '../routes/route_controller.dart';
import '/../models/route/app_link_redirect_helper.dart';
import '/../res/key/all_controllers_key.dart';
import 'app_link_redirect_controller.dart';
import 'deep_link_redirect_controller.dart';

class RedirectController {
  RouteController routeController = Get.find(
    tag: AllControllersKey.routerControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  void redirect({
    DeepLinkRedirectHelper? deepLinkRedirectHelper,
    AppLinkRedirectHelper? appLinkRedirectHelper,
    NotificationRedirectHelper? notificationLinkRedirectHelper,
  }) {
    if (deepLinkRedirectHelper != null) {
      DeepLinkRedirectController().manageDeepLinkAddress(
        deepLinkRedirectHelper,
      );
    }

    if (appLinkRedirectHelper != null) {
      AppLinkRedirectController().manageAppLinkAddress(appLinkRedirectHelper);
    }

    if (notificationLinkRedirectHelper != null) {
      navigateToTargetNotificationAddress(notificationLinkRedirectHelper.url);
    }
  }

  void navigateToTargetNotificationAddress(String address) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppNavigator.go(route: address);
    });
  }
}
