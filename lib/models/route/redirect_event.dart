// Project imports:
import 'app_link_redirect_helper.dart';
import 'deep_link_redirect_helper.dart';
import 'notification_redirect_helper.dart';

class RedirectEvent {
  final String type;
  final Uri uri;

  // Optionally store helper objects for convenience
  final DeepLinkRedirectHelper? deepLinkHelper;
  final AppLinkRedirectHelper? appLinkHelper;
  final NotificationRedirectHelper? notificationHelper;

  RedirectEvent({
    required this.type,
    required this.uri,
    this.deepLinkHelper,
    this.appLinkHelper,
    this.notificationHelper,
  });
}
