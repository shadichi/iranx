// Project imports:
import '/../res/common/universal_converter.dart';
import 'autho_doc.dart';
import 'autho_status_feature_access.dart';

class AuthOStatus {
  final String id;
  final String mobile;
  final String? email;
  final String? firstName;
  final String? lastName;
  final DateTime? birthDate;
  final List<AuthODoc> docs;
  final bool hasWallet;
  List<AuthOStatusFeatureAccess>? autoStatusAccessList;

  AuthOStatus({
    required this.id,
    required this.mobile,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    required this.docs,
    required this.hasWallet,
    this.autoStatusAccessList,
  });

  factory AuthOStatus.fromJson(Map<String, dynamic> json) {
    return AuthOStatus(
      id: DynamicConverter.toStringValue(json['_id']),
      mobile: DynamicConverter.toStringValue(json['mobile']),
      email: DynamicConverter.toNullableStringValue(json['email']) ?? '',
      firstName:
          DynamicConverter.toNullableStringValue(json['first_name']) ?? '',
      lastName: DynamicConverter.toNullableStringValue(json['last_name']) ?? '',
      birthDate: DynamicConverter.toNullableDateTimeValue(json['birth_date']),
      docs: List<AuthODoc>.from(
        json['doc'].map((x) => AuthODoc.fromJson(x)).toList(),
      ),
      hasWallet: DynamicConverter.toBoolValue(json['show_wallet']),
      autoStatusAccessList: [
        for (var item in json['new_feature_access'] ?? [])
          AuthOStatusFeatureAccess.fromJson(item),
      ],
    );
  }
}
