// Project imports:
import '../../res/common/universal_converter.dart';
import '../profile/order/receipt.dart';

//use this model in walletController
class DepositInfo {
  final String? accountNo;
  final String? shebaNo;
  final String? cardNo;
  final String? alert;
  final String? description;
  final List<Receipt> receipts;

  DepositInfo({
    required this.accountNo,
    required this.shebaNo,
    required this.cardNo,
    required this.alert,
    required this.description,
    required this.receipts,
  });

  factory DepositInfo.fromJson(Map<String, dynamic> json) {
    return DepositInfo(
      accountNo: DynamicConverter.toStringValue(json['account_no']),
      shebaNo: DynamicConverter.toStringValue(json['shaba_no']),
      cardNo: DynamicConverter.toStringValue(json['card_no']),
      alert: DynamicConverter.toStringValue(json['alert']),
      description: DynamicConverter.toStringValue(json['description']),
      receipts: json['receipt_info'] == null
          ? []
          : json['receipt_info']
                .map<Receipt>((receipt) => Receipt.fromJson(receipt))
                .toList(),
    );
  }
}
