// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/authorization/autho_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../res/iconsax.dart';
import '../../widgets/profile/account_information/account_info_section.dart';
import '../../widgets/switch_theme_icon.dart';
import '/../controllers/profile/profile_controller.dart';
import '/../controllers/theme_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/app_version_item.dart';
import '/../widgets/common/bottom_appbar_section.dart';
import '/../widgets/common/custom_back_button.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/profile/profile_item_section.dart';

class ProfileScreen extends StatefulWidget {
  final String? source;

  const ProfileScreen({super.key, this.source});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isLogoutLoading = false;
  bool isProfileLoading = false;

  ThemeController themeController = Get.find(
    tag: AllControllersKey.themeControllerKey,
  );

  ProfileController profileController = Get.find(
    tag: AllControllersKey.profileControllerKey,
  );

  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  Future<void> getProfileIdentity() async {
    setState(() {
      isProfileLoading = true;
    });
    await Future.wait([
      profileController.getProfileIdentityInfo(needRefresh: true),
      // to update autho status and check is authorization completed
      authOController.getAuthOStatusRelatedVars(
        needRefresh: true,
        needToCheckForCompleteAuthO: true,
      ),
    ]);
    setState(() {
      isProfileLoading = false;
    });
  }

  Future<void> logout() async {
    if (isLogoutLoading) return;

    setState(() {
      isLogoutLoading = true;
    });
    await profileController.authController.logout();
    setState(() {
      isLogoutLoading = false;
    });
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (profileController.authController.isAuth) {
        await getProfileIdentity();
      }
    });
    super.initState();
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          AppNavigator.go(route: widget.source ?? '/${RoutesName.homeScreen}');
        }
      },
      onRefresh: getProfileIdentity,
      appBar: AppBar(
        title: Text(
          'account'.tr,
          style: Theme.of(
            context,
          ).textTheme.titleMedium!.copyWith(color: theme.colorScheme.onSurface),
        ),
        forceMaterialTransparency: true,
        titleSpacing: 0.0,
        actions: [const SwitchThemeIcon(), const SizedBox(width: 16)],
        bottom: BottomAppBarSection(
          isLoading: isLogoutLoading,
          isDivider: true,
        ),
        leading: CustomBackButton(
          onTap: () {
            AppNavigator.go(
              route: widget.source ?? "/${RoutesName.homeScreen}",
            );
          },
        ),
      ),
      isSafeAreaBottom: false,
      bodyBuilder: ((BuildContext context) {
        return ListView(
          shrinkWrap: true,
          children: [
            AccountInfoSection(
              onTap: () async => await getProfileIdentity(),
              isProfileLoading: isProfileLoading,
            ),
            Divider(
              color: theme.colorScheme.outlineVariant,
              height: 0,
              indent: 0,
              thickness: 1,
            ),
            const SizedBox(height: 16),
            ProfileItemSection(
              icon: Iconsax.receipt_search_linear,
              title: 'exchange_report'.tr,
              onTap: () {
                AppNavigator.goNamed(routeName: RoutesName.ordersScreen);
              },
              getIdentity: () async => await getProfileIdentity(),
            ),
            ProfileItemSection(
              icon: Iconsax.receipt_item_linear,
              title: 'swap_history'.tr,
              onTap: () {
                AppNavigator.goNamed(routeName: RoutesName.swapHistoryScreen);
              },
            ),
            ProfileItemSection(
              icon: Iconsax.document_download_linear,
              title: 'received_factors'.tr,
              onTap: () {
                AppNavigator.goNamed(
                  routeName: RoutesName.receivedFactorsScreen,
                );
              },
              getIdentity: () async => await getProfileIdentity(),
            ),
            ProfileItemSection(
              icon: Iconsax.money_add_linear,
              title: 'transactions_report'.tr,
              onTap: () {
                AppNavigator.goNamed(routeName: RoutesName.paymentsScreen);
              },
              getIdentity: () async => await getProfileIdentity(),
            ),
            Padding(
              padding: globalMargin * 5,
              child: Divider(
                color: theme.colorScheme.outlineVariant,
                height: 0,
                indent: 0,
                thickness: 1,
              ),
            ),
            ProfileItemSection(
              icon: Iconsax.profile_circle_linear,
              title: 'account_information'.tr,
              onTap: () {
                AppNavigator.goNamed(
                  routeName: RoutesName.accountInformationScreen,
                );
              },
              getIdentity: () async => await getProfileIdentity(),
            ),
            ProfileItemSection(
              icon: Iconsax.card_pos_linear,
              title: 'bank_account_information'.tr,
              onTap: () {
                AppNavigator.goNamed(routeName: RoutesName.bankCardsScreen);
              },
              getIdentity: () async => await getProfileIdentity(),
            ),
            ProfileItemSection(
              icon: Iconsax.wallet_money_linear,
              title: 'saved_wallets'.tr,
              onTap: () {
                AppNavigator.goNamed(
                  routeName: RoutesName.profileCryptoWalletsScreen,
                );
              },
              getIdentity: () async => await getProfileIdentity(),
            ),
            ProfileItemSection(
              icon: Iconsax.shield_tick_linear,
              title: 'account_security'.tr,
              onTap: () {
                AppNavigator.goNamed(
                  routeName: RoutesName.profileSecurityScreen,
                );
              },
            ),
            Padding(
              padding: globalMargin * 5,
              child: Divider(
                color: theme.colorScheme.outlineVariant,
                height: 0,
                indent: 0,
                thickness: 1,
              ),
            ),
            ProfileItemSection(
              icon: Iconsax.user_cirlce_add_linear,
              title: 'introducing_friends'.tr,
              onTap: () {
                AppNavigator.goNamed(routeName: RoutesName.referralsScreen);
              },
              getIdentity: () async => await getProfileIdentity(),
            ),
            ProfileItemSection(
              icon: Iconsax.receipt_linear,
              title: 'privacy_policy'.tr,
              needAuthToEnableTap: false,
              onTap: () {
                AppNavigator.goNamed(
                  routeName: RoutesName.termAndConditionScreen,
                  extra: {'source': AppNavigator.getCurrentUrl()},
                );
              },
              getIdentity: () async => await getProfileIdentity(),
            ),
            if (profileController.authController.isAuth) ...[
              Padding(
                padding: globalMargin * 5,
                child: Divider(
                  color: theme.colorScheme.outlineVariant,
                  height: 0,
                  indent: 0,
                  thickness: 1,
                ),
              ),
              ProfileItemSection(
                icon: Iconsax.logout_linear,
                title: 'logout'.tr,
                onTap: () async => logout(),
              ),
            ],
            AppVersionItem(),
            const SizedBox(height: 200),
          ],
        );
      }),
    );
  }
}
