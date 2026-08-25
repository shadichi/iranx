// Project imports:
import 'base_condition.dart';

class WeightCondition extends BaseCondition {
  WeightCondition({
    required super.constant,
    required super.from,
    required super.percent,
    required super.to,
  });

  factory WeightCondition.fromJson(Map<String, dynamic> json) {
    return WeightCondition(
      constant: num.tryParse(json['constant']) ?? 0,
      from: num.tryParse(json['from']) ?? 0,
      percent: num.tryParse(json['percent']) ?? 0,
      to: num.tryParse(json['to']) ?? 0,
    );
  }
}
