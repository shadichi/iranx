// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../controllers/utils/text_controller.dart';
import '../../global_configs.dart';

class CustomBadge extends StatelessWidget {
  final String badgeNumber;
  final Widget? badge;
  final Widget child;
  final EdgeInsets padding;
  final double? topPositionedValue;
  final double? rightPositionedValue;

  const CustomBadge({
    super.key,
    required this.badgeNumber,
    required this.child,
    this.badge,
    this.padding = EdgeInsets.zero,
    this.topPositionedValue = 0,
    this.rightPositionedValue = 0,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Padding(padding: padding, child: child),
        if (badgeNumber != "0")
          Positioned(
            top: topPositionedValue,
            right: rightPositionedValue,
            child: badge != null
                ? badge!
                : Container(
                    height: 22,
                    width: badgeNumber.length > 2 ? 40 : 22,
                    padding: globalMarginAll,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error,
                      borderRadius: globalBorderRadius * 4,
                    ),
                    child: Center(
                      child: Text(
                        TextsController().convertDigitsByLocale(badgeNumber),
                        textAlign: TextAlign.center,
                        textDirection: TextsController()
                            .getReverseDirectionByLocale(),
                        style: theme.textTheme.labelSmall!.copyWith(
                          color: theme.colorScheme.onError,
                        ),
                      ),
                    ),
                  ),
          ),
      ],
    );
  }
}
