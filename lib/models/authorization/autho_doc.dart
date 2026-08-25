// Package imports:
import 'package:authorization_kyc/authorization_kyc.dart' as kyc;

// Project imports:
import '../../controllers/utils/status_controller.dart';
import '../../res/common/universal_converter.dart';
import '../status.dart';

class AuthODoc {
  final Status status;
  final String? value;
  final kyc.AuthorizationSteps type;

  AuthODoc({required this.type, required this.status, required this.value});

  factory AuthODoc.fromJson(Map<String, dynamic> json) {
    return AuthODoc(
      type: kyc.authoStepToDocType(
        DynamicConverter.toNullableStringValue(json['type']),
      ),
      value: DynamicConverter.toNullableStringValue(json['value']),
      status: StatusController().statusFinder(json['status']),
    );
  }
}
