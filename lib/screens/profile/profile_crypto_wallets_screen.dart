// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../models/route/routes_name.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/profile/crypto_wallet/crypto_wallet_item.dart';
import '/../controllers/profile/wallet/crypto_wallet_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto_wallet.dart';
import '/../res/assets.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_no_item_section.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../widgets/shimmer/profile_crypto_wallet_item_shimmer.dart';
import 'add_crypto_wallet_screen.dart';

class ProfileCryptoWalletsScreen extends StatefulWidget {
  const ProfileCryptoWalletsScreen({super.key});

  @override
  State<ProfileCryptoWalletsScreen> createState() =>
      _ProfileCryptoWalletsScreenState();
}

class _ProfileCryptoWalletsScreenState
    extends State<ProfileCryptoWalletsScreen> {
  CryptoWalletController cryptoWalletController = CryptoWalletController();

  bool isLoading = true;
  bool isWalletDeleting = false;

  List<CryptoWallet>? cryptoWallets;

  Future<void> _getAllWallets() async {
    setState(() {
      isLoading = true;
    });

    cryptoWallets = await cryptoWalletController.getCryptoWallets();

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _deleteWallet({required String walletId}) async {
    setState(() {
      isWalletDeleting = true;
    });
    bool result = await cryptoWalletController.deleteWallet(walletId: walletId);

    if (result) {
      _getAllWallets();
    }

    setState(() {
      isWalletDeleting = false;
    });
  }

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback(
      (_) async => await _getAllWallets(),
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarBackgroundColor: theme.colorScheme.surface,
      appBarBottomDivider: true,
      appBarText: 'saved_wallets'.tr,
      appBarBottomLoading: isWalletDeleting,
      appBarActions: isLoading || cryptoWallets == null
          ? null
          : [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    padding: globalMarginAll * 2.4,
                    onPressed: () {
                      AppNavigator.push(
                        id: RoutesName.addCryptoWalletScreen,
                        page: const AddCryptoWalletScreen(),
                      ).then((value) async {
                        if (value != null && value) await _getAllWallets();
                      });
                    },
                    icon: Icon(
                      Iconsax.add_circle_linear,
                      size: 24,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ],
      isContentLoading: isLoading,
      isContentFailed: cryptoWallets == null,
      loadingBuilder: (BuildContext context) => CustomListShimmer(
        padding: const EdgeInsets.only(top: 24),
        separator: const SizedBox(height: 16),
        itemCount: 6,
        listItem: const ProfileCryptoWalletItemShimmer(),
      ),
      isSafeAreaBottom: false,
      errorBuilder: (BuildContext context) =>
          CustomErrorWidget(onRetry: () async => await _getAllWallets()),
      isNoContentToShow:
          cryptoWallets != null && (cryptoWallets?.isEmpty ?? false),
      noContentToShowBuilder: (BuildContext context) => CustomNoItemSection(
        svg: Get.find<AssetsController>(
          tag: AllControllersKey.assetsControllerKey,
        ).getAsset(Assets.of(context).images.svgs.empty_crypto_wallet_svg),
        text: 'still_dont_add_wallet'.tr,
      ),
      onRefresh: _getAllWallets,
      bodyBuilder: (BuildContext context) => ListView.separated(
        padding: globalMargin * 5,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemCount: cryptoWallets?.length ?? 0,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (index == 0) const SizedBox(height: 24),
              CryptoWalletItem(
                cryptoWallet: cryptoWallets![index],
                deleteWallet: () async =>
                    await _deleteWallet(walletId: cryptoWallets![index].id),
              ),
              if (index == cryptoWallets!.length - 1)
                const SizedBox(height: 100),
            ],
          );
        },
      ),
    );
  }
}
