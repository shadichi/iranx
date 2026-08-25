// Project imports:
import '/../global_configs.dart';

class WalletCurrency {
  final String address;
  final String symbol;
  final num price;

  WalletCurrency({
    required this.address,
    required this.symbol,
    required this.price,
  });

  factory WalletCurrency.fromJson(Map<String, dynamic> json) {
    return WalletCurrency(
      address: json['address'] ?? nullString,
      symbol: json['currency'] ?? json["symbol"],
      price: json['balance'] is int
          ? json['balance']
          : num.tryParse(json['balance']) ?? 0,
    );
  }
}
