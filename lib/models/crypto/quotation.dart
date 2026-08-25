// Project imports:
import '/../res/common/universal_converter.dart';

class Quotation {
  final String maxPrice;
  final String minPrice;
  final String dailyChangePercent;

  Quotation({
    required this.minPrice,
    required this.maxPrice,
    required this.dailyChangePercent,
  });

  factory Quotation.fromJson(Map<String, dynamic> json) {
    return Quotation(
      minPrice: DynamicConverter.toStringValue(json['minPrice']),
      maxPrice: DynamicConverter.toStringValue(json['maxPrice']),
      dailyChangePercent: DynamicConverter.toStringValue(
        json['dailyChangePercent'],
      ),
    );
  }
}
