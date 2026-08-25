// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../res/common/button_style.dart';
import '../../../res/enum/selected_sell_type.dart';
import '../../../screens/crypto/reset_crypto_related_values_params.dart';
import '../../alert/custom_alert.dart';
import '../../bank/select_bank_card_text_field.dart';
import '../../common/custom_modal_bottom_sheet.dart';
import '../../common/custom_switch.dart';
import '../../common/radio/custom_radio_button.dart';
import '../../common/radio/custom_radio_group.dart';
import '../../common/tooltip_info_modal.dart';
import '../../wallet/wallet_address_memo_tag_section.dart';
import '../crypto_alert_row_item.dart';
import '../stock_description_section.dart';
import '/../controllers/authorization/autho_controller.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../global_configs.dart';
import '/../models/alert/alert_type.dart';
import '/../models/crypto/crypto.dart';
import '/../models/route/routes_name.dart';
import '/../res/enum/alert_types.dart';
import '/../res/enum/order_type.dart';
import '/../res/enum/selected_buy_type.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import '/../screens/profile/add_new_bank_card_screen.dart';
import '/../widgets/crypto/crypto_details/crypto_amount_section.dart';
import '/../widgets/crypto/crypto_details/direct_sell_details_section.dart';
import 'crypto_man_details_section.dart';
import 'crypto_network_section.dart';

class CryptoInputSection extends StatefulWidget {
  const CryptoInputSection({super.key});

  @override
  State<CryptoInputSection> createState() => _CryptoInputSectionState();
}

