// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../res/enum/custom_snackbar_position.dart';
import '../../../res/enum/purchase_type.dart';
import '../../../widgets/common/snack_bars.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../controllers/profile/wallet/withdraw_deposit_controller.dart';
import '/../controllers/routes/app_navigator.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/strapi/strapi_request_input.dart';
import '/../models/wallet/active_custodial_wallet.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/strapi_filter_type.dart';
import '/../res/enum/wallet_action_type.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_cached_network_image.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/faq/faq_question_list_section.dart';
import '/../widgets/main_app_bar_section.dart';
import '/../widgets/shimmer/button_shimmer.dart';
import '/../widgets/shimmer/withdraw_screen_shimmer.dart';
import '/../widgets/textfield/custom_text_field.dart';
import '/../widgets/wallet/otp_modal.dart';
import '/../widgets/wallet/withdraw/crypto_withdraw_info_modal.dart';
import '/../widgets/wallet/withdraw/withdraw_custodial_wallets_modal.dart';
import '/../widgets/wallet/withdraw/withdraw_final_price.dart';
import '/../widgets/wallet/withdraw/withdraw_input_section.dart';

class CryptoWithdrawScreen extends StatefulWidget {
  final String? source;
  final String? symbol;

  const CryptoWithdrawScreen({super.key, this.source, this.symbol});

  @override
  State<CryptoWithdrawScreen> createState() => _CryptoWithdrawScreenState();
}

class _CryptoWithdrawScreenState extends State<CryptoWithdrawScreen> {
  String? finalSymbol;

  bool isFailed = false;
  bool isLoading = false;
  bool isWithdrawActive = false;
  bool isRequestWithdrawLoading = false;
  bool isActivationWithdrawLoading = false;

  ActiveCustodialWallet? selectedCustodialWallet;

