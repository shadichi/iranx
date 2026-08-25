/*{
    "app_version": "V0.8.0",
    "is_mashe": false,
    "is_pre_mashe": false,
    "is_have_update": false,
    "is_token_valid": false,
    "api": {
        "base_url": "https://main-api.iranicard.plzdev.ir/app"
    },
    "app": {
        "latest_version": "V0.8.0",
        "release_notes": [],
        "description": "توضیحات مربوط به ورژن فعلی",
        "pre_mashe_notes": [
            "پری ماشه نوت 1",
            "پری ماشه نوت 2"
        ],
        "force_notes": [
            " فورس نوت 1",
            " فورس نوت 2"
        ]
    }
}*/

// Project imports:
import '../res/common/universal_converter.dart';

class Config {
  final String appVersion;
  final bool isMashe;
  final bool isPreMashe;
  final bool isHaveUpdate;
  final bool isTokenValid;
  final String latestVersion;
  final List<String> releaseNotes;
  final List<String> preMasheNotes;
  final List<String> forceNotes;
  final String? description;

  Config({
    required this.appVersion,
    required this.isMashe,
    required this.isPreMashe,
    required this.isHaveUpdate,
    required this.isTokenValid,
    required this.latestVersion,
    required this.releaseNotes,
    required this.preMasheNotes,
    required this.description,
    required this.forceNotes,
  });

  factory Config.fromJson(Map<String, dynamic> json) => Config(
    appVersion: DynamicConverter.toStringValue(json["app_version"]),
    isMashe: DynamicConverter.toBoolValue(json["is_mashe"]),
    isPreMashe: DynamicConverter.toBoolValue(json["is_pre_mashe"]),
    isHaveUpdate: DynamicConverter.toBoolValue(json["is_have_update"]),
    isTokenValid: DynamicConverter.toBoolValue(json["is_token_valid"]),
    latestVersion: DynamicConverter.toStringValue(
      json['app']['latest_version'],
    ),
    releaseNotes: List<String>.from(json['app']['release_notes'].map((x) => x)),
    preMasheNotes: List<String>.from(
      json['app']['pre_mashe_notes'].map((x) => x),
    ),
    description: DynamicConverter.toStringValue(json['app']['description']),
    forceNotes: List<String>.from(json['app']['force_notes'].map((x) => x)),
  );
}
