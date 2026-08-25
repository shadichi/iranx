// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../models/wallet/charge_wallet_params.dart';
import '../../../res/common/universal_converter.dart';
import '../../../widgets/common/snack_bars.dart';
import '../add_new_bank_card_screen.dart';
import '/../controllers/bank_controller.dart';
import '/../controllers/gateway_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/purchase_selector_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/purchase/payment_wage.dart';
import '/../models/purchase/purchase_item.dart';
import '/../models/route/routes_name.dart';
import '/../models/strapi/strapi_request_input.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/charge_wallet_type.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/enum/purchases_source.dart';
import '/../res/enum/strapi_filter_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/bank/select_bank_card_text_field.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/faq/faq_question_list_section.dart';
import '/../widgets/gateways_list.dart';
import '/../widgets/main_app_bar_section.dart';
import '/../widgets/textfield/custom_text_field.dart';
import '/../widgets/wallet/more_than_gateway_limit_alert.dart';

class ChargeWalletScreen extends StatefulWidget {
  final String? source;

  //use in invoice screen to fill
  //shortageWalletBalance in amount text controller
  final String? balance;

  final String? targetUrlAfterPayment;

  const ChargeWalletScreen({
    super.key,
    this.source,
    this.balance,
    this.targetUrlAfterPayment,
  });

  @override
  State<ChargeWalletScreen> createState() => _ChargeWalletScreenState();
}

class _ChargeWalletScreenState extends State<ChargeWalletScreen> {
  List<Map<String, String>> staticCurrencies = [
    {'currency': 'toman'.tr, 'amount': '10000000'},
    {'currency': 'toman'.tr, 'amount': '50000000'},
    {'currency': 'toman'.tr, 'amount': '100000000'},
  ];

  num minimumChargeAmount = 0;

  bool isCharging = false;

  bool isPaymentLoading = false;

  //gateway payment wage
  PaymentWage? paymentWage;
  double gatewayWage = 0;

  double totalPayment = 0;

  TextEditingController amountController = TextEditingController();
  BankController bankController = BankController();
  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  GatewayController gatewayController = GatewayController();
  bool isGatewayLoadCompleted = false;

  // initial index of suggestion amounts
  int selectedAmountIndex = -1;

  @override
  initState() {
    super.initState();
    resetUserData();

    SchedulerBinding.instance.addPostFrameCallback((_) async {
      //Fetch payment methods to get minimum of charge
      await _fetchPaymentMethods();

      //initial value if come from Invoice Screen
      if (widget.balance != null) {
        amountController.text = TextsController()
            .convertDigitsByLocale(widget.balance!.toToman())
            .seRagham();
      }

      await getRialDepositNeededInfo();
    });
  }

  Future<void> _fetchPaymentMethods() async {
    setState(() {
      isPaymentLoading = true;
    });

    await walletController.getPaymentMethods();

    //sent value from API is in rial, so the min will be either that or 100,000 toman
    minimumChargeAmount =
        walletController.paymentMethods
            .firstWhereOrNull(
              (methods) => methods.slug == ChargeWalletType.online,
            )
            ?.minimumAmount ??
        10000000;

    setState(() {
      isPaymentLoading = false;
    });
  }

  Future<void> getRialDepositNeededInfo() async {
    //get wallet currencies and wage
    paymentWage = await walletController.getGatewayWage();
    walletController.setGatewayController(gatewayController);
  }

  void calculateGatewayWagePrice() {
    double currentValue =
        double.tryParse(
          amountController.text.toEnglishDigit().removeSeRagham().toRial(),
        ) ??
        0.0;

    double value = 0;
    if (paymentWage != null) {
      if (paymentWage!.wageType == "percent") {
        value = paymentWage!.wageValue * currentValue / 100;
      } else if (paymentWage!.wageType == "fixed") {
        value = currentValue + paymentWage!.wageValue;
      }
      if (value > paymentWage!.wageMaxValue) {
        value = paymentWage!.wageMaxValue.toDouble();
      }
    }
    setState(() {
      gatewayWage = value;
      totalPayment = currentValue + gatewayWage;
    });
  }

  void resetUserData() {
    selectedAmountIndex = -1;
    gatewayController.setSelectedGatewayIndex(-1);
    bankController.setSelectedBankCardIndex(-1);
    walletController.setGatewayController(null);
    amountController.clear();
  }

  String? amountValidator(String value) {
    //return null if gateway is not loaded
    if (!isGatewayLoadCompleted) {
      return null;
    }

    String? validText;

    walletController.setIsUpByMillions(false);

    value = value.toEnglishDigit().removeSeRagham();
    if (value.isEmpty) {
      return null;
    }
    value = value.toRial();

    try {
      double parsedValue = double.parse(value);

      //up by 25 million
      if (parsedValue > walletController.maxPaymentByGateway) {
        walletController.setIsUpByMillions(true);
        return null;
      }
      String selectedLimitedAmount = gatewayController
          //TODO: check if the entered value is greater than the user's balance
          .gateways[gatewayController.selectedGatewayIndex.value]
          .paymentLimit
          .toString()
          .toRial();

      if (parsedValue < minimumChargeAmount) {
        validText = 'minimum_amount_charge'.trParams({
          'minimum': TextsController()
              .convertDigitsByLocale(minimumChargeAmount.toToman().toString())
              .seRagham(),
        });
      } else if (gatewayController.selectedGatewayIndex.value >= 0 &&
          gatewayController.selectedGatewayIndex.value <
              gatewayController.gateways.length &&
          gatewayController.gateways.isNotEmpty &&
          parsedValue > (double.tryParse(selectedLimitedAmount) ?? 0)) {
        validText = 'maximum_amount_charge_gateway'.trParams({
          'maximum': TextsController().convertDigitsByLocale(
            gatewayController
                .gateways[gatewayController.selectedGatewayIndex.value]
                .paymentLimit
                .toString()
                .seRagham(),
          ),
        });
      }
      return validText;
    } catch (exception) {
      return 'just_enter_numeric_value'.tr;
    }
  }

