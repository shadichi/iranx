// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../res/iconsax.dart';

class MiniCustomErrorWidget extends StatelessWidget {
  final String? text;
  final VoidCallback onRetry;
  final MainAxisAlignment? rowMainAxisAlignment;
  final MainAxisSize? mainAxisSize;
  final Color? textColor;
  final OutlinedBorder? shape;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? iconSize;

  const MiniCustomErrorWidget({
    super.key,
    this.text,
    required this.onRetry,
    this.rowMainAxisAlignment,
    this.mainAxisSize,
    this.textColor,
    this.shape,
    this.padding,
    this.height,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return SizedBox(
      height: height,
      child: Row(
        mainAxisSize: mainAxisSize ?? MainAxisSize.max,
        mainAxisAlignment: rowMainAxisAlignment ?? MainAxisAlignment.center,
        children: [
          TextButton.icon(
            style: TextButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: shape,
              padding: padding,
            ),
            onPressed: onRetry,
            label: Text(
              text ?? 'try_again'.tr,
              style: theme.textTheme.bodySmall!.copyWith(
                color: textColor ?? theme.colorScheme.primary,
              ),
            ),
            icon: Icon(
              Iconsax.refresh_linear,
              size: iconSize ?? 20,
              color: textColor ?? theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
