// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/purchase/default_purchase_controller.dart';
import '../../controllers/purchase/invoice_purchase_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/enum/payment_type.dart';
import '../common/snack_bars.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../controllers/profile/wallet/withdraw_deposit_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/wallet/pws_status.dart';
import '/../res/enum/crypto_wallet_status.dart';
import '/../res/enum/purchase_type.dart';
import '/../res/key/all_controllers_key.dart';
import 'withdraw/otp/submit_wallet_otp_section.dart';
import 'withdraw/otp/waiting_for_wallet_otp_section.dart';

// Package imports:
//TODO: fix dio in api_sentinel and remove dio import

// ignore: depend_on_referenced_packages

class OtpModal extends StatefulWidget {
  final String? symbol;
  final PurchaseType purchaseType;
  final InvoicePurchaseController? invoicePurchaseController;

  const OtpModal({
    super.key,
    this.symbol,
    required this.purchaseType,
    this.invoicePurchaseController,
  });

  @override
  State<OtpModal> createState() => _OtpModalState();
}

class _OtpModalState extends State<OtpModal> {
  DefaultPurchaseController defaultPurchaseController = Get.find(
    tag: AllControllersKey.defaultPurchaseControllerKey,
  );

  WithdrawDepositController withdrawDepositController = Get.find(
    tag: AllControllersKey.withDrawDepositControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  int counterCancellationToken = 0;

  bool isShownWalletOtpOnce = false;

  int maxNumberOfPoolingRetry = 20;

  //for listen to invoice timer
  StreamSubscription? subscription;

  Future<void> _waitingForOtp() async {
    switch (widget.purchaseType) {
      case PurchaseType.buy:
        await _requestBuyOtp();
      case PurchaseType.withdraw:
        await _requestWithdrawOtp();
      case PurchaseType.sell:
        await _requestSellOtp();
      case PurchaseType.receivedFactor:
        await _requestReceivedFactorPay();
      case PurchaseType.tomanWithdraw:
        defaultPurchaseController.isWaitingForOtp.value = false;
    }
  }

  Future<void> _requestReceivedFactorPay() async {
    if (defaultPurchaseController.receivedFactorId != null) {
      _requestBuyOtp();
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: defaultPurchaseController.apiMessage,
        type: SnackBarType.fail,
      );
    }
  }

  //this request use when user want to buy crypto in trade screen
  Future<void> _requestBuyOtp() async {
    counterCancellationToken += 1;

    while (counterCancellationToken < maxNumberOfPoolingRetry) {
      counterCancellationToken++;

      bool isSuccess = await defaultPurchaseController.waitingForWalletOtp();

      if (isSuccess) {
        if (!defaultPurchaseController.isOtpActive) {
          //close modal otp/totp
          AppNavigator.pop();

          if (defaultPurchaseController.paymentType == PaymentType.partial) {
            //this is for partial payment
            //do nothing
          } else if (defaultPurchaseController.paymentType ==
              PaymentType.wallet) {
            //this is for pay all with walletBalance
            if (defaultPurchaseController.walletOtp?.orderId != null) {
              //navigate to order details
              AppNavigator.goNamed(
                routeName: RoutesName.orderDetailsScreen,
                pathParameters: {
                  'orderId': defaultPurchaseController.walletOtp?.orderId ?? "",
                },
              );
            } else {
              //navigate to order screen
              AppNavigator.goNamed(routeName: RoutesName.ordersScreen);
            }
          }

          //return from method and not continue
        } else {
          if (defaultPurchaseController.paymentType == PaymentType.partial) {
            //this is for partial payment
            //TODO check this for when otp is active
          } else if (defaultPurchaseController.paymentType ==
              PaymentType.wallet) {
            //this is for pay all with walletBalance
          }
        }
        return;
      } else {
        // Wait before retrying
        await Future.delayed(const Duration(seconds: 3));
      }
    }

    // Max retries reached
    _cancelOtpRequest();

    //close modal
    AppNavigator.pop();

    //if request send for MAX_NUMBER_OF_POOLING_RETRY time cancel request
    showSnackBar(
      title: 'error'.tr,
      message: 'timeout_error'.tr,
      type: SnackBarType.fail,
    );
  }

