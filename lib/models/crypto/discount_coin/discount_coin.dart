// Project imports:
import '/../controllers/crypto/discount_crypto_controller.dart';
import '/../res/common/universal_converter.dart';

// This model used in [strapi/api/discount-coin] api
class DiscountCoin {
  final num percent;

  final bool isActive;

  final num amount;
  final String slug;

  const DiscountCoin({
    required this.slug,
    required this.isActive,
    required this.percent,
    required this.amount,
  });

  factory DiscountCoin.fromJson(Map<String, dynamic> json) {
    return DiscountCoin(
      percent: DynamicConverter.toNumValue(
        json['percent'] ?? DiscountCryptoController.defaultDiscountPercent,
      ),
      isActive: DynamicConverter.toBoolValue(json['isActive']),
      amount: DynamicConverter.toNumValue(
        json['amount'] ?? DiscountCryptoController.defaultDiscountAmount,
      ),
      slug: DynamicConverter.toStringValue(
        json['slug'] ?? DiscountCryptoController.defaultDiscountSlug,
      ),
    );
  }
}
