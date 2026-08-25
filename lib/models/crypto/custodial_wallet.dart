// Project imports:
import '../wallet/wallet_deposit_withdrawal.dart';

class CustodialWallet {
  WalletDepositWithdrawal deposit;
  WalletDepositWithdrawal withdrawal;

  CustodialWallet({required this.deposit, required this.withdrawal});

  factory CustodialWallet.fromJson(Map<String, dynamic> json) {
    return CustodialWallet(
      deposit: WalletDepositWithdrawal.fromJson(json["deposit"]),
      withdrawal: WalletDepositWithdrawal.fromJson(json["withdrawal"]),
    );
  }
}
