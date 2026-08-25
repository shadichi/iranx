class Currency {
  String name;
  String label;
  String symbol;
  final num price;

  Currency({
    required this.name,
    required this.price,
    required this.label,
    required this.symbol,
  });

  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      name: json['label'],
      price: json['price'],
      label: json['label'],
      symbol: json['symbol'],
    );
  }
}
