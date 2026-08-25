// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/crypto/trade_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/tether_gold/gold_crypto_calculator_controller.dart';
import '../../models/crypto/crypto.dart';
import '../../models/route/routes_name.dart';
import '../../res/assets.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/custom_scaffold.dart';
import '../../widgets/common/snack_bars.dart';
import '../../widgets/main_app_bar_section.dart';
import '../../widgets/shimmer/base/custom_item_shimmer.dart';
import '../../widgets/shimmer/calculator_shimmer.dart';
import '../../widgets/tether_gold/tether_gold_calculator_section.dart';

class TetherGoldScreen extends StatefulWidget {
  final String? source;

  const TetherGoldScreen({super.key, this.source});

  @override
  State<TetherGoldScreen> createState() => _TetherGoldScreenState();
}

class _TetherGoldScreenState extends State<TetherGoldScreen> {
  final GoldCryptoCalculatorController goldCryptoCalculatorController = Get.put(
    GoldCryptoCalculatorController(),
    tag: AllControllersKey.goldCryptoCalculatorControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => fetchCryptoDetail());
  }

  Future<void> fetchCryptoDetail() async {
    setState(() {
      isLoading = true;
    });
    goldCryptoCalculatorController.clearCalculatorFormData();

    Crypto? cryptoDetail = await tradeController.getCryptoDetails(
      symbol: goldCryptoCalculatorController.defaultCrypto,
    );

    goldCryptoCalculatorController.setSelectedCrypto(cryptoDetail);

    if (cryptoDetail == null) {
      showSnackBar(
        title: 'error'.tr,
        message: tradeController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          AppNavigator.go(route: widget.source ?? '/${RoutesName.homeScreen}');
        }
      },
      isSafeAreaBottom: false,
      onRefresh: fetchCryptoDetail,
      appBar: MainAppBarSection(
        key: const ValueKey('tether-gold-app-bar'),
        context: context,
        needSupport: true,
        needBackButton: true,
        titleSpacing: 0,
        title: 'tether_gold'.tr,
        onTap: () {
          //navigate to source or home screen
          AppNavigator.go(route: widget.source ?? '/${RoutesName.homeScreen}');
        },
      ),
      isContentLoading: isLoading,
      loadingBuilder: (context) {
        return CustomItemShimmer(
          item: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 230,
                    child: SvgPicture.asset(
                      Get.find<AssetsController>(
                        tag: AllControllersKey.assetsControllerKey,
                      ).getAsset(
                        Assets.of(context).images.svgs.digital_gold_svg,
                      ),
                      width: 230,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const CalculatorShimmer(),
            ],
          ),
        );
      },
      bodyBuilder: (BuildContext context) => ListView(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 230,
                child: SvgPicture.asset(
                  Get.find<AssetsController>(
                    tag: AllControllersKey.assetsControllerKey,
                  ).getAsset(Assets.of(context).images.svgs.digital_gold_svg),
                  width: 230,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const TetherGoldCalculatorSection(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}