class _CryptoInputSectionState extends State<CryptoInputSection>
    with AutomaticKeepAliveClientMixin {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  Crypto? crypto;

  bool showDirectSaleHint = false;
  bool showCryptoManHint = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Set crypto from controller
      crypto = cryptoCalculatorController.crypto;

      // Set default radio button value
      cryptoCalculatorController.setDefaultSelectedSellAndBuyType();

      // Update selected radio button
      showSellDifferentTypeHintModal(
        cryptoCalculatorController.selectedSellType,
      );
      // On check box changed
      _onCheckBoxChanged(
        buyType: cryptoCalculatorController.selectedBuyType,
        sellType: cryptoCalculatorController.selectedSellType,
      );

      // Recalculate min and max values
      cryptoCalculatorController.minMaxCalculator();
    });
  }

  // Change radio button selected option
  void _onCheckBoxChanged({
    SelectedBuyType? buyType,
    SelectedSellType? sellType,
  }) {
    // Reset value onChanged radio state to use user's selected network
    cryptoCalculatorController.needSetInitialNetwork = false;

    // Reset all crypto related variables
    cryptoCalculatorController.resetCryptoRelatedValue(
      params: ResetCryptoRelatedValuesParams().defaultValues.copyWith(
        needPriceReset: false,
        resetEnteredValues: false,
        needResetBuyType: false,
        needResetSellType: false,
        needResetInitialNetwork: false,
      ),
    );

    // Update ui selection
    setState(() {
      if (buyType != null) {
        cryptoCalculatorController.setSelectedBuyType = buyType;
      }
      if (sellType != null) {
        cryptoCalculatorController.setSelectedSellType = sellType;
      }
    });

    // Handle visibility of the wallet balance section again
    // (to hide crypto balance when not choosing custodialSell)
    cryptoCalculatorController.needToShowWalletBalanceSection();
  }

  // Navigate to bank card list screen and then open add new bank card screen
  void _navigateToBankCardListScreen() {
    AppNavigator.goNamed(routeName: RoutesName.bankCardsScreen);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => AppNavigator.pushNamed(
        id: RoutesName.pushNavigatorRoute,
        page: const AddNewBankCardScreen(),
      ),
    );
  }

  void showSellDifferentTypeHintModal(SelectedSellType sellType) {
    if (sellType == SelectedSellType.directSell && !showDirectSaleHint) {
      showDirectSaleHint = true;
      CustomModalBottomSheet(
        bottomSheetModal: TooltipInfoModal(
          descriptions: [
            CryptoAlertRowItem(
              text:
                  'message_sell_hint_maximum_time_to_register_a_cryptocurrency_sell'
                      .tr,
            ),
            CryptoAlertRowItem(
              text: 'message_sell_hint_calculate_exact_amount'.tr,
            ),
            CryptoAlertRowItem(
              text:
                  'message_sell_hint_matching_the_type_of_cryptocurrency_and_the_selected_blockchain_network'
                      .tr,
            ),
          ],
          buttonText: 'close'.tr,
        ),
      ).openBottomSheet(context: context);
    }

    if (sellType == SelectedSellType.cryptoMan && !showCryptoManHint) {
      showCryptoManHint = true;
      CustomModalBottomSheet(
        bottomSheetModal: TooltipInfoModal(
          descriptions: [
            CryptoAlertRowItem(
              text: 'message_sell_hint_introducing_crypto_man'.tr,
            ),
            CryptoAlertRowItem(
              text: 'message_sell_hint_description_crypto_man'.tr,
            ),
            CryptoAlertRowItem(
              text:
                  'message_sell_hint_crypto_man_minimum_and_maximum_amount_of_cryptocurrency'
                      .tr,
            ),
          ],
          buttonText: 'close'.tr,
        ),
      ).openBottomSheet(context: context);
    }
  }

  void _changeMemoStatus() {
    cryptoCalculatorController.needMemoTagCheck.value =
        !cryptoCalculatorController.needMemoTagCheck.value;

    if (cryptoCalculatorController.needMemoTagCheck.value) {
      cryptoCalculatorController.walletMemoTagTextEditingController.text = '';
    }
  }

  void _onBankCardSelect(int index) {
    // Fill the selected bank card index
    cryptoCalculatorController.bankController.selectedBankCardIndex.value =
        index;

    // Set the default bank card as selected
    cryptoCalculatorController.bankController.isChangingDefaultBankCard.value =
        true;
  }

  void _toggleDepositToWallet() {
    setState(() {
      cryptoCalculatorController.depositSellToWallet.value =
          !cryptoCalculatorController.depositSellToWallet.value;
    });
  }

  List<CustomRadioButton<T>> _buyRadioButtons<T>() {
    ThemeData theme = Theme.of(context);

    // Create the list of radio buttons
    List<CustomRadioButton<T>> radioButtons = [];

    // Personal wallet selection
    radioButtons.add(
      CustomRadioButton<T>(
        label: 'send_to_personal_wallet'.tr,
        value: SelectedBuyType.directBuy as T,
        enabled: crypto?.isSellToCustomerActive ?? false,
        radioChild: [
          Text(
            'crypto_send_to_your_wallet'.tr,
            style: theme.textTheme.bodySmall?.copyWith(
              height: 1.8,
              color: theme.colorScheme.outline,
            ),
          ),
          if (cryptoCalculatorController.selectedBuyType ==
              SelectedBuyType.directBuy) ...[
            const SizedBox(height: 12),
            const CryptoNetworkSection(needToShowTransferFee: true),
            if (cryptoCalculatorController.selectedNetworkIndex != -1 &&
                cryptoCalculatorController.selectedNetwork.value != null) ...[
              const SizedBox(height: 12),
              _walletAddressSection,
            ],
          ],
        ],
      ),
    );

    // Custodial selection
    radioButtons.add(
      CustomRadioButton<T>(
        label: 'keep_in_exchange_wallet'.tr,
        value: SelectedBuyType.custodialBuy as T,
        enabled: cryptoCalculatorController.hasCustodial,
        radioChild: [
          Text(
            'your_asset_add_to_iran_exchange'.tr,
            style: theme.textTheme.bodySmall?.copyWith(
              height: 1.8,
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );

    return radioButtons;
  }

  List<CustomRadioButton<T>> _sellRadioButtons<T>() {
    ThemeData theme = Theme.of(context);

    // Create the list of radio buttons
    List<CustomRadioButton<T>> radioButtons = [];

    bool hasQty =
        cryptoCalculatorController.qtyValue != nullString &&
        cryptoCalculatorController.qtyValue.isNotEmpty;

    // Not shown direct sell if crypto man is activated
    if (crypto?.isCryptoManActive == false) {
      bool showNetworkSection =
          cryptoCalculatorController.selectedSellType ==
              SelectedSellType.directSell &&
          hasQty;

      radioButtons.add(
        CustomRadioButton<T>(
          label: 'direct_sell_and_submit_order'.tr,
          enabled: crypto?.isBuyFromCustomerActive ?? false,
          value: SelectedSellType.directSell as T,
          radioChild: [
            Text(
              'use_your_wallet_txid'.tr,
              style: theme.textTheme.bodySmall?.copyWith(
                height: 1.8,
                color: theme.colorScheme.outline,
              ),
            ),
            if (showNetworkSection) ...[
              const SizedBox(height: 14),
              CryptoNetworkSection(
                key: ValueKey(cryptoCalculatorController.selectedSellType),
              ),
            ],
            if (cryptoCalculatorController.selectedNetwork.value != null &&
                cryptoCalculatorController.authController.isAuth) ...[
              const SizedBox(height: 8),
              DirectSellDetailsSection(
                key: ValueKey(cryptoCalculatorController.selectedNetwork.value),
              ),
            ],
            if (showNetworkSection) ...[_bankCardSection],
          ],
        ),
      );
    }

    // Sell personal wallet
    radioButtons.add(
      CustomRadioButton<T>(
        label: 'sell_from_iran_exchange_wallet'.tr,
        value: SelectedSellType.custodialSell as T,
        enabled: cryptoCalculatorController.hasCustodial,
        radioChild: [
          Text(
            'will_be_sold_crypto_currency'.tr,
            style: theme.textTheme.bodySmall?.copyWith(
              height: 1.8,
              color: theme.colorScheme.outline,
            ),
          ),
          if (cryptoCalculatorController.selectedSellType ==
                  SelectedSellType.custodialSell &&
              cryptoCalculatorController.hasCustodial) ...[
            _bankCardSection,
          ],
        ],
      ),
    );

    if (crypto?.isCryptoManActive == true) {
      radioButtons.add(
        CustomRadioButton<T>(
          label: 'fast_sell_crypto_man'.tr,
          value: SelectedSellType.cryptoMan as T,
          enabled: crypto?.isCryptoManActive ?? false,
          radioChild: [
            Text(
              'personal_wallet_to_crypto_man_address'.tr,
              style: theme.textTheme.bodySmall?.copyWith(
                height: 1.8,
                color: theme.colorScheme.outline,
              ),
            ),
            if (cryptoCalculatorController.selectedSellType ==
                SelectedSellType.cryptoMan) ...[
              const SizedBox(height: 12),
              //if not auth, show login button
              if (!cryptoCalculatorController.authController.isAuth) ...[
                OutlinedButton(
                  onPressed: () {
                    cryptoCalculatorController.authController
                        .navigateToAuthScreen(
                          context: context,
                          actionOnCloseLogin: (_) => Future.microtask(() async {
                            // await _initCryptoManControllerVariables();
                            setState(() {});
                          }),
                        );
                  },
                  style: buttonStyle,
                  child: Text('login_to_account'.tr),
                ),
              ] else if (!authOController.bankCardVerified.value) ...[
                CustomAlert(
                  alertType: AlertType(
                    type: AlertTypes.information,
                    button: 'add_bank_card'.tr,
                    alertTitle: 'add_bank_card'.tr,
                    alertDesc: 'use_crypto_man_need_a_verified_bank_card'.tr,
                  ),
                  needIcon: false,
                  needTitle: false,
                  isDismissible: false,
                  onTap: _navigateToBankCardListScreen,
                ),
              ] else ...[
                CustomAlert(
                  alertType: AlertType(
                    type: AlertTypes.warning,
                    alertTitle: 'crypto_man'.tr,
                    alertDesc: 'crypto_man_alert_description'.tr,
                  ),
                  needIcon: false,
                  needTitle: false,
                  isDismissible: false,
                ),
                const SizedBox(height: 20),
                CryptoNetworkSection(
                  key: ValueKey(cryptoCalculatorController.selectedSellType),
                ),
                if (cryptoCalculatorController.selectedNetwork.value !=
                    null) ...[
                  CryptoManDetailsSection(
                    key: ValueKey(
                      cryptoCalculatorController.selectedNetwork.value,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ],
          ],
        ),
      );
    }

    return radioButtons;
  }

  // Show bank card selection if not deposit to wallet
  Widget get _bankCardSection {
    ThemeData theme = Theme.of(context);

    return Obx(
      () => Column(
        children: [
          const SizedBox(height: 14),
          // Bank card selection section
          cryptoCalculatorController.depositSellToWallet.value
              ? const SizedBox.shrink()
              : SelectBankCardTextField(
                  labelText: 'select_the_card_number'.tr,
                  bankController: cryptoCalculatorController.bankController,
                  enabled:
                      !cryptoCalculatorController.depositSellToWallet.value,
                  selectedBankCardIndex: cryptoCalculatorController
                      .bankController
                      .selectedBankCardIndex
                      .value,
                  onSelectItemClicked: (int index) {
                    _onBankCardSelect(index);
                  },
                  needMargin: false,
                  needToSetSelectedCarsAsDefault: true,
                  needToSetDefaultBankCardAsSelected: true,
                ),
          if (cryptoCalculatorController.authController.isAuth) ...[
            Row(
              children: [
                InkWell(
                  borderRadius: globalBorderRadius,
                  onTap: () => _toggleDepositToWallet(),
                  child: Row(
                    children: [
                      CustomSwitch(
                        value: cryptoCalculatorController
                            .depositSellToWallet
                            .value,
                        activeColor: theme.colorScheme.primary,
                        inactiveColor: theme.colorScheme.outlineVariant,
                        activeBoxColor: theme.colorScheme.surface,
                        inactiveBoxColor: theme.colorScheme.surface,
                        onChanged: (bool value) => _toggleDepositToWallet(),
                      ),
                      const SizedBox(width: 8),
                      Text('${'deposit_to_wallet'.tr} ${'iran_exchange'.tr}'),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    CustomModalBottomSheet(
                      bottomSheetModal: TooltipInfoModal(
                        title: 'deposit_to_iran_exchange'.tr,
                        description:
                            'desired_amount_will_deposited_to_iran_exchange_site'
                                .tr,
                      ),
                    ).openBottomSheet(context: context);
                  },
                  icon: const Icon(size: 16, Iconsax.info_circle_linear),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Show this section just in buy from iranicard
  Widget get _walletAddressSection {
    if (cryptoCalculatorController.cryptoOrderType.value ==
        OrderType.sellToIranicard) {
      return const SizedBox.shrink();
    }

    return Obx(
      () => WalletAddressMemoTagSection(
        cryptoSymbol: crypto?.symbol ?? '',
        changeMemoStatus: _changeMemoStatus,
        network: cryptoCalculatorController.selectedNetwork.value!,
        addressTextEditingController:
            cryptoCalculatorController.walletAddressTextEditingController,
        memoTagTextEditingController:
            cryptoCalculatorController.walletMemoTagTextEditingController,
        needMemoTag: cryptoCalculatorController.selectedNetworkIndex != -1
            ? crypto
                      ?.buyFromIraniCardNetworks[cryptoCalculatorController
                          .selectedNetworkIndex]
                      .sameAddress ??
                  false
            : false,
        needMemoTagCheck: cryptoCalculatorController.needMemoTagCheck.value,
        addressValidation: (bool isValid) {
          // Check address validation
          cryptoCalculatorController.isWalletAddressValid = isValid;
        },
        memoTagValidation: (bool isValid) {
          // Check memo tag validation
          cryptoCalculatorController.isWalletMemoTagValid = isValid;
        },
      ),
    );
  }

  Widget get _buildTypeSelectionSection {
    if (cryptoCalculatorController.productHasStock) {
      return const SizedBox.shrink();
    }

    // Check for order type
    switch (cryptoCalculatorController.cryptoOrderType.value) {
      case OrderType.buyFromIranicard:
        return CustomRadioGroup<SelectedBuyType>(
          groupValue: cryptoCalculatorController.selectedBuyType,
          onChanged: (SelectedBuyType? value) {
            if (value != null) _onCheckBoxChanged(buyType: value);
          },
          radioButtons: _buyRadioButtons<SelectedBuyType>(),
        );
      case OrderType.sellToIranicard:
        return CustomRadioGroup<SelectedSellType>(
          groupValue: cryptoCalculatorController.selectedSellType,
          onChanged: (SelectedSellType? value) {
            if (value != null) {
              showSellDifferentTypeHintModal(value);
              _onCheckBoxChanged(sellType: value);
              //recalculate min and max values
              cryptoCalculatorController.minMaxCalculator();
            }
          },
          radioButtons: _sellRadioButtons<SelectedSellType>(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required when using AutomaticKeepAliveClientMixin

    return GetBuilder(
      init: cryptoCalculatorController,
      builder: (_) => ListView(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 16),
          //show stock description if product has stock
          if (cryptoCalculatorController.productHasStock) ...[
            StockDescriptionSection(
              stockDescription: crypto?.stockDescription ?? '',
            ),
          ] else if (!cryptoCalculatorController.isSelectedTradeActive) ...[
            Padding(
              padding: globalMargin * 4,
              child: Text(
                'crypto_not_active'.trParams({
                  'type':
                      cryptoCalculatorController.cryptoOrderType.value ==
                          OrderType.buyFromIranicard
                      ? 'buy'.tr
                      : 'sell'.tr,
                  'cryptoName': crypto?.nameFa ?? crypto?.symbol ?? '',
                }),
              ),
            ),
          ],
          Padding(
            padding: globalMargin * 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const CryptoAmountSection(),
                const SizedBox(height: 18),
                Text(
                  'select_type_way'.trParams({
                    'type':
                        cryptoCalculatorController.cryptoOrderType.value ==
                            OrderType.buyFromIranicard
                        ? 'buy'.tr
                        : 'sell'.tr,
                  }),
                ),
                const SizedBox(height: 8),
                _buildTypeSelectionSection,
                const SizedBox(height: 200),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
