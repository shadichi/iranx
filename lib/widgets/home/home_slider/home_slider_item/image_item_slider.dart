// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../controllers/home/dashboard_controller.dart';
import '../../../../controllers/theme_controller.dart';
import '../../../../controllers/utils/size_controller.dart';
import '../../../../global_configs.dart';
import '../../../../models/slider/app_content_slider.dart';
import '../../../../res/key/all_controllers_key.dart';
import '../../../common/custom_cached_network_image.dart';

class ImageItemSlider extends StatefulWidget {
  final AppContentSlider appContentSlider;
  const ImageItemSlider({super.key, required this.appContentSlider});

  @override
  State<ImageItemSlider> createState() => _ImageItemSliderState();
}

class _ImageItemSliderState extends State<ImageItemSlider> {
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
        child: CustomCachedNetworkImage(
          imageUrl: themeController.currentTheme == ThemeMode.light
              ? widget.appContentSlider.lightContentUrl ?? ''
              : widget.appContentSlider.darkContentUrl ?? '',
          fit: BoxFit.fitWidth,
        ),
      ),
    );
  }
}
