// Project imports:
import '../../res/enum/strapi_filter_type.dart';

class StrapiRequestInput {
  final String? populate;
  final Map<StrapiFaqFilterType, String> filters;
  final Map<StrapiFaqFilterType, String>? customPopulate;
  final Map<String, dynamic>? deepPopulate;

  StrapiRequestInput({
    this.populate,
    this.customPopulate,
    required this.filters,
    this.deepPopulate,
  });

  // For query parameters (optional)
  Map<String, String> toQueryParams() {
    final Map<String, String> params = {};

    if (populate != null) {
      params['populate'] = populate ?? '*';
    }

    filters.forEach((key, value) {
      params[key.toQueryString(value)] = '';
    });

    customPopulate?.forEach((key, value) {
      params[key.toPopulateString(value)] = '';
    });

    if (deepPopulate != null) {
      params.addAll(_buildDeepPopulate);
    }

    return params;
  }

  // Use this method in warnings list in strapi structure
  Map<String, String> get _buildDeepPopulate {
    if (deepPopulate == null) return {};

    String current = 'populate';
    Map<String, dynamic> structure = deepPopulate ?? {};

    Map<String, String> result = <String, String>{};

    void traverse(String path, dynamic value) {
      if (value is Map) {
        if (value.isEmpty) {
          result[path] = '*';
          return;
        }

        // Traverse the child nodes
        value.forEach((key, child) {
          traverse('$path[$key]', child);
        });
      } else {
        result[path] = value.toString();
      }
    }

    structure.forEach((key, value) {
      traverse('$current[$key]', value);
    });

    return result;
  }

  factory StrapiRequestInput.fromJson(Map<String, dynamic> json) {
    return StrapiRequestInput(
      populate: json['populate'] as String?,
      filters: (json['filters'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(_stringToFilterType(key), value as String),
      ),
      customPopulate: json['customPopulate'] != null
          ? (json['customPopulate'] as Map<String, dynamic>).map(
              (key, value) =>
                  MapEntry(_stringToFilterType(key), value as String),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (populate != null) 'populate': populate,
      'filters': filters.map((key, value) => MapEntry(key.name, value)),
      if (customPopulate != null)
        'customPopulate': customPopulate!.map(
          (key, value) => MapEntry(key.name, value),
        ),
    };
  }

  static StrapiFaqFilterType _stringToFilterType(String key) {
    return StrapiFaqFilterType.values.firstWhere(
      (e) => e.name == key,
      orElse: () => throw Exception('Unknown filter type: $key'),
    );
  }
}
