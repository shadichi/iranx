// Package imports:
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../global_configs.dart';
import '/../controllers/utils/text_controller.dart';

/// A utility class for converting dynamic values to any desired type.
class _UniversalConvertor {
  /// Converts a dynamic value to a specified type [T].
  ///
  /// Supported types: String, num, bool, DateTime.
  /// Returns `null` if the conversion is not possible.
  static T? anythingToAnything<T>(
    dynamic value, {
    bool needToReturnNull = false,
  }) {
    if (value == null) {
      return needToReturnNull ? null : _getDefaultValue<T>();
    }

    // Convert based on the target type [T]
    if (T == String) {
      return _anythingToString(value, needToReturnNull: needToReturnNull) as T?;
    } else if (T == num) {
      return _toNum(value, needToReturnNull: needToReturnNull) as T?;
    } else if (T == bool) {
      return _toBool(value, needToReturnNull: needToReturnNull) as T?;
    } else if (T == DateTime) {
      return _toDateTime(value, needToReturnNull: needToReturnNull) as T?;
    } else {
      throw ArgumentError('Unsupported type: $T');
    }
  }

  /// Converts a dynamic value to a String.
  static String? _anythingToString(
    dynamic value, {
    bool needToReturnNull = false,
  }) {
    if (value == null) {
      return needToReturnNull ? null : nullString;
    } else if (value is String) {
      return value;
    } else if (value is num || value is int || value is double) {
      return value.toString();
    } else if (value is bool) {
      return value ? "true" : "false";
    } else if (value is List || value is Map || value is Set) {
      return value.toString();
    } else if (value is DateTime) {
      return value.toIso8601String();
    } else {
      return value.toString();
    }
  }

  /// Converts a dynamic value to a num.
  static num? _toNum(dynamic value, {bool needToReturnNull = false}) {
    if (value == null) {
      return needToReturnNull ? null : 0;
    } else if (value is num) {
      return value;
    } else if (value is String) {
      //remove possible seRagham and convert to english
      String formatValue = value.toEnglishDigit().removeSeRagham();
      return num.tryParse(formatValue) ?? (needToReturnNull ? null : 0);
    } else if (value is bool) {
      return value ? 1 : 0;
    } else if (value is DateTime) {
      return value.millisecondsSinceEpoch;
    } else {
      return needToReturnNull ? null : 0;
    }
  }

  /// Converts a dynamic value to a bool.
  static bool? _toBool(dynamic value, {bool needToReturnNull = false}) {
    if (value == null) {
      return needToReturnNull ? null : false;
    } else if (value is bool) {
      return value;
    } else if (value is num || value is int || value is double) {
      return value != 0;
    } else if (value is String) {
      final lowerCaseValue = value.toLowerCase();
      return lowerCaseValue == 'true';
    } else if (value is DateTime) {
      return value.millisecondsSinceEpoch != 0;
    } else {
      return needToReturnNull ? null : false;
    }
  }

  /// Converts a dynamic value to a DateTime.
  static DateTime? _toDateTime(dynamic value, {bool needToReturnNull = false}) {
    if (value == null) {
      return needToReturnNull ? null : DateTime(1970);
    } else if (value is DateTime) {
      return value;
    } else if (value is String) {
      return DateTime.tryParse(value) ??
          (needToReturnNull ? null : DateTime(1970));
    } else if (value is num || value is int || value is double) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    } else {
      return needToReturnNull ? null : DateTime(1970);
    }
  }

  /// Returns a default value for the specified type [T].
  static T _getDefaultValue<T>() {
    if (T == String) {
      return nullString as T;
    } else if (T == num) {
      return 0 as T;
    } else if (T == bool) {
      return false as T;
    } else if (T == DateTime) {
      return DateTime(1970) as T;
    } else {
      throw ArgumentError('Unsupported type: $T');
    }
  }
}

/// Extension methods for converting dynamic values to any desired type.
extension ConvertExtensions on Object? {
  /// Converts the value to a specified type [T] using [_UniversalConvertor.anythingToAnything].
  T? toAnything<T>() => _UniversalConvertor.anythingToAnything<T>(this);

  /// Converts the value to a String using [_UniversalConvertor._anythingToString].
  String toStringValue() =>
      _UniversalConvertor.anythingToAnything<String>(this) ?? nullString;

  /// Converts the value to a nullable String using [_UniversalConvertor._anythingToString].
  String? toNullableStringValue() =>
      _UniversalConvertor.anythingToAnything<String>(
        this,
        needToReturnNull: true,
      );

  /// Converts the value to a num using [_UniversalConvertor._toNum].
  num toNumValue() => _UniversalConvertor.anythingToAnything<num>(this) ?? 0;

  /// Converts the value to a nullable num using [_UniversalConvertor._toNum].
  num? toNullableNumValue() =>
      _UniversalConvertor.anythingToAnything<num>(this, needToReturnNull: true);

  /// Converts the value to a bool using [_UniversalConvertor._toBool].
  bool toBoolValue() =>
      _UniversalConvertor.anythingToAnything<bool>(this) ?? false;

  /// Converts the value to a nullable bool using [_UniversalConvertor._toBool].
  bool? toNullableBoolValue() => _UniversalConvertor.anythingToAnything<bool>(
    this,
    needToReturnNull: true,
  );

  /// Converts the value to a DateTime using [_UniversalConvertor._toDateTime].
  DateTime toDateTimeValue() =>
      _UniversalConvertor.anythingToAnything<DateTime>(this) ?? DateTime(1970);

  /// Converts the value to a nullable DateTime using [_UniversalConvertor._toDateTime].
  DateTime? toNullableDateTimeValue() =>
      _UniversalConvertor.anythingToAnything<DateTime>(
        this,
        needToReturnNull: true,
      );
}

class DynamicConverter {
  static T? toAnything<T>(dynamic value) =>
      _UniversalConvertor.anythingToAnything<T>(value);

  static String toStringValue(dynamic value) =>
      _UniversalConvertor.anythingToAnything<String>(value) ?? '';

  static String? toNullableStringValue(dynamic value) =>
      _UniversalConvertor.anythingToAnything<String>(
        value,
        needToReturnNull: true,
      );

  static num toNumValue(dynamic value) =>
      _UniversalConvertor.anythingToAnything<num>(value) ?? 0;

  static num? toNullableNumValue(dynamic value) =>
      _UniversalConvertor.anythingToAnything<num>(
        value,
        needToReturnNull: true,
      );

  static bool toBoolValue(dynamic value) =>
      _UniversalConvertor.anythingToAnything<bool>(value) ?? false;

  static bool? toNullableBoolValue(dynamic value) =>
      _UniversalConvertor.anythingToAnything<bool>(
        value,
        needToReturnNull: true,
      );

  static DateTime toDateTimeValue(dynamic value) =>
      _UniversalConvertor.anythingToAnything<DateTime>(value) ?? DateTime(1970);

  static DateTime? toNullableDateTimeValue(dynamic value) =>
      _UniversalConvertor.anythingToAnything<DateTime>(
        value,
        needToReturnNull: true,
      );
}
