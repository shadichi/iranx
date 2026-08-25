// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:get/get_rx/src/rx_typedefs/rx_typedefs.dart';

// Project imports:
import '../../res/iconsax.dart';
import '/../global_configs.dart';
import '/../res/common/color_scheme_finder.dart';
import '/../res/enum/notification_type.dart';

class CustomInAppNotification extends StatefulWidget {
  final String messageText;
  final NotificationType type;
  final Callback? clickAction;
  final VoidCallback? onDismiss;

  const CustomInAppNotification({
    super.key,
    this.clickAction,
    required this.type,
    required this.messageText,
    this.onDismiss,
  });

  @override
  State<CustomInAppNotification> createState() =>
      _CustomInAppNotificationState();
}

class _CustomInAppNotificationState extends State<CustomInAppNotification> {
  //background color of notification icon
  Color? backColor;

  //create notification icon base on type
  Widget notificationIcon() {
    var theme = Theme.of(context);

    //result icon
    Widget icon;

    //size of icon
    double iconSize = 20;

    switch (widget.type) {
      case NotificationType.authorization:
        backColor = ColorSchemeFinder()
            .customColorsFinder()
            .secondaryContainerVariant;
        icon = Icon(
          size: iconSize,
          Iconsax.finger_scan_linear,
          color: theme.colorScheme.primary,
        );
      case NotificationType.order:
        backColor = ColorSchemeFinder()
            .customColorsFinder()
            .yellowContainer
            ?.withValues(alpha: 0.4);
        icon = Icon(
          size: iconSize,
          Iconsax.shopping_cart_linear,
          color: theme.colorScheme.tertiary,
        );
      case NotificationType.poll:
        backColor = ColorSchemeFinder()
            .customColorsFinder()
            .secondaryContainerVariant;
        icon = Icon(
          size: iconSize,
          Iconsax.message_minus_linear,
          color: theme.colorScheme.primary,
        );
      case NotificationType.support:
        backColor = ColorSchemeFinder().customColorsFinder().greenContainer;
        icon = Icon(
          size: iconSize,
          Iconsax.message_linear,
          color: ColorSchemeFinder().customColorsFinder().greenBorder,
        );
      case NotificationType.increase_crypto:
        backColor = ColorSchemeFinder().customColorsFinder().greenContainer;
        icon = Icon(
          size: iconSize,
          Iconsax.trend_up_linear,
          color: ColorSchemeFinder().customColorsFinder().greenBorder,
        );
      case NotificationType.decrease_crypto:
        backColor = ColorSchemeFinder().customColorsFinder().redContainer;
        icon = Icon(
          size: iconSize,
          Iconsax.trend_down_linear,
          color: ColorSchemeFinder().customColorsFinder().redBorder,
        );
      case NotificationType.ads:
        backColor = theme.colorScheme.tertiaryContainer;
        icon = Icon(
          size: iconSize,
          Iconsax.alarm_linear,
          color: ColorSchemeFinder().customColorsFinder().yellowBorder,
        );

      case NotificationType.inform:
        backColor = ColorSchemeFinder()
            .customColorsFinder()
            .secondaryContainerVariant;
        icon = Icon(
          size: iconSize,
          Iconsax.notification_linear,
          color: theme.colorScheme.primary,
        );
    }

    return Container(
      padding: globalMarginAll,
      decoration: BoxDecoration(color: backColor, shape: BoxShape.circle),
      child: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.vertical,
      child: Container(
        padding: globalMargin * 2,
        margin: globalMarginAll * 3,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: globalBorderRadius,
        ),
        child: Column(
          children: [
            const SizedBox(height: 15),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      notificationIcon(),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          widget.messageText,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w400,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                if (widget.clickAction != null) ...[
                  InkWell(
                    onTap: widget.clickAction,
                    child: Text(
                      'observe'.tr,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