  //this request use when user want to withdraw from wallet
  Future<void> _requestWithdrawOtp() async {
    defaultPurchaseController.isWaitingForOtp.value = true;

    bool isSuccess = await withdrawDepositController.withdrawWalletInfo();

    if (isSuccess) {
      if (withdrawDepositController.cryptoWalletStatus != null) {
        await _checkWithdrawStatus();
      }
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: withdrawDepositController.apiMessage,
        type: SnackBarType.fail,
      );
    }
  }

  //this request use when user want to withdraw from wallet
  Future<void> _requestSellOtp() async {
    defaultPurchaseController.isWaitingForOtp.value = true;

    bool isSuccess = await tradeController.getSellCustodialWalletInfo();

    if (isSuccess) {
      await _checkSellStatus();
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: tradeController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    defaultPurchaseController.isWaitingForOtp.value = false;
  }

  void navigateToOrderDetails() {
    //close modal otp/totp
    AppNavigator.pop();

    if (defaultPurchaseController.walletOtp?.orderId != null) {
      //navigate to order details
      AppNavigator.goNamed(
        routeName: RoutesName.orderDetailsScreen,
        pathParameters: {
          'orderId': defaultPurchaseController.walletOtp?.orderId ?? "",
        },
      );
    } else {
      //navigate to order screen
      AppNavigator.goNamed(routeName: RoutesName.ordersScreen);
    }
  }

  //check return status from sell in trade controller
  Future<void> _checkSellStatus() async {
    counterCancellationToken += 1;

    PwsStatus? cryptoWalletStatus = tradeController.custodialWalletStatus;

    //pwsStatus can be null or empty string
    if (cryptoWalletStatus == null ||
        cryptoWalletStatus.pwsStatus == null ||
        cryptoWalletStatus.pwsStatus!.name == "") {
      //do nothing
      navigateToOrderDetails();
    } else {
      CryptoWalletStatus? status =
          tradeController.custodialWalletStatus?.pwsStatus;

      //if status `COMMIT` or `FIRST_COMMIT` operation successful
      if (status?.name == CryptoWalletStatus.COMMIT.name ||
          status?.name == CryptoWalletStatus.FIRST_COMMIT.name) {
        navigateToOrderDetails();
        return;
      } else if (status?.name ==
              CryptoWalletStatus.AWAITING_USER_VALIDATE.name &&
          !isShownWalletOtpOnce) {
        counterCancellationToken = 0;

        //set to true in order of waiting for success status after correct otp entered
        isShownWalletOtpOnce = true;
        //this section mean otp send and user should `insert code`
        defaultPurchaseController.isWaitingForOtp.value = false;
        return;
      } else if (status?.name == CryptoWalletStatus.FAIL.name) {
        //if request send for MAX_NUMBER_OF_POOLING_RETRY time cancel request
        _cancelOtpRequest();

        //this section mean transaction `not success`
        showSnackBar(
          title: 'error'.tr,
          message: 'error_occurred'.tr,
          type: SnackBarType.fail,
        );
        return;
      }
    }

    //this section mean transaction need to send again
    //for statues other that these three
    //AWAITING_USER_VALIDATE - COMMIT - FIRST_COMMIT
    if (counterCancellationToken <= maxNumberOfPoolingRetry) {
      await Future.delayed(const Duration(seconds: 3));
      await _requestSellOtp();
    } else {
      //if request send for 10 time cancel request
      _cancelOtpRequest();
      showSnackBar(
        title: 'error'.tr,
        message: 'timeout_error'.tr,
        type: SnackBarType.fail,
      );
    }
  }

  //check return status from withdraw wallet
  Future<void> _checkWithdrawStatus() async {
    counterCancellationToken += 1;

    PwsStatus? cryptoWalletStatus =
        withdrawDepositController.cryptoWalletStatus;

    //pwsStatus can be null or empty string
    if (cryptoWalletStatus == null ||
        cryptoWalletStatus.pwsStatus == null ||
        cryptoWalletStatus.pwsStatus!.name == "") {
      //do nothing
    } else {
      CryptoWalletStatus? status =
          withdrawDepositController.cryptoWalletStatus?.pwsStatus;

      //if status `COMMIT` or `FIRST_COMMIT` operation successful
      if (status?.name == CryptoWalletStatus.COMMIT.name ||
          status?.name == CryptoWalletStatus.FIRST_COMMIT.name) {
        //close modal otp/totp
        AppNavigator.pop();

        //navigate to wallet transaction screen
        AppNavigator.goNamed(
          routeName: RoutesName.walletTransactionScreen,
          queryParameters: {'symbol': widget.symbol},
        );
        return;
      } else if (status?.name ==
              CryptoWalletStatus.AWAITING_USER_VALIDATE.name &&
          !isShownWalletOtpOnce) {
        counterCancellationToken = 0;

        //set to true in order of waiting for success status after correct otp entered
        isShownWalletOtpOnce = true;
        //this section mean otp send and user should `insert code`
        defaultPurchaseController.isWaitingForOtp.value = false;
        return;
      } else if (status?.name == CryptoWalletStatus.FAIL.name) {
        //if request send for 10 time cancel request
        _cancelOtpRequest();

        //this section mean transaction `not success`
        showSnackBar(
          title: 'error'.tr,
          message: 'error_occurred'.tr,
          type: SnackBarType.fail,
        );
        return;
      }
    }

    //this section mean transaction need to send again
    //for statues other that these three
    //AWAITING_USER_VALIDATE - COMMIT - FIRST_COMMIT
    if (counterCancellationToken <= maxNumberOfPoolingRetry) {
      await Future.delayed(const Duration(seconds: 3));
      await _requestWithdrawOtp();
    } else {
      //if request send for MAX_NUMBER_OF_POOLING_RETRY time cancel request
      _cancelOtpRequest();
      showSnackBar(
        title: 'error'.tr,
        message: 'timeout_error'.tr,
        type: SnackBarType.fail,
      );
    }
  }

  //handle cancellation if OTP/TOTP modal close
  void _cancelOtpRequest() {
    //reset flag
    counterCancellationToken = 0;

    switch (widget.purchaseType) {
      case PurchaseType.withdraw:
      case PurchaseType.tomanWithdraw:
        {
          if (!withdrawDepositController.withdrawInfoCancelToken.isCancelled) {
            withdrawDepositController.withdrawInfoCancelToken.cancel();

            //Renew Cancel token
            withdrawDepositController.withdrawInfoCancelToken = CancelToken();
          }
        }
      case PurchaseType.sell:
        {
          if (!tradeController.sellInfoCancelToken.isCancelled) {
            tradeController.sellInfoCancelToken.cancel();

            //Renew Cancel token
            tradeController.sellInfoCancelToken = CancelToken();
          }
        }
      case PurchaseType.buy:
      case PurchaseType.receivedFactor:
        {
          if (!defaultPurchaseController.otpCancelToken.isCancelled) {
            defaultPurchaseController.otpCancelToken.cancel();

            //Renew Cancel token
            defaultPurchaseController.otpCancelToken = CancelToken();
          }
        }
    }
  }

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _waitingForOtp();
    });
  }

  @override
  void dispose() {
    //clear counter if modal dispose
    counterCancellationToken = 0;
    subscription?.cancel();

    _cancelOtpRequest();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 4,
      child: Obx(
        () => defaultPurchaseController.isWaitingForOtp.value
            ? const WaitingForWalletOtpSection()
            : ListView(
                shrinkWrap: true,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    'enter_verification_code'.tr,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SubmitWalletOtpSection(
                    purchaseType: widget.purchaseType,
                    isComeFromWalletTransaction: false,
                    poolingRequest: widget.purchaseType == PurchaseType.withdraw
                        ? () async => await _requestWithdrawOtp()
                        : widget.purchaseType == PurchaseType.sell
                        ? () async => await _requestSellOtp()
                        : null,
                    isPartialPayment:
                        widget.invoicePurchaseController
                            ?.isPartialWalletPayment() ??
                        false,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
      ),
    );
  }
}
