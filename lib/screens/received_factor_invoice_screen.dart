// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../controllers/routes/app_navigator.dart';
import '../controllers/utils/text_controller.dart';
import '../global_configs.dart';
import '../res/common/universal_converter.dart';
import '../res/enum/custom_snackbar_position.dart';
import '../res/enum/purchase_type.dart';
import '../widgets/common/row_column_item_section.dart';
import '../widgets/common/snack_bars.dart';
import '../widgets/purchase/purchase_box_section.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../controllers/profile/received_factor/received_factors_controller.dart';
import '/../models/route/routes_name.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/bottom_appbar_section.dart';
import '/../widgets/common/custom_back_button.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/purchase/purchase_final_price_section.dart';
import '/../widgets/shimmer/button_shimmer.dart';
import '/../widgets/shimmer/invoice_screen_shimmer.dart';

class ReceivedFactorInvoiceScreen extends StatefulWidget {
  final String? source;
  final String? factorId;

  const ReceivedFactorInvoiceScreen({super.key, this.source, this.factorId});

  @override
  State<ReceivedFactorInvoiceScreen> createState() =>
      _ReceivedFactorInvoiceScreenState();
}

class _ReceivedFactorInvoiceScreenState
    extends State<ReceivedFactorInvoiceScreen> {
  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  ReceivedFactorsController? receivedFactorsController;

  bool isLoading = false;
  bool isFailed = false;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      receivedFactorsController = ReceivedFactorsController();

      //fill purchaseType with incoming type
      tradeController.defaultPurchaseController.purchaseType =
          PurchaseType.receivedFactor;

      await _fetchReceivedFactorDetails();
    });
    super.initState();
  }

  @override
  void dispose() {
    cryptoCalculatorController.isSaveOrderLoading.value = false;
    super.dispose();
  }

  Future<void> _fetchReceivedFactorDetails() async {
    setState(() {
      isLoading = true;
      isFailed = false;
    });

    //reset received factor related vars
    tradeController.defaultPurchaseController.resetReceivedFactorRelatedVars();

    final receivedFactorDetails = await receivedFactorsController
        ?.getReceivedFactorDetails(widget.factorId ?? '');

    if (receivedFactorDetails == null) {
      setState(() {
        isFailed = true;
      });

      showSnackBar(
        title: 'error'.tr,
        message: tradeController.defaultPurchaseController.apiMessage,
        type: SnackBarType.fail,
      );
    } else {
      //fill gotten receivedFactor from api
      tradeController.defaultPurchaseController.receivedFactor =
          receivedFactorDetails;

      //fill final price
      tradeController.defaultPurchaseController.setFinalPrice(
        DynamicConverter.toNumValue(
          tradeController.defaultPurchaseController.receivedFactor?.total,
        ).toInt(),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  void handleBackButton() {
    AppNavigator.go(
      route:
          widget.source ??
          "/${RoutesName.profileScreen}/${RoutesName.receivedFactorsScreen}",
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        leading: CustomBackButton(onTap: handleBackButton),
        titleSpacing: 0.0,
        automaticallyImplyLeading: false,
        title: Text(
          'manual_factor_payment'.tr,
          style: theme.textTheme.titleMedium,
        ),
        bottom: BottomAppBarSection(
          isDivider: true,
          rxLoading: cryptoCalculatorController.isSaveOrderLoading,
        ),
      ),
      isContentFailed: isFailed,
      errorBuilder: (BuildContext context) =>
          CustomErrorWidget(onRetry: _fetchReceivedFactorDetails),
      isContentLoading: isLoading,
      loadingBuilder: (BuildContext context) => const InvoiceScreenShimmer(),
      bodyBuilder: (BuildContext context) => ListView(
        shrinkWrap: true,
        children: [
          const SizedBox(height: 12),
          Obx(
            () =>
                cryptoCalculatorController
                        .walletController
                        .shortageWalletBalance
                        .value >
                    0
                ? Container(
                    margin: globalMargin * 4,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'shortage_wallet_balance_description'.trParams({
                                  'shortageWalletBalance': TextsController()
                                      .convertDigitsByLocale(
                                        cryptoCalculatorController
                                            .walletController
                                            .shortageWalletBalance
                                            .value
                                            .toToman()
                                            .seRagham(),
                                      ),
                                }),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  )
                : const SizedBox(),
          ),
          PurchaseBoxSection(
            children: [
              RowColumnItemSection(
                title: 'factor_number'.tr,
                value: Text(
                  tradeController
                          .defaultPurchaseController
                          .receivedFactor
                          ?.id ??
                      '',
                  textAlign: TextAlign.end,
                  textDirection: TextsController().getDirectionByLocale(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              RowColumnItemSection(
                title: 'payment_deadline'.tr,
                value: Text(
                  '${tradeController.defaultPurchaseController.receivedFactor?.expireDate.toLocal().toPersianDateStr()} | '
                  '${TextsController().convertDigitsByLocale(TextsController().correctDateTimeType(tradeController.defaultPurchaseController.receivedFactor?.expireDate.toLocal().minute ?? 0))} : '
                  '${TextsController().convertDigitsByLocale(TextsController().correctDateTimeType(tradeController.defaultPurchaseController.receivedFactor?.expireDate.toLocal().hour ?? 0))}',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                needDivider: true,
              ),
              const SizedBox(height: 16),
              RowColumnItemSection(
                title: 'total_amount'.tr,
                value: Text(
                  '${TextsController().convertDigitsByLocale(int.tryParse(tradeController.defaultPurchaseController.receivedFactor?.total ?? '0')?.toToman().seRagham() ?? '')} ${'toman'.tr}',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                needDivider:
                    tradeController
                        .defaultPurchaseController
                        .receivedFactor
                        ?.description !=
                    null,
              ),
              if (tradeController
                      .defaultPurchaseController
                      .receivedFactor
                      ?.description !=
                  null) ...[
                const SizedBox(height: 16),
                RowColumnItemSection(
                  title: 'description'.tr,
                  value: Text(
                    tradeController
                            .defaultPurchaseController
                            .receivedFactor
                            ?.description ??
                        '',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  needDivider: false,
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ],
      ),
      bottomSheetLoadingBuilder: (context) => const ButtonShimmer(),
      bottomSheet: const PurchaseFinalPriceSection(),
    );
  }
}
