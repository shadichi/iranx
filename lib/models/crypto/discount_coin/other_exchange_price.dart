// Project imports:
import '/../res/common/universal_converter.dart';

class OtherExchangePrice {
  final num price;
  final String exchangeFaName;

  const OtherExchangePrice({required this.price, required this.exchangeFaName});

  factory OtherExchangePrice.fromJson(Map<String, dynamic> json) {
    return OtherExchangePrice(
      price: DynamicConverter.toNumValue(json['price']),
      exchangeFaName: DynamicConverter.toStringValue(json['exchange']),
    );
  }
}
