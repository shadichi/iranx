// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../controllers/crypto/discount_crypto_controller.dart';
import '../controllers/purchase/default_purchase_controller.dart';
import '../controllers/purchase/invoice_purchase_controller.dart';
import '../controllers/routes/app_navigator.dart';
import '../models/purchase/invcoie_row_item_params.dart';
import '../models/strapi/strapi_request_input.dart';
import '../res/common/universal_converter.dart';
import '../res/enum/purchase_type.dart';
import '../res/key/all_controllers_key.dart';
import '../widgets/invoice/invoice_discount_section.dart';
import '../widgets/invoice/invoice_price_section.dart';
import '../widgets/invoice/invoice_wallet_balance_switch_section.dart';
import '../widgets/purchase/warnings/invoice_warnings_modal.dart';
import '../widgets/shimmer/button_shimmer.dart';
import '../widgets/wallet/otp_modal.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/enum/order_type.dart';
import '/../widgets/bank/select_bank_card_text_field.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/row_column_item_section.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/common/tooltip_info_modal.dart';
import '/../widgets/gateways_list.dart';
import '/../widgets/main_app_bar_section.dart';
import '/../widgets/shimmer/invoice_screen_shimmer.dart';

class InvoiceScreen extends StatefulWidget {
  final String? source;
  final String? factorId;

  //this is for tether_10
  final bool isDiscountCrypto;

  const InvoiceScreen({
    super.key,
    this.source,
    this.factorId,
    this.isDiscountCrypto = false,
  });

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  InvoicePurchaseController invoicePurchaseController = Get.put(
    InvoicePurchaseController(),
    tag: AllControllersKey.invoicePurchaseControllerKey,
  );

  Worker? worker;

  bool isFactorFailed = false;
  bool isFactorLoading = true;

  bool isPayFactorLoading = false;

  num currencyRate = 0;
  num interchangeWage = 0;

