// Project imports:
import '/../res/common/universal_converter.dart';
import '/../res/enum/slider_type.dart';
import 'app_content_slider.dart';

class AppImageSlider {
  final bool needAuth;
  final String? customRoute;
  final SliderType sliderType;
  final AppContentSlider appContentSlider;

  AppImageSlider({
    this.customRoute,
    this.needAuth = false,
    required this.sliderType,
    required this.appContentSlider,
  });

  factory AppImageSlider.fromJson(Map<String, dynamic> json) {
    List contentList = json['content'] as List? ?? [];

    return AppImageSlider(
      needAuth: DynamicConverter.toBoolValue(json['needAuth']),
      sliderType: mapStringToSliderType(json['type']),
      appContentSlider: contentList.isNotEmpty
          ? AppContentSlider.fromJson(contentList.first)
          : AppContentSlider(),
      customRoute: DynamicConverter.toNullableStringValue(json['customRoute']),
    );
  }
}
