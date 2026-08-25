// Project imports:
import '/../res/common/universal_converter.dart';

class MonthlyReferral {
  final num year;
  final num month;
  final num invitedCount;

  MonthlyReferral({
    required this.year,
    required this.month,
    required this.invitedCount,
  });

  factory MonthlyReferral.fromJson(Map<String, dynamic> json) {
    return MonthlyReferral(
      year: DynamicConverter.toNumValue(json['year']),
      month: DynamicConverter.toNumValue(json['month']),
      invitedCount: DynamicConverter.toNumValue(json['invited_count']),
    );
  }
}
