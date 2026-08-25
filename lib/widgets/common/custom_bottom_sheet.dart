// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';

class CustomBottomSheet extends StatelessWidget {
  const CustomBottomSheet({
    super.key,
    required this.child,
    this.backgroundColor,
    this.paddingBottom,
  });

  final Widget child;
  final Color? backgroundColor;
  final double? paddingBottom;

  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: globalBorderRadius.topLeft * 7,
          topRight: globalBorderRadius.topRight * 7,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        kIsWeb
            ? 20
            : Platform.isAndroid
            ? 20
            : mediaQuery.viewInsets.bottom > 0
            ? 20
            : paddingBottom ?? 25,
      ),
      width: SizeController().getWidthOfScreen(context),
      child: Wrap(children: [child]),
    );
  }
}
