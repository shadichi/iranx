// Project imports:
import '../../res/common/universal_converter.dart';

class PaymentWage {
  final bool wageActive;
  final String wageType;
  final num wageValue;
  final num wageMaxValue;

  PaymentWage({
    required this.wageActive,
    required this.wageType,
    required this.wageValue,
    required this.wageMaxValue,
  });

  factory PaymentWage.fromJson(Map<String, dynamic> json) => PaymentWage(
    wageActive: DynamicConverter.toBoolValue(json['wage_active']),
    wageType: DynamicConverter.toStringValue(json['wage_type']),
    wageValue: DynamicConverter.toNumValue(json['wage_value']),
    wageMaxValue: DynamicConverter.toNumValue(json['wage_max_value']),
  );

  Map<String, dynamic> toJson() => {
    'wage_active': wageActive,
    'wage_type': wageType,
    'wage_value': wageValue,
    'wage_max_value': wageMaxValue,
  };
}
