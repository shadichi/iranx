// Project imports:
import '../../res/common/universal_converter.dart';

class AuthOStatusFeatureAccess {
  final bool isActive;
  final String label;
  final String slug;

  AuthOStatusFeatureAccess({
    required this.isActive,
    required this.label,
    required this.slug,
  });

  factory AuthOStatusFeatureAccess.fromJson(Map<String, dynamic> json) {
    return AuthOStatusFeatureAccess(
      isActive: DynamicConverter.toBoolValue(json['is_active']),
      label: DynamicConverter.toStringValue(json['label']),
      slug: DynamicConverter.toStringValue(json['slug']),
    );
  }
}
