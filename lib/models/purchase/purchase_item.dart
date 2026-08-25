// Project imports:
import '/../global_configs.dart';

class PurchaseItem {
  final String productId;
  final String productName;
  final double productPrice;
  final String? productSlug;
  final String categoryName;
  final int? isSellingAutomatic;
  final String imageUrl;
  final String moduleName;
  final String moduleSlug;
  final List<Map<String, String>> afterSaveDetails;
  final String type;
  final String orderId;
  final String productCurrencyName;
  final bool isManualFactor;
  final num manualFactorGatewayWage;
  final String
  manualFactorBeforeMainPrice; //price without tax and gateway wage,

  PurchaseItem({
    required this.productId,
    required this.productName,
    required this.productPrice,
    this.productSlug,
    required this.categoryName,
    this.isSellingAutomatic,
    required this.imageUrl,
    required this.moduleName,
    required this.moduleSlug,
    required this.afterSaveDetails,
    this.type = 'buy_from_iranicard',
    this.orderId = nullString,
    this.productCurrencyName = nullString,
    this.isManualFactor = false,
    this.manualFactorGatewayWage = 0,
    this.manualFactorBeforeMainPrice = nullString,
  });
}

class PurchaseItemsHelper {
  final String moduleSlug;
  final String type;
  final String? manualFactorId;
  final bool isSellVoucherPerfectMoney;
  final String? source;
  //basket related
  final String? basketFactorId;

  PurchaseItemsHelper({
    required this.moduleSlug,
    this.type = 'buy_from_iranicard',
    this.manualFactorId,
    this.isSellVoucherPerfectMoney = false,
    this.source,
    this.basketFactorId,
  });
}
