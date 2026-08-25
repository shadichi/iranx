enum WalletPaymentStatus { success, fail, waiting }

enum WalletTransactionType {
  walletCharge,
  buyFromIraniCard,
  sellToIraniCard,
  cryptoSell,
  cryptoBuy,
  cryptoDeposit,
  cryptoWithdraw,
  //swap
  swapWithdraw,
  swapDeposit,
  unknown,
}

WalletTransactionType getWalletTransactionType(String type) {
  switch (type) {
    case 'wallet_charge':
      return WalletTransactionType.walletCharge;
    case 'buy_from_iranicard':
      return WalletTransactionType.buyFromIraniCard;
    case 'sell_to_iranicard':
      return WalletTransactionType.sellToIraniCard;
    case 'SELL':
      return WalletTransactionType.cryptoSell;
    case 'BUY':
      return WalletTransactionType.cryptoBuy;
    case 'DEPOSIT':
      return WalletTransactionType.cryptoDeposit;
    case 'WITHDRAW':
      return WalletTransactionType.cryptoWithdraw;
    case 'SWAP_WITHDRAW':
      return WalletTransactionType.swapWithdraw;
    case 'SWAP_DEPOSIT':
      return WalletTransactionType.swapDeposit;
    default:
      return WalletTransactionType.unknown;
  }
}

String getWalletTransactionString(WalletTransactionType type) {
  switch (type) {
    case WalletTransactionType.walletCharge:
      return 'wallet_charge';
    case WalletTransactionType.buyFromIraniCard:
      return 'buy_from_iranicard';
    case WalletTransactionType.sellToIraniCard:
      return 'sell_to_iranicard';
    case WalletTransactionType.cryptoSell:
      return 'SELL';
    case WalletTransactionType.cryptoBuy:
      return 'BUY';
    case WalletTransactionType.cryptoDeposit:
      return 'DEPOSIT';
    case WalletTransactionType.cryptoWithdraw:
      return 'WITHDRAW';
    case WalletTransactionType.swapWithdraw:
      return 'SWAP_WITHDRAW';
    case WalletTransactionType.swapDeposit:
      return 'SWAP_DEPOSIT';
    default:
      return '';
  }
}
