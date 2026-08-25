// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../res/common/color_scheme.dart';
import '../res/common/input_decoration_theme.dart';
import '../res/common/text_theme.dart';
import '../res/enum/theme_types.dart';
import '../res/key/all_storages_key.dart';
import 'iran_exchange_config_manager.dart';

class ThemeController extends GetxController {
  ThemeController() {
    Future.delayed(Duration.zero, getTheme);
  }
  ThemeMode _currentTheme = ThemeMode.light;
  ThemeMode get currentTheme => _currentTheme;
  Future<void> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(AllStoragesKey.themeKey)) {
      var themeString = prefs.getString(AllStoragesKey.themeKey);

      if (themeString == ThemeTypes.light.name) {
        _currentTheme = ThemeMode.light;
      } else {
        _currentTheme = ThemeMode.dark;
      }
    } else {
      prefs.setString(AllStoragesKey.themeKey, ThemeTypes.light.name);
      _currentTheme = ThemeMode.light;
    }
    update();
  }

  Future<void> switchTheme() async {
    if (IranExchangeConfigManager.config.isSuperApp) {
      await IranExchangeConfigManager.config.themeConfig.changeTheme?.call();

      await getTheme();
      update();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await getTheme();
    if (_currentTheme == ThemeMode.light) {
      _currentTheme = ThemeMode.dark;
      prefs.setString(AllStoragesKey.themeKey, ThemeTypes.dark.name);
    } else {
      _currentTheme = ThemeMode.light;
      prefs.setString(AllStoragesKey.themeKey, ThemeTypes.light.name);
    }
    //update super app theme as well when calling update()
    update();
  }

  ThemeData getLightThemeData() => ThemeData(
    colorScheme: lightColorScheme,
    textTheme: textTheme,
    inputDecorationTheme: lightInputDecorationTheme,
    hoverColor: Colors.transparent,

    /// Navigation bar
    navigationBarTheme: NavigationBarThemeData(
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((
        Set<WidgetState> states,
      ) {
        return states.contains(WidgetState.selected)
            ? textTheme.labelMedium!.copyWith(color: lightColorScheme.primary)
            : textTheme.labelMedium!.copyWith(
                color: lightColorScheme.onSurfaceVariant,
              );
      }),
      surfaceTintColor: Colors.transparent,
      backgroundColor: lightColorScheme.surfaceContainerLow,
      indicatorColor: lightColorScheme.surfaceContainerLow,
    ),

    /// Bottom sheet
    bottomSheetTheme: BottomSheetThemeData(
      elevation: 0,
      constraints: const BoxConstraints(maxWidth: 500),
      backgroundColor: Color.alphaBlend(
        lightColorScheme.secondaryContainer.withValues(alpha: 0.3),
        lightColorScheme.surface,
      ),
    ),

    /// Makes the top and bottom dividers invisible when expanded.
    dividerColor: Colors.transparent,

    /// Make background transparent.
    expansionTileTheme: const ExpansionTileThemeData(
      backgroundColor: Colors.transparent,
      collapsedBackgroundColor: Colors.transparent,
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
    ),
    fontFamily: 'Estedad',
    appBarTheme: const AppBarTheme(centerTitle: false),
    iconButtonTheme: const IconButtonThemeData(
      style: ButtonStyle(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
      ),
    ),
  );

  ThemeData getDarkThemeData() => ThemeData(
    colorScheme: darkColorScheme,
    textTheme: textTheme,
    inputDecorationTheme: darkInputDecorationTheme,
    hoverColor: Colors.transparent,

    /// Navigation bar
    navigationBarTheme: NavigationBarThemeData(
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((
        Set<WidgetState> states,
      ) {
        return states.contains(WidgetState.selected)
            ? textTheme.labelMedium!.copyWith(color: darkColorScheme.primary)
            : textTheme.labelMedium!.copyWith(
                color: darkColorScheme.onSurfaceVariant,
              );
      }),
      surfaceTintColor: Colors.transparent,
      backgroundColor: darkColorScheme.surfaceContainerLow,
      indicatorColor: darkColorScheme.surfaceContainerLow,
    ),

    /// Bottom sheet
    bottomSheetTheme: BottomSheetThemeData(
      elevation: 0,
      constraints: const BoxConstraints(maxWidth: 500),
      backgroundColor: Color.alphaBlend(
        darkColorScheme.secondaryContainer.withValues(alpha: 0.3),
        darkColorScheme.surface,
      ),
    ),

    /// Makes the top and bottom dividers invisible when expanded.
    dividerColor: Colors.transparent,

    /// Make background transparent.
    expansionTileTheme: const ExpansionTileThemeData(
      backgroundColor: Colors.transparent,
      collapsedBackgroundColor: Colors.transparent,
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
    ),
    fontFamily: 'Estedad',
    appBarTheme: const AppBarTheme(centerTitle: false),
  );
}
