// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class FaqScreenRoute {
  GoRoute createFaqScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        final String? source = DynamicConverter.toNullableStringValue(
          sourceRoute['source'],
        );

        return DeferredLoaderHelper.otherScreen.faqScreen.build(
          builder: (ctor) => ctor(source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'faq'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.faqScreen}',
      name: RoutesName.faqScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }
}
