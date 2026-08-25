// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/theme_controller.dart';
import '/../res/key/all_controllers_key.dart';
import 'color_scheme.dart';
import 'custom_color.dart';

class ColorSchemeFinder {
  ThemeController themeController = Get.find(
    tag: AllControllersKey.themeControllerKey,
  );

  BuildContext? get _appContext {
    final BuildContext? context = Get.context;
    return (context != null && context.mounted) ? context : null;
  }

  ColorScheme colorSchemeFinder() {
    final BuildContext? context = _appContext;
    if (context != null) {
      return Theme.of(context).colorScheme;
    }
    if (themeController.currentTheme == ThemeMode.light) {
      return lightColorScheme;
    } else {
      return darkColorScheme;
    }
  }

  CustomColors customColorsFinder() {
    final BuildContext? context = _appContext;
    if (context != null) {
      return Theme.of(context).brightness == Brightness.light
          ? lightCustomColors
          : darkCustomColors;
    }
    if (themeController.currentTheme == ThemeMode.light) {
      return lightCustomColors;
    } else {
      return darkCustomColors;
    }
  }
}
