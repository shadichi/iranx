// Project imports:
import '/../controllers/utils/status_controller.dart';
import '/../models/status.dart';
import '/../models/wallet/deposit_info.dart';
import '/../res/common/universal_converter.dart';

class FactorOrder {
  final String id;
  final num paid;
  final Status status;
  final String? method;
  final String? gateway;
  final String? gatewayName;
  final bool isManual;
  final DepositInfo? depositInfo;
  final num gatewayPayWage;

  FactorOrder({
    required this.id,
    required this.paid,
    required this.status,
    required this.method,
    required this.gateway,
    required this.gatewayName,
    required this.isManual,
    required this.depositInfo,
    required this.gatewayPayWage,
  });

  factory FactorOrder.fromJson(Map<String, dynamic> json) {
    return FactorOrder(
      id: DynamicConverter.toStringValue(json['_id']),
      paid: DynamicConverter.toNumValue(json['paid']),
      status: StatusController().statusFinder(
        DynamicConverter.toNullableStringValue(json['status']),
      ),
      method: DynamicConverter.toNullableStringValue(json['method']),
      gateway: DynamicConverter.toNullableStringValue(json['gateway']),
      gatewayName: DynamicConverter.toNullableStringValue(json['gateway_name']),
      isManual: DynamicConverter.toBoolValue(json['is_manually']),
      gatewayPayWage: DynamicConverter.toNumValue(
        json['gateway_pay_wage_factor_value'],
      ),
      depositInfo: json['deposit_info'] != null
          ? DepositInfo.fromJson(json['deposit_info'])
          : null,
    );
  }
}
