// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../res/assets.dart';
import '/../res/common/button_style.dart';
import '/../res/key/all_controllers_key.dart';

class CustomLoginSection extends StatelessWidget {
  final String? svg;
  final double size;
  final double? height;

  final String text;
  final String? buttonText;
  final Function? actionOnCloseAuth;

  const CustomLoginSection({
    super.key,
    this.svg,
    this.size = 200,
    this.height,
    required this.text,
    this.buttonText,
    this.actionOnCloseAuth,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    AuthController authController = Get.find(
      tag: AllControllersKey.authControllerKey,
    );

    return SizedBox(
      height: height ?? SizeController().getHeightOfScreen(context),
      child: Padding(
        padding: globalMargin * 6,
        child: Center(
          child: ListView(
            shrinkWrap: true,
            children: [
              SvgPicture.asset(
                Get.find<AssetsController>(
                  tag: AllControllersKey.assetsControllerKey,
                ).getAsset(
                  svg ?? Assets.of(context).images.svgs.wallet_login_svg,
                ),
                width: size,
                height: size,
              ),
              const SizedBox(height: 48),
              Text(
                text,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  authController.navigateToAuthScreen(
                    context: context,
                    actionOnCloseLogin: (_) {
                      if (actionOnCloseAuth != null) {
                        actionOnCloseAuth!();
                      }
                    },
                  );
                },
                style: buttonStyle,
                child: Text(buttonText ?? 'login_to_account'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
