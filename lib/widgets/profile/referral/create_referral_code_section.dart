// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/assets_controller.dart';
import '../../../res/key/all_controllers_key.dart';
import '/../global_configs.dart';
import '/../res/assets.dart';

class CreateReferralCodeSection extends StatelessWidget {
  const CreateReferralCodeSection({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 4,
      child: Column(
        children: [
          const SizedBox(height: 50),
          SvgPicture.asset(
            Get.find<AssetsController>(
              tag: AllControllersKey.assetsControllerKey,
            ).getAsset(Assets.of(context).images.svgs.create_referral_code_svg),
          ),
          const SizedBox(height: 48),
          Text(
            'create_referral_code_desc'.tr,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
