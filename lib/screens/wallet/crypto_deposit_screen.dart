// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../models/strapi/strapi_request_input.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/enum/strapi_filter_type.dart';
import '../../res/iconsax.dart';
import '../../widgets/common/snack_bars.dart';
import '../../widgets/faq/faq_question_list_section.dart';
import '/../controllers/profile/wallet/withdraw_deposit_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto_network.dart';
import '/../models/route/routes_name.dart';
import '/../models/wallet/active_custodial_wallet.dart';
import '/../res/enum/wallet_action_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_cached_network_image.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/main_app_bar_section.dart';
import '/../widgets/shimmer/base/custom_shimmer.dart';
import '/../widgets/textfield/custom_text_field.dart';
import '/../widgets/wallet/deposit/crypto_deposit_info_modal.dart';
import '/../widgets/wallet/deposit/crypto_deposit_section.dart';
import '/../widgets/wallet/deposit/memo_tag_modal.dart';
import '/../widgets/wallet/withdraw/withdraw_custodial_wallets_modal.dart';
import '/../widgets/wallet/withdraw_deposit_network/withdraw_deposit_network_drop_down.dart';
import '/../widgets/wallet/withdraw_deposit_network/withdraw_deposit_network_wrap.dart';

class CryptoDepositScreen extends StatefulWidget {
  final String? source;
  final String? symbol;

  const CryptoDepositScreen({super.key, this.source, this.symbol});

  @override
  State<CryptoDepositScreen> createState() => _CryptoDepositScreenState();
}

class _CryptoDepositScreenState extends State<CryptoDepositScreen> {
  String? selectedSymbol;

  bool activeCryptoLoading = false;
  bool isFailed = false;

  bool isLoading = false;
  bool isFetchingWalletFailed = false;

  ActiveCustodialWallet? activeCustodialWallet;

  WithdrawDepositController withdrawDepositController = Get.find(
    tag: AllControllersKey.withDrawDepositControllerKey,
  );

