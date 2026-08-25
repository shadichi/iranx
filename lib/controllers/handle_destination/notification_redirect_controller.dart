// Project imports:
import '../../global_configs.dart';
import '../../models/route/notification_redirect_helper.dart';
import '../routes/app_navigator.dart';

class NotificationRedirectController {
  Future<void> manageNotificationAddress(
    NotificationRedirectHelper notificationRedirectHelper,
  ) async {
    final String targetUrl = notificationRedirectHelper.url;

    customLogger.info(
      'IRANEXCHANGE UNIVERSAL REDIRECTION -> NotificationRedirectController: manageNotificationAddress called with targetUrl: $targetUrl.',
    );

    AppNavigator.go(route: targetUrl);
  }
}
