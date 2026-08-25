// Project imports:
import 'wallet_deposit_withdrawal.dart';

class ActiveCustodialWallet {
  final String symbol;
  final num qty;
  final String name;
  final String logo;
  final String faName;
  final num price;
  final num dollarPrice;
  final WalletDepositWithdrawal withdrawal;
  final WalletDepositWithdrawal deposit;

  ActiveCustodialWallet({
    required this.symbol,
    required this.qty,
    required this.name,
    required this.logo,
    required this.faName,
    required this.price,
    required this.dollarPrice,
    required this.withdrawal,
    required this.deposit,
  });

  factory ActiveCustodialWallet.fromJson(Map<String, dynamic> json) {
    return ActiveCustodialWallet(
      symbol: json['symbol'],
      qty: json['qty'],
      name: json['name'],
      logo: json['logo'],
      faName: json['fa_name'],
      price: json['price'],
      dollarPrice: json['dollar_price'],
      deposit: WalletDepositWithdrawal.fromJson(json["deposit"]),
      withdrawal: WalletDepositWithdrawal.fromJson(json["withdrawal"]),
    );
  }
}
