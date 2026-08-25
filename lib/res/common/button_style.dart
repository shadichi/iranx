// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';

ButtonStyle buttonStyle = ButtonStyle(
  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
    RoundedRectangleBorder(
      borderRadius: globalBorderRadius,
      //side: BorderSide(color: Colors.red),
    ),
  ),
  fixedSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
);

ButtonStyle roundedButtonStyle = ButtonStyle(
  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
    RoundedRectangleBorder(borderRadius: globalBorderRadius * 25),
  ),
  fixedSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
);
