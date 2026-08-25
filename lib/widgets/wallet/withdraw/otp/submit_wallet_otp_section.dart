// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../controllers/purchase/default_purchase_controller.dart';
import '../../../../controllers/routes/app_navigator.dart';
import '../../../../res/enum/custom_snackbar_position.dart';
import '../../../common/snack_bars.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/profile/wallet/withdraw_deposit_controller.dart';
import '/../controllers/routes/route_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../controllers/utils/timer_controller.dart';
import '/../models/route/routes_name.dart';
import '/../models/wallet/approve_otp.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/purchase_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';
import '/../widgets/textfield/custom_text_field.dart';

class SubmitWalletOtpSection extends StatefulWidget {
  final PurchaseType purchaseType;
  final bool isComeFromWalletTransaction;
  final Future<void> Function()? poolingRequest;
  final bool isPartialPayment;

  const SubmitWalletOtpSection({
    super.key,
    this.poolingRequest,
    required this.purchaseType,
    this.isComeFromWalletTransaction = false,
    this.isPartialPayment = false,
  });

  @override
  State<SubmitWalletOtpSection> createState() => _SubmitWalletOtpSectionState();
}

class _SubmitWalletOtpSectionState extends State<SubmitWalletOtpSection> {
  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  DefaultPurchaseController defaultPurchaseController = Get.find(
    tag: AllControllersKey.defaultPurchaseControllerKey,
  );

  WithdrawDepositController withdrawDepositController = Get.find(
    tag: AllControllersKey.withDrawDepositControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  RouteController routeController = Get.find(
    tag: AllControllersKey.routerControllerKey,
  );

  bool isOtpResending = false;
  bool isSubmitOtpLoading = false;

  //Timer
  int counter = 120;
  bool isOtpTimerFinished = false;

  Timer timer = Timer(const Duration(seconds: 1), () {});

  TextEditingController otpVerificationCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _startTimer();
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    //not start timer if come from wallet transaction screen, instead set timer finished to true
    if (!widget.isComeFromWalletTransaction) {
      const oneSec = Duration(seconds: 1);
      counter = 120;
      timer = Timer.periodic(oneSec, (Timer timer) {
        if (counter == 0) {
          setState(() {
            isOtpTimerFinished = true;
            timer.cancel();
          });
        } else {
          setState(() {
            counter--;
          });
        }
      });
    } else {
      setState(() {
        isOtpTimerFinished = true;
      });
    }
  }

  Future<void> _waitingForOtp() async {
    await defaultPurchaseController.waitingForWalletOtp();
    if (!defaultPurchaseController.isWaitingOtpSucceed) {
      // Add a delay before retrying (optional)
      await Future.delayed(const Duration(seconds: 3));
      await _waitingForOtp();
    } else {
      //close modal
      AppNavigator.pop();

      if (defaultPurchaseController.purchaseType ==
          PurchaseType.receivedFactor) {
        AppNavigator.goNamed(routeName: RoutesName.receivedFactorsScreen);
      } else {
        //navigate to order details
        AppNavigator.goNamed(
          routeName: RoutesName.orderDetailsScreen,
          pathParameters: {
            'orderId': defaultPurchaseController.walletOtp?.orderId ?? "",
          },
        );
      }
    }
  }

  Future<void> _submitOtpVerificationCode() async {
    if ((otpVerificationCodeController.text.length) < 6) {
      showSnackBar(
        title: 'error'.tr,
        message: 'otp_code_should_contains_six_number'.tr,
        type: SnackBarType.fail,
      );
      return;
    }
    setState(() {
      isSubmitOtpLoading = true;
    });

    ApproveOtp bodyData;

    switch (widget.purchaseType) {
      case PurchaseType.buy:
      case PurchaseType.receivedFactor:
        {
          //if user come from buy crypto in trade screen or received factor screen
          bodyData = ApproveOtp(
            trackingId: Uri.decodeComponent(
              defaultPurchaseController.walletOtp?.trackingId ?? "",
            ),
            walletAddress:
                defaultPurchaseController.walletOtp?.fromWalletAddress ?? "",
            verificationCode: otpVerificationCodeController.text,
          );
        }
      case PurchaseType.withdraw:
      case PurchaseType.tomanWithdraw:
        {
          //if user come from withdraw screen from wallet
          bodyData = ApproveOtp(
            trackingId: Uri.decodeComponent(
              withdrawDepositController.cryptoWalletStatus?.trackingId ?? "",
            ),
            walletAddress:
                withdrawDepositController.cryptoWalletStatus?.walletAddress ??
                "",
            verificationCode: otpVerificationCodeController.text,
          );
        }
      case PurchaseType.sell:
        {
          //if user come from sell in trade screen
          bodyData = ApproveOtp(
            trackingId: Uri.decodeComponent(
              tradeController.custodialWalletStatus?.trackingId ?? "",
            ),
            walletAddress:
                tradeController.custodialWalletStatus?.walletAddress ?? "",
            verificationCode: otpVerificationCodeController.text,
          );
        }
    }

    await defaultPurchaseController.sendOtpApproveTransaction(bodyData).then((
      isSuccess,
    ) async {
      if (!isSuccess) {
        showSnackBar(
          title: 'try_again'.tr,
          message: defaultPurchaseController.apiMessage,
          type: SnackBarType.fail,
        );
      } else {
        switch (widget.purchaseType) {
          //for buy crypto or received factor => do wait for otp
          case PurchaseType.buy:
          case PurchaseType.receivedFactor:
            //when use wallet balance for payment
            if (widget.isPartialPayment) {
              // use partial wallet balance
              //this case is only for PurchaseType.buy
              //PurchaseType.receivedFactor has no partial payment
              AppNavigator.pop(result: {'approved_partial_payment': true});
            } else {
              //use full wallet balance
              await _waitingForOtp();
            }
          //for withdraw and sell => do pooling
          case PurchaseType.withdraw:
          case PurchaseType.sell:
            await widget.poolingRequest!();
          case PurchaseType.tomanWithdraw:
            await _navigateToRialTransaction();
        }
      }
    });
    setState(() {
      isSubmitOtpLoading = false;
    });
  }

