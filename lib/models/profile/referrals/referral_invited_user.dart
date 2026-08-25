// Project imports:
import '/../res/common/universal_converter.dart';

class ReferralInvitedUser {
  final String id;
  final String mobile;
  final String? firstName;
  final String? lastName;
  final DateTime createdAt;
  final num profit;

  ReferralInvitedUser({
    required this.id,
    required this.mobile,
    required this.firstName,
    required this.lastName,
    required this.profit,
    required this.createdAt,
  });

  factory ReferralInvitedUser.fromJson(Map<String, dynamic> json) {
    return ReferralInvitedUser(
      id: DynamicConverter.toStringValue(json['_id']),
      mobile: DynamicConverter.toStringValue(json['mobile']),
      firstName: DynamicConverter.toNullableStringValue(json['first_name']),
      lastName: DynamicConverter.toNullableStringValue(json['last_name']),
      createdAt: DynamicConverter.toDateTimeValue(json["created_at"]),
      profit: DynamicConverter.toNumValue(json['profit']),
    );
  }
}
