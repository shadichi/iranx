//use this model class for `createBuyCryptoOperation` api in create_order contoller

class BuyCryptoOperation {
  final String quoteCurrency;
  final String quoteNetwork;
  final num quoteQuantity;
  final String quoteAddress;
  final num minTradeAmount;
  final String? quoteTag;

  BuyCryptoOperation({
    required this.quoteCurrency,
    required this.quoteNetwork,
    required this.quoteQuantity,
    required this.quoteAddress,
    required this.minTradeAmount,
    this.quoteTag,
  });

  Map<String, String> toQueryParams() {
    final queryParams = {
      'quote_currency': quoteCurrency,
      'quote_network': quoteNetwork,
      'quote_quantity': quoteQuantity.toString(),
      'quote_address': quoteAddress,
      'min_trade_amount': minTradeAmount.toString(),
    };

    if (quoteTag != null) queryParams['quote_tag'] = quoteTag!;

    return queryParams;
  }
}
