// Project imports:
import '../../res/common/universal_converter.dart';

class DepositWalletCharge {
  final String id;
  final String payId;
  final bool? isVerified;
  final String cardNumber;
  final String accountNumber;
  final String bankName;
  final String userShebaNumber;
  final String userCardNumber;

  DepositWalletCharge({
    required this.id,
    required this.payId,
    required this.isVerified,
    required this.cardNumber,
    required this.accountNumber,
    required this.bankName,
    required this.userShebaNumber,
    required this.userCardNumber,
  });

  factory DepositWalletCharge.fromJson(
    Map<String, dynamic> json,
  ) => DepositWalletCharge(
    id: DynamicConverter.toStringValue(json["id"]),
    payId: DynamicConverter.toStringValue(json["pay_id"]),
    isVerified: DynamicConverter.toNullableBoolValue(json["is_verified"]),
    cardNumber: DynamicConverter.toStringValue(json["card_number"]),
    accountNumber: DynamicConverter.toStringValue(json["account_number"]),
    bankName: DynamicConverter.toStringValue(json["bank_name"]),
    userShebaNumber: DynamicConverter.toStringValue(json["user_sheba_number"]),
    userCardNumber: DynamicConverter.toStringValue(json["user_card_number"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "pay_id": payId,
    "is_verified": isVerified,
    "card_number": cardNumber,
    "account_number": accountNumber,
    "bank_name": bankName,
    "user_sheba_number": userShebaNumber,
    "user_card_number": userCardNumber,
  };
}
