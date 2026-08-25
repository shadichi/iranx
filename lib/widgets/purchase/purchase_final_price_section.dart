// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/purchase/default_purchase_controller.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../common/snack_bars.dart';
import '../wallet/otp_modal.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/authorization/autho_controller.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/common/button_style.dart';
import '/../res/common/universal_converter.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';
import '/../widgets/wallet/choose_deposit_type/select_wallet_charge_method_modal.dart';

class PurchaseFinalPriceSection extends StatefulWidget {
  const PurchaseFinalPriceSection({super.key});

  @override
  State<PurchaseFinalPriceSection> createState() =>
      _PurchaseFinalPriceSectionState();
}

class _PurchaseFinalPriceSectionState extends State<PurchaseFinalPriceSection> {
  bool isFailed = false;
  bool isLoading = true;

  String finalPriceToman = '';

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  AuthOController authoController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  DefaultPurchaseController defaultPurchaseController = Get.find(
    tag: AllControllersKey.defaultPurchaseControllerKey,
  );

  //get wallet balance
  Future<void> getWallet() async {
    setState(() {
      isLoading = true;
      isFailed = false;
    });
    await walletController.isWalletEnable();

    if (walletController.hasRialWallet) {
      await walletController.getWalletDetails();

      //get wallet balance from rial wallet
      cryptoCalculatorController.needToShowWalletBalanceSection();
    } else {
      setState(() {
        isFailed = true;
      });
    }
    setState(() {
      isLoading = false;
    });
  }

  Future<void> handleChargeButtonPressed() async {
    CustomModalBottomSheet(
      bottomSheetModal: SelectWalletChargeMethodModal(
        balance: cryptoCalculatorController
            .walletController
            .shortageWalletBalance
            .value
            .toString(),
      ),
    ).openBottomSheet(context: context);
  }

  //call `_payManualFactor` to get OTP/TOTP code
  Future<void> _payManualFactor() async {
    cryptoCalculatorController.isSaveOrderLoading.value = true;
    bool isSuccess = false;

    //since invoice is now used only for PurchaseType.receivedFactor
    isSuccess = await defaultPurchaseController.payManualFactor(
      defaultPurchaseController.receivedFactor?.id ?? '',
    );

    if (isSuccess && mounted) {
      //set the open modal variable to true
      cryptoCalculatorController.isOtpModalOpened = true;

      CustomModalBottomSheet(
        enableDrag: true,
        isDismissible: false,
        bottomSheetModal: OtpModal(
          purchaseType: defaultPurchaseController.purchaseType,
        ),
        actionOnCloseModal: (_) {
          //set the open modal variable to false
          cryptoCalculatorController.isOtpModalOpened = false;
        },
      ).openBottomSheet(context: context);
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: defaultPurchaseController.apiMessage,
        type: SnackBarType.fail,
      );
    }
    cryptoCalculatorController.isSaveOrderLoading.value = false;
  }

  @override
  void initState() {
    walletController.setShortageWalletBalance(0);

    SchedulerBinding.instance.addPostFrameCallback((_) async {
      authController.isAuth ? await getWallet() : null;
      fillNeededValues();
    });
    super.initState();
  }

  void fillNeededValues() {
    num finalPrice = fillShortageWalletBalance();

    setState(() {
      finalPriceToman = finalPrice.toToman();
    });
  }

  num fillShortageWalletBalance() {
    num finalPrice = 0;
    //fill final price when sell to iranicard using factors final price
    finalPrice = defaultPurchaseController.finalPrice.value;

    num rialBalance = DynamicConverter.toNumValue(
      cryptoCalculatorController.specificWalletBalance.value,
    );

    //fill shortage value with the difference of the price and user balance
    if (rialBalance < finalPrice) {
      walletController.setShortageWalletBalance(finalPrice - rialBalance);
    }
    return finalPrice;
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        if (cryptoCalculatorController.hasCustodial)
          Row(
            children: [
              Expanded(
                child: Text(
                  'wallet_balance'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (isLoading) ...[
                SpinKitThreeBounce(size: 13, color: theme.colorScheme.primary),
              ] else if (isFailed) ...[
                SizedBox(
                  height: 13,
                  child: MiniCustomErrorWidget(
                    onRetry: () async => await getWallet(),
                    text: 'error'.tr,
                  ),
                ),
              ] else ...[
                Obx(
                  () => RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              '${TextsController().convertDigitsByLocale(cryptoCalculatorController.specificWalletBalance.value.toToman(maxDigits: 0)).seRagham()} ',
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
              const SizedBox(width: 16),
            ],
          ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: globalBorderRadius,
          ),
          child: Padding(
            padding: symmetricMargin * 4,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'final_price'.tr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (isLoading) ...[
                  SpinKitThreeBounce(
                    size: 13,
                    color: theme.colorScheme.primary,
                  ),
                ] else ...[
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              '${TextsController().convertDigitsByLocale(finalPriceToman.seRagham())} ',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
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
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => FilledButton(
                  onPressed: cryptoCalculatorController.isSaveOrderLoading.value
                      ? null
                      : cryptoCalculatorController
                                .walletController
                                .shortageWalletBalance
                                .value >
                            0
                      ? () => handleChargeButtonPressed()
                      : () => _payManualFactor(),
                  style: buttonStyle,
                  child: Text(
                    cryptoCalculatorController
                                .walletController
                                .shortageWalletBalance
                                .value >
                            0
                        // && authoController.authorizationCompleted.value
                        ? 'wallet_charge'.tr
                        : 'confirm_and_pay'.tr,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
