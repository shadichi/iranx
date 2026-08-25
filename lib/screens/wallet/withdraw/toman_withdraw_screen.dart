// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '/../controllers/bank_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/profile/wallet/withdraw_deposit_controller.dart';
import '/../controllers/routes/app_navigator.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/strapi/strapi_request_input.dart';
import '/../res/common/button_style.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/enum/purchase_type.dart';
import '/../res/enum/strapi_filter_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/bank/select_bank_card_text_field.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';
import '/../widgets/faq/faq_question_list_section.dart';
import '/../widgets/main_app_bar_section.dart';
import '/../widgets/textfield/custom_text_field.dart';
import '/../widgets/wallet/all_stock_section.dart';
import '/../widgets/wallet/otp_modal.dart';
import '/../widgets/wallet/withdraw/toman_withdraw_info_modal.dart';

class TomanWithdrawScreen extends StatefulWidget {
  final String? source;

  const TomanWithdrawScreen({super.key, this.source});

  @override
  State<TomanWithdrawScreen> createState() => _TomanWithdrawScreenState();
}

class _TomanWithdrawScreenState extends State<TomanWithdrawScreen> {
  List<Map<String, String>> staticCurrencies = [
    {'currency': 'toman'.tr, 'amount': '2500000'},
    {'currency': 'toman'.tr, 'amount': '5000000'},
    {'currency': 'toman'.tr, 'amount': '10000000'},
  ];

  bool isLoading = false;
  bool isInitValidator = true;

  bool isWalletLoading = false;
  bool isWalletFailed = false;

  int selectedAmountIndex = -1;

  TextEditingController withdrawAmountController = TextEditingController();

  BankController bankController = BankController();

  WithdrawDepositController withdrawDepositController = Get.find(
    tag: AllControllersKey.withDrawDepositControllerKey,
  );

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  // Open hint modal in init state
  void _openWithdrawHintModal() {
    const CustomModalBottomSheet(
      bottomSheetModal: TomanWithdrawInfoModal(),
    ).openBottomSheet(context: context);
  }

  Future<void> _fetchWalletsDetails() async {
    setState(() {
      isWalletLoading = true;
      isWalletFailed = false;
    });
    await walletController.isWalletEnable();
    if (walletController.hasRialWallet || walletController.hasCryptoWallet) {
      await walletController.getWalletDetails().then((isSuccess) {
        if (!isSuccess) {
          setState(() {
            isWalletFailed = true;
          });
          showSnackBar(
            title: 'error'.tr,
            message: walletController.apiMessage,
            type: SnackBarType.fail,
          );
        }
      });
    } else {
      setState(() {
        isWalletFailed = true;
      });
    }
    setState(() {
      isWalletLoading = false;
    });
  }

  //validate input values
  Future<void> validateInputValues() async {
    if (withdrawAmountController.text.trim().isEmpty) {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: 'please_enter_withdrawal_amount'.tr,
      );
      return;
    }

