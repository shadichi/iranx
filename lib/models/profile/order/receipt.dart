// Project imports:
import '../../../res/common/universal_converter.dart';

//use this model for depositInfo model
class Receipt {
  final String payId;
  final bool? isVerified;
  final String? description;
  final num amount;

  Receipt({
    required this.payId,
    required this.isVerified,
    required this.description,
    required this.amount,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      payId: DynamicConverter.toStringValue(json['pay_id']),
      isVerified: DynamicConverter.toNullableBoolValue(json['is_verified']),
      description: DynamicConverter.toNullableStringValue(json['description']),
      amount: DynamicConverter.toNumValue(json['amount']),
    );
  }
}
