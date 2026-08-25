// Project imports:
import '../../res/common/universal_converter.dart';

class FeeCondition {
  final num from;
  final num to;
  final num percentValue;
  final num fixValue;

  FeeCondition({
    required this.from,
    required this.to,
    required this.percentValue,
    required this.fixValue,
  });

  factory FeeCondition.fromJson(Map<String, dynamic> json) => FeeCondition(
    from: DynamicConverter.toNumValue(json["from"]),
    to: DynamicConverter.toNumValue(json["to"]),
    percentValue: DynamicConverter.toNumValue(json["percent_value"]),
    fixValue: DynamicConverter.toNumValue(json["fix_value"]),
  );

  Map<String, dynamic> toJson() => {
    "from": from,
    "to": to,
    "percent_value": percentValue,
    "fix_value": fixValue,
  };
}
