enum OrderType { buyFromIranicard, sellToIranicard }

OrderType orderTypeFromString(String type) {
  switch (type) {
    case 'buy_from_iranicard':
      return OrderType.buyFromIranicard;
    case 'sell_to_iranicard':
      return OrderType.sellToIranicard;
    default:
      return OrderType.buyFromIranicard;
  }
}
