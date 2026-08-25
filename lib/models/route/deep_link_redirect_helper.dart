// Project imports:
import '../../res/common/universal_converter.dart';
import '../../res/enum/purchases_source.dart';
import '/../res/enum/payment_status.dart';

class DeepLinkRedirectHelper {
  final String? orderId;
  final String? factorId;
  final PaymentStatus status;
  final String? targetDestination;
  // this should be nullable due to make redirection to dashboard possible when the source is not provided
  final PurchaseSources? source;
  //product related
  final String? productSymbol;

  //* productSlug is used when buying Discount Coin only
  final String? productSlug;

  DeepLinkRedirectHelper({
    required this.orderId,
    required this.factorId,
    required this.status,
    required this.targetDestination,
    required this.source,
    required this.productSymbol,
    required this.productSlug,
  });

  // factory for converting uri to RedirectHelper when all items are query parameters (for webApp redirect url)
  factory DeepLinkRedirectHelper.fromUri(Uri uri) {
    final orderId = DynamicConverter.toNullableStringValue(
      uri.queryParameters['orderId'],
    );
    final factorId = DynamicConverter.toNullableStringValue(
      uri.queryParameters['factorId'],
    );
    final status =
        DynamicConverter.toNullableStringValue(uri.queryParameters['status']) ==
            'success'
        ? PaymentStatus.success
        : PaymentStatus.fail;
    final targetDestination = DynamicConverter.toNullableStringValue(
      uri.queryParameters['targetUrl'],
    );

    final source = stringToPurchaseSource(uri.queryParameters['source']);

    final productSymbol = DynamicConverter.toNullableStringValue(
      uri.queryParameters['productSymbol'],
    );

    final productSlug = DynamicConverter.toNullableStringValue(
      uri.queryParameters['productSlug'],
    );

    return DeepLinkRedirectHelper(
      orderId: orderId,
      factorId: factorId,
      status: status,
      targetDestination: targetDestination,
      source: source,
      productSymbol: productSymbol,
      productSlug: productSlug,
    );
  }

  // factory for converting uri to RedirectHelper when factor and order ids and status are path params and other are query parameters (for deepLink redirect url)
  factory DeepLinkRedirectHelper.fromParamsUri(Uri uri) {
    final receivedUrl = uri.toString();

    final orderId = DynamicConverter.toNullableStringValue(
      receivedUrl.split('/')[7],
    );
    final factorId = DynamicConverter.toNullableStringValue(
      receivedUrl.split('/')[6],
    );
    PaymentStatus? status = receivedUrl.contains('/success/')
        ? PaymentStatus.success
        : receivedUrl.contains('/fail/')
        ? PaymentStatus.fail
        : PaymentStatus.unknown;
    final targetDestination = DynamicConverter.toNullableStringValue(
      uri.queryParameters['targetUrl'],
    );

    final source = stringToPurchaseSource(uri.queryParameters['source']);

    final productSymbol = DynamicConverter.toNullableStringValue(
      uri.queryParameters['productSymbol'],
    );

    final productSlug = DynamicConverter.toNullableStringValue(
      uri.queryParameters['productSlug'],
    );

    return DeepLinkRedirectHelper(
      orderId: orderId,
      factorId: factorId,
      status: status,
      targetDestination: targetDestination,
      source: source,
      productSymbol: productSymbol,
      productSlug: productSlug,
    );
  }
}