  @override
  void initState() {
    super.initState();
    invoicePurchaseController.resetInvoiceVariables();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchFactorDetails();

      /// Open Modal warnings and guidelines
      _openWarningsModal();

      // If timer was finished, fetch factor details again
      worker = ever(invoicePurchaseController.isOtpTimerFinished, (
        value,
      ) async {
        if (value) await _refetchFactorDetails();
      });
    });
  }

  Future<void> _refetchFactorDetails() async {
    invoicePurchaseController.resetTimer();
    await _fetchFactorDetails(isRefetch: true);
  }

  @override
  void dispose() {
    invoicePurchaseController.timer?.cancel();
    worker?.dispose();
    super.dispose();
  }

  void _openWarningsModal() {
    // not show modal if open webview
    if (invoicePurchaseController
        .cryptoCalculatorController
        .defaultPurchaseController
        .isWebViewOpen) {
      return;
    }

    const CustomModalBottomSheet(
      bottomSheetModal: InvoiceWarningsModal(),
    ).openBottomSheet(context: context);
  }

  /// Validates the required input fields before proceeding with payment.
  Future<void> _validateFields() async {
    //if timer was finished, navigate back
    if (invoicePurchaseController.isOtpTimerFinished.value) return;

    //if no bank was selected and user have to pay some amount via WebView bank gateway, show error
    if (invoicePurchaseController.bankController.selectedBankCardIndex.value ==
            -1 &&
        invoicePurchaseController.bankPayableAmount.value > 0) {
      showSnackBar(
        title: 'error'.tr,
        message: 'enter_your_bank_card_number'.tr,
        type: SnackBarType.fail,
      );

      return;
    }

    await _payFactor();
  }

  /// Fetch factor details
  Future<void> _fetchFactorDetails({bool isRefetch = false}) async {
    setState(() {
      isFactorLoading = !isRefetch;
      invoicePurchaseController.isRefetchingFactor.value = isRefetch;
      isFactorFailed = false;
    });

    if (!isRefetch) {
      //reset received factor related vars
      invoicePurchaseController
          .cryptoCalculatorController
          .defaultPurchaseController
          .resetFactorRelatedVars();
    }
    bool isSuccess = await invoicePurchaseController
        .cryptoCalculatorController
        .defaultPurchaseController
        .getFactorDetails(factorId: widget.factorId ?? '');

    if (isSuccess && mounted) {
      invoicePurchaseController.factor = invoicePurchaseController
          .cryptoCalculatorController
          .defaultPurchaseController
          .factor;

      /// Start timer after fetch factor
      invoicePurchaseController.startTimer();

      /// Calculate blockchain fee
      invoicePurchaseController.calculateBlockchainFee();

      //calculate currency rate and interchange wage
      calculateCurrencyRateAndInterchangeWage();

      //this is for tether_10
      if (widget.isDiscountCrypto) {
        DiscountCryptoController discountCryptoController = Get.find(
          tag: AllControllersKey.discountCryptoControllerKey,
        );
        await discountCryptoController.getDiscountCrypto(
          inputs: StrapiRequestInput(filters: {}, populate: '*'),
        );
      }
    } else {
      setState(() => isFactorFailed = true);

      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: invoicePurchaseController
            .cryptoCalculatorController
            .defaultPurchaseController
            .apiMessage,
      );
    }

    setState(() {
      isFactorLoading = false;
      invoicePurchaseController.isRefetchingFactor.value = false;
    });
  }

  void calculateCurrencyRateAndInterchangeWage() {
    currencyRate =
        DynamicConverter.toNumValue(
          invoicePurchaseController.factor?.productPrice,
        ) *
        DynamicConverter.toNumValue(
          invoicePurchaseController.factor?.selectedCurrency.price,
        );

    interchangeWage =
        DynamicConverter.toNumValue(
          invoicePurchaseController.factor?.priceMakerWage,
        ) /
        currencyRate;

    // update UI
    setState(() {});
  }

  //handle wallet partial, full on none payment
  bool? getWithDrawFromWalletValue() {
    bool? withdrawFromWallet;

    if (invoicePurchaseController.useWalletBalance.value) {
      // withdrawFromWallet set to null when only use wallet
      // withdrawFromWallet set to true when use wallet for some amount
      withdrawFromWallet =
          !invoicePurchaseController.isPaymentGraterThanWallet.value
          ? null
          : true;
    } else {
      // withdrawFromWallet set false when not using wallet at all
      withdrawFromWallet = false;
    }

    return withdrawFromWallet;
  }

  Future<void> _payFactor() async {
    setState(() {
      isPayFactorLoading = true;
    });

    DefaultPurchaseController purchaseController = invoicePurchaseController
        .cryptoCalculatorController
        .defaultPurchaseController;

    bool isSuccess = await purchaseController.payFactor(
      withdrawFromWallet: getWithDrawFromWalletValue(),
    );

    if (isSuccess) {
      if (invoicePurchaseController.useWalletBalance.value) {
        //waiting for otp
        await waitingForOtp();
      } else {
        purchaseController.gatewayPaymentProcess();
      }
    } else {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: purchaseController.apiMessage,
      );
    }

    setState(() {
      isPayFactorLoading = false;
    });
  }

  Future<void> waitingForOtp() async {
    CustomModalBottomSheet(
      enableDrag: true,
      isDismissible: false,
      bottomSheetModal: OtpModal(
        purchaseType: PurchaseType.buy,
        invoicePurchaseController: invoicePurchaseController,
      ),
      actionOnCloseModal: (result) {
        //if result was {"approved_partial_payment" : true}, the gatewayPaymentProcess with use redirect url true
        if (result != null && result['approved_partial_payment'] == true) {
          invoicePurchaseController
              .cryptoCalculatorController
              .defaultPurchaseController
              .gatewayPaymentProcess(useRedirectUrl: true);
        }
      },
    ).openBottomSheet(context: context);
  }

  Widget rowItemValue({required InvoiceRowItemParams params}) {
    ThemeData theme = Theme.of(context);

    return RichText(
      textAlign: TextAlign.end,
      text: TextSpan(
        children: [
          //this is for tether_10
          if (params.discount != null) ...[
            TextSpan(
              text: params.needToToman
                  ? '${TextsController().convertDigitsByLocale(params.discount!.toToman()).seRagham()} '
                  : '${TextsController().convertDigitsByLocale(params.discount!)} ',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.outline,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
          TextSpan(
            text: params.needToToman
                ? '  ${TextsController().convertDigitsByLocale(params.price.toToman()).seRagham()} '
                : '  ${TextsController().convertDigitsByLocale(params.price)} ',
            style: theme.textTheme.titleSmall,
          ),
          TextSpan(
            text: params.currency ?? 'toman'.tr,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return CustomScaffold(
      appBar: MainAppBarSection(
        context: context,
        needProfile: false,
        needSupport: true,
        title: 'invoice'.tr,
        needBackButton: true,
        isLoading: isPayFactorLoading,
        onTap: () {
          AppNavigator.go(
            route:
                widget.source ??
                (widget.isDiscountCrypto
                    ? '/${RoutesName.discountCryptoScreen}/${Get.find<DiscountCryptoController>(tag: AllControllersKey.discountCryptoControllerKey).discountSymbol}'
                    : '/${RoutesName.tradeScreen}/${invoicePurchaseController.factor?.productSymbol}'),
          );
        },
      ),
      isContentFailed: isFactorFailed,
      errorBuilder: (_) {
        return CustomErrorWidget(
          onRetry: () async {
            await _fetchFactorDetails();
          },
        );
      },
      bottomSheetLoadingBuilder: (_) => const ButtonShimmer(),
      isContentLoading: isFactorLoading,
      loadingBuilder: (_) => const InvoiceScreenShimmer(),
      bodyBuilder: (_) {
        return ListView(
          shrinkWrap: true,
          padding: globalMargin * 4,
          children: [
            const SizedBox(height: 24),
            Text('order_details'.tr, style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            RowColumnItemSection(
              needDivider: false,
              title: 'type_and_quantity'.tr,
              value: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text:
                          '${invoicePurchaseController.factor?.type == OrderType.buyFromIranicard ? 'buy'.tr : 'sell'.tr} ${TextsController().convertDigitsByLocale(DynamicConverter.toStringValue(invoicePurchaseController.factor?.qty))} ',
                      style: theme.textTheme.titleSmall,
                    ),
                    TextSpan(
                      text: invoicePurchaseController.factor?.productName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            RowColumnItemSection(
              needDivider: false,
              title: 'rate_crypto'.trParams({
                'crypto':
                    invoicePurchaseController
                        .cryptoCalculatorController
                        .crypto
                        ?.name ??
                    '',
              }),
              value: rowItemValue(
                params: InvoiceRowItemParams(
                  price: currencyRate.toStringValue(),
                  //this is for tether_10
                  discount: !widget.isDiscountCrypto
                      ? null
                      : Get.find<DiscountCryptoController>(
                          tag: AllControllersKey.discountCryptoControllerKey,
                        ).priceBeforeDiscount.toStringValue(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            RowColumnItemSection(
              needDivider: false,
              title:
                  '${'blockchain_network_transfer_fee'.tr} ${invoicePurchaseController.factor?.network ?? ''}',
              value: invoicePurchaseController.factor?.withdrawFee == 0
                  ? Text(
                      'free'.tr,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    )
                  : rowItemValue(
                      params: InvoiceRowItemParams(
                        needToToman: false,
                        price:
                            '${TextsController().removeTrailingZeros(invoicePurchaseController.factor?.withdrawFee?.toStringAsFixed(6) ?? '').seRagham()} ',
                        currency: invoicePurchaseController.factor?.productName,
                      ),
                    ),
              onToolTipTap: () {
                CustomModalBottomSheet(
                  bottomSheetModal: TooltipInfoModal(
                    title: 'transfer_fee'.tr,
                    description: 'exchange_fee_get_by_blockchain'.tr,
                  ),
                ).openBottomSheet(context: context);
              },
            ),
            const SizedBox(height: 10),
            RowColumnItemSection(
              needDivider: false,
              title: 'interchange_wage'.tr,
              value: interchangeWage == 0
                  ? Text(
                      'free'.tr,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    )
                  : rowItemValue(
                      params: InvoiceRowItemParams(
                        needToToman: false,
                        price: TextsController().removeTrailingZeros(
                          interchangeWage.toStringAsFixed(9),
                        ),
                        currency: invoicePurchaseController.factor?.productName,
                      ),
                    ),
              onToolTipTap: () {
                CustomModalBottomSheet(
                  bottomSheetModal: TooltipInfoModal(
                    title: 'interchange_wage'.tr,
                    description:
                        'iran_exchanges_fee_depending_on_cryptocurrencies'.tr,
                  ),
                ).openBottomSheet(context: context);
              },
            ),
            const SizedBox(height: 10),
            RowColumnItemSection(
              needDivider: false,
              title: 'destination_address'.tr,
              value: Text(
                textAlign: .end,
                invoicePurchaseController
                        .cryptoCalculatorController
                        .walletAddressTextEditingController
                        .text
                        .trim()
                        .isEmpty
                    ? 'custodial'.tr
                    : invoicePurchaseController
                          .cryptoCalculatorController
                          .walletAddressTextEditingController
                          .text,
              ),
            ),
            if (invoicePurchaseController
                .cryptoCalculatorController
                .walletMemoTagTextEditingController
                .text
                .trim()
                .isNotEmpty) ...[
              const SizedBox(height: 10),
              RowColumnItemSection(
                needDivider: false,
                title: 'wallet_tag'.tr,
                value: Text(
                  invoicePurchaseController
                      .cryptoCalculatorController
                      .walletMemoTagTextEditingController
                      .text,
                ),
              ),
            ],
            const SizedBox(height: 18),
            const InvoiceWalletBalanceSwitchSection(),
            AnimatedSize(
              duration: const Duration(seconds: 1),
              curve: Curves.fastLinearToSlowEaseIn,
              child: Obx(
                () => invoicePurchaseController.bankPayableAmount.value == 0
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          Text(
                            'select_the_card_number'.tr,
                            style: theme.textTheme.bodyMedium!.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SelectBankCardTextField(
                            selectedBankCardIndex: invoicePurchaseController
                                .bankController
                                .selectedBankCardIndex
                                .value,
                            onSelectItemClicked: (index) {
                              setState(() {
                                /// Fill the selected bank card index
                                invoicePurchaseController
                                        .bankController
                                        .selectedBankCardIndex
                                        .value =
                                    index;
                              });
                            },
                            bankController:
                                invoicePurchaseController.bankController,
                            labelText: 'select_the_card_number'.tr,
                          ),

                          //this is for tether_10
                          const SizedBox(height: 16),
                          GatewaysList(
                            text: 'choose_gateway'.tr,
                            gatewayController:
                                invoicePurchaseController.gatewayController,
                          ),
                        ],
                      ),
              ),
            ),

            //this is for tether_10
            if (!widget.isDiscountCrypto) ...[
              const SizedBox(height: 18),
              InvoiceDiscountSection(
                invoicePurchaseController: invoicePurchaseController,
              ),
              const SizedBox(height: 6),
              Obx(
                () => Column(
                  mainAxisSize: .min,
                  children: [
                    InkWell(
                      borderRadius: globalBorderRadius * 1.5,
                      onTap: () {
                        invoicePurchaseController.toggleFactorRequested();
                        invoicePurchaseController.calculateTotalPrice();
                      },
                      child: RowColumnItemSection(
                        needDivider: false,
                        title: 'official_invoice'.tr,
                        value: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 1.5,
                              color:
                                  invoicePurchaseController
                                      .isFactorRequested
                                      .value
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: Checkbox(
                            checkColor: theme.colorScheme.primary,
                            fillColor: WidgetStatePropertyAll<Color>(
                              theme.colorScheme.surface,
                            ),
                            side: BorderSide.none,
                            value: invoicePurchaseController
                                .isFactorRequested
                                .value,
                            onChanged: (value) {
                              invoicePurchaseController.toggleFactorRequested();
                              invoicePurchaseController.calculateTotalPrice();
                            },
                          ),
                        ),
                        onToolTipTap: () {
                          CustomModalBottomSheet(
                            bottomSheetModal: TooltipInfoModal(
                              title: 'official_invoice'.tr,
                              descriptions: [
                                Text(
                                  'official_invoice_tooltip_description'.tr,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ).openBottomSheet(context: context);
                        },
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child:
                          (invoicePurchaseController.isFactorRequested.value &&
                              invoicePurchaseController
                                      .factor
                                      ?.wagePercentTax !=
                                  0)
                          ? Column(
                              mainAxisSize: .min,
                              children: [
                                const SizedBox(height: 6),
                                RowColumnItemSection(
                                  needDivider: false,
                                  title: 'vat'.tr,
                                  value: RichText(
                                    textAlign: .end,
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text:
                                              ' ${TextsController().convertDigitsByLocale(invoicePurchaseController.vat.value.toToman()).seRagham()} ',
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        TextSpan(
                                          text: 'toman'.tr,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 200),
          ],
        );
      },
      bottomSheet: InvoicePriceSection(
        onClick: _validateFields,
        isLoading: isPayFactorLoading,
        isDiscountCrypto: widget.isDiscountCrypto,
      ),
    );
  }
}
