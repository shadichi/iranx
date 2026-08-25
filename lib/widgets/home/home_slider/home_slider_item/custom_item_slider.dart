// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';

// Project imports:
import '/../controllers/theme_controller.dart';
import '/../global_configs.dart';
import '/../models/slider/app_content_slider.dart';
import '/../res/common/color_scheme.dart';
import '/../res/common/strapi_styles.dart';
import '/../res/key/all_controllers_key.dart';

class CustomItemSlider extends StatefulWidget {
  final AppContentSlider appContentSlider;

  const CustomItemSlider({super.key, required this.appContentSlider});

  @override
  State<CustomItemSlider> createState() => _CustomItemSliderState();
}

class _CustomItemSliderState extends State<CustomItemSlider> {
  ThemeController themeController = Get.find(
    tag: AllControllersKey.themeControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.appContentSlider.title != null)
          HtmlWidget(
            widget.appContentSlider.title ?? '',
            customStylesBuilder: (element) {
              return strapiStyles(
                element: element,
                theme: theme,
                additionalStyle: {'text-align': 'center'},
              );
            },
            textStyle: TextStyle(color: lightColorScheme.onPrimary),
            onLoadingBuilder:
                (BuildContext context, element, double? loadingProgress) =>
                    const SizedBox.shrink(),
          ),
        const SizedBox(height: 16),
        if (widget.appContentSlider.description != null)
          HtmlWidget(
            widget.appContentSlider.description ?? '',
            customStylesBuilder: (element) {
              return strapiStyles(
                element: element,
                theme: theme,
                additionalStyle: {'text-align': 'center'},
              );
            },
            textStyle: TextStyle(color: lightColorScheme.onPrimary),
            onLoadingBuilder:
                (BuildContext context, element, double? loadingProgress) =>
                    const SizedBox.shrink(),
          ),
        const SizedBox(height: 22),
        if (widget.appContentSlider.buttonText != null)
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: lightColorScheme.onPrimary,
              borderRadius: globalBorderRadius * 1.5,
            ),
            padding: globalMargin * 8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.appContentSlider.buttonText ?? '',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: lightColorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
