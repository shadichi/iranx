// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../models/scroll_back_to_top_params.dart';

class ScrollControllerManager extends GetxController {
  //home related
  static String homeScrollKey = 'homeKey';
  static String walletScrollKey = 'walletKey';
  static String marketScrollKey = 'marketKey';

  //wallet related
  static String walletTransactionScrollKey = 'walletTransactionKey';

  final Map<String, ScrollController> _controllers = {};

  //Get or create a scroll controller for a specific screen key
  ScrollController getController(String key) {
    _controllers.putIfAbsent(key, () => ScrollController());
    return _controllers[key] ?? ScrollController();
  }

  //Use this function to come back top in any where needed
  void scrollBackToTop({required ScrollBackToTopParams params}) {
    //only scroll to top
    if (params.index == params.currentIndex && _controllers != {}) {
      if (_controllers[params.key]!.positions.isNotEmpty) {
        _controllers[params.key]!.animateTo(
          0,
          curve: params.scrollCurve,
          duration: params.scrollDuration,
        );
      }
    }
  }

  @override
  void onClose() {
    //Dispose all scroll controllers when the controller is closed
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.onClose();
  }
}
