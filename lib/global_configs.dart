// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Project imports:
import 'controllers/utils/logger_controller.dart';

EdgeInsets globalMargin = const EdgeInsets.symmetric(horizontal: 4);
EdgeInsets verticalGlobalMargin = const EdgeInsets.symmetric(vertical: 4);
EdgeInsets globalMarginAll = const EdgeInsets.all(5);
EdgeInsets symmetricMargin = const EdgeInsets.symmetric(
  horizontal: 4,
  vertical: 2,
);
BorderRadius globalBorderRadius = BorderRadius.circular(4);
double globalLetterSpacing = -3 / 100;
const String nullString = 'null';

const String errorMessageKey = 'message';

ScrollPhysics defaultScrollPhysics = kIsWeb || Platform.isIOS
    ? const BouncingScrollPhysics()
    : Platform.isAndroid
    ? const ClampingScrollPhysics()
    : const AlwaysScrollableScrollPhysics();

final customLogger = LoggerController();

/// Returns a [SystemUiOverlayStyle] based on the current theme brightness.
///
/// This function determines the appropriate status bar icon brightness and status
/// bar brightness to use, depending on whether the app's theme is light or dark.
///
/// The [context] parameter is required to access the theme data.
SystemUiOverlayStyle getSystemOverlayStyle({required BuildContext context}) {
  var systemOverlayStyle = SystemUiOverlayStyle(
    statusBarIconBrightness: Theme.of(context).brightness == Brightness.light
        ? Brightness.dark
        : Brightness.light,
    statusBarBrightness: Theme.of(context).brightness,
  );
  return systemOverlayStyle;
}
