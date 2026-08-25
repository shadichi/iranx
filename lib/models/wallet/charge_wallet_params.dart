class ChargeWalletParams {
  final String gateway;
  final String cardNumber;
  final int amount;
  // target url for redirect after payment
  final String? targetUrlAfterPayment;

  ChargeWalletParams({
    required this.gateway,
    required this.cardNumber,
    required this.amount,
    required this.targetUrlAfterPayment,
  });
}
