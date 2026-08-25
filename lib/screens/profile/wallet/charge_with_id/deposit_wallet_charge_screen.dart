// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../../controllers/authorization/autho_controller.dart';
import '../../../../controllers/routes/app_navigator.dart';
import '../charge_without_id/deposit_without_id_screen.dart';
import '/../controllers/bank_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/alert/alert_type.dart';
import '/../models/route/routes_name.dart';
import '/../models/strapi/strapi_request_input.dart';
import '/../res/common/button_style.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/alert_types.dart';
import '/../res/enum/charge_wallet_type.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/enum/strapi_filter_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/alert/custom_alert.dart';
import '/../widgets/bank/select_bank_card_text_field.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/faq/faq_question_list_section.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import '/../widgets/textfield/custom_text_field.dart';
import 'deposit_wallet_charge_detail_screen.dart';

class DepositWalletChargeScreen extends StatefulWidget {
  final String? source;
  final String? depositAmount;
  final ChargeWalletType type;

  //use in invoice screen to fill
  //shortageWalletBalance in amount text controller
  final String? balance;

  const DepositWalletChargeScreen({
    super.key,
    this.source,
    this.balance,
    required this.type,
    required this.depositAmount,
  });

  @override
  State<DepositWalletChargeScreen> createState() =>
      _DepositWalletChargeScreenState();
}

class _DepositWalletChargeScreenState extends State<DepositWalletChargeScreen> {
  BankController bankController = BankController();

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  TextEditingController depositAmountTextController = TextEditingController();

  bool isInitValidator = true;

  int selectedAmount = 0;

  String selectedBankCardId = nullString;

  bool isBalanceFailed = false;
  bool isCharging = false;
  bool isBalanceLoading = true;

  //only called in deposit with id type
  Future<void> _depositWithIdChargeWallet() async {
    if (selectedBankCardId == nullString || selectedAmount == 0) return;

    setState(() {
      isCharging = true;
    });

    bool result = await walletController.depositChargeWallet(
      bankId: selectedBankCardId,
      amount: selectedAmount,
    );

    if (result) {
      //if type was with id -> navigate to deposit wallet charge detail (selectedAmount is Toman)
      AppNavigator.push(
        id: RoutesName.depositWalletChargeDetailScreen,
        page: DepositWalletChargeDetailScreen(
          paymentAmount: selectedAmount.toString(),
        ),
        withTransition: true,
      );
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: walletController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    setState(() {
      isCharging = false;
    });
  }

  Future<void> _fetchPalizBankInfo() async {
    setState(() {
      isCharging = true;
    });
    bool isSuccess = await walletController.getPalizBankInfo();
    if (isSuccess) {
      AppNavigator.push(
        id: RoutesName.depositWithoutIdScreen,
        page: DepositWithoutIdScreen(depositAmount: widget.depositAmount),
      );
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: walletController.apiMessage,
        type: SnackBarType.fail,
      );
    }
    setState(() {
      isCharging = false;
    });
  }

  Future<void> getWalletBalance() async {
    setState(() {
      isBalanceLoading = true;
      isBalanceFailed = false;
    });

    //get wallet total balance
    bool result = await walletController.getRialCurrency();

    setState(() {
      isBalanceLoading = false;
      isBalanceFailed = !result;
    });
  }

  bool isButtonDisabled() {
    return isCharging ||
        isBalanceLoading ||
        (selectedAmount == 0 &&
            widget.type == ChargeWalletType.with_payment_id) ||
        selectedBankCardId == nullString;
  }

  @override
  void initState() {
    super.initState();

    //fill amount if the depositAmount is not null
    if (widget.depositAmount != null) {
      depositAmountTextController.text = TextsController()
          .convertDigitsByLocale(widget.depositAmount!)
          .seRagham();

      selectedAmount = DynamicConverter.toNumValue(
        widget.depositAmount,
      ).toInt();
    }

    SchedulerBinding.instance.addPostFrameCallback((_) async {
      //initial value if come from Invoice Screen
      if (widget.balance != null) {
        depositAmountTextController.text = TextsController()
            .convertDigitsByLocale(widget.balance!.toToman())
            .seRagham();

        //fill selected amount if come from Invoice Screen
        selectedAmount = DynamicConverter.toNumValue(
          widget.balance!.removeSeRagham().toEnglishDigit(),
        ).toInt();
      }
      //get details
      await getWalletBalance();
    });
  }

