// Project imports:
import '../controllers/utils/status_controller.dart';
import '../res/common/universal_converter.dart';
import 'status.dart';

class ReceivedFactor {
  final String id;
  final num displayId;
  final String module;
  final String price;
  final num currencyRial;
  final String total;
  final String? description;
  final Status status;
  final DateTime expireDate;
  final num gatewayPaymentWage;

  ReceivedFactor({
    required this.id,
    required this.displayId,
    required this.module,
    required this.price,
    required this.currencyRial,
    required this.total,
    this.description,
    required this.status,
    required this.expireDate,
    required this.gatewayPaymentWage,
  });

  factory ReceivedFactor.fromJson(Map<String, dynamic> json) {
    return ReceivedFactor(
      id: DynamicConverter.toStringValue(json['_id']),
      displayId: DynamicConverter.toNumValue(json['display_id']),
      module: DynamicConverter.toStringValue(json['module']),
      price: DynamicConverter.toStringValue(json['price'] ?? '-'),
      currencyRial: DynamicConverter.toNumValue(json['currency_rial']),
      total: DynamicConverter.toStringValue(json['total']),
      description: DynamicConverter.toNullableStringValue(json['description']),
      status: StatusController().statusFinder(
        DynamicConverter.toNullableStringValue(json['status']),
      ),
      expireDate: DynamicConverter.toDateTimeValue(json['expire_date']),
      gatewayPaymentWage: DynamicConverter.toNumValue(
        json["gateway_pay_wage_factor_value"],
      ),
    );
  }
}