  WithdrawDepositController withdrawDepositController = Get.find(
    tag: AllControllersKey.withDrawDepositControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // show hint
      _openWithdrawHintModal();
      await _fetchCustodialWallets();
    });
    super.initState();
  }

  // Open hint modal in init state
  void _openWithdrawHintModal() {
    const CustomModalBottomSheet(
      bottomSheetModal: CryptoWithdrawInfoModal(),
    ).openBottomSheet(context: context);
  }

  Future<void> _fetchCustodialWallets() async {
    //fill final symbol with coming symbol
    if (widget.symbol != null) {
      finalSymbol = widget.symbol ?? '';
    }

    setState(() {
      isLoading = true;
      isFailed = false;
    });

    //check withdraw status if symbol selected
    if (finalSymbol != null) await _checkWithdrawActivation(finalSymbol!);

    await withdrawDepositController
        .getActiveCustodialWallets(WalletActionType.withdrawal)
        .then((isSuccess) async {
          if (!isSuccess) {
            isFailed = true;
            showSnackBar(
              title: 'error'.tr,
              message: withdrawDepositController.apiMessage,
              type: SnackBarType.fail,
            );
          } else {
            if (finalSymbol != null) {
              _findSelectedSymbol();
              _fetchWalletsBalance();
            }
            //fill selected wallet name
            if (selectedCustodialWallet == null) {
              withdrawDepositController
                      .selectedCryptoNameTextEditingController
                      .text =
                  '';
            } else {
              withdrawDepositController
                      .selectedCryptoNameTextEditingController
                      .text =
                  '${selectedCustodialWallet?.faName} / ${selectedCustodialWallet?.symbol}';
            }
            isFailed = false;
          }
        });
    setState(() {
      isLoading = false;
    });
  }

  void _findSelectedSymbol() {
    selectedCustodialWallet = withdrawDepositController.activeCustodialWallets
        .firstWhereOrNull((wallet) => wallet.symbol == finalSymbol);
  }

  Future<void> _fetchWalletsBalance() async {
    await withdrawDepositController.getCryptoWalletBalance(finalSymbol!);
  }

  Future<void> _checkWithdrawActivation(String symbol) async {
    setState(() {
      isWithdrawActive = false;
      isActivationWithdrawLoading = true;
    });
    await withdrawDepositController.checkWithdrawActivation(symbol).then((
      isActive,
    ) {
      isWithdrawActive = isActive;
    });
    setState(() {
      isActivationWithdrawLoading = false;
    });
  }

  //validate all withdraw fields
  Future<void> _validateWithDrawFields() async {
    String? calculateFinalPrice = '0';

    if (withdrawDepositController.amountTextEditingController.text
        .trim()
        .isNotEmpty) {
      //calculate final price with adding the entered amount and fee
      num amount =
          num.tryParse(
            withdrawDepositController.amountTextEditingController.text
                .trim()
                .toEnglishDigit()
                .removeSeRagham(),
          ) ??
          0;
      num fee = selectedCustodialWallet?.withdrawal.fee ?? 0;
      calculateFinalPrice = (amount + fee).toString();
    }

    // check if user didn't select any symbol
    if (finalSymbol == null) {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_select_desired_currency'.tr,
        type: SnackBarType.fail,
      );
      return;
    }

    //check if amount is empty
    if (withdrawDepositController.amountTextEditingController.text
        .trim()
        .isEmpty) {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_enter_withdrawal_amount'.tr,
        type: SnackBarType.fail,
      );
      return;
    }

    //check if selected qty amount greater than min withdraw
    final withdrawMin = withdrawDepositController
        .findSelectedNetworkMinMaxWithdraw(
          selectedCustodialWallet: selectedCustodialWallet,
        )
        .$1;
    if ((num.tryParse(calculateFinalPrice) ?? 0) < withdrawMin) {
      showSnackBar(
        title: 'error'.tr,
        message: 'currency_must_be_greater_than_min_value'.trParams({
          'name': selectedCustodialWallet?.faName ?? '',
          'minValue': TextsController().convertDigitsByLocale(
            TextsController().removeTrailingZeros(
              withdrawMin.toStringAsFixed(3),
            ),
          ),
        }),
        type: SnackBarType.fail,
      );
      return;
    }

    //check wallet address
    if (withdrawDepositController.addressTextEditingController.text
        .trim()
        .isEmpty) {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_select_wallet_address'.tr,
        type: SnackBarType.fail,
      );
      return;
    }

    //check if wallet balance smaller than qty amount
    // if (num.tryParse(withdrawDepositController.cryptoWalletBalance)! <
    //     num.tryParse(calculateFinalPrice)!) {
    //   showSnackBar(
    //     title: 'error'.tr,
    //     message: 'wallet_balance_smaller_than_selected_amount'.trParams({
    //       'name': selectedCustodialWallet?.faName ?? '',
    //     }),
    //     type: SnackBarType.fail,
    //   );
    //   return;
    // }

    //check if user tap on memo tag tick
    if (!withdrawDepositController.needMemoTag.value &&
        withdrawDepositController.memoTagTextEditingController.text
            .trim()
            .isEmpty &&
        selectedCustodialWallet
                ?.withdrawal
                .networks[withdrawDepositController.selectedNetwork.$1.value]
                .sameAddress ==
            true) {
      showSnackBar(
        title: 'error'.tr,
        message: 'input_memo_tag_is_required'.tr,
        type: SnackBarType.fail,
      );
      return;
    }

    await _sendWithdrawRequest();
  }

  Future<void> _sendWithdrawRequest() async {
    setState(() {
      isRequestWithdrawLoading = true;
    });

    final isSuccess = await withdrawDepositController.withdrawWallet(
      wallet: selectedCustodialWallet!,
    );

    if (isSuccess) {
      if (withdrawDepositController.traceCode != null && mounted) {
        CustomModalBottomSheet(
          enableDrag: true,
          isDismissible: false,
          bottomSheetModal: OtpModal(
            purchaseType: PurchaseType.withdraw,
            symbol: finalSymbol ?? tradeController.defaultCrypto,
          ),
        ).openBottomSheet(context: context);
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: 'error_occurred'.tr,
          type: SnackBarType.fail,
        );
      }
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: withdrawDepositController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    setState(() {
      isRequestWithdrawLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: MainAppBarSection(
        context: context,
        title: 'withdraw_currency'.trParams({
          'currency': !isLoading ? selectedCustodialWallet?.faName ?? '' : '',
        }),
        needBackButton: true,
        onTap: () => widget.source == null
            ? AppNavigator.pop()
            : AppNavigator.go(route: widget.source ?? ''),
        needSupport: true,
        isLoading: isActivationWithdrawLoading || isRequestWithdrawLoading,
      ),
      isContentLoading: isLoading,
      loadingBuilder: (context) => const WithdrawScreenShimmer(),
      isContentFailed: isFailed,
      errorBuilder: (context) => Center(
        child: CustomErrorWidget(
          onRetry: () async => await _fetchCustodialWallets(),
        ),
      ),
      bodyBuilder: (BuildContext context) => Padding(
        padding: globalMargin * 4,
        child: ListView(
          shrinkWrap: true,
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
              readOnly: true,
              prefixIcon: finalSymbol != null
                  ? Padding(
                      padding: globalMargin * 3,
                      child: CustomCachedNetworkImage(
                        imageUrl: selectedCustodialWallet?.logo ?? '',
                        height: 24,
                        width: 24,
                        fit: BoxFit.contain,
                      ),
                    )
                  : const SizedBox(),
              onTap: () {
                CustomModalBottomSheet(
                  bottomSheetModal: const WithdrawCustodialWalletsModal(),
                  actionOnCloseModal: (value) {
                    if (value != null) {
                      setState(() {
                        //get symbol from this example 'تتر / USDT'
                        finalSymbol = value.split(' / ').last;

                        //reset all exiting wallet
                        withdrawDepositController.resetWithdrawValue();

                        //get selected wallet detail
                        _findSelectedSymbol();

                        //check if selected wallet active or not
                        _checkWithdrawActivation(finalSymbol!);

                        //get wallet balance of selected wallet
                        _fetchWalletsBalance();

                        //set value of crypto name text controller
                        withdrawDepositController
                                .selectedCryptoNameTextEditingController
                                .text =
                            value;
                      });
                    }
                  },
                ).openBottomSheet(context: context);
              },
            ),
            if (isWithdrawActive &&
                finalSymbol != null &&
                selectedCustodialWallet!.withdrawal.networks.isNotEmpty) ...[
              WithdrawInputSection(
                symbol: finalSymbol ?? '',
                selectCustodialWallet: selectedCustodialWallet!,
              ),
              const SizedBox(height: 35),
              Obx(
                () => withdrawDepositController.selectedNetwork.$1.value != -1
                    ? WithdrawFinalPrice(
                        selectedCustodialWallet: selectedCustodialWallet!,
                      )
                    : const SizedBox(),
              ),
            ],
            FaqQuestionListSection(
              title: Text('faq'.tr, style: theme.textTheme.titleMedium),
              inputs: StrapiRequestInput(
                populate: StrapiFaqFilterType.question.name,
                filters: {
                  StrapiFaqFilterType.faqCategory:
                      StrapiFaqType.withdrawal.name,
                },
              ),
            ),
          ],
        ),
      ),
      bottomSheetLoadingBuilder: (context) => const ButtonShimmer(),
      bottomSheet: isWithdrawActive
          ? Obx(
              () => FilledButton(
                onPressed:
                    isRequestWithdrawLoading ||
                        isActivationWithdrawLoading ||
                        withdrawDepositController.selectedNetwork.$1.value != -1
                    ? () async => await _validateWithDrawFields()
                    : null,
                style: buttonStyle,
                child: Text('withdraw'.tr),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
