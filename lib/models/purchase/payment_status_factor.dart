// Project imports:
import '../status.dart';
import '/../controllers/utils/status_controller.dart';
import '/../res/common/universal_converter.dart';

//Use for api `getWalletChargePaymentStatus` in wallet controller
class WalletChargePaymentStatus {
  final Status status;
  final num displayId;

  WalletChargePaymentStatus({required this.status, required this.displayId});

  factory WalletChargePaymentStatus.fromJson(Map<String, dynamic> json) {
    return WalletChargePaymentStatus(
      status: StatusController().statusFinder(
        DynamicConverter.toStringValue(json['status']),
      ),
      displayId: DynamicConverter.toNumValue(json['display_id']),
    );
  }
}
