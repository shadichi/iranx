// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/profile/wallet/crypto_wallet_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../models/route/routes_name.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/iconsax.dart';
import '../../widgets/common/snack_bars.dart';
import '../../widgets/crypto/crypto_list_modal.dart';
import '../../widgets/shimmer/base/custom_item_shimmer.dart';
import '../../widgets/wallet/withdraw_deposit_network/withdraw_deposit_network_drop_down.dart';
import '../../widgets/wallet/withdraw_deposit_network/withdraw_deposit_network_wrap.dart';
import '../qr_code_scanner_screen.dart';
import '/../controllers/crypto/crypto_search_controller.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../models/add_new_wallet.dart';
import '/../models/crypto/crypto.dart';
import '/../models/crypto/crypto_network.dart';
import '/../models/search_result.dart';
import '/../res/common/button_style.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_cached_network_image.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/shimmer/button_shimmer.dart';
import '/../widgets/textfield/custom_text_field.dart';

class AddCryptoWalletScreen extends StatefulWidget {
  const AddCryptoWalletScreen({super.key});

  @override
  State<AddCryptoWalletScreen> createState() => _AddCryptoWalletScreenState();
}

class _AddCryptoWalletScreenState extends State<AddCryptoWalletScreen> {
  CryptoSearchController cryptoSearchController = Get.find(
    tag: AllControllersKey.cryptoControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  bool isInitValidator = true;
  bool isNetworkLoading = false;
  bool isCryptoSelected = false;
  bool isUploadingWallet = false;
  bool isNetworkSelected = false;

  bool needMemo = false;

  Crypto? crypto;
  String? selectedCryptoSymbol;
  CryptoNetwork? cryptoNetwork;
  SearchResult? selectedNetwork;

  TextEditingController walletNameController = TextEditingController();
  TextEditingController walletAddressController = TextEditingController();
  TextEditingController walletMemoTagController = TextEditingController();
  CryptoWalletController cryptoWalletController = CryptoWalletController();

  void _handleScanWalletClicked() {
    AppNavigator.push(
      id: RoutesName.qrCodeScannerScreen,
      page: QrCodeScannerScreen(title: 'scan_wallet'.tr),
    ).then((value) {
      setState(() {
        isInitValidator = false;
      });
      if (value != null) {
        setState(() {
          walletAddressController.text = value;
        });
      } else {
        walletAddressController.text = '';
      }
    });
  }

  String? _walletNameValidator(String value) {
    if (isInitValidator) return null;
    if (value.isEmpty) {
      return 'enter_crypto_wallet_name'.tr;
    }
    return null;
  }

  String? _memoTagValidator(CryptoNetwork cryptoNetwork, String value) {
    if (isInitValidator) return null;
    if (cryptoNetwork.sameAddress && cryptoNetwork.memoRegex != null) {
      final memoRegex = RegExp(cryptoNetwork.memoRegex!);
      if (!memoRegex.hasMatch(value)) {
        return 'crypto_wallet_memo_not_valid'.tr;
      }
    }
    return null;
  }

  String? _walletAddressValidator(CryptoNetwork cryptoNetwork, String value) {
    if (isInitValidator) return null;
    if (value.isEmpty) {
      return 'enter_wallet_address'.tr;
    }
    final walletRegex = RegExp(cryptoNetwork.addressRegex);
    if (!walletRegex.hasMatch(value)) {
      return 'crypto_wallet_address_not_valid'.tr;
    }

    return null;
  }

  //reset all data if user select new crypto
  void _resetExitingData(String symbol) {
    // set crypto selected value
    selectedCryptoSymbol = symbol;

    //reset network index
    cryptoWalletController.selectedNetworkIndex.value = -1;

    //reset boolean value
    isInitValidator = true;
    isCryptoSelected = true;
    isNetworkSelected = false;

    //clear all textEditingController text
    walletNameController.clear();
    walletAddressController.clear();
    walletMemoTagController.clear();

    //update ui
    setState(() {});
  }

  //check if any variable empty don't let user to press save button
  bool _validateFiled() {
    return (crypto == null ||
        cryptoNetwork == null ||
        walletNameController.text.isEmpty ||
        walletAddressController.text.isEmpty ||
        isNetworkLoading ||
        !isCryptoSelected ||
        !isNetworkSelected);
  }

  //set selected network value
  void _setSelectedNetworkWrap({required bool selected, required int index}) {
    setState(() {
      if (selected) {
        cryptoWalletController.selectedNetworkIndex.value = index;
        isNetworkSelected = true;
        cryptoNetwork = crypto!.buyFromIraniCardNetworks[index];
      } else {
        cryptoWalletController.selectedNetworkIndex.value = -1;
        isNetworkSelected = false;
        cryptoNetwork = null;
      }
      walletNameController.clear();
      walletAddressController.clear();
      walletMemoTagController.clear();
      isInitValidator = true;
    });
  }

  Future<void> _setSelectedNetworkDropDown(CryptoNetwork? cryptoNetwork) async {
    var index = crypto!.buyFromIraniCardNetworks.indexWhere(
      (entry) => entry.network == cryptoNetwork?.network,
    );
    _setSelectedNetworkWrap(selected: true, index: index);
  }

  //load selected crypto data
  Future<void> _loadSelectedCrypto(String? cryptoSymbol) async {
    if (cryptoSymbol == null) return;
    setState(() {
      isNetworkLoading = true;
    });
    await tradeController.getCryptoDetails(symbol: cryptoSymbol).then((value) {
      if (value != null) {
        crypto = value;
      } else {
        crypto = null;

        showSnackBar(
          title: 'error'.tr,
          message: tradeController.apiMessage,
          type: SnackBarType.fail,
        );
      }
    });
    setState(() {
      isNetworkLoading = false;
    });
  }

  Future<void> _addNewWallet() async {
    //check fields validation
    if (_walletNameValidator(walletNameController.text) != null ||
        _walletAddressValidator(cryptoNetwork!, walletAddressController.text) !=
            null) {
      return;
    }
    if (cryptoNetwork!.sameAddress) {
      if (_memoTagValidator(cryptoNetwork!, walletMemoTagController.text) !=
          null) {
        return;
      }
    }

    setState(() {
      isUploadingWallet = true;
    });

    //fill save wallet api body data
    AddNewWallet walletBody = AddNewWallet(
      walletAddress: walletAddressController.text,
      network: cryptoNetwork!.network,
      cryptoSymbol: crypto!.symbol,
      walletName: walletNameController.text,
      needMemoTag: cryptoNetwork!.sameAddress,
      memoTag: walletMemoTagController.text,
    );

    await cryptoWalletController.addNewWallet(walletData: walletBody).then((
      value,
    ) {
      if (value) {
        AppNavigator.pop(result: true);
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: cryptoWalletController.apiMessage,
          type: SnackBarType.fail,
        );
      }
    });
    setState(() {
      isUploadingWallet = false;
    });
  }

