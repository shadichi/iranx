//use for make body for `save order` api in create_order controller

// Project imports:
import '../../controllers/utils/text_controller.dart';
import '/../res/common/universal_converter.dart';

class SaveOrder {
  final num quantity;
  final String? symbol;
  final String type;
  final String network;
  final String networkName;
  final String? wallet;
  final String? walletTag;
  final String? productId;
  final num? operationId;
  final num? percent;
  final String? totalPrice;

  //deposit related vars
  final String? walletName;
  final String? walletAddress;
  final String? transactionLink;
  final bool? settlementBillByWallet;

  SaveOrder({
    this.walletTag,
    this.walletName,
    this.walletAddress,
    required this.quantity,
    required this.type,
    required this.network,
    required this.networkName,
    this.symbol,
    this.wallet,
    this.transactionLink,
    this.productId,
    this.operationId,
    this.percent,
    this.totalPrice,
    this.settlementBillByWallet,
  });

  //use for charge wallet
  factory SaveOrder.fromWalletChargeJson(Map<String, dynamic> json) {
    return SaveOrder(
      type: DynamicConverter.toStringValue(json['type']),
      symbol: DynamicConverter.toStringValue(json['symbol']),
      quantity: DynamicConverter.toNumValue(json['qty']),
      network: DynamicConverter.toStringValue(json['network']),
      networkName: DynamicConverter.toStringValue(json['networkName']),
    );
  }

  Map<String, dynamic> toBuyMap() {
    return {
      'qty': quantity,
      'type': type,
      'network': network,
      'networkName': networkName,
      'wallet': wallet,
      'product_id': productId,
      'operation_id': operationId,
      'withdraw_percent': percent,
      'total_price': totalPrice,
      if (walletTag != null) 'tagAddress': walletTag,
    };
  }

  Map<String, dynamic> toSellMap() {
    return {
      'transaction_id': transactionLink,
      'qty': quantity,
      'type': type,
      'network': network,
      'networkName': networkName,
      'deposit_wallet_address': walletAddress,
      'wallet_name': walletName,
      'product_id': productId,
      'operation_id': operationId,
      'total_price': totalPrice,
      'deposit_percent': percent,
      'settlement_bill_by_wallet': settlementBillByWallet.toString(),
      //when there was an option for choosing wallet or bankCard this value was dynamic
    };
  }

  @override
  String toString() =>
      "SaveOrder(symbol: $symbol, quantity: $quantity, type: $type, network: $network, networkName: $networkName) + uuid: ${TextsController().generateRandomKey()}";
}
