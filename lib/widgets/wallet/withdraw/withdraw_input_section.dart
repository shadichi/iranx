// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../textfield/custom_text_field.dart';
import '../all_stock_section.dart';
import '../wallet_address_memo_tag_section.dart';
import '../withdraw_deposit_network/withdraw_deposit_network_drop_down.dart';
import '../withdraw_deposit_network/withdraw_deposit_network_wrap.dart';
import '/../controllers/profile/wallet/withdraw_deposit_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../models/crypto/crypto_network.dart';
import '/../models/wallet/active_custodial_wallet.dart';
import '/../res/common/universal_converter.dart';
import '/../res/key/all_controllers_key.dart';

class WithdrawInputSection extends StatefulWidget {
  final String symbol;
  final ActiveCustodialWallet selectCustodialWallet;

  const WithdrawInputSection({
    super.key,
    required this.symbol,
    required this.selectCustodialWallet,
  });

  @override
  State<WithdrawInputSection> createState() => _WithdrawInputSectionState();
}

class _WithdrawInputSectionState extends State<WithdrawInputSection> {
  WithdrawDepositController withdrawDepositController = Get.find(
    tag: AllControllersKey.withDrawDepositControllerKey,
  );

  bool isInitValidator = true;

  void changeMemoStatus() {
    withdrawDepositController.needMemoTag.value =
        !withdrawDepositController.needMemoTag.value;

    if (withdrawDepositController.needMemoTag.value) {
      withdrawDepositController.memoTagTextEditingController.text = '';
    }
  }

  /// Fetches the selected network's min/max withdraw values.
  (num min, num max) get _selectedMinMax =>
      withdrawDepositController.findSelectedNetworkMinMaxWithdraw(
        selectedCustodialWallet: widget.selectCustodialWallet,
      );

  /// Formats a numeric value: fixed 6 decimals → grouping → trim zeros → locale digits.
  String _formatAmount(num value) {
    return TextsController().convertDigitsByLocale(
      TextsController().removeTrailingZeros(
        value.toStringAsFixed(6).seRagham(),
      ),
    );
  }

  /// Builds the translated "min_max_withdrawal_amount" string.
  String _minMaxMessage() {
    final (min, max) = _selectedMinMax;
    return 'min_max_withdrawal_amount'.trParams({
      'min': _formatAmount(min),
      'max': _formatAmount(max),
    });
  }

  String? minMaxValidator(String? value) {
    if (isInitValidator) return null;

    final (min, max) = _selectedMinMax;
    final amount = DynamicConverter.toNumValue(value ?? '0');

    if (amount > max || amount < min) {
      return _minMaxMessage();
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        if (widget.selectCustodialWallet.withdrawal.networks.length > 3)
          WithdrawDepositNetworkDropDown(
            cryptoNetwork: widget.selectCustodialWallet.withdrawal.networks,
            onSelect: (CryptoNetwork? cryptoNetwork) {
              if (cryptoNetwork == null) return;

              withdrawDepositController.resetWithdrawValue(
                needResetNetwork: false,
              );

              withdrawDepositController.setSelectedNetwork(
                widget.selectCustodialWallet.withdrawal.networks.indexWhere(
                  (entry) => entry.network == cryptoNetwork.network,
                ),
                cryptoNetwork,
              );
            },
          )
        else
          WithdrawDepositNetworkWrap(
            selectedNetworkIndex: withdrawDepositController.selectedNetwork.$1,
            cryptoNetwork: widget.selectCustodialWallet.withdrawal.networks,
            onSelect: (int index, bool selected) {
              withdrawDepositController.resetWithdrawValue(
                needResetNetwork: false,
              );

              withdrawDepositController.setSelectedNetwork(
                selected ? index : -1,
                widget.selectCustodialWallet.withdrawal.networks[index],
              );
            },
          ),
        const SizedBox(height: 24),
        Obx(
          () => withdrawDepositController.selectedNetwork.$1.value != -1
              ? Column(
                  children: [
                    CustomTextField(
                      controller:
                          withdrawDepositController.amountTextEditingController,
                      labelText: 'withdrawal_amount'.tr,
                      parentContext: context,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      scrollPadding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom + 200,
                      ),
                      // 9 digits of maxNumberOfDecimals + 2 for 0.
                      maxLength:
                          WithdrawDepositController.maxNumberOfDecimals + 2,
                      suffixIcon: AllStockSection(
                        balance: DynamicConverter.toNumValue(
                          withdrawDepositController.cryptoWalletBalance,
                        ),
                        onStockTap: () {
                          // Fill amount with the crypto wallet balance of the user
                          withdrawDepositController
                              .amountTextEditingController
                              .text = TextsController().convertDigitsByLocale(
                            withdrawDepositController.cryptoWalletBalance
                                .seRagham(),
                          );

                          // Calculate final price
                          withdrawDepositController.calculateWithdrawPrice(
                            wallet: widget.selectCustodialWallet,
                            amountValue:
                                withdrawDepositController.cryptoWalletBalance,
                          );
                        },
                      ),
                      needSeRagham: true,
                      needFormatTextFieldNumber: true,
                      onChanged: (value) {
                        // Set withdraw value
                        String amountValue = withdrawDepositController
                            .amountTextEditingController
                            .text
                            .removeSeRagham()
                            .toEnglishDigit();

                        withdrawDepositController.calculateWithdrawPrice(
                          amountValue: amountValue,
                          wallet: widget.selectCustodialWallet,
                        );

                        isInitValidator = false;

                        setState(() {});
                      },
                      supporting: minMaxValue,
                      errorText: minMaxValidator(
                        withdrawDepositController
                            .amountTextEditingController
                            .text,
                      ),
                    ),
                    const SizedBox(height: 24),
                    WalletAddressMemoTagSection(
                      cryptoSymbol: widget.symbol,
                      network:
                          widget
                              .selectCustodialWallet
                              .withdrawal
                              .networks[withdrawDepositController
                              .selectedNetwork
                              .$1
                              .value],
                      addressTextEditingController: withdrawDepositController
                          .addressTextEditingController,
                      memoTagTextEditingController: withdrawDepositController
                          .memoTagTextEditingController,
                      needMemoTag: widget
                          .selectCustodialWallet
                          .withdrawal
                          .networks[withdrawDepositController
                              .selectedNetwork
                              .$1
                              .value]
                          .sameAddress,
                      needMemoTagCheck:
                          withdrawDepositController.needMemoTag.value,
                      changeMemoStatus: changeMemoStatus,
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget get minMaxValue {
    final theme = Theme.of(context);

    return Text(
      _minMaxMessage(),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
