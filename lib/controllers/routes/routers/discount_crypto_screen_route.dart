// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/universal_converter.dart';
import '/../screens/deferred_loading_screen.dart';
import 'invoice_screen_route.dart';

class DiscountCryptoScreenRoute {
  GoRoute createDiscountCryptoRouter() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        Map<String, dynamic> sourceRoute =
            state.extra as Map<String, dynamic>? ?? {};

        String? symbol = DynamicConverter.toNullableStringValue(
          state.pathParameters['symbol'],
        );

        String? source = DynamicConverter.toNullableStringValue(
          sourceRoute['source'],
        );

        final bool? didPaymentFailed = DynamicConverter.toNullableBoolValue(
          sourceRoute['didPaymentFailed'],
        );

        return DeferredLoaderHelper.otherScreen.cryptoDiscountScreen.build(
          builder: (ctor) => ctor(
            symbol: symbol,
            source: source,
            didPaymentFailed: didPaymentFailed,
          ),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'discount_crypto'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.discountCryptoScreen}/:symbol',
      name: RoutesName.discountCryptoScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      routes: [InvoiceScreenRoute().createInvoiceScreenRoute()],
    );
  }
}
