// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';

class InvoiceScreenRoute {
  GoRoute createInvoiceScreenRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        String? source = DynamicConverter.toNullableStringValue(
          sourceRoute['source'],
        );

        // Extract the factorId from the path parameters
        String factorId = state.pathParameters['factorId'] ?? '';

        //this is for tether_10
        bool isDiscountCrypto = DynamicConverter.toBoolValue(
          sourceRoute['isDiscountCrypto'],
        );

        return DeferredLoaderHelper.invoiceScreen.invoiceScreen.build(
          builder: (ctor) => ctor(
            source: source,
            factorId: factorId,
            isDiscountCrypto: isDiscountCrypto,
          ),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'invoice'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: '/${RoutesName.invoiceScreen}/:factorId',
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: RouteHelper().authRedirectAddress(),
    );
  }
}
