// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../models/purchase/purchase_item.dart';
import '/../res/enum/purchases_source.dart';
import '/../res/key/all_controllers_key.dart';
import 'server_controller.dart';
import 'utils/web_url_launcher_controller.dart';

class PurchaseSelectorController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  WebUrlLauncherController webUrlLauncherController =
      WebUrlLauncherController();

  Uri? selector(PurchaseItemsHelper purchaseItemHelper) {
    if (purchaseItemHelper.moduleSlug == walletCharge) {
      // check for sell perfect money to iranicard
      WalletController walletController = Get.find(
        tag: AllControllersKey.walletControllerKey,
      );

      webUrlLauncherController.launchWebUrl(
        url: walletController.payUrl,
        isPaymentMode: true,
        purchaseSources: PurchaseSources.walletCharge,
        needOpenInTheSameTab: true,
      );
      return null;
    }
    return null;
  }
}
