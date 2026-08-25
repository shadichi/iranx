// Use for response in `save order` API in create_order controller

// Project imports:
import '/../res/common/universal_converter.dart';

class SaveOrderResponse {
  final String redirectUrl;
  final String factorId;

  SaveOrderResponse({required this.factorId, required this.redirectUrl});

  factory SaveOrderResponse.fromJson(Map<String, dynamic> data) {
    String redirectUrl = DynamicConverter.toStringValue(data['redirect_to']);

    return SaveOrderResponse(
      factorId: redirectUrl.split('/').last,
      redirectUrl: redirectUrl,
    );
  }
}
