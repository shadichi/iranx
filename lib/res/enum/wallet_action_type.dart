// use for get list of active custodial wallets for user
enum WalletActionType { deposit, withdrawal }

WalletActionType? convertStringToWalletActionType(String? walletActionType) {
  switch (walletActionType) {
    case "deposit":
      return WalletActionType.deposit;
    case "withdrawal":
      return WalletActionType.withdrawal;
    default:
      return null;
  }
}
