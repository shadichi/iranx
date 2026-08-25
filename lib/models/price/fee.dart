// Project imports:
import 'fee_condition.dart';

class Fee {
  final String id;
  final String type;
  final String label;
  final num? fixValue;
  final num? percentValue;
  final List<FeeCondition>? conditions;

  Fee({
    required this.id,
    required this.type,
    required this.label,
    required this.fixValue,
    required this.percentValue,
    required this.conditions,
  });

  factory Fee.fromJson(Map<String, dynamic> json) => Fee(
    id: json["id"],
    type: json["type"],
    label: json["label"],
    fixValue: json["fix_value"],
    percentValue: json["percent_value"],
    conditions: json["conditions"] == null
        ? null
        : List<FeeCondition>.from(
            json["conditions"].map((x) => FeeCondition.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "label": label,
    "fix_value": fixValue,
    "percent_value": percentValue,
    "conditions": List<dynamic>.from(conditions!.map((x) => x.toJson())),
  };
}
