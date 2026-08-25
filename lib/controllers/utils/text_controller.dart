// Dart imports:
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:shimmer/shimmer.dart';

// Project imports:
import '../../res/enum/custom_snackbar_position.dart';
import '../../widgets/common/snack_bars.dart';

class TextsController {
  Locale? currentLocale = Get.locale;

  String correctDateTimeType(int number) {
    //we should send month and days  that are less than 10 like 01,02 to backend but our picker set it like 1,2
    //here we add 0 before numbers less than 10
    if (number < 10) {
      return '0$number';
    } else {
      return number.toString();
    }
  }

  String convertDigitsByLocale(String text) {
    if (currentLocale!.languageCode == 'fa' ||
        currentLocale!.languageCode == 'ar') {
      return text.toPersianDigit();
    }
    return text.toEnglishDigit();
  }

  String convertDateByLocale(
    Jalali jalaliDate, {
    bool isGeorgianNeeded = false,
  }) {
    if (currentLocale!.languageCode == 'fa' && !isGeorgianNeeded) {
      return '${jalaliDate.year}/${jalaliDate.month}/${jalaliDate.day}';
    }
    Gregorian gregorianDate = jalaliDate.toGregorian();
    return '${gregorianDate.year}/${gregorianDate.month}/${gregorianDate.day}';
  }

  String parseDate({required DateTime date}) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Formats a [Duration] into a string with the format "HH:mm:ss",
  /// padding hours, minutes, and seconds with leading zeros if needed.
  ///
  /// Example:
  /// ```
  /// Duration duration = Duration(hours: 2, minutes: 5, seconds: 9);
  /// String formatted = formatDurationAsHms(duration); // "02:05:09"
  /// ```
  String formatDurationAsHms(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return convertDigitsByLocale('$hours:$minutes:$seconds');
  }

  /// Converts a local phone number to an international format using the provided country code.
  ///
  /// If the phone number starts with '0', it replaces the leading '0' with the given country code
  /// prefixed by '+'. For example, if `phone` is '09123456789' and `countryCode` is '98',
  /// the function will return '+989123456789'.
  ///
  /// If the phone number does not start with '0', it returns the phone number unchanged.
  String convertToInternationalNumber(String phone, String countryCode) {
    if (phone.startsWith('0')) {
      return '+$countryCode${phone.substring(1)}';
    }
    // return unchanged if it does not start with 0
    return phone;
  }

  TextDirection getReverseDirectionByLocale() {
    if (currentLocale!.languageCode == 'fa' ||
        currentLocale!.languageCode == 'ar') {
      return TextDirection.ltr;
    }
    return TextDirection.rtl;
  }

  TextDirection getDirectionByLocale() {
    if (currentLocale!.languageCode == 'fa' ||
        currentLocale!.languageCode == 'ar') {
      return TextDirection.rtl;
    }
    return TextDirection.ltr;
  }