  void clickOnConfirmMemo() {
    setState(() {
      needMemo = !needMemo;
    });

    //clear text when need memo checked
    if (needMemo) {
      walletMemoTagController.text = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return CustomScaffold(
      appBarCenterTitle: false,
      appBarText: 'add_wallet'.tr,
      appBarBackgroundColor: theme.colorScheme.surface,
      appBarBottomDivider: true,
      appBarBottomLoading: isUploadingWallet,
      bottomSheetLoadingBuilder: (context) => const ButtonShimmer(),
      bottomSheet: FilledButton(
        style: buttonStyle,
        onPressed: _validateFiled() ? null : () async => await _addNewWallet(),
        child: Text('save_crypto_wallet'.tr),
      ),
      bodyBuilder: (BuildContext context) => Column(
        children: [
          Expanded(
            child: ListView(
              shrinkWrap: true,
              children: [
                const SizedBox(height: 27),
                if (isNetworkLoading) ...[
                  CustomItemShimmer(
                    item: Container(
                      height: 54,
                      margin: globalMargin * 4,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
                ] else ...[
                  InkWell(
                    onTap: () {
                      CustomModalBottomSheet(
                        bottomSheetModal: const CryptoListModal(),
                        bottomSafeArea: false,
                        enableDrag: false,
                        actionOnCloseModal: (value) async {
                          if (value != null) {
                            _resetExitingData(value);
                            await _loadSelectedCrypto(value);
                          }
                        },
                      ).openBottomSheet(context: context);
                    },
                    child: Padding(
                      padding: globalMargin * 4,
                      child: Container(
                        width: width,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: globalBorderRadius,
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(width: 16),
                            if (isCryptoSelected &&
                                selectedCryptoSymbol != null &&
                                crypto != null) ...[
                              CustomCachedNetworkImage(
                                width: 20,
                                height: 20,
                                imageUrl: crypto!.imageUrl,
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: Text(
                                isCryptoSelected && selectedCryptoSymbol != null
                                    ? crypto?.name ?? ''
                                    : 'choose_cryptocurrency'.tr,
                                style: theme.textTheme.bodyMedium!.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(size: 24, Iconsax.arrow_down_1_linear),
                            const SizedBox(width: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (isCryptoSelected &&
                    !isNetworkLoading &&
                    crypto != null) ...[
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      if (crypto!.buyFromIraniCardNetworks.length > 3) ...[
                        Padding(
                          padding: globalMargin * 4,
                          child: Text(
                            'transmission_network'.tr,
                            style: theme.textTheme.bodyLarge!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: EdgeInsets.only(
                            right: globalMargin.right * 4,
                          ),
                          child: WithdrawDepositNetworkDropDown(
                            cryptoNetwork: crypto!.buyFromIraniCardNetworks,
                            onSelect: (CryptoNetwork? cryptoNetwork) {
                              _setSelectedNetworkDropDown(cryptoNetwork);
                            },
                          ),
                        ),
                      ] else ...[
                        Padding(
                          padding: EdgeInsets.only(
                            right: globalMargin.right * 4,
                          ),
                          child: WithdrawDepositNetworkWrap(
                            selectedNetworkIndex:
                                cryptoWalletController.selectedNetworkIndex,
                            cryptoNetwork: crypto!.buyFromIraniCardNetworks,
                            onSelect: (int index, bool selected) {
                              _setSelectedNetworkWrap(
                                selected: selected,
                                index: index,
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                (isCryptoSelected &&
                        isNetworkSelected &&
                        crypto != null &&
                        cryptoNetwork != null)
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 32),
                          Padding(
                            padding: globalMargin * 4,
                            child: CustomTextField(
                              controller: walletAddressController,
                              labelText: 'wallet_address'.tr,
                              enableBorderColor:
                                  theme.colorScheme.outlineVariant,
                              errorText: _walletAddressValidator(
                                cryptoNetwork!,
                                walletAddressController.text,
                              ),
                              parentContext: context,
                              onChanged: (value) => setState(() {
                                isInitValidator = false;
                              }),
                              supporting: Obx(
                                () => Text(
                                  'crypto_wallet_address_desc'.trParams({
                                    'name':
                                        cryptoWalletController
                                                .selectedNetworkIndex
                                                .value ==
                                            -1
                                        ? cryptoNetwork!.name
                                        : crypto!
                                              .buyFromIraniCardNetworks[cryptoWalletController
                                                  .selectedNetworkIndex
                                                  .value]
                                              .name,
                                  }),
                                  style: theme.textTheme.labelMedium!.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(width: 8),
                                  InkWell(
                                    borderRadius: globalBorderRadius,
                                    onTap: () => _handleScanWalletClicked(),
                                    child: Icon(
                                      size: 24,
                                      Iconsax.scan_linear,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (cryptoNetwork!.sameAddress) ...[
                            const SizedBox(height: 32),
                            Padding(
                              padding: globalMargin * 4,
                              child: CustomTextField(
                                enabled: !needMemo,
                                controller: walletMemoTagController,
                                labelText: 'wallet_tag'.tr,
                                enableBorderColor:
                                    theme.colorScheme.outlineVariant,
                                parentContext: context,
                                errorText: _memoTagValidator(
                                  cryptoNetwork!,
                                  walletAddressController.text,
                                ),
                                onChanged: (value) => setState(() {
                                  isInitValidator = false;
                                }),
                              ),
                            ),
                            Padding(
                              padding: globalMargin * 4,
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    child: Checkbox(
                                      visualDensity: VisualDensity.compact,
                                      value: needMemo,
                                      side: BorderSide(
                                        width: 1.5,
                                        color: theme.colorScheme.outline,
                                      ),
                                      onChanged: (value) =>
                                          clickOnConfirmMemo(),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: InkWell(
                                      splashColor: Colors.transparent,
                                      highlightColor: Colors.transparent,
                                      onTap: clickOnConfirmMemo,
                                      child: Text(
                                        'i_dont_have_memo'.tr,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 32),
                          Padding(
                            padding: globalMargin * 4,
                            child: CustomTextField(
                              controller: walletNameController,
                              enableBorderColor:
                                  theme.colorScheme.outlineVariant,
                              errorText: _walletNameValidator(
                                walletNameController.text,
                              ),
                              labelText: 'custom_title'.tr,
                              parentContext: context,
                              onChanged: (value) => setState(() {
                                isInitValidator = false;
                              }),
                              hintText: 'crypto_wallet_name_desc'.tr,
                              hintStyle: theme.textTheme.bodyLarge!.copyWith(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                          const SizedBox(height: 150),
                        ],
                      )
                    : const SizedBox(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
