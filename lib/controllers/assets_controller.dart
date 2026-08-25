// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'iran_exchange_config_manager.dart';

class AssetsController extends GetxController {
  final String _iranExchangePackageName = 'packages/iranexchange/';

  String getAsset(String svgPath) {
    return IranExchangeConfigManager.config.isSuperApp
        ? _iranExchangePackageName + svgPath
        : svgPath;
  }
}
