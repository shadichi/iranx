// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../models/route/redirect_event.dart';
import '../../res/enum/incoming_link_type.dart';
import '../routes/route_controller.dart';
import '/../res/key/all_controllers_key.dart';
import 'app_link_redirect_controller.dart';
import 'deep_link_redirect_controller.dart';
import 'incoming_url_controller.dart';
import 'notification_redirect_controller.dart';

class UrlDestinationController extends GetxController {
  RouteController routeController = Get.find(
    tag: AllControllersKey.routerControllerKey,
  );

  static const notificationLinkAddress = 'notificationLinkAddress';
  static const appLinkAddress = 'appLinkAddress';

  bool isIranExchangeDomain(String url) => IncomingUrlController
      .iranExchangeAppLinksDomains
      .any((domain) => url.contains(domain));

  //handle incoming deep links from external browser payments
  Future<void> handleDestination(RedirectEvent? redirectEvent) async {
    if (redirectEvent == null) return;

    await Future.delayed(const Duration(milliseconds: 300));

    switch (convertStringToIncomingLinkType(redirectEvent.type)) {
      case IncomingLinkType.appLink:
        _handleAppLinks(redirectEvent);
        break;
      case IncomingLinkType.deepLink:
        _handleDeepLinks(redirectEvent);
        break;
      case IncomingLinkType.notification:
        _handleNotification(redirectEvent);
        break;
    }
  }

  void _handleDeepLinks(RedirectEvent redirectEvent) {
    if (redirectEvent.deepLinkHelper == null) {
      customLogger.error(
        'IRANEXCHANGE UNIVERSAL REDIRECTION -> DeepLinkRedirectHelper is null',
      );
      return;
    }

    DeepLinkRedirectController().manageDeepLinkAddress(
      redirectEvent.deepLinkHelper!,
    );
  }

  void _handleAppLinks(RedirectEvent redirectEvent) {
    if (redirectEvent.appLinkHelper == null) {
      customLogger.error(
        'IRANEXCHANGE UNIVERSAL REDIRECTION -> AppLinkRedirectHelper is null',
      );
      return;
    }

    if (isIranExchangeDomain(redirectEvent.uri.toString())) {
      // navigate to redirect screen with queryParameters
      AppLinkRedirectController().manageAppLinkAddress(
        redirectEvent.appLinkHelper!,
      );
    }
  }

  void _handleNotification(RedirectEvent redirectEvent) {
    if (redirectEvent.notificationHelper == null) {
      customLogger.error(
        'IRANEXCHANGE UNIVERSAL REDIRECTION -> NotificationRedirectHelper is null',
      );
      return;
    }

    NotificationRedirectController().manageNotificationAddress(
      redirectEvent.notificationHelper!,
    );
  }
}
