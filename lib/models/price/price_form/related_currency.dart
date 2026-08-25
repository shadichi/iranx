class RelatedCurrency {
  // Id: string;
  // label: string; // show this to user
  // parentCurrencyConvertedValue: number;
  // price: number;

  final String id;
  final String label;
  final String symbol;
  final num parentCurrencyConvertedValue;
  final num price;

  RelatedCurrency({
    required this.id,
    required this.label,
    required this.symbol,
    required this.parentCurrencyConvertedValue,
    required this.price,
  });

  factory RelatedCurrency.fromJson(Map<String, dynamic> json) {
    return RelatedCurrency(
      id: json['_id'],
      symbol: json['symbol'],
      label: json['label'],
      parentCurrencyConvertedValue:
          json.containsKey('parent_currency_converted_value')
          ? (json['parent_currency_converted_value'] is num)
                ? json['parent_currency_converted_value']
                : num.parse(json['parent_currency_converted_value'].toString())
          : 1,
      price: json['price'],
    );
  }
}
