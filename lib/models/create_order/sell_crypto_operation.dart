//use for make body for `save order` api in create_order controller

// Dart imports:
import 'dart:convert';

class SellCryptoOperation {
  final String symbol;
  final String network;
  final double amount;
  final bool? settlementByWallet;

  SellCryptoOperation({
    required this.symbol,
    required this.network,
    required this.amount,
    this.settlementByWallet,
  });

  String toJson() {
    return json.encode({
      'baseCurrency': symbol,
      'baseNetwork': network,
      'baseQuantity': amount,
    });
  }

  String toCustodialJson() {
    return json.encode({
      "coin": symbol,
      "amount": amount,
      "network": network,
      "settlement_by_wallet": settlementByWallet,
    });
  }
}
