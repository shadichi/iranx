// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../res/key/all_controllers_key.dart';
import '/../controllers/theme_controller.dart';
import '/../res/iconsax.dart';

class SwitchThemeIcon extends StatefulWidget {
  const SwitchThemeIcon({super.key});

  @override
  State<SwitchThemeIcon> createState() => _SwitchThemeIconState();
}

class _SwitchThemeIconState extends State<SwitchThemeIcon> {
  ThemeController themeController = Get.find(
    tag: AllControllersKey.themeControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        // Switch theme
        await themeController.switchTheme();
        setState(() {});
      },
      icon: Icon(
        themeController.currentTheme == ThemeMode.dark
            ? Iconsax.sun_1_linear
            : Iconsax.moon_linear,
      ),
    );
  }
}
