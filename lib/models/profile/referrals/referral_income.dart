// Project imports:
import '../../status.dart';
import '/../controllers/utils/status_controller.dart';
import '/../res/common/universal_converter.dart';

class ReferralIncome {
  final String id;
  final String moduleSlug;
  final bool isPayable;
  final Status status;
  final num amount;
  final DateTime createdAt;

  ReferralIncome({
    required this.id,
    required this.moduleSlug,
    required this.isPayable,
    required this.status,
    required this.amount,
    required this.createdAt,
  });

  factory ReferralIncome.fromJson(Map<String, dynamic> json) {
    return ReferralIncome(
      id: DynamicConverter.toStringValue(json["_id"]),
      moduleSlug: DynamicConverter.toStringValue(json["module"]),
      status: StatusController().statusFinder(
        DynamicConverter.toNullableStringValue(json['status']),
      ),
      amount: DynamicConverter.toNumValue(json["amount"]),
      createdAt: DateTime.parse(json["created_at"]),
      isPayable: DynamicConverter.toBoolValue(json["is_payable"]),
    );
  }
}
