// Project imports:
import '../../../controllers/iran_exchange_config_manager.dart';
import '/../res/common/universal_converter.dart';

class Warning {
  final bool isActive;
  final List<WarningItem> warnings;

  Warning({required this.isActive, required this.warnings});

  factory Warning.fromJson(Map<String, dynamic> json) {
    return Warning(
      isActive: DynamicConverter.toBoolValue(json['isActive']),
      warnings: json['warnings'] != null
          ? (json['warnings'] as List)
                .map((e) => WarningItem.fromJson(e))
                .toList()
          : [],
    );
  }
}

class WarningItem {
  final String? title;
  final String description;
  final String displayOnRoute;

  final bool isActive;
  final num countDown;

  final CallToActionModel? cta;

  WarningItem({
    this.cta,
    this.title,
    required this.isActive,
    required this.countDown,
    required this.description,
    required this.displayOnRoute,
  });

  factory WarningItem.fromJson(Map<String, dynamic> json) {
    return WarningItem(
      isActive: DynamicConverter.toBoolValue(json['isActive']),
      countDown: DynamicConverter.toNumValue(json['countDown']),
      title: DynamicConverter.toNullableStringValue(json['title']),
      description: DynamicConverter.toStringValue(json['description']),
      displayOnRoute: DynamicConverter.toStringValue(
        json['displayOnRoute'],
      ).guardStrapiRoutes,
      cta: json['callToAction'] != null
          ? CallToActionModel.fromJson(json['callToAction'])
          : null,
    );
  }
}

class CallToActionModel {
  final String title;
  final String route;

  CallToActionModel({required this.title, required this.route});

  factory CallToActionModel.fromJson(Map<String, dynamic> json) {
    return CallToActionModel(
      title: DynamicConverter.toStringValue(json['title']),
      route: DynamicConverter.toStringValue(json['route']),
    );
  }
}

extension WarningItemExt on String {
  // gurd incmoing url to have /iranexchange if come from superApp
  String get guardStrapiRoutes {
    return IranExchangeConfigManager.config.isSuperApp
        ? '/iranexchange$this'
        : this;
  }
}
