// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../res/iconsax.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../models/alert/alert.dart';
import '/../models/alert/alert_type.dart';
import '/../res/common/color_scheme_finder.dart';
import '/../res/enum/alert_types.dart';

class CustomAlert extends StatefulWidget {
  final AlertType alertType;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final bool needIcon;
  final bool isDismissible;
  final bool needTitle;
  final bool needBackground;
  final bool needCloseButton;

  const CustomAlert({
    super.key,
    required this.alertType,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.onDismiss,
    this.needIcon = true,
    this.isDismissible = true,
    this.needTitle = true,
    this.needBackground = true,
    this.needCloseButton = false,
  });

  @override
  State<CustomAlert> createState() => _CustomAlertState();
}

class _CustomAlertState extends State<CustomAlert> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    Alert? alert;

    switch (widget.alertType.type) {
      case AlertTypes.fail:
        {
          alert = Alert(
            textColor: theme.colorScheme.onErrorContainer,
            buttonBackground: theme.colorScheme.errorContainer,
            buttonTextColor: theme.colorScheme.onErrorContainer,
            bgColor: ColorSchemeFinder()
                .customColorsFinder()
                .redContainer
                ?.withValues(alpha: 0.6),
            borderColor: ColorSchemeFinder().customColorsFinder().redBorder,
            icon: Iconsax.forbidden_2_linear,
          );
        }
      case AlertTypes.warning:
        {
          alert = Alert(
            textColor: ColorSchemeFinder()
                .customColorsFinder()
                .onYellowContainer,
            bgColor: ColorSchemeFinder()
                .customColorsFinder()
                .yellowContainer
                ?.withValues(alpha: 0.4),
            buttonBackground: theme.colorScheme.tertiaryContainer,
            buttonTextColor: ColorSchemeFinder()
                .customColorsFinder()
                .onYellowContainer,
            borderColor: theme.colorScheme.tertiary,
            icon: Iconsax.danger_linear,
          );
        }
      case AlertTypes.information:
        {
          alert = Alert(
            textColor: ColorSchemeFinder().customColorsFinder().onBlueContainer,
            bgColor: ColorSchemeFinder().customColorsFinder().blueContainer,
            buttonBackground: ColorSchemeFinder()
                .customColorsFinder()
                .secondaryContainerVariant,
            buttonTextColor: ColorSchemeFinder()
                .customColorsFinder()
                .onBlueContainer,
            borderColor: ColorSchemeFinder().customColorsFinder().blueBorder,
            icon: Iconsax.info_circle_linear,
          );
        }
      case AlertTypes.success:
        {
          alert = Alert(
            textColor: ColorSchemeFinder()
                .customColorsFinder()
                .onSuccessContainer,
            bgColor: ColorSchemeFinder().customColorsFinder().greenContainer,
            buttonBackground: ColorSchemeFinder()
                .customColorsFinder()
                .successContainer
                ?.withValues(alpha: 0.5),
            buttonTextColor: ColorSchemeFinder()
                .customColorsFinder()
                .onSuccessContainer,
            borderColor: ColorSchemeFinder().customColorsFinder().greenBorder,
            icon: Iconsax.tick_circle_linear,
          );
        }
      case AlertTypes.neutral:
        {
          alert = Alert(
            textColor: theme.colorScheme.onSecondaryContainer,
            bgColor: theme.colorScheme.surfaceContainerLow,
            buttonBackground: theme.colorScheme.surfaceContainer,
            buttonTextColor: theme.colorScheme.onSecondaryContainer,
            borderColor: theme.colorScheme.outlineVariant,
            icon: Iconsax.info_circle_linear,
          );
        }
    }

    return InkWell(
      onTap: widget.onTap,
      child: Padding(
        padding: widget.padding,
        child: Dismissible(
          key: UniqueKey(),
          direction: widget.isDismissible
              ? DismissDirection.horizontal
              : DismissDirection.none,
          onDismissed: (_) {
            if (widget.onDismiss != null) {
              widget.onDismiss!();
            }
          },
          child: Container(
            width: width,
            padding: globalMargin * 3,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius,
              color: widget.needBackground
                  ? Color.alphaBlend(
                      alert.bgColor ?? Colors.transparent,
                      theme.colorScheme.surface,
                    )
                  : Colors.transparent,
              border: widget.needBackground && alert.borderColor != null
                  ? Border.all(color: alert.borderColor!)
                  : null,
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.needIcon)
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: alert.buttonBackground,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          size: 24,
                          alert.icon,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.needTitle) ...[
                            Text(
                              widget.alertType.alertTitle,
                              style: theme.textTheme.titleMedium!.copyWith(
                                color: alert.textColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          Text(
                            widget.alertType.alertDesc,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: alert.textColor,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.needCloseButton) ...[
                      InkWell(
                        onTap: () {
                          if (widget.onDismiss != null) {
                            widget.onDismiss!();
                          }
                        },
                        child: Row(
                          children: [
                            const SizedBox(width: 8),
                            Icon(
                              size: 20,
                              Iconsax.close_circle_linear,
                              color: theme.colorScheme.onSurface,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                if (widget.alertType.button != null) ...[
                  SizedBox(
                    width: width,
                    child: FilledButton(
                      onPressed: widget.onTap,
                      style: ButtonStyle(
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: globalBorderRadius,
                          ),
                        ),
                        backgroundColor: WidgetStateProperty.all<Color>(
                          alert.buttonBackground!,
                        ),
                      ),
                      child: Text(
                        widget.alertType.button ?? "",
                        style: theme.textTheme.labelLarge!.copyWith(
                          color: alert.buttonTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
