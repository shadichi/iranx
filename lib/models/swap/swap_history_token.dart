// Project imports:
import '../../res/common/universal_converter.dart';

class SwapHistoryToken {
  final num amount;

  final String token;
  final String name;
  final String faName;
  final String logo;

  SwapHistoryToken({
    required this.token,
    required this.name,
    required this.faName,
    required this.logo,
    required this.amount,
  });

  factory SwapHistoryToken.fromJson(Map<dynamic, dynamic> json) {
    return SwapHistoryToken(
      token: DynamicConverter.toStringValue(json['token']),
      name: DynamicConverter.toStringValue(json['name']),
      faName: DynamicConverter.toStringValue(json['fa_name']),
      logo: DynamicConverter.toStringValue(json['logo']),
      amount: DynamicConverter.toNumValue(json['amount']),
    );
  }
}
