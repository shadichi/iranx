// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../controllers/routes/app_navigator.dart';
import '../../../../models/route/routes_name.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../controllers/theme_controller.dart';
import '/../global_configs.dart';
import '/../models/slider/app_image_slider.dart';
import '/../res/common/color_scheme.dart';
import '/../res/enum/slider_type.dart';
import '/../res/key/all_controllers_key.dart';
import 'custom_item_slider.dart';
import 'image_item_slider.dart';
import 'lottie_item_slider.dart';

class ItemSliderSection extends StatefulWidget {
  final AppImageSlider appImageSlider;

  const ItemSliderSection({super.key, required this.appImageSlider});

  @override
  State<StatefulWidget> createState() => ItemSliderSectionState();
}

class ItemSliderSectionState extends State<ItemSliderSection> {
  ThemeController themeController = Get.find(
    tag: AllControllersKey.themeControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  Widget get _buildSliderItem {
    switch (widget.appImageSlider.sliderType) {
      case SliderType.image:
        return ImageItemSlider(
          appContentSlider: widget.appImageSlider.appContentSlider,
        );
      case SliderType.gif:
        return ImageItemSlider(
          appContentSlider: widget.appImageSlider.appContentSlider,
        );
      case SliderType.lottie:
        return LottieItemSlider(
          appContentSlider: widget.appImageSlider.appContentSlider,
        );
      case SliderType.custom:
        return Container(
          padding: globalMarginAll * 4,
          decoration: BoxDecoration(color: lightColorScheme.primary),
          child: CustomItemSlider(
            appContentSlider: widget.appImageSlider.appContentSlider,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () {
        if (widget.appImageSlider.customRoute != null) {
          if (widget.appImageSlider.needAuth && !authController.isAuth) {
            // Navigate to login screen if not authenticated
            authController.navigateToAuthScreen(context: context);
          } else {
            AppNavigator.go(
              route:
                  widget.appImageSlider.customRoute ??
                  '/${RoutesName.marketScreen}',
              extra: {
                'isComeFromOtherMainPages': 'true',
                'source': AppNavigator.getCurrentUrl(),
              },
            );
          }
        }
      },
      child: _buildSliderItem,
    );
  }
}
