// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../res/key/all_controllers_key.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../res/assets.dart';
import 'base/custom_item_shimmer.dart';

class ChargeWalletPaymentStatusScreenShimmer extends StatelessWidget {
  const ChargeWalletPaymentStatusScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return CustomItemShimmer(
      item: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    Get.find<AssetsController>(
                      tag: AllControllersKey.assetsControllerKey,
                    ).getAsset(
                      Assets.of(context).images.svgs.wallet_charge_waiting_svg,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 20,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: globalBorderRadius * 1.5,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 20,
                    width: 180,
                    decoration: BoxDecoration(
                      borderRadius: globalBorderRadius * 1.5,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
