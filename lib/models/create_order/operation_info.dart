//use this model class for `OperationInfo` api in create_order contoller

// Project imports:
import '../../res/common/universal_converter.dart';

class OperationInfo {
  final num? withdrawFee;
  final num? withdrawPercent;
  final num? lastPrice;

  OperationInfo({
    required this.withdrawFee,
    required this.withdrawPercent,
    required this.lastPrice,
  });

  factory OperationInfo.fromJson(Map<String, dynamic> json) {
    return OperationInfo(
      withdrawFee: DynamicConverter.toNumValue(json['withdraw_percent']),
      withdrawPercent: DynamicConverter.toNumValue(json['withdraw_percent']),
      lastPrice: DynamicConverter.toNumValue(json['last_price']),
    );
  }
}
