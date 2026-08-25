// Flutter imports:
import 'package:flutter/material.dart';

class CustomNavigatorObserver extends NavigatorObserver {
  @override
  void didPop(Route route, Route? previousRoute) {
    // if (previousRoute?.settings.name == RouteController.nestedIrxRoute) {
    //   //navigate to iranicard
    //   Get.find<RouteController>(
    //     tag: AllControllersKey.routerControllerKey,
    //   ).setIsStartApp(true);
    //   // Navigate back to the iranicard
    //   Get.find<IraniCardController>(
    //     tag: AllControllersKey.iraniCardControllerKey,
    //   ).navigateBackToIraniCard();
    // }
    // Add your custom logic here
    super.didPop(route, previousRoute);
  }
}
