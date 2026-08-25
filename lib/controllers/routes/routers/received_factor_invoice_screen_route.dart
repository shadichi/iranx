// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class ReceivedFactorInvoiceScreenRoute {
  GoRoute createFactorInvoiceScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        String? source = sourceRoute['source'] as String?;

        String factorId = state.pathParameters['factorId'] ?? "";

        return DeferredLoaderHelper.invoiceScreen.receivedFactorInvoiceScreen
            .build(
              builder: (ctor) => ctor(source: source, factorId: factorId),
              loading: DeferredLoadingScreen(source: source),
            );
      },
      tabName: 'invoice'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: '/${RoutesName.factorInvoiceScreen}/:factorId',
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(),
    );
  }
}
