// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../controllers/assets_controller.dart';
import '../controllers/routes/app_navigator.dart';
import '../res/assets.dart';
import '../res/common/button_style.dart';
import '../res/key/all_controllers_key.dart';
import '../widgets/common/custom_scaffold.dart';

class PageNotFoundScreen extends StatelessWidget {
  const PageNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      bodyBuilder: (context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              Get.find<AssetsController>(
                tag: AllControllersKey.assetsControllerKey,
              ).getAsset(
                Assets.of(context).images.svgs.launch_day_not_found_svg,
              ),
            ),
            const SizedBox(height: 64),
            Text(
              'page_not_found'.tr,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 170,
              child: FilledButton(
                onPressed: () {
                  AppNavigator.goToDefaultRoute();
                },
                style: buttonStyle,
                child: Text('return'.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
