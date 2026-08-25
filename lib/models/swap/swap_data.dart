// Project imports:
import '../../controllers/utils/status_controller.dart';
import '../../res/common/universal_converter.dart';
import '../status.dart';

class SwapData {
  final num destinationAmount;
  final String destinationToken;
  final num exchangeRate;
  final num fee;
  final num sourceAmount;
  final String sourceToken;
  final Status status;

  SwapData({
    required this.destinationAmount,
    required this.destinationToken,
    required this.exchangeRate,
    required this.fee,
    required this.sourceAmount,
    required this.sourceToken,
    required this.status,
  });

  factory SwapData.fromJson(Map<String, dynamic> json) {
    return SwapData(
      destinationAmount: DynamicConverter.toNumValue(
        json['destination_amount'],
      ),
      destinationToken: DynamicConverter.toStringValue(
        json['destination_token'],
      ),
      sourceAmount: DynamicConverter.toNumValue(json['source_amount']),
      fee: DynamicConverter.toNumValue(json['fee']),
      sourceToken: DynamicConverter.toStringValue(json['source_token']),
      exchangeRate: DynamicConverter.toNumValue(json['exchange_rate']),
      status: StatusController().statusFinder(
        DynamicConverter.toStringValue(json['state']).toLowerCase(),
      ),
    );
  }
}
