// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../../models/route/notification_redirect_helper.dart';
import '../route_helper.dart';
import '/../controllers/handle_destination/url_destination_controller.dart';
import '/../models/route/app_link_redirect_helper.dart';
import '/../models/route/deep_link_redirect_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/redirect_screen.dart';

class RedirectScreenRoute {
  GoRoute createRedirectScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        AppLinkRedirectHelper? appLinkRedirectHelper;
        DeepLinkRedirectHelper? deepLinkRedirectHelper;
        NotificationRedirectHelper? notificationLinkRedirectHelper;

        if (state.uri.queryParameters.containsKey(
          UrlDestinationController.appLinkAddress,
        )) {
          appLinkRedirectHelper = AppLinkRedirectHelper.fromParamsUri(
            state.uri,
          );
        } else if (state.uri.queryParameters.containsKey(
          UrlDestinationController.notificationLinkAddress,
        )) {
          notificationLinkRedirectHelper =
              NotificationRedirectHelper.fromParamsUri(state.uri);
        } else {
          deepLinkRedirectHelper = DeepLinkRedirectHelper.fromUri(state.uri);
        }

        return RedirectScreen(
          deepLinkRedirectHelper: deepLinkRedirectHelper,
          appLinkRedirectHelper: appLinkRedirectHelper,
          notificationLinkRedirectHelper: notificationLinkRedirectHelper,
        );
      },
      tabName: 'redirecting'.tr,
    );

    return GoRoute(
      path: "/${RoutesName.redirect}",
      name: RoutesName.redirect,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }
}