  //Convert milliseconds to DateTime
  String convertMillisToJalali(
    int milliseconds, {
    bool needTime = true,
    bool needDate = true,
  }) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);

    Jalali jalaliDate = Jalali.fromDateTime(dateTime);

    //Use formatter for a structured date format and return month name in persian
    final f = jalaliDate.formatter;
    String formattedDate = '${f.d} ${f.mN} ${f.yyyy}';

    String formattedTime =
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';

    if (!needTime) {
      return convertDigitsByLocale(formattedDate);
    } else if (!needDate) {
      return '${'hour'.tr} ${convertDigitsByLocale(formattedTime)}';
    } else {
      return convertDigitsByLocale(
        '$formattedDate ${'hour'.tr} $formattedTime',
      );
    }
  }

  String textCorrector(String rawText) {
    String result = rawText.replaceAll(RegExp(' +'), ' ').trim();
    return result;
  }

  Alignment getLocaleAlignment() {
    if (currentLocale!.languageCode == 'fa' ||
        currentLocale!.languageCode == 'ar') {
      return Alignment.centerRight;
    } else {
      return Alignment.centerLeft;
    }
  }

  Alignment getReverseLocaleAlignment() {
    if (currentLocale!.languageCode == 'fa' ||
        currentLocale!.languageCode == 'ar') {
      return Alignment.centerLeft;
    } else {
      return Alignment.centerRight;
    }
  }

  ShimmerDirection getReverseShimmerDirectionByLocale() {
    if (currentLocale!.languageCode == 'fa' ||
        currentLocale!.languageCode == 'ar') {
      return ShimmerDirection.ltr;
    }
    return ShimmerDirection.rtl;
  }

  ShimmerDirection getShimmerDirectionByLocale() {
    if (currentLocale!.languageCode == 'fa' ||
        currentLocale!.languageCode == 'ar') {
      return ShimmerDirection.rtl;
    }
    return ShimmerDirection.ltr;
  }

  // remove unnecessary zeros after decimal point
  String removeTrailingZeros(String value) {
    int decimalSeparatorIndex = value.indexOf('.');
    if (decimalSeparatorIndex != -1) {
      value = value.replaceAll(RegExp(r'0*$'), '');
      if (value.endsWith('.')) {
        value = value.substring(0, value.length - 1);
      }
    }
    return value;
  }

  String idFromRedirectUrl(String redirectUrl) {
    String factorId = redirectUrl.split('/').last;
    return factorId;
  }

  String htmlParser(String text) {
    RegExp htmlRegExp = RegExp(
      r"<[^>]*>",
      multiLine: true,
      caseSensitive: true,
    );
    return text.replaceAll(htmlRegExp, '');
  }

  Future<bool> copyTextToClipboard(
    String text, {
    bool needToShowSuccessSnackBar = true,
    BuildContext? context,
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (needToShowSuccessSnackBar && context != null) {
      showSnackBar(
        title: 'success'.tr,
        message: 'content_copied'.tr,
        type: SnackBarType.success,
      );
    }
    return true;
  }

  //remove desired number of digit
  double cutDigitsAfterDot(num number) {
    int digitToCut = 0;
    if (number >= 1 && number < 10) {
      digitToCut = 1;
    } else if (number < 1 && number >= 0) {
      digitToCut = 4;
    }
    return double.tryParse(number.toStringAsFixed(digitToCut)) ?? 0.0;
  }

  String extractTimeFromDateTime(DateTime dateTime) {
    String hour = correctDateTimeType(dateTime.hour);
    String min = correctDateTimeType(dateTime.minute);
    return '$hour:$min';
  }

  int? decimalCount(num? number) {
    String numberAsString = '';
    if (number == null) {
      numberAsString = "0.100000000000";
    } else {
      numberAsString = number.toString();
    }

    // String Contains Decimal
    if (numberAsString.contains(".")) {
      final tradeDecimal = numberAsString.split(".")[1].length;
      return tradeDecimal;
    }
    return null;
  }

  String camelCaseToUnderscore(String input) {
    String result = input
        .replaceAllMapped(
          RegExp(r'(?<!^)[A-Z]'),
          (Match match) => '_${match.group(0)}',
        )
        .toLowerCase();
    return result;
  }

  /// Splits the given stock label text into three parts:
  /// 1. The product description before the keyword
  /// 2. The product description after the keyword
  /// 3. The keyword itself
  ///
  /// The function iterates over a list of predefined keywords and returns
  /// the split text as soon as a match is found.
  ///
  /// If no keyword is found, the whole text is returned as 'this_product'
  Map<String, String> splitStockLabelByKeyword(String text) {
    //given example
    //text: 'این محصول در حال حاضر ناموجود می‌باشد.'
    //keyword: 'ناموجود'
    //return: {
    //  'this_product': 'این محصول در حال حاضر ',
    //  'with_be_stocked': 'می‌باشد.',
    //  'keyword: 'ناموجود'
    //}

    //FIXME: maybe oneday get from api :)
    List<String> keywords = [
      'موقتا غیرفعال',
      'فروش ویژه',
      'تحویل فوری',
      'لیست شده',
      'محدودیت خرید/فروش',
      'محدودیت خرید',
      'محدودیت فروش',
      'به‌زودی',
      'به زودی',
      'ناموجود',
      'لیست',
    ];

    String leftDescription = '';
    String rightDescription = text;
    String keywordText = '';

    for (var keyword in keywords) {
      if (text.contains(keyword)) {
        int index = text.indexOf(keyword);
        rightDescription = text.substring(0, index).trim();
        leftDescription = text.substring(index + keyword.length).trim();
        keywordText = keyword;

        //return the split text as soon as a match is found
        return {
          'this_product': rightDescription,
          'with_be_stocked': leftDescription,
          'keyword': keywordText,
        };
      }
    }

    //if no keyword not found, return the whole text as 'this_product'
    return {'this_product': text, 'with_be_stocked': '', 'keyword': ''};
  }

  /// Generates a random key of a given length.
  ///
  /// The key is generated using the English alphabet (both uppercase and
  /// lowercase) and the numbers 0-9. The default length is 32 characters.
  ///
  /// The generated key is a string of the given length, with each character
  /// chosen randomly from the set of possible characters.
  String generateRandomKey({int length = 32}) {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  /// Formats the given [value] string and updates the provided [controller] with the result.
  ///
  /// This method supports:
  /// - [needSeRagham]: Adds thousand separators (e.g., "1,000") for better readability
  ///
  /// The formatted value is then assigned to the [controller] and the cursor is moved to the end.
  ///
  /// Example:
  ///   Input: "1234567"
  ///   Output in TextField (Persian, with separators): "۱,۲۳۴,۵۶۷"
  ///
  /// Use this to localize and format numeric input fields in real-time (e.g. prices, amounts).
  void formatTextFieldNumber({
    required String value,
    required TextEditingController controller,
    bool needSeRagham = false,
  }) {
    String newText = value.toEnglishDigit();

    if (needSeRagham) newText = newText.seRagham();

    controller.value = TextEditingValue(
      text: newText,
      // Set the cursor to the end of the formatted text
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

extension StringSeRaghamExtension on String {
  ///convert 123456789 to 123,456,789
  String customSeRagham({String separator = ","}) {
    if (contains('.')) {
      // If the input contains a decimal point
      List<String> parts = split('.');
      String integerPart = parts[0];
      String decimalPart = parts[1];
      String formattedIntegerPart = NumberUtility.seRagham(
        integerPart,
        separator: separator,
      );
      return '$formattedIntegerPart.$decimalPart';
    } else {
      // If the input doesn't contain a decimal point
      return NumberUtility.seRagham(this, separator: separator);
    }
  }

  ///convert 123,456,789 to 123456789
  String removeSeRagham({String separator = ","}) {
    // Remove all occurrences of the separator from the formatted string
    return replaceAll(separator, '');
  }

  /// Converts rial value to toman by dividing by 10
  /// Returns the result as a string with maximum precision
  String toToman({int maxDigits = 0}) {
    var parsedNum = num.tryParse(this) ?? 0;
    var result = (parsedNum / 10).toStringAsFixed(maxDigits);
    return result;
  }

  /// Formats a card number by inserting a hyphen after every group of four digits.
  ///
  /// This method processes the string by using a regular expression to match
  /// every four characters and appending a hyphen (`-`) after each group.
  /// It ensures that there is no trailing hyphen at the end of the formatted string.
  ///
  /// Returns:
  /// A reformatted string where the card number is segmented into groups of four
  /// digits, separated by hyphens.
  String formatCardNumber({bool withSpace = true}) {
    final result = replaceAllMapped(
      RegExp(r'.{4}'),
      (match) => "${match.group(0)}-",
    ).replaceAll(RegExp(r'-$'), '');
    if (withSpace) {
      return result.replaceAll("-", "  "); // Remove the trailing hyphen
    }
    return result;
  }

  /// Converts toman value to rial by multiplying by 10
  /// Returns the result as a string with maximum precision
  String toRial({int maxDigits = 0}) {
    var parsedNum = num.tryParse(this) ?? 0;
    var result = (parsedNum * 10).toStringWithMaxPrecision(
      maxDigits: maxDigits,
    );
    return result;
  }

  String replaceMiddleWithStars() {
    if (length < 3) {
      return this; // Return the original string if it has less than 3 characters
    }

    final midIndex = (length / 2).floor(); // Calculate the middle index

    // Extract the substring with the middle characters and replace them with stars
    final modifiedString = replaceRange(midIndex - 1, midIndex + 2, '***');

    return modifiedString;
  }
}

//format the text inputs in crypto details screen - crypto text-field
class CustomInputFormatter extends TextInputFormatter {
  final RegExp _regex;

  //get persian and english number and comma and decimal dot and numberOfAllowedDecimalDigits after decimal
  //if numberOfAllowedDecimalDigits was zero only get persian and english number and comma
  CustomInputFormatter(int numberOfAllowedDecimalDigits)
    : _regex = numberOfAllowedDecimalDigits == 0
          ? RegExp(r'^(?:[۰-۹0-9]+(?:,[۰-۹0-9]+)*)?$')
          : RegExp(
              r'^(?:[۰-۹0-9]+(?:,[۰-۹0-9]+)*(?:\.[۰-۹0-9]{0,' +
                  numberOfAllowedDecimalDigits.toString() +
                  r'})?)?$',
            );

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_regex.hasMatch(newValue.text)) {
      return newValue;
    }
    return oldValue;
  }
}

// if a whole number, rounded to a string;
// if it has decimals, unnecessary trailing zeros are removed using regex or, if specified, it's formatted with a certain number of decimal places using toStringAsFixed.
extension ToString on num {
  String toStringWithMaxPrecision({int? maxDigits}) {
    if (round() == this) {
      return round().toString();
    } else {
      if (maxDigits == null) {
        return toString().replaceAll(RegExp(r'([.]*0)(?!.*\d)'), "");
      } else {
        return toStringAsFixed(
          maxDigits,
        ).replaceAll(RegExp(r'([.]*0)(?!.*\d)'), "");
      }
    }
  }

  /// Converts rial value to toman by dividing by 10
  /// Returns the result as a string with maximum precision
  String toToman({int maxDigits = 0}) => (this / 10).toStringAsFixed(maxDigits);
}

extension TakeIf<T> on T {
  /// Returns the value if the condition is true, otherwise returns null.
  T? takeIf(bool Function(T) condition) => condition(this) ? this : null;
}

extension Let<T> on T {
  /// Executes a block of code with the value as its argument and returns the result.
  R let<R>(R Function(T) block) => block(this);
}
