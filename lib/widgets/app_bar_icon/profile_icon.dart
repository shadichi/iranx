// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../common/custom_cached_network_image.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/profile/profile_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';

class ProfileIcon extends StatelessWidget {
  const ProfileIcon({super.key});

  @override
  Widget build(BuildContext context) {
    AuthController authController = Get.find(
      tag: AllControllersKey.authControllerKey,
    );

    ProfileController profileController = Get.find(
      tag: AllControllersKey.profileControllerKey,
    );

    return InkWell(
      borderRadius: globalBorderRadius * 2,
      onTap: () async {
        AppNavigator.goNamed(
          routeName: RoutesName.profileScreen,
          extra: {'source': AppNavigator.getCurrentUrl()},
        );
      },
      child: SizedBox(
        height: 48,
        width: 48,
        child: GetBuilder<ProfileController>(
          init: profileController,
          tag: AllControllersKey.profileControllerKey,
          builder: (_) =>
              !authController.isAuth ||
                  profileController.imageUrl.value == nullString
              ? const Icon(Iconsax.profile_circle_linear)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: globalBorderRadius * 10,
                      child: CustomCachedNetworkImage(
                        imageUrl: profileController.imageUrl.value,
                        fit: BoxFit.cover,
                        width: 24,
                        height: 24,
                        needAuth: true,
                        errorWidget: (context, url, error) {
                          return const Icon(Iconsax.profile_circle_linear);
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
