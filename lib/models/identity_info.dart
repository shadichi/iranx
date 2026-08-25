// Project imports:
import '../res/common/universal_converter.dart';

class IdentityInfo {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String mobile;
  final String? profileImageUrl;
  final String? referralCode;

  IdentityInfo({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobile,
    required this.profileImageUrl,
    required this.referralCode,
  });

  factory IdentityInfo.fromJson(Map<String, dynamic> json) {
    return IdentityInfo(
      firstName:
          DynamicConverter.toNullableStringValue(json['first_name']) ?? '',
      lastName: DynamicConverter.toNullableStringValue(json['last_name']) ?? '',
      email: DynamicConverter.toNullableStringValue(json['email']?['value']),
      mobile: DynamicConverter.toStringValue(json['mobile']),
      profileImageUrl: json['profile_image'] == null
          ? null
          : ((json['profile_image'] is List)
                ? null
                : DynamicConverter.toNullableStringValue(
                    json['profile_image']?['url'],
                  )),
      referralCode: DynamicConverter.toNullableStringValue(
        json['referral_code'],
      ),
    );
  }
}
