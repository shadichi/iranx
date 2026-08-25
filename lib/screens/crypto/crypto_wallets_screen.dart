// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../models/route/routes_name.dart';
import '../../res/iconsax.dart';
import '../../widgets/app_bar_icon/support_icon.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/profile/wallet/crypto_wallet_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto_network.dart';
import '/../models/crypto/crypto_wallet.dart';
import '/../res/assets.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/key/all_controllers_key.dart';
import '/../res/key/all_get_builders_unique_ids.dart';
import '/../screens/crypto/crypto_new_wallet_screen.dart';
import '/../widgets/common/bottom_appbar_section.dart';
import '/../widgets/common/custom_back_button.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_no_item_section.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/profile/crypto_wallet/crypto_wallet_item.dart';
import '/../widgets/shimmer/crypto_wallet_screen_shimmer.dart';

class CryptoWalletsScreen extends StatefulWidget {
  final String? symbol;
  final CryptoNetwork? cryptoNetwork;

  // If user select address, select the
  final String? selectedAddress;

  const CryptoWalletsScreen({
    super.key,
    this.symbol,
    this.cryptoNetwork,
    this.selectedAddress,
  });

  @override
  State<CryptoWalletsScreen> createState() => _CryptoWalletsScreenState();
}

class _CryptoWalletsScreenState extends State<CryptoWalletsScreen> {
  bool isLoading = false;

  CryptoWallet? selectedWallet;

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  CryptoWalletController cryptoWalletController = CryptoWalletController();

  List<CryptoWallet>? cryptoWallets;

  @override
  void initState() {
    super.initState();
    //fetch wallets
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      cryptoCalculatorController.walletAddressTextEditingController.text = '';
      cryptoCalculatorController.walletMemoTagTextEditingController.text = '';
      await getWallets();
    });
  }

  Future<void> getWallets() async {
    setState(() {
      isLoading = true;
      selectedWallet = null;
    });

    List<CryptoWallet>? result = await cryptoWalletController.getCryptoWallets(
      symbol: widget.symbol ?? cryptoCalculatorController.crypto?.symbol,
      network:
          widget.cryptoNetwork?.network ??
          cryptoCalculatorController.selectedNetwork.value?.network,
    );

    if (result != null) {
      cryptoWallets = result;

      selectedWallet = cryptoWallets?.firstWhereOrNull(
        (item) => item.address == widget.selectedAddress,
      );

      // Fill selected wallet
      if (selectedWallet != null) {
        cryptoCalculatorController.walletAddressTextEditingController.text =
            selectedWallet!.address;
      }
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: cryptoWalletController.apiMessage,
        type: SnackBarType.fail,
      );
    }
    setState(() => isLoading = false);
  }

  void _selectWallet(CryptoWallet wallet) {
    cryptoCalculatorController.walletAddressTextEditingController.text =
        wallet.address;
    cryptoCalculatorController.walletMemoTagTextEditingController.text =
        wallet.memoTag ?? '';
    AppNavigator.pop(result: (wallet.address, wallet.memoTag));
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: AppBar(
        leading: CustomBackButton(onTap: () => AppNavigator.pop()),
        titleSpacing: 0.0,
        backgroundColor: theme.colorScheme.surfaceContainerLowest,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Text('select_wallet'.tr, style: theme.textTheme.titleMedium),
          ],
        ),
        centerTitle: false,
        actions: const [SupportIcon()],
        bottom: BottomAppBarSection(
          isDivider: true,
          rxLoading: cryptoCalculatorController.isSaveOrderLoading,
        ),
      ),
      isSafeAreaBottom: false,
      isContentLoading: isLoading,
      loadingBuilder: (context) => const CryptoWalletScreenShimmer(),
      isContentFailed: cryptoWallets == null,
      errorBuilder: (context) =>
          CustomErrorWidget(onRetry: () async => await getWallets()),
      isNoContentToShow: cryptoWallets?.isEmpty,
      noContentToShowBuilder: (context) => CustomNoItemSection(
        svg: Get.find<AssetsController>(
          tag: AllControllersKey.assetsControllerKey,
        ).getAsset(Assets.of(context).images.svgs.empty_crypto_wallet_svg),
        text: 'not_found_wallet'.trParams({
          'wallet': cryptoCalculatorController.crypto?.name ?? '',
          'network':
              cryptoCalculatorController.selectedNetwork.value?.name ?? "",
        }),
        buttonText: 'add_new_crypto_wallet'.tr,
        buttonOnTap: () {
          AppNavigator.push(
            id: RoutesName.cryptoNewWalletScreen,
            page: CryptoNewWalletScreen(
              symbol:
                  widget.symbol ?? cryptoCalculatorController.crypto!.symbol,
              cryptoNetwork:
                  widget.cryptoNetwork ??
                  cryptoCalculatorController.selectedNetwork.value!,
            ),
          ).then((value) {
            if (value is bool && value) {
              setState(() {
                getWallets();
              });
            }
          });
        },
      ),
      onRefresh: () async => await getWallets(),
      bodyBuilder: (context) => ListView(
        shrinkWrap: true,
        padding: globalMargin * 4,
        children: [
          GetBuilder(
            id: AllGetBuildersUniqueIds.chooseWalletSection,
            init: cryptoCalculatorController,
            builder: (_) => RadioGroup<String>(
              groupValue: cryptoCalculatorController
                  .walletAddressTextEditingController
                  .text,
              onChanged: (String? address) {
                if (address == null) return;
                final wallet = cryptoWallets!.firstWhere(
                  (w) => w.address == address,
                );
                _selectWallet(wallet);
              },
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cryptoWallets!.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (index == 0) const SizedBox(height: 15),
                      CryptoWalletItem(
                        cryptoWallet: cryptoWallets![index],
                        onSelected: () => _selectWallet(cryptoWallets![index]),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    AppNavigator.push(
                      id: RoutesName.cryptoNewWalletScreen,
                      page: CryptoNewWalletScreen(
                        symbol:
                            widget.symbol ??
                            cryptoCalculatorController.crypto!.symbol,
                        cryptoNetwork:
                            widget.cryptoNetwork ??
                            cryptoCalculatorController.selectedNetwork.value!,
                      ),
                    ).then((value) {
                      if (value is bool && value) {
                        setState(() {
                          getWallets();
                        });
                      }
                    });
                  },
                  icon: Icon(
                    Iconsax.add_linear,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  label: Text(
                    'add_wallet'.tr,
                    style: theme.textTheme.labelLarge,
                  ),
                  style: buttonStyle.copyWith(
                    padding: WidgetStateProperty.all(globalMarginAll * 2),
                    side: WidgetStateProperty.all(BorderSide.none),
                    backgroundColor: WidgetStateProperty.all(
                      theme.colorScheme.secondaryContainer,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 150),
        ],
      ),
    );
  }
}
