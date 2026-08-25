// Project imports:
import '/../res/common/universal_converter.dart';

class DefaultNetwork {
  final String name;
  final String symbol;

  DefaultNetwork({required this.name, required this.symbol});

  factory DefaultNetwork.fromJson(Map<String, dynamic> json) {
    return DefaultNetwork(
      name: DynamicConverter.toStringValue(json['name']),
      symbol: DynamicConverter.toStringValue(json['symbol']),
    );
  }
}
