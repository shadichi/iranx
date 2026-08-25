// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../../controllers/assets_controller.dart';
import '../../../../res/key/all_controllers_key.dart';
import '/../res/assets.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';

class WaitingForWalletOtpSection extends StatelessWidget {
  const WaitingForWalletOtpSection({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return ListView(
      shrinkWrap: true,
      children: [
        SvgPicture.asset(
          width: 200,
          Get.find<AssetsController>(
            tag: AllControllersKey.assetsControllerKey,
          ).getAsset(Assets.of(context).images.svgs.undraw_mobile_pay_svg),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'please_wait_for_processing_wallet_balance'.tr,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 4),
            Transform.scale(
              scale: 0.5,
              child: SpinKitThreeBounce(
                size: 18,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
