// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../common/custom_cached_network_image.dart';
import '../../shimmer/account_info_section_shimmer.dart';
import '/../controllers/assets_controller.dart';
import '/../controllers/authorization/autho_controller.dart';
import '/../controllers/profile/profile_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/assets.dart';
import '/../res/common/button_style.dart';
import '/../res/common/color_scheme_finder.dart';
import '/../res/common/custom_color.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';

class AccountInfoSection extends StatefulWidget {
  final bool isProfileLoading;
  final Future Function() onTap;

  const AccountInfoSection({
    super.key,
    required this.onTap,
    required this.isProfileLoading,
  });

  @override
  State<AccountInfoSection> createState() => _AccountInfoSectionState();
}

class _AccountInfoSectionState extends State<AccountInfoSection> {
  ProfileController profileController = Get.find(
    tag: AllControllersKey.profileControllerKey,
  );

  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  Widget get authorizationSection {
    ThemeData theme = Theme.of(context);
    CustomColors colors = ColorSchemeFinder().customColorsFinder();

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        InkWell(
          borderRadius: globalBorderRadius * 2,
          onTap: () {
            authOController.navigateToAuthorizationScreen(
              source: AppNavigator.getCurrentUrl(),
            );
          },
          child: widget.isProfileLoading
              ? Row(
                  children: [
                    SpinKitThreeBounce(
                      size: 13,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 20),
                  ],
                )
              : Obx(() {
                  bool isAuth = authOController.authorizationCompleted.value;

                  return Container(
                    padding: globalMargin * 4,
                    decoration: BoxDecoration(
                      borderRadius: isAuth
                          ? globalBorderRadius
                          : globalBorderRadius * 2,
                      color: isAuth
                          ? colors.greenContainer
                          : colors.warningContainer,
                      border: Border.all(
                        color: isAuth
                            ? colors.greenBorder!
                            : colors.warningContainer!,
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 6),
                        Text(
                          isAuth
                              ? 'authorized'.tr
                              : 'upgrade_user_authorization'.tr,
                          style: isAuth
                              ? theme.textTheme.labelLarge?.copyWith(
                                  color: colors.onGreenContainer,
                                )
                              : theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  );
                }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);

    return Padding(
      padding: globalMargin * 4,
      child: Column(
        children: [
          const SizedBox(height: 16),
          if (profileController.authController.isAuth) ...[
            if (widget.isProfileLoading) ...[
              const AccountInfoSectionShimmer(),
            ] else ...[
              Row(
                children: [
                  Obx(() {
                    return SizedBox(
                      height: 40,
                      width: 40,
                      child: profileController.imageUrl.value == nullString
                          ? profileLogo
                          : ClipRRect(
                              borderRadius: globalBorderRadius * 20,
                              child: CustomCachedNetworkImage(
                                imageUrl: profileController.imageUrl.value,
                                fit: BoxFit.cover,
                                errorWidget: (_, _, _) => profileLogo,
                              ),
                            ),
                    );
                  }),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (profileController.identityInfo != null) ...[
                          Text(
                            '${profileController.identityInfo!.firstName} ${profileController.identityInfo!.lastName}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            TextsController().convertDigitsByLocale(
                              profileController.identityInfo!.mobile,
                            ),
                            style: theme.textTheme.bodyMedium!.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ] else ...[
                          Text(
                            'problem_in_getting_user_info'.tr,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 2),
                          InkWell(
                            onTap: () async => await widget.onTap(),
                            child: Row(
                              children: [
                                Icon(
                                  Iconsax.refresh_linear,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'try_again'.tr,
                                  style: theme.textTheme.labelMedium!.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (profileController.identityInfo != null)
                    authorizationSection,
                ],
              ),
            ],
          ] else ...[
            SizedBox(
              width: width,
              child: FilledButton(
                onPressed: () {
                  profileController.authController.navigateToAuthScreen(
                    context: context,
                    actionOnCloseLogin: (value) async {
                      await widget.onTap();
                    },
                  );
                },
                style: buttonStyle,
                child: Text('login_to_account'.tr),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget get profileLogo => SvgPicture.asset(
    Get.find<AssetsController>(
      tag: AllControllersKey.assetsControllerKey,
    ).getAsset(Assets.of(context).images.svgs.profile_svg),
  );
}
