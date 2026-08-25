// Project imports:
import '../../res/common/universal_converter.dart';
import '../price/fee_condition.dart';

class CryptoWithDrawalFeeDetail {
  final String feeId;
  final String label;
  final String type;
  final List<FeeCondition> conditions;

  CryptoWithDrawalFeeDetail({
    required this.feeId,
    required this.label,
    required this.type,
    required this.conditions,
  });

  //from json
  factory CryptoWithDrawalFeeDetail.fromJson(Map<String, dynamic> json) {
    return CryptoWithDrawalFeeDetail(
      feeId: DynamicConverter.toStringValue(json['fee_id']),
      label: DynamicConverter.toStringValue(json['label']),
      type: DynamicConverter.toStringValue(json['type']),
      conditions: List<FeeCondition>.from(
        json["conditions"].map((x) => FeeCondition.fromJson(x)),
      ),
    );
  }
}
