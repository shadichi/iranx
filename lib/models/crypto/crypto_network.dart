// Project imports:
import '/../res/common/universal_converter.dart';

class CryptoNetwork {
  final String network;
  final String name;
  final String addressRegex;
  final String coin;
  final bool withdrawEnable;
  final bool depositEnable;
  // final num? withdrawMin;
  // final num? withdrawMax;
  final String? withdrawFee;
  final bool sameAddress;
  final String? memoRegex;
  final bool tradeEnable;

  CryptoNetwork({
    required this.network,
    required this.name,
    required this.addressRegex,
    required this.coin,
    required this.withdrawEnable,
    required this.depositEnable,
    // required this.withdrawMin,
    // required this.withdrawMax,
    required this.withdrawFee,
    required this.sameAddress,
    required this.memoRegex,
    required this.tradeEnable,
  });

  factory CryptoNetwork.fromJson(Map<String, dynamic> json) {
    return CryptoNetwork(
      network: DynamicConverter.toStringValue(json['network']),
      name: DynamicConverter.toStringValue(json['name']),
      addressRegex:
          DynamicConverter.toNullableStringValue(json['addressRegex']) ?? '',
      coin: DynamicConverter.toStringValue(json['coin']),
      withdrawEnable: DynamicConverter.toBoolValue(json['withdrawEnable']),
      depositEnable: DynamicConverter.toBoolValue(json['depositEnable']),
      // withdrawMin: DynamicConverter.toNullableNumValue(json['withdrawMin']),
      // withdrawMax: DynamicConverter.toNullableNumValue(json['withdrawMax']),
      withdrawFee: DynamicConverter.toNullableStringValue(json['withdrawFee']),
      sameAddress: json['sameAddress'] is bool
          ? DynamicConverter.toBoolValue(json['sameAddress'])
          : DynamicConverter.toNumValue(json['sameAddress']) == 1
          ? true
          : false,
      memoRegex: DynamicConverter.toNullableStringValue(json['memoRegex']),
      tradeEnable: DynamicConverter.toBoolValue(json['tradeEnable']),
    );
  }
}
