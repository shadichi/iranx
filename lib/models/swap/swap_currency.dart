// Project imports:
import '../../res/common/universal_converter.dart';

class SwapCurrency {
  final num sellPrice;
  final num dollarPrice;
  final num dailyChangePercent;

  final String id;
  final String logo;
  final String name;
  final String token;
  final String faName;

  // Destination swap
  final num? maxAmount;
  final num? minAmount;
  final num? exchangeRate;

  // whether the reverse pair exists for this currency, e.g. if this currency is USDT, whether there is a pair for USDT in other side or not
  final bool hasReversePair;

  SwapCurrency({
    required this.sellPrice,
    required this.dollarPrice,
    required this.dailyChangePercent,
    required this.id,
    required this.logo,
    required this.name,
    required this.token,
    required this.faName,

    // Destination
    this.maxAmount,
    this.minAmount,
    this.exchangeRate,

    required this.hasReversePair,
  });

  factory SwapCurrency.fromJson(Map<String, dynamic> json) {
    return SwapCurrency(
      dailyChangePercent: DynamicConverter.toNumValue(
        json['daily_change_percent'],
      ),
      id: DynamicConverter.toStringValue(json['id']),
      logo: DynamicConverter.toStringValue(json['logo']),
      name: DynamicConverter.toStringValue(json['name']),
      token: DynamicConverter.toStringValue(json['token']),
      faName: DynamicConverter.toStringValue(json['fa_name']),
      sellPrice: DynamicConverter.toNumValue(json['sell_price']),
      dollarPrice: DynamicConverter.toNumValue(json['dollar_price']),

      // Destination
      maxAmount: DynamicConverter.toNullableNumValue(json['max_amount']),
      minAmount: DynamicConverter.toNullableNumValue(json['min_amount']),
      exchangeRate: DynamicConverter.toNullableNumValue(json['exchange_rate']),

      hasReversePair: DynamicConverter.toBoolValue(json['has_reverse_pair']),
    );
  }
}