  void navigateToAddCardScreen() {
    AppNavigator.push(
      id: RoutesName.addNewBankCardScreen,
      page: const AddNewBankCardScreen(),
    ).then((value) async {
      if (value != null) {
        //update the bank cards for newly added card
        await bankController.getBankCards().then((value) => setState(() {}));
      }
    });
  }

  bool isButtonDisable() {
    return (gatewayController.selectedGatewayIndex.value == -1 ||
        bankController.selectedBankCardIndex.value == -1 ||
        amountValidator(amountController.text) != null ||
        amountController.text.isEmpty ||
        isCharging ||
        isPaymentLoading);
  }

  void onDepositButtonPressed() async {
    setState(() {
      isCharging = true;
    });

    await walletController
        .chargeWallet(
          params: ChargeWalletParams(
            cardNumber: bankController
                .bankCards[bankController.selectedBankCardIndex.value]
                .cardNumber,
            amount: DynamicConverter.toNumValue(
              amountController.text.toEnglishDigit().removeSeRagham().toRial(),
            ).toInt(),
            gateway: gatewayController
                .gateways[gatewayController.selectedGatewayIndex.value]
                .slug,
            targetUrlAfterPayment: widget.targetUrlAfterPayment,
          ),
        )
        .then((value) {
          if (value) {
            try {
              Uri? selector = PurchaseSelectorController().selector(
                PurchaseItemsHelper(moduleSlug: walletCharge),
              );
              if (selector != null) {
                AppNavigator.go(
                  route: selector.toString(),
                  extra: {'source': AppNavigator.getCurrentUrl()},
                );
              }
            } catch (e) {
              showSnackBar(
                title: 'error'.tr,
                message: e.toString(),
                type: SnackBarType.fail,
              );
            }
          } else {
            showSnackBar(
              title: 'error'.tr,
              message: walletController.apiMessage,
              type: SnackBarType.fail,
            );
          }
        });

    setState(() {
      isCharging = false;
    });
  }

  @override
  void dispose() {
    walletController.resetChargeValue();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: MainAppBarSection(
        context: context,
        title: 'toman_deposit'.tr,
        needSupport: true,
        needBackButton: true,
        isLoading: isCharging,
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
      bottomSheet: Obx(
        () => walletController.isUpByMillions.value
            ? FilledButton(
                style: buttonStyle,
                onPressed: () {
                  //navigate to charge with id screen
                  AppNavigator.goNamed(
                    routeName: RoutesName.depositCharge,
                    extra: {
                      'depositAmount': amountController.text
                          .removeSeRagham()
                          .toEnglishDigit(),
                    },
                    queryParameters: {
                      'type': ChargeWalletType.with_payment_id.name,
                    },
                  );
                },
                child: Text('deposit_with_charge_id'.tr),
              )
            : FilledButton(
                style: buttonStyle,
                onPressed: isButtonDisable()
                    ? (bankController.bankCards.isEmpty
                          ? () => navigateToAddCardScreen()
                          : null)
                    : onDepositButtonPressed,
                child: Text(
                  bankController.bankCards.isEmpty
                      ? 'add_bank_card'.tr
                      : 'wallet_charge'.tr,
                ),
              ),
      ),
      bodyBuilder: (context) => ListView(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 24),
          Padding(
            padding: globalMargin * 4,
            child: CustomTextField(
              labelText: 'deposit_amount'.tr,
              controller: amountController,
              parentContext: context,
              enabled: !isCharging && !isPaymentLoading,
              keyboardType: TextInputType.number,
              errorText: amountValidator(amountController.text),
              suffixIcon: Padding(
                padding: globalMargin * 5,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'toman'.tr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              needSeRagham: true,
              needFormatTextFieldNumber: true,
              onChanged: (value) {
                selectedAmountIndex = -1;

                // If input value exist in static Currencies list
                for (Map<String, String> amount in staticCurrencies) {
                  String amountValue = amountController.text
                      .toEnglishDigit()
                      .removeSeRagham()
                      .toRial();

                  if (amountValue == amount['amount']) {
                    selectedAmountIndex = staticCurrencies.indexOf(amount);
                  }
                }

                // Update ui
                setState(() {});

                // Calculate gateway wage price
                calculateGatewayWagePrice();
              },
            ),
          ),
          Obx(
            () => Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                if (walletController.isUpByMillions.value) ...[
                  const MoreThanGatewayLimitAlert(),
                ] else ...[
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
                  const SizedBox(height: 24),
                  GatewaysList(
                    text: 'choose_gateway'.tr,
                    gatewayController: gatewayController,
                    type: 'wallet_charge',
                    padding: globalMargin * 4,
                    onItemClicked: () {
                      amountValidator(amountController.value.text);
                    },
                    gatewayLoadCompleted: (bool completed) {
                      //set the state to update the UI accordingly
                      setState(() {
                        isGatewayLoadCompleted = completed;
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 100),
          Padding(
            padding: globalMargin * 4,
            child: FaqQuestionListSection(
              title: Text('faq'.tr, style: theme.textTheme.titleMedium),
              inputs: StrapiRequestInput(
                populate: StrapiFaqFilterType.question.name,
                filters: {
                  StrapiFaqFilterType.faqCategory: StrapiFaqType.deposit.name,
                },
              ),
            ),
          ),
          const SizedBox(height: 200),
        ],
      ),
    );
  }
}
