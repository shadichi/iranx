// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/crypto/crypto_polling_service.dart';
import '../../../controllers/routes/app_navigator.dart';
import '../../../res/enum/selected_sell_type.dart';
import '../crypto_price_detail_modal.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/stock_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/button_style.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/enum/order_type.dart';
import '/../res/enum/selected_buy_type.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';
import 'does_not_have_enough_wallet_balance_modal.dart';

class CryptoFinalPriceSection extends StatefulWidget {
  final StockController stockController;
  final CryptoPollingService? cryptoPollingService;

  const CryptoFinalPriceSection({
    super.key,
    required this.stockController,
    required this.cryptoPollingService,
  });

  @override
  State<CryptoFinalPriceSection> createState() =>
      _CryptoFinalPriceSectionState();
}

class _CryptoFinalPriceSectionState extends State<CryptoFinalPriceSection>
    with WidgetsBindingObserver {
  Worker? worker;

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  Widget _buildWalletSection() {
    ThemeData theme = Theme.of(context);

    return Obx(
      () => InkWell(
        onTap: () => _navigateToWalletScreen(),
        child: Row(
          children: [
            Icon(
              Iconsax.add_square_linear,
              color: theme.colorScheme.primary,
              size: 24,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'wallet_balance'.tr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                Visibility(
                  visible: walletController.isWalletLoading.value,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: SpinKitThreeBounce(
                    size: 13,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Visibility(
                  visible: walletController.isWalletFailed.value,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: MiniCustomErrorWidget(
                    height: 35,
                    onRetry: () async {
                      await getWallet();
                    },
                    text: 'error'.tr,
                  ),
                ),
                Visibility(
                  visible:
                      !walletController.isWalletLoading.value &&
                      !walletController.isWalletFailed.value,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(
                        () => RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    '${TextsController().convertDigitsByLocale(cryptoCalculatorController.cryptoOrderType.value == OrderType.buyFromIranicard ? cryptoCalculatorController.specificWalletBalance.value.toToman() : cryptoCalculatorController.specificWalletBalance.value).seRagham()} ',
                                style: theme.textTheme.titleSmall,
                              ),
                              TextSpan(
                                text: cryptoCalculatorController
                                    .walletBalanceCurrency
                                    .value,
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
              ],
            ),
          ],
        ),
      ),
    );
  }

  //get wallet balance
  Future<void> getWallet() async {
    walletController.isWalletLoading.value = true;
    walletController.isWalletFailed.value = false;

    await walletController.isWalletEnable();

    if (walletController.hasRialWallet) {
      await walletController.getWalletDetails();

      //Update lack of inventory value
      cryptoCalculatorController.needToShowLackOfInventory();
    } else {
      walletController.isWalletFailed.value = true;
    }
    walletController.isWalletLoading.value = false;
  }

  //toggle stock status notification for a product for each user
  //active or inactive the notification
  Future<void> toggleStockStatusNotification(String productId) async {
    cryptoCalculatorController.isSaveOrderLoading.value = true;
    //toggle notification
    await widget.stockController.toggleStockStatusNotification(productId);

    if (widget.stockController.isProductNotificationActive.value) {
      showSnackBar(
        title: 'success'.tr,
        message: 'notify_you_asap_product_available'.tr,
        type: SnackBarType.success,
      );
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: 'product_availability_notif_disabled'.tr,
        type: SnackBarType.fail,
      );
    }

    cryptoCalculatorController.isSaveOrderLoading.value = false;
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (authController.isAuth) await getWallet();
    });

    // Re-fetch wallet data after login
    worker = ever(authController.isLoggedIn, (isLoggedIn) async {
      if (isLoggedIn) await getWallet();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    worker?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !walletController.isWalletLoading.value) {
      getWallet();
    }
    super.didChangeAppLifecycleState(state);
  }

  //function to handle sending needed requests for each order type
  Future<void> _handleButtonPressed() async {
    //If product has stock toggle it and return null
    if (cryptoCalculatorController.productHasStock) {
      await toggleStockStatusNotification(
        cryptoCalculatorController.crypto!.id,
      );
      return;
    }

    switch (cryptoCalculatorController.cryptoOrderType.value) {
      case OrderType.sellToIranicard:
        bool shouldProceed = true;
        if (cryptoCalculatorController.selectedSellType ==
            SelectedSellType.custodialSell) {
          // For custodial sell, check balance and decide if we should proceed
          shouldProceed = !_showNotEnoughCryptoWalletBalanceModal();
        }
        // For direct sell, shouldProceed is true by default.
        // For custodial sell, it's true only if balance is sufficient.
        if (shouldProceed) {
          await cryptoCalculatorController.handleSellButtonPressed(context);
        }

        if (cryptoCalculatorController.selectedSellType ==
            SelectedSellType.directSell) {
          // After direct sell save order successfully navigate user to detail screen
          await _navigateToOrderDetailScreen();
        }
        break;

      case OrderType.buyFromIranicard:
        if (cryptoCalculatorController.lackOfInventory.value != nullString) {
          await _checkForSufficientTomanWalletBalance();
          return;
        }
        _navigateToInvoiceScreen();
        break;
    }
  }

  // After direct sell save order successfully navigate user to detail screen
  Future<void> _navigateToOrderDetailScreen() async {
    bool isSuccess = await cryptoCalculatorController.requestForSaveOrder(
      transactionLink: cryptoCalculatorController
          .transactionListTextEditingController
          .text
          .trim()
          .toEnglishDigit(),
    );

    if (isSuccess) {
      //navigate to order detail screen if success
      AppNavigator.goNamed(
        routeName: RoutesName.orderDetailsScreen,
        pathParameters: {
          'orderId':
              cryptoCalculatorController
                  .tradeController
                  .saveOrderResponse
                  ?.factorId ??
              '',
        },
        extra: {'source': AppNavigator.getCurrentUrl()},
      );
    }
  }

  bool _showNotEnoughCryptoWalletBalanceModal() {
    num enteredQty = DynamicConverter.toNumValue(
      cryptoCalculatorController.qtyValue,
    );

    num userWalletBalance = DynamicConverter.toNumValue(
      cryptoCalculatorController.specificWalletBalance.value,
    );

    if (enteredQty > userWalletBalance) {
      CustomModalBottomSheet(
        bottomSheetModal: DoesNotHaveEnoughWalletBalanceModal(
          cryptoName: cryptoCalculatorController.crypto!.symbol,
          description: 'does_not_have_enough_crypto_in_wallet'.trParams({
            'crypto': cryptoCalculatorController.crypto?.symbol ?? '',
          }),
        ),
      ).openBottomSheet(context: context);

      return true;
    }

    return false;
  }

  Future<void> validateInputFields() async {
    // Return null if price is fetching
    if (widget.cryptoPollingService?.isPollingLoading.value == true) return;

    // If user not login try login user
    if (!authController.isAuth) {
      authController.navigateToAuthScreen(
        context: context,
        actionOnCloseLogin: (value) {
          cryptoCalculatorController.update();
        },
      );

      return;
    }

    // Return null if selected trade is not active
    if (!cryptoCalculatorController.isSelectedTradeActive) return;

    // Return null if any processing is handle on page
    if (cryptoCalculatorController.isPriceAmountLoading.value ||
        cryptoCalculatorController.isQtyAmountLoading.value ||
        cryptoCalculatorController.isSaveOrderLoading.value) {
      return;
    }

    // Return if product has stock
    if (cryptoCalculatorController.productHasStock) {
      await _handleButtonPressed();
      return;
    }

    // Return null if transaction link empty
    if (cryptoCalculatorController.selectedSellType ==
            SelectedSellType.directSell &&
        cryptoCalculatorController.transactionListTextEditingController.text
            .trim()
            .isEmpty) {
      showSnackBar(
        title: 'error'.tr,
        message: 'transaction_link_cannot_be_empty'.tr,
        type: SnackBarType.fail,
      );

      return;
    }

    // Check if qty is empty
    if (cryptoCalculatorController.qtyController.text.trim().isEmpty) {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_enter_currency_amount'.trParams({
          'currency': cryptoCalculatorController.crypto?.nameFa ?? '',
        }),
        type: SnackBarType.fail,
      );
      return;
    }

    // Check if rial is empty (likely never happens)
    if (cryptoCalculatorController.rialController.text.trim().isEmpty) {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_enter_desired_toman_amount'.tr,
        type: SnackBarType.fail,
      );
      return;
    }

    // Check if validator of crypto text controller has any value or not
    String? cryptoValidatorResult = cryptoCalculatorController
        .cryptoValidator();
    if (cryptoValidatorResult != null) {
      showSnackBar(
        title: 'error'.tr,
        message: cryptoValidatorResult,
        type: SnackBarType.fail,
      );
      return;
    }

    await _handleBuyOrSellProcess();
  }

  Future<void> _handleBuyOrSellProcess() async {
    switch (cryptoCalculatorController.cryptoOrderType.value) {
      case OrderType.buyFromIranicard:
        await _handleBuyProcess();
        break;
      case OrderType.sellToIranicard:
        await _handleSellProcess();
        break;
    }
  }

  Future<void> _handleBuyProcess() async {
    switch (cryptoCalculatorController.selectedBuyType) {
      case SelectedBuyType.none:
        {
          // Return null if user not select buy type radio
          showSnackBar(
            title: 'error'.tr,
            message: 'please_select_type_cryptocurrency_purchase'.tr,
            type: SnackBarType.fail,
          );
          return;
        }
      case SelectedBuyType.directBuy:
        {
          // Check network is selected or not
          if (cryptoCalculatorController.selectedNetworkIndex == -1) {
            showSnackBar(
              title: 'error'.tr,
              message: 'please_choose_network'.tr,
              type: SnackBarType.fail,
            );
            return;
          }

          if (!cryptoCalculatorController.isWalletAddressValid) {
            showSnackBar(
              title: 'error'.tr,
              message: 'please_select_wallet_address'.tr,
              type: SnackBarType.fail,
            );
            return;
          }

          if (!cryptoCalculatorController.isWalletMemoTagValid) {
            showSnackBar(
              title: 'error'.tr,
              message: 'please_enter_memo_tag'.tr,
              type: SnackBarType.fail,
            );
            return;
          }

          await _handleButtonPressed();
        }
      case SelectedBuyType.custodialBuy:
        {
          await _checkForSufficientTomanWalletBalance();
        }
    }
  }

  Future<void> _handleSellProcess() async {
    switch (cryptoCalculatorController.selectedSellType) {
      case SelectedSellType.none:
        // Return null if user not select buy type radio
        showSnackBar(
          title: 'error'.tr,
          message: 'please_select_cryptocurrency_sell_type'.tr,
          type: SnackBarType.fail,
        );
        return;

      case SelectedSellType.directSell:
        // Check network is selected or not
        if (cryptoCalculatorController.selectedNetworkIndex == -1) {
          showSnackBar(
            title: 'error'.tr,
            message: 'please_choose_network'.tr,
            type: SnackBarType.fail,
          );
          return;
        }

        // Check for bank card selection of deposit to bank account was selected and bank card was not selected
        if (!cryptoCalculatorController.depositSellToWallet.value &&
            cryptoCalculatorController
                    .bankController
                    .selectedBankCardIndex
                    .value ==
                -1) {
          showSnackBar(
            title: 'error'.tr,
            message: 'please_select_card_number'.tr,
            type: SnackBarType.fail,
          );
          return;
        }

        _handleButtonPressed();
        break;

      case SelectedSellType.custodialSell:
        //checking whether the user selects a bank account if the deposit to bank account check box is checked
        if (!cryptoCalculatorController.depositSellToWallet.value &&
            cryptoCalculatorController
                    .bankController
                    .selectedBankCardIndex
                    .value ==
                -1) {
          showSnackBar(
            title: 'error'.tr,
            message: 'please_select_card_number'.tr,
            type: SnackBarType.fail,
          );
          return;
        }

        _handleButtonPressed();
        break;

      case SelectedSellType.cryptoMan:
        // do nothing
        break;
    }
  }

  ButtonStyle handleButtonStyle() {
    var theme = Theme.of(context);

    Color color;
    BorderSide? border;

    //return outline variant color if selected trade is not active
    if (!cryptoCalculatorController.isSelectedTradeActive) {
      color = theme.colorScheme.outlineVariant;
    } else if (cryptoCalculatorController.productHasStock) {
      //return outline variant color if product has stock
      color = widget.stockController.isProductNotificationActive.value
          ? theme.colorScheme.surface
          : theme.colorScheme.primary;

      border = widget.stockController.isProductNotificationActive.value
          ? BorderSide(color: theme.colorScheme.outlineVariant)
          : null;
    } else if (widget.cryptoPollingService?.isPollingLoading.value == true) {
      color = theme.colorScheme.outlineVariant;
    } else {
      color = theme.colorScheme.primary;
    }

    return buttonStyle.copyWith(
      backgroundColor: WidgetStateProperty.all(color),
      side: border == null ? null : WidgetStateProperty.all(border),
    );
  }

  TextStyle handleButtonTextStyle() {
    var theme = Theme.of(context);

    Color color;

    //return surface color if selected trade is not active
    if (!cryptoCalculatorController.isSelectedTradeActive) {
      color = theme.colorScheme.surface;
    } else if (cryptoCalculatorController.productHasStock) {
      //return on primary color if product has stock and notification is active, otherwise onPrimary
      color = widget.stockController.isProductNotificationActive.value
          ? theme.colorScheme.primary
          : theme.colorScheme.onPrimary;
    } else {
      color = theme.colorScheme.surface;
    }

    return theme.textTheme.labelLarge!.copyWith(color: color);
  }

  String handleButtonText() {
    if (!authController.isAuth) {
      return 'login'.tr;
    } else if (cryptoCalculatorController.lackOfInventory.value != nullString &&
        DynamicConverter.toNumValue(
              cryptoCalculatorController.lackOfInventory.value,
            ) >
            walletController.maxPaymentByGateway &&
        authController.isAuth) {
      return 'increase_balance'.tr;
    } else if (cryptoCalculatorController.productHasStock) {
      return widget.stockController.isProductNotificationActive.value
          ? 'dont_inform_me_anymore'.tr
          : 'notify_me_when_activated'.tr;
    } else if (cryptoCalculatorController.selectedSellType ==
        SelectedSellType.directSell) {
      return 'sell'.tr;
    } else {
      return 'next_step'.tr;
    }
  }

  // If user need to charge wallet
  Future<void> _checkForSufficientTomanWalletBalance() async {
    //if the lack of inventory was more than maxChargeGateway (25 million tomans), open charge wallet modal
    if (cryptoCalculatorController.lackOfInventory.value != nullString) {
      if (DynamicConverter.toNumValue(
            cryptoCalculatorController.lackOfInventory.value,
          ) >
          walletController.maxPaymentByGateway) {
        // Open charge wallet modal
        CustomModalBottomSheet(
          bottomSheetModal: DoesNotHaveEnoughWalletBalanceModal(
            depositAmount: cryptoCalculatorController.lackOfInventory.value,
            description: 'buy_crypto_with_high_value'.trParams({
              'value': TextsController().convertDigitsByLocale(
                //remove last 6 zeros from the value
                (walletController.maxPaymentByGateway / 1000000)
                    .round()
                    .toStringAsFixed(0),
              ),
            }),
          ),
        ).openBottomSheet(context: context);

        return;
      }
    }

    //Navigate to invoice
    _navigateToInvoiceScreen();
  }

  Future<void> _navigateToInvoiceScreen() async {
    // Request for pre save order then if success navigate to invoice
    final bool result = await cryptoCalculatorController.requestForSaveOrder();

    final String symbol =
        cryptoCalculatorController.crypto?.symbol ??
        cryptoCalculatorController.tradeController.defaultCrypto;

    if (result && mounted) {
      AppNavigator.go(
        route:
            '/${RoutesName.tradeScreen}/$symbol/${RoutesName.invoiceScreen}/${cryptoCalculatorController.tradeController.saveOrderResponse?.factorId ?? ''}',
        extra: {'source': AppNavigator.getCurrentUrl()},
      );
    }
  }

  // Use this function on add icon near the wallet balance text to navigate wallet screen base on condition
  void _navigateToWalletScreen() {
    // if order type of sell to iranicard active and has custodial, navigate to crypto specified deposit screen
    if (cryptoCalculatorController.cryptoOrderType.value ==
        OrderType.sellToIranicard) {
      if (cryptoCalculatorController.hasCustodial) {
        if (cryptoCalculatorController.crypto != null) {
          AppNavigator.goNamed(
            routeName: RoutesName.walletTransactionScreen,
            queryParameters: {
              'symbol': cryptoCalculatorController.crypto!.symbol,
            },
            extra: {'source': AppNavigator.getCurrentUrl()},
          );
        } else {
          AppNavigator.goNamed(routeName: RoutesName.walletScreen);
        }
      } else {
        //if order type of sell to iranicard active and does not have custodial, do nothing!
        return;
      }
    }

    //if order type of buy from iranicard active regardless of custodial, navigate to rial transactions screen
    if (cryptoCalculatorController.cryptoOrderType.value ==
        OrderType.buyFromIranicard) {
      AppNavigator.goNamed(
        routeName: RoutesName.walletTransactionScreen,
        queryParameters: {'symbol': WalletController.rialSymbol},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return GetBuilder<CryptoCalculatorController>(
      tag: AllControllersKey.cryptoCalculatorControllerKey,
      builder: (controller) {
        return Obx(
          () => Column(
            children: [
              if (authController.isAuth &&
                  !cryptoCalculatorController.productHasStock) ...[
                Obx(
                  () => cryptoCalculatorController.needToShowWalletBalance.value
                      ? _buildWalletSection()
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 8),
              ],
              // //if buy from iranicard should see this section
              // if (cryptoCalculatorController.lackOfInventory.value != nullString &&
              //     authController.isAuth)
              //   Row(
              //     mainAxisAlignment: MainAxisAlignment.start,
              //     children: [
              //       Text(
              //         textAlign: TextAlign.start,
              //         'you_have_balance_lack'.trParams({
              //           'balance': TextsController()
              //               .convertDigitsByLocale(
              //                 TextsController().removeTrailingZeros(
              //                   cryptoCalculatorController.lackOfInventory.value,
              //                 ),
              //               )
              //               .seRagham(),
              //         }),
              //         style: theme.textTheme.bodyMedium?.copyWith(
              //           color: theme.colorScheme.error,
              //           fontWeight: FontWeight.w400,
              //         ),
              //       ),
              //     ],
              //   ),
              if (!cryptoCalculatorController.productHasStock &&
                  cryptoCalculatorController.cryptoOrderType.value !=
                      OrderType.buyFromIranicard) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: symmetricMargin * 4,
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            if (cryptoCalculatorController
                                    .cryptoFinalPrice
                                    .value !=
                                '0') {
                              const CustomModalBottomSheet(
                                bottomSheetModal: CryptoPriceDetailModal(),
                              ).openBottomSheet(context: context);
                            }
                          },
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      '${'avg_final_price'.tr} ${cryptoCalculatorController.cryptoOrderType.value == OrderType.sellToIranicard ? 'sell'.tr : 'buy'.tr}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (cryptoCalculatorController
                                        .cryptoFinalPrice
                                        .value !=
                                    '0')
                                  TextSpan(
                                    text: '  ( ${'details'.tr} )',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Obx(
                        () =>
                            widget
                                    .cryptoPollingService
                                    ?.isPollingLoading
                                    .value ==
                                true
                            ? SpinKitThreeBounce(
                                size: 13,
                                color: theme.colorScheme.primary,
                              )
                            : RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                          '${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(cryptoCalculatorController.cryptoFinalPrice.value)).seRagham()} ',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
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
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (cryptoCalculatorController.selectedSellType !=
                  SelectedSellType.cryptoMan) ...[
                Row(
                  children: [
                    Expanded(
                      child: Obx(
                        () => FilledButton(
                          onPressed: validateInputFields,
                          style: handleButtonStyle(),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (cryptoCalculatorController.productHasStock &&
                                  !widget
                                      .stockController
                                      .isProductNotificationActive
                                      .value) ...[
                                Icon(
                                  size: 24,
                                  Iconsax.notification_linear,
                                  color: handleButtonTextStyle().color,
                                ),
                                const SizedBox(width: 4),
                              ],
                              Flexible(
                                child: Text(
                                  handleButtonText(),
                                  style: handleButtonTextStyle(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
