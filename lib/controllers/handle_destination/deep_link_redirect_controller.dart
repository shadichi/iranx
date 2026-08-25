// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '../../models/route/deep_link_redirect_helper.dart';
import '../../models/route/routes_name.dart';
import '../../res/enum/payment_status.dart';
import '../../res/enum/purchases_source.dart';
import '../crypto/discount_crypto_controller.dart';
import '../routes/app_navigator.dart';

class DeepLinkRedirectController {
  void manageDeepLinkAddress(DeepLinkRedirectHelper deepLinkRedirectHelper) {
    customLogger.info(
      'UNIVERSAL REDIRECTION -> DeepLinkRedirectController: manageDeepLinkAddress called ${deepLinkRedirectHelper.source?.name}',
    );

    // first navigate to home, then decide on the final destination
    AppNavigator.goToDefaultRoute();

    switch (deepLinkRedirectHelper.source) {
      case PurchaseSources.order:
        {
          //in case of succeed payment, navigate to order details
          if (deepLinkRedirectHelper.status == PaymentStatus.success &&
              deepLinkRedirectHelper.orderId != null &&
              deepLinkRedirectHelper.orderId != '0') {
            _navigateToOrderDetailsScreen(deepLinkRedirectHelper.orderId!);
          } else {
            //otherwise navigate back to the previous screen (Trade With symbol)
            _navigateBackFromInvoices(deepLinkRedirectHelper);
          }
          break;
        }
      case PurchaseSources.walletCharge:
        {
          _navigateToChargeWalletPaymentStatusScreen(deepLinkRedirectHelper);
          break;
        }
      default:
        _navigateToChargeWalletPaymentStatusScreen(deepLinkRedirectHelper);
    }
  }

  void _navigateToOrderDetailsScreen(String orderId) {
    //navigate to order details screen with the extracted orderId after the view is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppNavigator.goNamed(
        routeName: RoutesName.orderDetailsScreen,
        pathParameters: {'orderId': orderId},
      );
    });
  }

  void _navigateBackFromInvoices(
    DeepLinkRedirectHelper deepLinkRedirectHelper,
  ) {
    // if no symbol provided return immediately
    if (deepLinkRedirectHelper.productSymbol == null) {
      AppNavigator.goToDefaultRoute();
      return;
    }

    // if product slug was provided and its e.g tether10, its a discount coin redirection event
    if (deepLinkRedirectHelper.productSlug != null &&
        deepLinkRedirectHelper.productSlug ==
            DiscountCryptoController.defaultDiscountSlug) {
      AppNavigator.goNamed(
        routeName: RoutesName.discountCryptoScreen,
        pathParameters: {
          'symbol':
              deepLinkRedirectHelper.productSlug ??
              DiscountCryptoController.defaultDiscountSlug,
        },
        extra: {'didPaymentFailed': true},
      );
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppNavigator.goNamed(
        routeName: RoutesName.tradeSymbol,
        pathParameters: {'symbol': deepLinkRedirectHelper.productSymbol ?? ''},
        extra: {'didPaymentFailed': true},
      );
    });
  }

  void _navigateToChargeWalletPaymentStatusScreen(
    DeepLinkRedirectHelper deepLinkRedirectHelper,
  ) {
    //navigate to charge wallet payment status screen with the extracted factorId after the view is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppNavigator.goNamed(
        routeName: RoutesName.chargeWalletPaymentStatusScreen,
        pathParameters: {'factorId': deepLinkRedirectHelper.factorId ?? ''},
        extra: {
          'targetDestination': deepLinkRedirectHelper.targetDestination ?? '',
        },
      );
    });
  }
}
