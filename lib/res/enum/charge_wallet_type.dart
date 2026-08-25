// ignore: constant_identifier_names
enum ChargeWalletType { online, with_payment_id, without_payment_id }

ChargeWalletType convertToChargeWalletType(String? type) {
  switch (type) {
    case 'online':
      return ChargeWalletType.online;
    case 'with_payment_id':
      return ChargeWalletType.with_payment_id;
    case 'without_payment_id':
      return ChargeWalletType.without_payment_id;
    default:
      return ChargeWalletType.online;
  }
}
