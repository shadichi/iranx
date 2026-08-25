// Project imports:
import '../res/crypto_module.dart';
import '/../res/common/universal_converter.dart';

class SearchResult {
  final String productName;
  final String productId;
  final String productSlug;
  final String? productNameFa;
  final String? productSymbol;

  final String moduleName;
  final String moduleId;
  final String moduleSlug;

  final String imageUrl;
  final String imageUrl16X9;

  final num price;

  //stock related
  final String? stockLabel;
  final String? stockStatus;

  final num? dailyPercentChange;
  final num? sellToCustomerCurrencyPrice;

  SearchResult({
    required this.productName,
    required this.productId,
    required this.productSlug,
    required this.productNameFa,
    required this.productSymbol,
    required this.moduleName,
    required this.moduleId,
    required this.moduleSlug,
    required this.imageUrl,
    required this.imageUrl16X9,
    this.price = 0.0,
    this.stockLabel,
    this.stockStatus,
    this.dailyPercentChange,
    this.sellToCustomerCurrencyPrice,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      productName: DynamicConverter.toStringValue(json['name']),
      productNameFa: DynamicConverter.toNullableStringValue(json['fa_name']),
      productSymbol: DynamicConverter.toNullableStringValue(json['symbol']),
      productSlug: DynamicConverter.toStringValue(json['slug']),
      productId: DynamicConverter.toStringValue(json['_id']),
      imageUrl: DynamicConverter.toNullableStringValue(json['logo']) ?? '',
      imageUrl16X9: DynamicConverter.toNullableStringValue(json['logo']) ?? '',
      price: DynamicConverter.toNumValue(json['dollar_price']),
      moduleName: CryptoModule.crypto.name,
      moduleId: CryptoModule.crypto.id,
      moduleSlug: CryptoModule.crypto.slug,
      stockLabel: DynamicConverter.toNullableStringValue(json['stock_label']),
      stockStatus: DynamicConverter.toNullableStringValue(json['stock_status']),
      dailyPercentChange: DynamicConverter.toNullableNumValue(
        json['dailyChangePercent'],
      ),
      sellToCustomerCurrencyPrice: DynamicConverter.toNullableNumValue(
        json['buy_from_iranicard_currency_price'],
      ),
    );
  }
}
