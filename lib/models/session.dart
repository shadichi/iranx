// Project imports:
import '../res/common/universal_converter.dart';
import '../res/enum/sessions/browser_type.dart';
import '../res/enum/sessions/client_type.dart';
import '../res/enum/sessions/os_type.dart';

class Session {
  final String id;
  final String ipAddress;
  final String deviceName;

  final bool? isCurrent;
  final bool? isSuccessfulLogin;

  final DateTime createdAt;

  final OsType osType;
  final ClientType clientType;
  final BrowserType browserType;

  Session({
    this.isCurrent,
    this.isSuccessfulLogin,
    required this.id,
    required this.osType,
    required this.ipAddress,
    required this.createdAt,
    required this.clientType,
    required this.deviceName,
    required this.browserType,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: DynamicConverter.toStringValue(json['id']),
      osType: convertStringToOsType(
        DynamicConverter.toStringValue(json['os']).toLowerCase(),
      ),
      clientType: convertStringToClientType(
        DynamicConverter.toStringValue(json['client_type']).toLowerCase(),
      ),
      browserType: convertStringToBrowserType(
        DynamicConverter.toStringValue(json['browser']).toLowerCase(),
      ),
      ipAddress: DynamicConverter.toStringValue(json['ip_address']),
      createdAt: DynamicConverter.toDateTimeValue(json['created_at']),
      deviceName: DynamicConverter.toStringValue(json['device_name']),
      isCurrent: DynamicConverter.toNullableBoolValue(json['is_current']),
      isSuccessfulLogin: DynamicConverter.toNullableBoolValue(
        json['is_successful_login'],
      ),
    );
  }
}
