// {
//     "statusCode": 200,
//     "status": "success",
//     "data": {
//         "is_active": true,
//         "fee": "2",
//         "daily_limit": "100000000",
//         "remaining_daily_limit": "100000000"
//     }
// }

// Project imports:
import '../../res/common/universal_converter.dart';

class SwapInfo {
  final bool isActive;
  final num fee;
  final num dailyLimit;
  final num remainingDailyLimit;

  SwapInfo({
    required this.isActive,
    required this.fee,
    required this.dailyLimit,
    required this.remainingDailyLimit,
  });

  factory SwapInfo.fromJson(Map<String, dynamic> json) {
    return SwapInfo(
      isActive: DynamicConverter.toBoolValue(json['is_active']),
      fee: DynamicConverter.toNumValue(json['fee']),
      dailyLimit: DynamicConverter.toNumValue(json['daily_limit']),
      remainingDailyLimit: DynamicConverter.toNumValue(
        json['remaining_daily_limit'],
      ),
    );
  }
}
