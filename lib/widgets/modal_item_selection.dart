// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';

// Project imports:
import '/../global_configs.dart';
import '/../res/iconsax.dart';
import 'support/unread_ticker_count.dart';

class ModalItemSelection extends StatelessWidget {
  final IconData? icon;
  final String? svgPicture;
  final String itemTitle;
  final Color? itemTitleColor;
  final GestureTapCallback? onTap;
  final bool needUnreadCount;
  final bool needDivider;
  final SizedBox? space;
  final bool needTrailingIcon;
  final bool isDeactivate;

  //if add this do not need to add item Title
  final Widget? extraWidget;

  const ModalItemSelection({
    super.key,
    this.icon,
    this.svgPicture,
    this.onTap,
    required this.itemTitle,
    this.itemTitleColor,
    this.needUnreadCount = false,
    this.needDivider = true,
    this.space,
    this.needTrailingIcon = true,
    this.extraWidget,
    this.isDeactivate = false,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    var itemOpacity = isDeactivate ? 0.3 : 1.0;

    return InkWell(
      onTap: onTap == null
          ? null
          : () {
              if (!isDeactivate) {
                onTap!();
              }
            },
      splashColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
      highlightColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: globalMarginAll * 4,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (space != null) ...[space!],
                svgPicture != null
                    ? Opacity(
                        opacity: itemOpacity,
                        child: SvgPicture.asset(svgPicture ?? '', width: 24),
                      )
                    : Opacity(
                        opacity: itemOpacity,
                        child: Icon(
                          icon,
                          color: theme.colorScheme.outline,
                          size: 24,
                        ),
                      ),
                const SizedBox(width: 8),
                Expanded(
                  child: Opacity(
                    opacity: itemOpacity,
                    child: Text(
                      itemTitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: itemTitleColor ?? theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                if (extraWidget != null) ...[
                  extraWidget ?? const SizedBox.shrink(),
                ],
                if (needUnreadCount) ...[
                  const UnreadTicketCount(),
                  const SizedBox(width: 8),
                ],
                if (needTrailingIcon)
                  Icon(
                    Iconsax.arrow_left_2_linear,
                    color: theme.colorScheme.outline,
                    size: 24,
                  ),
              ],
            ),
          ),
          if (needDivider) ...[
            const SizedBox(width: 16),
            Divider(
              height: 0,
              thickness: 1,
              color: theme.colorScheme.secondaryContainer.withValues(
                alpha: 0.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