    if (bankController.selectedBankCardIndex.value == -1) {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: 'please_select_card_number'.tr,
      );
      return;
    }

    //request for withdraw toman from wallet and send OTP/TOTP
    await requestForSettlement();
  }

  Future<void> requestForSettlement() async {
    String bankCardId =
        bankController.bankCards[bankController.selectedBankCardIndex.value].id;

    String amount = withdrawAmountController.text
        .removeSeRagham()
        .toEnglishDigit()
        .toRial(maxDigits: 0);

    setState(() => isLoading = true);

    bool isSuccess = await withdrawDepositController.tomanWithdraw(
      amount: amount,
      bankCardId: bankCardId,
    );

    if (isSuccess && mounted) {
      //! OTP has been activated for the wallet withdrawal

      // Check crypto wallet status
      // if success and pwsStatus is SUCCESS navigate to rial transaction screen
      // if (withdrawDepositController.cryptoWalletStatus != null &&
      //     withdrawDepositController.cryptoWalletStatus?.pwsStatus ==
      //         CryptoWalletStatus.SUCCESS) {
      //   // Navigate to rial transaction screen
      //   await _navigateToRialTransaction();
      // } else {
      // Open otp/totp modal
      const CustomModalBottomSheet(
        enableDrag: true,
        isDismissible: false,
        bottomSheetModal: OtpModal(purchaseType: PurchaseType.tomanWithdraw),
      ).openBottomSheet(context: context);
      // }
    } else {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: TextsController().convertDigitsByLocale(
          withdrawDepositController.apiMessage,
        ),
      );
    }
    setState(() => isLoading = false);
  }

  // Future<void> _navigateToRialTransaction() async {
  //   showSnackBar(
  //     title: 'success'.tr,
  //     message: withdrawDepositController.apiMessage,
  //     type: SnackBarType.success,
  //   );

  //   await Future.delayed(Duration(seconds: 1));

  //   AppNavigator.goNamed(
  //     routeName: RoutesName.walletTransactionScreen,
  //     queryParameters: {'symbol': WalletController.rialSymbol},
  //   );
  // }

  //validator for amount input value
  String? amountValidator() {
    if (isInitValidator) return null;

    if (withdrawAmountController.text.trim().isEmpty) {
      return 'please_enter_withdrawal_amount'.tr;
    } else {
      return null;
    }
  }

  void onChangedAmount() {
    isInitValidator = false;
    selectedAmountIndex = -1;

    // If input value in list `staticCurrencies`
    // This code select amount from list
    for (Map<String, String> amount in staticCurrencies) {
      String amountValue = withdrawAmountController.text
          .toEnglishDigit()
          .removeSeRagham()
          .toRial();
      if (amountValue == amount['amount']) {
        selectedAmountIndex = staticCurrencies.indexOf(amount);
      }
    }

    setState(() {});
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      //show hint
      _openWithdrawHintModal();
      // Fetch wallet detail
      await _fetchWalletsDetails();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: MainAppBarSection(
        context: context,
        title: 'withdraw_from_the_wallet'.tr,
        needSupport: true,
        needBackButton: true,
        isLoading: isLoading,
        titleSpacing: 0.0,
        onTap: () {
          if (widget.source != null) {
            AppNavigator.go(route: widget.source!);
          } else {
            AppNavigator.pop();
          }
        },
      ),
      appBarBackButtonTap: () {
        AppNavigator.go(route: widget.source ?? "/${RoutesName.walletScreen}");
      },
      backgroundColor: theme.colorScheme.surface,
      bottomSheet: FilledButton(
        style: buttonStyle,
        onPressed: isLoading ? null : () async => await validateInputValues(),
        child: Text('settlement_request'.tr),
      ),
      bodyBuilder: (context) => ListView(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: globalMargin * 5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('wallet_balance'.tr, style: theme.textTheme.labelLarge),
                SizedBox(
                  height: 30,
                  child: isWalletLoading
                      ? SpinKitThreeBounce(
                          size: 12,
                          color: theme.colorScheme.primary,
                        )
                      : isWalletFailed
                      ? MiniCustomErrorWidget(
                          text: 'error'.tr,
                          onRetry: () async {
                            await _fetchWalletsDetails();
                          },
                        )
                      : Align(
                          alignment: Alignment.center,
                          child: Obx(
                            () => Text(
                              "${TextsController().convertDigitsByLocale(walletController.rialWalletBalance.value.toToman()).seRagham()} ${'toman'.tr}",
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: globalMargin * 4,
            child: CustomTextField(
              labelText: 'withdrawal_price'.tr,
              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outlineVariant,
              ),
              controller: withdrawAmountController,
              parentContext: context,
              enabled: !isLoading,
              keyboardType: TextInputType.number,
              errorText: amountValidator(),
              suffixIcon: isWalletLoading
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SpinKitThreeBounce(
                          size: 13,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    )
                  : AllStockSection(
                      balance: DynamicConverter.toNumValue(
                        walletController.rialWalletBalance.value.toToman(),
                      ),
                      onStockTap: () {
                        // Fill amount with the rial wallet balance of the user
                        withdrawAmountController.text = TextsController()
                            .convertDigitsByLocale(
                              walletController.rialWalletBalance.value
                                  .toToman()
                                  .seRagham(),
                            );
                      },
                    ),
              needSeRagham: true,
              needFormatTextFieldNumber: true,
              onChanged: (_) => onChangedAmount(),
            ),
          ),
          Obx(
            () => Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                SelectBankCardTextField(
                  padding: globalMargin * 4,
                  selectedBankCardIndex:
                      bankController.selectedBankCardIndex.value,
                  onSelectItemClicked: (index) {
                    setState(() {
                      //fill the selected bank card index
                      bankController.selectedBankCardIndex.value = index;
                    });
                  },
                  labelText: 'select_the_card_number'.tr,
                  bankController: bankController,
                  needMargin: false,
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
          const SizedBox(height: 100),
          FaqQuestionListSection(
            title: Text('faq'.tr, style: theme.textTheme.titleMedium),
            padding: globalMargin * 4,
            inputs: StrapiRequestInput(
              populate: StrapiFaqFilterType.question.name,
              filters: {
                StrapiFaqFilterType.faqCategory: StrapiFaqType.withdrawal.name,
              },
            ),
          ),
          const SizedBox(height: 200),
        ],
      ),
    );
  }
}
