// Flutter imports:
import 'package:flutter/material.dart';

class SizeController {
  double getHeightOfScreen(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  double getWidthOfScreen(BuildContext context) {
    return MediaQuery.of(context).size.width <= 500
        ? MediaQuery.of(context).size.width
        : 500;
  }
}