  @override
  void initState() {
    withdrawDepositController.selectedCryptoNameTextEditingController.text =
        widget.symbol == null ? "" : widget.symbol!;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCustodialWallets();

      //show info modal on start of the screen
      CustomModalBottomSheet(
        bottomSheetModal: const CryptoDepositInfoModal(),
        actionOnCloseModal: (value) {},
      ).openBottomSheet(context: context);
    });
    super.initState();
  }

  @override
  void dispose() {
    withdrawDepositController.resetDepositValue();
    super.dispose();
  }

  Future<void> _fetchCustodialWallets() async {
    //fill the symbol with upcoming symbol if possible
    if (widget.symbol != null) {
      selectedSymbol = widget.symbol;
    }

    setState(() {
      activeCryptoLoading = true;
      isFailed = false;
    });

    await withdrawDepositController
        .getActiveCustodialWallets(WalletActionType.deposit)
        .then((isSuccess) async {
          if (!isSuccess) {
            //set isFailed to true
            isFailed = true;
            //show snackbar
            showSnackBar(
              title: 'error'.tr,
              message: withdrawDepositController.apiMessage,
              type: SnackBarType.fail,
            );
          } else {
            if (selectedSymbol != null) {
              //if come with filled symbol then find the wallet and fill [activeCustodialWallet]
              activeCustodialWallet = withdrawDepositController
                  .activeCustodialWallets
                  .firstWhereOrNull(
                    (wallet) => wallet.symbol == selectedSymbol,
                  );

              //if activeCustodialWallet is null then set isFailed to true as well
              if (activeCustodialWallet == null) {
                isFailed = true;
              }
            }
          }
        });
    setState(() {
      activeCryptoLoading = false;
    });
  }

  Future<void> _fetchWalletAddress() async {
    setState(() {
      isLoading = true;
    });

    //first get the wallet address without needing to create it
    bool result = await withdrawDepositController.getWalletAddress(
      symbol: selectedSymbol ?? "",
      selectedNetwork:
          withdrawDepositController.selectedNetwork.$2.value?.network ?? "",
      needCreate: false,
    );
    //if the result was true,
    //then check if the wallet address is null or empty
    //if so send post request using [needCreate: true]
    //otherwise the cryptoWalletAddress was filled with the api response
    if (result) {
      bool isWalletNullOrEmpty =
          withdrawDepositController.cryptoWalletAddress?.isEmpty ?? true;
      if (isWalletNullOrEmpty) {
        await withdrawDepositController
            .getWalletAddress(
              symbol: selectedSymbol ?? "",
              selectedNetwork:
                  withdrawDepositController.selectedNetwork.$2.value?.network ??
                  "",
              needCreate: true,
            )
            .then((value) => isFetchingWalletFailed = !value);
      } else {
        isFetchingWalletFailed = false;
      }
    } else {
      isFetchingWalletFailed = true;
    }
    setState(() {
      isLoading = false;
    });
  }

  void showChooseCryptoModal() {
    CustomModalBottomSheet(
      bottomSheetModal: const WithdrawCustodialWalletsModal(),
      actionOnCloseModal: (value) {
        if (value != null) {
          setState(() {
            //get symbol from this example 'تتر / USDT'
            String selectedCrypto = value.split(' / ').last;

            //do nothing if the selected crypto is already the shown one
            if (selectedCrypto == selectedSymbol) {
              return;
            }

            selectedSymbol = selectedCrypto;

            //reset all exiting wallet
            withdrawDepositController.resetDepositValue();

            activeCustodialWallet = withdrawDepositController
                .activeCustodialWallets
                .firstWhereOrNull((wallet) => wallet.symbol == selectedSymbol);

            //set value of crypto name text controller
            withdrawDepositController
                    .selectedCryptoNameTextEditingController
                    .text =
                value;
          });
        }
      },
    ).openBottomSheet(context: context);
  }

  void showMemoTagModal() {
    var theme = Theme.of(context);

    if (withdrawDepositController.cryptoMemoTag != null) {
      CustomModalBottomSheet(
        enableDrag: false,
        isDismissible: false,
        bottomSheetModal: MemoTagModal(
          cryptoName: activeCustodialWallet?.faName ?? '',
        ),
        backgroundColor: Color.alphaBlend(
          theme.colorScheme.primary.withValues(alpha: 0.05),
          theme.colorScheme.surface,
        ),
      ).openBottomSheet(context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return CustomScaffold(
      appBar: MainAppBarSection(
        context: context,
        title: "deposit_to_wallet".tr,
        needSupport: true,
        needBackButton: true,
        onTap: () {
          AppNavigator.go(
            route: widget.source ?? "/${RoutesName.walletScreen}",
          );
        },
        isLoading: isLoading,
      ),
      isContentLoading: activeCryptoLoading,
      isContentFailed: isFailed,
      errorBuilder: (context) =>
          CustomErrorWidget(onRetry: _fetchCustodialWallets),
      loadingBuilder: (context) {
        return Column(
          children: [
            const SizedBox(height: 24),
            CustomShimmer(
              child: Container(
                width: SizeController().getWidthOfScreen(context),
                height: 60,
                margin: globalMargin * 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius,
                ),
              ),
            ),
          ],
        );
      },
      bodyBuilder: (context) {
        return ListView(
          shrinkWrap: true,
          padding: globalMargin * 4,
          children: [
            const SizedBox(height: 24),
            CustomTextField(
              controller: withdrawDepositController
                  .selectedCryptoNameTextEditingController,
              labelText: 'choose_cryptocurrency'.tr,
              parentContext: context,
              suffixIcon: Icon(
                size: 24,
                Iconsax.arrow_down_1_linear,
                color: theme.colorScheme.outline,
              ),
              onTap: showChooseCryptoModal,
              readOnly: true,
              prefixIcon: selectedSymbol != null
                  ? Padding(
                      padding: globalMargin * 3,
                      child: CustomCachedNetworkImage(
                        imageUrl: activeCustodialWallet?.logo ?? "",
                        height: 24,
                        width: 24,
                        fit: BoxFit.contain,
                      ),
                    )
                  : const SizedBox(),
            ),
            const SizedBox(height: 24),
            if (activeCustodialWallet?.deposit.networks.isNotEmpty ??
                false) ...[
              if (selectedSymbol != null &&
                  (activeCustodialWallet?.deposit.networks.length ?? 0) > 3)
                WithdrawDepositNetworkDropDown(
                  cryptoNetwork: activeCustodialWallet!.deposit.networks,
                  onSelect: (CryptoNetwork? network) async {
                    withdrawDepositController.resetDepositValue();

                    if (activeCustodialWallet == null || network == null) {
                      return;
                    }

                    withdrawDepositController.setSelectedNetwork(
                      activeCustodialWallet!.deposit.networks.indexWhere(
                        (entry) => entry.network == network.network,
                      ),
                      network,
                    );

                    await _fetchWalletAddress();

                    showMemoTagModal();
                  },
                )
              else if (selectedSymbol != null)
                WithdrawDepositNetworkWrap(
                  selectedNetworkIndex:
                      withdrawDepositController.selectedNetwork.$1,
                  cryptoNetwork: activeCustodialWallet!.deposit.networks,
                  onSelect: (int index, bool selected) async {
                    withdrawDepositController.resetDepositValue();

                    if (activeCustodialWallet == null) {
                      return;
                    }

                    withdrawDepositController.setSelectedNetwork(
                      selected ? index : -1,
                      activeCustodialWallet!.deposit.networks[index],
                    );

                    await _fetchWalletAddress();

                    showMemoTagModal();
                  },
                ),
            ],
            const SizedBox(height: 24),
            if (isFetchingWalletFailed) ...[
              CustomErrorWidget(
                onRetry: _fetchWalletAddress,
                ignoreHeightParameter: false,
              ),
            ] else if (selectedSymbol != null &&
                activeCustodialWallet!.deposit.networks.isNotEmpty &&
                withdrawDepositController.cryptoWalletAddress != null &&
                withdrawDepositController.cryptoWalletAddress!.isNotEmpty &&
                withdrawDepositController.selectedNetwork.$1.value != -1) ...[
              CryptoDepositSection(
                symbol: selectedSymbol ?? "",
                activeCustodialWallet: activeCustodialWallet!,
              ),
              const SizedBox(height: 24),
            ],
            FaqQuestionListSection(
              title: Text('faq'.tr, style: theme.textTheme.titleMedium),
              inputs: StrapiRequestInput(
                populate: StrapiFaqFilterType.question.name,
                filters: {
                  StrapiFaqFilterType.faqCategory: StrapiFaqType.deposit.name,
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
