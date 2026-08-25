// Project imports:
import '/../res/common/universal_converter.dart';
import '/../res/enum/charge_wallet_type.dart';

class PaymentMethod {
  final String id;
  final String label;
  final String section;
  final String description;

  final ChargeWalletType slug;

  final num minimumAmount;
  final num maximumAmount;

  PaymentMethod({
    required this.id,
    required this.slug,
    required this.label,
    required this.section,
    required this.description,
    required this.minimumAmount,
    required this.maximumAmount,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      slug: convertToChargeWalletType(json['slug']),
      id: DynamicConverter.toStringValue(json['id']),
      label: DynamicConverter.toStringValue(json['label']),
      section: DynamicConverter.toStringValue(json['section']),
      description: DynamicConverter.toStringValue(json['description']),
      minimumAmount: DynamicConverter.toNumValue(json['minimum_amount']),
      maximumAmount: DynamicConverter.toNumValue(json['maximum_amount']),
    );
  }
}
