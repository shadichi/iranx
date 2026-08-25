// Project imports:
import '/../controllers/handle_destination/url_destination_controller.dart';

class AppLinkRedirectHelper {
  final List<String> pathParams;
  final Map<String, String> queryParams;

  AppLinkRedirectHelper({required this.pathParams, required this.queryParams});

  factory AppLinkRedirectHelper.fromUri(Uri uri) {
    // Extract path parameters
    List<String> pathSegments = uri.pathSegments;

    // Extract query parameters
    Map<String, String> queryParams = uri.queryParameters;

    return AppLinkRedirectHelper(
      pathParams: pathSegments,
      queryParams: queryParams,
    );
  }

  /// Create an instance of [AppLinkRedirectHelper] from a [Uri] with a query parameter named `appLinkAddress`
  factory AppLinkRedirectHelper.fromParamsUri(Uri uri) {
    // Extract query parameters
    Map<String, String> queryParams = uri.queryParameters;

    String appLinkAddress =
        uri.queryParameters[UrlDestinationController.appLinkAddress] ?? '';
    List<String> pathSegments = appLinkAddress.split('/');

    return AppLinkRedirectHelper(
      pathParams: pathSegments,
      queryParams: queryParams,
    );
  }
}
