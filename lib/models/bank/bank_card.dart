// Project imports:
import '../../res/common/universal_converter.dart';
import '/../controllers/bank_controller.dart';
import '/../global_configs.dart';

class BankCard {
  final String id;
  final String ownerName;
  final String bankName;
  final String cardNumber;
  final String shebaNumber;
  final bool isVerified;
  final bool isPending;
  final bool isDeny;
  final String? denyReason;
  final bool isDefault;

  BankCard({
    required this.id,
    required this.ownerName,
    required this.bankName,
    required this.cardNumber,
    required this.shebaNumber,
    required this.isVerified,
    this.isPending = false,
    this.denyReason = nullString,
    this.isDeny = false,
    this.isDefault = false,
  });

  factory BankCard.fromJson(Map<String, dynamic> json) {
    return BankCard(
      id: json['_id'],
      ownerName: DynamicConverter.toStringValue(json['account_owner']),
      bankName:
          DynamicConverter.toNullableStringValue(json['bank_name']) ??
          BankController()
              .getBankInfo(DynamicConverter.toStringValue(json['card_number']))
              .nameFa,
      cardNumber: DynamicConverter.toStringValue(json['card_number']),
      shebaNumber: DynamicConverter.toStringValue(json['shaba_number']),
      isVerified: DynamicConverter.toStringValue(json['status']) == 'verify',
      isPending: DynamicConverter.toStringValue(json['status']) == 'pending',
      isDeny: DynamicConverter.toStringValue(json['status']) == 'deny',
      isDefault: DynamicConverter.toBoolValue(json['is_default']),
      denyReason: DynamicConverter.toNullableStringValue(
        json['last_deny_reason'],
      ),
    );
  }
}

BankCard defaultBankCard = BankCard(
  id: '',
  ownerName: '',
  bankName: '',
  cardNumber: '',
  shebaNumber: '',
  isVerified: false,
  isPending: false,
  isDeny: false,
  isDefault: false,
);
