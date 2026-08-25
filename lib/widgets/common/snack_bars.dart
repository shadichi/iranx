// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../res/common/color_scheme_finder.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/iconsax.dart';
import '../custom_snack_bar/custom_snack_bar.dart';
import '../custom_snack_bar/snack_bar_card.dart';

void showSnackBar({
  required String? title,
  required String message,
  required SnackBarType type,
  bool autoDismiss = true,
  CustomSnackbarPosition position = CustomSnackbarPosition.top,
}) {
  final BuildContext? context = Get.overlayContext;

  if (context == null) return;

  var theme = Theme.of(context);

  Color backgroundColor;
  Color textColor;
  Icon? leadingIcon;

  switch (type) {
    case SnackBarType.success:
      {
        backgroundColor = ColorSchemeFinder()
            .customColorsFinder()
            .greenContainer!;
        textColor = ColorSchemeFinder().customColorsFinder().onGreenContainer!;
        leadingIcon = Icon(
          Iconsax.tick_circle_linear,
          color: ColorSchemeFinder().customColorsFinder().onGreenContainer,
        );
      }
    case SnackBarType.fail:
      {
        backgroundColor = ColorSchemeFinder()
            .customColorsFinder()
            .redContainer!;
        textColor = ColorSchemeFinder().customColorsFinder().onRedContainer!;
        leadingIcon = Icon(
          Iconsax.forbidden_2_linear,
          color: ColorSchemeFinder().customColorsFinder().onRedContainer,
        );
      }
  }

  CustomSnackBar(
    autoDismiss: autoDismiss,
    position: position,
    builder: (context) => SnackBarCard(
      color: backgroundColor,
      leading: leadingIcon,
      title: title != null
          ? Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(color: textColor),
            )
          : const SizedBox.shrink(),
      subtitle: Text(message, style: theme.textTheme.bodyMedium),
    ),
  ).show(context);
}
