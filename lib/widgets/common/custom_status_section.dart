// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../models/status.dart';
import '../../res/common/color_scheme_finder.dart';
import '../../res/enum/status_types.dart';

//this widget is for showing the status of a purchase
//it's a new widget and we will gradually replace the old status we use in the app with this one
class CustomStatusSection extends StatefulWidget {
  final Status status;

  const CustomStatusSection({super.key, required this.status});

  @override
  State<CustomStatusSection> createState() => _CustomStatusSectionState();
}

class _CustomStatusSectionState extends State<CustomStatusSection> {
  Color? backgroundColor;
  Color? textColor;
  Color? borderColor;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    switch (widget.status.type) {
      case StatusType.error:
        backgroundColor = ColorSchemeFinder().customColorsFinder().redContainer;
        textColor = ColorSchemeFinder().customColorsFinder().onRedContainer;
        borderColor = ColorSchemeFinder().customColorsFinder().redBorder;
        break;
      case StatusType.success:
        backgroundColor = ColorSchemeFinder()
            .customColorsFinder()
            .greenContainer;
        textColor = ColorSchemeFinder().customColorsFinder().onGreenContainer;
        borderColor = ColorSchemeFinder().customColorsFinder().greenBorder;
        break;
      case StatusType.warning:
        backgroundColor = ColorSchemeFinder()
            .customColorsFinder()
            .yellowContainer;
        textColor = ColorSchemeFinder().customColorsFinder().onYellowContainer;
        borderColor = ColorSchemeFinder().customColorsFinder().yellowBorder;
        break;
      case StatusType.inProgress:
        backgroundColor = ColorSchemeFinder()
            .customColorsFinder()
            .blueContainer;
        textColor = ColorSchemeFinder().customColorsFinder().onBlueContainer;
        borderColor = ColorSchemeFinder().customColorsFinder().blueBorder;
        break;
      case StatusType.info:
        //TODO: fix when color is ready
        backgroundColor = theme.colorScheme.surfaceContainer;
        textColor = theme.colorScheme.outline;
        borderColor = theme.colorScheme.outlineVariant;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: globalBorderRadius,
        border: Border.all(width: 1, color: borderColor ?? Colors.transparent),
      ),
      child: SizedBox(
        child: Padding(
          padding: globalMargin * 2,
          child: Column(
            children: [
              const SizedBox(height: 4),
              Text(
                widget.status.status.name.tr,
                style: theme.textTheme.bodySmall?.copyWith(color: textColor),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}