  Future<void> _navigateToRialTransaction() async {
    AppNavigator.pop();

    showSnackBar(
      title: 'success'.tr,
      message: withdrawDepositController.apiMessage,
      type: SnackBarType.success,
    );

    await Future.delayed(const Duration(seconds: 1));

    AppNavigator.goNamed(
      routeName: RoutesName.walletTransactionScreen,
      queryParameters: {'symbol': WalletController.rialSymbol},
    );
  }

  Future<void> _resendOtpCode() async {
    String trackingId;

    switch (widget.purchaseType) {
      case PurchaseType.buy:
      case PurchaseType.receivedFactor:
        {
          //if user come from buy crypto in trade screen
          trackingId = Uri.decodeComponent(
            defaultPurchaseController.walletOtp?.trackingId ?? "",
          );
        }
      case PurchaseType.withdraw:
      case PurchaseType.tomanWithdraw:
        {
          //if user come from withdraw screen from wallet
          trackingId = Uri.decodeComponent(
            withdrawDepositController.cryptoWalletStatus?.trackingId ?? "",
          );
        }
      case PurchaseType.sell:
        {
          //if user come from sell in trade screen
          trackingId = Uri.decodeComponent(
            tradeController.custodialWalletStatus?.trackingId ?? "",
          );
        }
    }

    setState(() {
      isOtpResending = true;
    });

    await defaultPurchaseController.resendWalletOtpCode(trackingId).then((
      isSuccess,
    ) {
      if (isSuccess) {
        setState(() {
          isOtpTimerFinished = false;
        });
        _startTimer();
      } else {
        showSnackBar(
          title: 'try_again'.tr,
          message: defaultPurchaseController.apiMessage,
          type: SnackBarType.fail,
        );
      }
    });

    setState(() {
      isOtpResending = false;
    });
  }

  Future<void> handleButtonPressed() async {
    if (isOtpTimerFinished) {
      //clear former text in text felid
      otpVerificationCodeController.text = '';
      //resend otp code
      await _resendOtpCode();
    } else {
      if (otpVerificationCodeController.text.isEmpty ||
          isSubmitOtpLoading ||
          isOtpResending) {
        return;
      }
      await _submitOtpVerificationCode();
    }
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'enter_wallet_otp'.trParams({
                  'mobile': TextsController().convertDigitsByLocale(
                    authController.mobileNumber ?? '',
                  ),
                }),
                style: theme.textTheme.labelLarge,
                textAlign: TextAlign.start,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: otpVerificationCodeController,
                parentContext: context,
                textDirection: TextDirection.rtl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textInputAction: TextInputAction.done,
                labelText: 'verification_code'.tr,
                enabled: !isSubmitOtpLoading,
                needFormatTextFieldNumber: true,
                suffixIcon: isSubmitOtpLoading || isOtpResending
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SpinKitThreeBounce(
                            size: 13,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                        ],
                      )
                    : isOtpTimerFinished
                    ? const SizedBox()
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        textDirection: TextDirection.ltr,
                        children: [
                          Container(
                            width: 25,
                            height: 25,
                            alignment: Alignment.centerRight,
                            child: Text(
                              TextsController().convertDigitsByLocale(
                                TimerController().minutesDisplayString(counter),
                              ),
                              style: theme.textTheme.titleSmall!.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          const Text(':'),
                          Container(
                            width: 30,
                            height: 25,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              TextsController().convertDigitsByLocale(
                                TimerController().secondsDisplayString(counter),
                              ),
                              style: theme.textTheme.titleSmall!.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                suffixIconConstraints: const BoxConstraints(
                  maxHeight: 60,
                  maxWidth: 90,
                ),
                onSubmitted: isSubmitOtpLoading || isOtpResending
                    ? null
                    : (text) async => await _submitOtpVerificationCode(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                style: buttonStyle,
                onPressed: isSubmitOtpLoading ? null : handleButtonPressed,
                child: Text(
                  isOtpTimerFinished
                      ? 'did_not_received_code'.tr
                      : 'confirm_and_pay'.tr,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
