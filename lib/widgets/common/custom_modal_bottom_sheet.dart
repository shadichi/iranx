// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

// Project imports:
import '../../controllers/routes/route_helper.dart';
import '../../models/route/routes_name.dart';
import '/../global_configs.dart';

class CustomModalBottomSheet {
  final bool expand;
  final bool enableDrag;
  final bool needAnimation;
  final bool? isDismissible;
  final bool? bottomSafeArea;

  final Color? backgroundColor;

  final Widget bottomSheetModal;
  final Function(dynamic)? actionOnCloseModal;

  const CustomModalBottomSheet({
    this.expand = false,
    this.enableDrag = true,
    this.needAnimation = true,
    this.bottomSafeArea = true,
    this.isDismissible,
    this.backgroundColor,
    this.actionOnCloseModal,
    required this.bottomSheetModal,
  });

  void openBottomSheet({required BuildContext context}) {
    var theme = Theme.of(context);

    showCupertinoModalBottomSheet(
      settings: const RouteSettings(name: RoutesName.customModalBottomSheet),
      context: context,
      expand: expand,
      enableDrag: enableDrag,
      useRootNavigator: true,
      isDismissible: isDismissible,
      //350 is default Duration
      duration: Duration(
        milliseconds: RouteHelper.needAnimation && needAnimation ? 800 : 350,
      ),
      //Cubic is Like this Cubic(a, b, c, d)
      //a and b is Axis x - c and d is Axis y
      animationCurve: RouteHelper.needAnimation && needAnimation
          ? const Cubic(0.68, -0.3, 0.2, 1.15)
          : null,
      barrierColor: Colors.black.withValues(alpha: 0.52),
      builder: (context) => Material(
        child: Container(
          color: backgroundColor,
          child: SafeArea(
            bottom: bottomSafeArea ?? false,
            child: ListView(
              shrinkWrap: true,
              children: [
                // Custom header (instead of CupertinoNavigationBar)
                SizedBox(
                  height: 44,
                  child: Center(
                    child: Container(
                      width: 55,
                      height: 6,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outline.withValues(alpha: 0.4),
                        borderRadius: globalBorderRadius,
                      ),
                    ),
                  ),
                ),
                // Modal content
                bottomSheetModal,
              ],
            ),
          ),
        ),
      ),
    ).then((value) {
      if (actionOnCloseModal != null) actionOnCloseModal!(value);
    });
  }
}