  String? depositAmountValidator(String? value) {
    if (isInitValidator) return null;

    if (value == null || value.trim().isEmpty) {
      return 'please_insert_amount'.tr;
    } else {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarText: widget.type == ChargeWalletType.with_payment_id
          ? "charge_with_id".tr
          : "charge_without_id".tr,
      appBarCenterTitle: true,
      appBarBottomDivider: true,
      appBarBottomLoading: isCharging,
      appBarBackButtonTap: () {
        AppNavigator.go(route: widget.source ?? "/${RoutesName.walletScreen}");
      },
      bottomSheet: FilledButton(
        style: buttonStyle,
        onPressed: isButtonDisabled()
            ? null
            : () async => widget.type == ChargeWalletType.with_payment_id
                  ? await _depositWithIdChargeWallet()
                  : await _fetchPalizBankInfo(),
        child: Text('receive_id_of_the_deposit'.tr),
      ),
      bodyBuilder: (context) => Padding(
        padding: globalMargin * 4,
        child: ListView(
          shrinkWrap: true,
          children: [
            const SizedBox(height: 24),
            SizedBox(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'current_balance'.tr,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  isBalanceLoading
                      ? Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              CustomItemShimmer(
                                item: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: globalBorderRadius,
                                    color: theme.colorScheme.scrim,
                                  ),
                                  height: 24,
                                  width: 120,
                                ),
                              ),
                            ],
                          ),
                        )
                      : isBalanceFailed
                      ? MiniCustomErrorWidget(
                          text: 'error'.tr,
                          onRetry: () async => await getWalletBalance(),
                        )
                      : Flexible(
                          child: RichText(
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: TextsController().convertDigitsByLocale(
                                    '${(walletController.rialCurrencies.firstWhereOrNull((item) => item.symbol == WalletController.rialSymbol)?.price ?? 0).toToman().seRagham()} ',
                                  ),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                TextSpan(
                                  text: 'toman'.tr,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),
            ),
            if (widget.type == ChargeWalletType.with_payment_id) ...[
              const SizedBox(height: 24),
              CustomTextField(
                controller: depositAmountTextController,
                labelText: 'deposit_amount'.tr,
                parentContext: context,
                suffixIconConstraints: const BoxConstraints(minWidth: 35),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'toman'.tr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
                errorText: depositAmountValidator(
                  depositAmountTextController.text,
                ),
                keyboardType: TextInputType.number,
                needSeRagham: true,
                needFormatTextFieldNumber: true,
                onChanged: (String value) {
                  isInitValidator = false;

                  //If value not empty fill selected amount
                  selectedAmount = value.trim().isEmpty
                      ? 0
                      : DynamicConverter.toNumValue(
                          value.removeSeRagham().toEnglishDigit(),
                        ).toInt();

                  // Update Ui
                  setState(() {});
                },
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
            Obx(
              () => SelectBankCardTextField(
                selectedBankCardIndex:
                    bankController.selectedBankCardIndex.value,
                onSelectItemClicked: (index) {
                  setState(() {
                    //fill the selected bank card index
                    bankController.selectedBankCardIndex.value = index;

                    //fill the selected bank card id
                    if (bankController.selectedBankCardIndex.value != -1) {
                      selectedBankCardId = bankController
                          .bankCards[bankController.selectedBankCardIndex.value]
                          .id;
                    }
                  });
                },
                labelText: 'select_the_card_number'.tr,
                bankController: bankController,
                needMargin: false,
              ),
            ),
            if (widget.type == ChargeWalletType.without_payment_id) ...[
              const SizedBox(height: 24),
              Obx(
                () => (bankController.hasNoVerifiedCard.value)
                    ? CustomAlert(
                        alertType: AlertType(
                          type: AlertTypes.warning,
                          alertTitle: 'authorization'.tr,
                          button: 'complete_authorization'.tr,
                          alertDesc:
                              'to_deposit_please_complete_your_authentication'
                                  .tr,
                        ),
                        needTitle: true,
                        needIcon: true,
                        onTap: () {
                          AuthOController().navigateToAuthorizationScreen(
                            source: AppNavigator.getCurrentUrl(),
                          );
                        },
                      )
                    : const SizedBox.shrink(),
              ),
            ],
            if (widget.type == ChargeWalletType.with_payment_id) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                    child: Text(
                      'done_with_automatic_confirmation'.tr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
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
        ),
      ),
    );
  }
}
