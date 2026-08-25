// Project imports:
import 'wallet_currency.dart';
import 'wallet_deposit_withdrawal.dart';

class WalletDetails extends WalletCurrency {
  String name;
  String nameFa;
  String qty;
  String logo;
  num? dollarPrice;
  WalletDepositWithdrawal? deposits;
  WalletDepositWithdrawal? withdrawal;

  WalletDetails({
    required super.address,
    required this.name,
    required this.nameFa,
    required super.symbol,
    required this.qty,
    required this.dollarPrice,
    required this.logo,
    required super.price,
    required this.deposits,
    required this.withdrawal,
  });

  factory WalletDetails.fromJson(Map<String, dynamic> json) {
    return WalletDetails(
      address: json['address'],
      name: json['name'],
      nameFa: json['fa_name'],
      symbol: json['symbol'],
      qty: json['qty'],
      dollarPrice: json['dollar_price'],
      logo: json['logo'],
      price: json['price'],
      deposits: json["deposit"] != null
          ? WalletDepositWithdrawal.fromJson(json["deposit"])
          : null,
      withdrawal: json["withdrawal"] != null
          ? WalletDepositWithdrawal.fromJson(json["withdrawal"])
          : null,
    );
  }
}
