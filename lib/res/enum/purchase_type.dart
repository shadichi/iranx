// Use for indicating whether otp/toto flow is for withdrawal of buy - also for received factor payment
enum PurchaseType { withdraw, buy, sell, receivedFactor, tomanWithdraw }

PurchaseType convertStringToPurchaseType(String? type) {
  switch (type) {
    case "buy":
      return PurchaseType.buy;
    case "sell":
      return PurchaseType.sell;
    case "withdraw":
      return PurchaseType.withdraw;
    case "receivedFactor":
      return PurchaseType.receivedFactor;
    case "tomanWithdraw":
      return PurchaseType.tomanWithdraw;
    default:
      return PurchaseType.buy;
  }
}
