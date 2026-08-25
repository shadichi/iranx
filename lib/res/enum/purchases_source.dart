enum PurchaseSources { order, walletCharge }

// wallet charge is just an in app module
const String walletCharge = 'walletCharge';

//convert string to purchase source
PurchaseSources? stringToPurchaseSource(String? source) {
  switch (source) {
    case 'walletCharge':
      return PurchaseSources.walletCharge;
    case 'order':
      return PurchaseSources.order;
    default:
      return null;
  }
}
