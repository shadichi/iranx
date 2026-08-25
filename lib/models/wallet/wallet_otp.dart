// Project imports:
import '/../res/common/universal_converter.dart';

class WalletOtp {
  String trackingId;
  String status;
  String fromWalletAddress;
  String gatewayUrl;
  String paymentId;
  String orderId;

  WalletOtp({
    required this.trackingId,
    required this.status,
    required this.fromWalletAddress,
    required this.gatewayUrl,
    required this.paymentId,
    required this.orderId,
  });

  factory WalletOtp.fromJson(Map<String, dynamic> json) {
    return WalletOtp(
      trackingId: DynamicConverter.toStringValue(json['tracking_id']),
      status: DynamicConverter.toStringValue(json['status']),
      fromWalletAddress: DynamicConverter.toStringValue(
        json['from_wallet_address'],
      ),
      gatewayUrl: DynamicConverter.toStringValue(json['gateway_url']),
      paymentId: DynamicConverter.toStringValue(json['payment_id']),
      orderId: DynamicConverter.toStringValue(json['order_id']),
    );
  }
}
