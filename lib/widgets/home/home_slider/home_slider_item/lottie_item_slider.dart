// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

// Project imports:
import '../../../../controllers/home/dashboard_controller.dart';
import '../../../../controllers/theme_controller.dart';
import '../../../../controllers/utils/size_controller.dart';
import '../../../../global_configs.dart';
import '../../../../models/slider/app_content_slider.dart';
import '../../../../res/key/all_controllers_key.dart';

class LottieItemSlider extends StatefulWidget {
  final AppContentSlider appContentSlider;
  const LottieItemSlider({super.key, required this.appContentSlider});

  @override
  State<LottieItemSlider> createState() => _LottieItemSliderState();
}

class _LottieItemSliderState extends State<LottieItemSlider> {
  ThemeController themeController = Get.find(
    tag: AllControllersKey.themeControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var width = SizeController().getWidthOfScreen(context);

    return SizedBox(
      width: width,
      height: DashboardController.fixedDashBoardSliderHeight,
      child: ClipRRect(
        borderRadius: globalBorderRadius * 2,
        child: Center(
          child: Lottie.network(
            themeController.currentTheme == ThemeMode.light
                ? widget.appContentSlider.lightContentUrl ?? ''
                : widget.appContentSlider.darkContentUrl ?? '',
            repeat: true,
          ),
        ),
      ),
    );
  }
}
