// Project imports:
import '../../res/common/universal_converter.dart';

class DepositAddress {
  final String symbol;
  final String network;
  final String quantity;
  final String networkName;

  DepositAddress({
    required this.symbol,
    required this.network,
    required this.quantity,
    required this.networkName,
  });

  Map<String, String> toQueryParams() {
    final queryParams = {
      'symbol': symbol,
      'network': network,
      'quantity': quantity,
      'network_name': networkName,
    };

    return queryParams;
  }
}

class DepositAddressResponse {
  final String? memoTag;
  final String? walletName;
  final num? depositPercent;
  final String? walletAddress;

  DepositAddressResponse({
    this.memoTag,
    this.walletName,
    this.walletAddress,
    this.depositPercent,
  });

  factory DepositAddressResponse.fromJson(Map<String, dynamic> json) =>
      DepositAddressResponse(
        memoTag: DynamicConverter.toNullableStringValue(json['tag']),
        walletName: DynamicConverter.toNullableStringValue(json['wallet_name']),
        depositPercent: DynamicConverter.toNullableNumValue(
          json['deposit_percent'],
        ),
        walletAddress: DynamicConverter.toNullableStringValue(json['address']),
      );
}
