// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../controllers/assets_controller.dart';
import '../controllers/handle_destination/redirect_controller.dart';
import '../controllers/routes/app_navigator.dart';
import '../models/route/app_link_redirect_helper.dart';
import '../models/route/deep_link_redirect_helper.dart';
import '../models/route/notification_redirect_helper.dart';
import '/../res/assets.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_scaffold.dart';

class RedirectScreen extends StatefulWidget {
  final DeepLinkRedirectHelper? deepLinkRedirectHelper;
  final AppLinkRedirectHelper? appLinkRedirectHelper;
  final NotificationRedirectHelper? notificationLinkRedirectHelper;

  const RedirectScreen({
    super.key,
    this.deepLinkRedirectHelper,
    this.appLinkRedirectHelper,
    this.notificationLinkRedirectHelper,
  });

  @override
  State<RedirectScreen> createState() => _RedirectScreenState();
}

class _RedirectScreenState extends State<RedirectScreen> {
  RedirectController redirectController = Get.put(
    RedirectController(),
    tag: AllControllersKey.redirectControllerKey,
  );

  @override
  void initState() {
    super.initState();
    //redirect the url logic
    redirectController.redirect(
      deepLinkRedirectHelper: widget.deepLinkRedirectHelper,
      appLinkRedirectHelper: widget.appLinkRedirectHelper,
      notificationLinkRedirectHelper: widget.notificationLinkRedirectHelper,
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarBackButtonTap: () {
        //navigate back to home on click
        AppNavigator.goToDefaultRoute();
      },
      bodyBuilder: (context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              Get.find<AssetsController>(
                tag: AllControllersKey.assetsControllerKey,
              ).getAsset(
                Assets.of(context).images.svgs.up_by_gateway_limit_svg,
              ),
            ),
            const SizedBox(height: 32),
            Text('redirecting'.tr, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'please_wait'.tr,
              style: theme.textTheme.bodyLarge!.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
