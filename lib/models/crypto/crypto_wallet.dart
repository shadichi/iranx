// Project imports:
import '/../res/common/universal_converter.dart';

class CryptoWallet {
  final String id;
  final String title;
  final String address;
  final String? memoTag;
  final String symbol;
  final String network;

  CryptoWallet({
    required this.id,
    required this.title,
    required this.address,
    this.memoTag,
    required this.symbol,
    required this.network,
  });

  factory CryptoWallet.fromJson(Map<String, dynamic> json) {
    return CryptoWallet(
      id: DynamicConverter.toStringValue(json['_id']),
      title: DynamicConverter.toStringValue(json['title']),
      address: DynamicConverter.toStringValue(json['address']),
      memoTag: DynamicConverter.toNullableStringValue(json['memo']),
      symbol: DynamicConverter.toStringValue(json['symbol']),
      network: DynamicConverter.toStringValue(json['network']),
    );
  }
}
