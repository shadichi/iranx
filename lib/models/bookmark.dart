// Project imports:
import '/../res/common/universal_converter.dart';

class Bookmark {
  final String productSlug;
  final String productName;
  final String productImageUrl;
  final String? productImageUrl16X9;
  final String moduleSlug;
  final String moduleName;
  final String route;

  Bookmark({
    required this.productSlug,
    required this.productName,
    required this.productImageUrl,
    required this.productImageUrl16X9,
    required this.moduleSlug,
    required this.moduleName,
    required this.route,
  });

  factory Bookmark.fromJson(Map<String, dynamic> json) => Bookmark(
    productSlug: DynamicConverter.toStringValue(json["productSlug"]),
    productName: DynamicConverter.toStringValue(json["productName"]),
    productImageUrl: DynamicConverter.toStringValue(json["productImage"]),
    productImageUrl16X9: DynamicConverter.toNullableStringValue(
      json["productImage16x9"],
    ),
    moduleSlug: DynamicConverter.toStringValue(json["moduleSlug"]),
    moduleName: DynamicConverter.toStringValue(json["moduleName"]),
    route: DynamicConverter.toStringValue(json["route"]),
  );

  Map<String, dynamic> toJson() => {
    "productSlug": productSlug,
    "productName": productName,
    "productImage": productImageUrl,
    "productImage16x9": productImageUrl16X9,
    "moduleSlug": moduleSlug,
    "moduleName": moduleName,
    "route": route,
  };
}
