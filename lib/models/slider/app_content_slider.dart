// Project imports:
import '../../res/common/universal_converter.dart';

class AppContentSlider {
  final String? lightContentUrl;
  final String? darkContentUrl;
  final String? title;
  final String? description;
  final String? buttonText;

  AppContentSlider({
    this.lightContentUrl,
    this.darkContentUrl,
    this.title,
    this.description,
    this.buttonText,
  });

  factory AppContentSlider.fromJson(Map<String, dynamic> json) {
    return AppContentSlider(
      lightContentUrl: DynamicConverter.toNullableStringValue(json['lightUrl']),
      darkContentUrl: DynamicConverter.toNullableStringValue(json['darkUrl']),
      title: DynamicConverter.toNullableStringValue(json['title']),
      description: DynamicConverter.toNullableStringValue(json['description']),
      buttonText: DynamicConverter.toNullableStringValue(json['buttonText']),
    );
  }
}
