// Project imports:
import '../../controllers/utils/status_controller.dart';
import '../../res/common/universal_converter.dart';
import '../status.dart';
import 'swap_history_token.dart';

class SwapHistory {
  final num id;
  final DateTime createdAt;

  final String referenceId;

  final SwapHistoryToken source;
  final SwapHistoryToken destination;

  final num exchangeRate;
  final num fee;

  final Status state;

  SwapHistory({
    required this.id,
    required this.createdAt,
    required this.referenceId,
    required this.source,
    required this.destination,
    required this.exchangeRate,
    required this.fee,
    required this.state,
  });

  factory SwapHistory.fromJson(Map<dynamic, dynamic> json) {
    return SwapHistory(
      id: DynamicConverter.toNumValue(json['id']),
      createdAt: DynamicConverter.toDateTimeValue(json['created_at']),
      referenceId: DynamicConverter.toStringValue(json['reference_id']),
      source: SwapHistoryToken.fromJson(json['source']),
      destination: SwapHistoryToken.fromJson(json['destination']),
      exchangeRate: DynamicConverter.toNumValue(json['exchange_rate']),
      fee: DynamicConverter.toNumValue(json['fee']),
      state: StatusController().statusFinder(
        DynamicConverter.toStringValue(json['state']).toLowerCase(),
      ),
    );
  }
}
