// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../res/enum/payment_type.dart';
import '../http/http_controller.dart';
import '../utils/web_url_launcher_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/server_controller.dart';
import '/../models/purchase/factor.dart';
import '/../models/received_factor.dart';
import '/../models/wallet/approve_otp.dart';
import '/../models/wallet/wallet_otp.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/purchase_type.dart';
import '/../res/key/all_controllers_key.dart';
import 'invoice_purchase_controller.dart';

class DefaultPurchaseController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  final WebUrlLauncherController _webUrlLauncherController =
      WebUrlLauncherController();

  //webview related
  bool _isWebviewOpen = false;

  String _payUrl = '';

  String? _partialPaymentPollingFactorId;

  Factor? _factor;

  String _apiMessage = '';

  final RxInt _finalPrice = 0.obs;

  WalletOtp? _walletOtp;

  final RxBool _isWaitingForOtp = true.obs;

  bool _isWaitingOtpSucceed = false;

  bool _isOtpActive = false;

  PaymentType paymentType = PaymentType.gateway;

  PurchaseType purchaseType = PurchaseType.buy;

  String? receivedFactorId;

  ReceivedFactor? receivedFactor;

  CancelToken otpCancelToken = CancelToken();

  bool get isWebViewOpen => _isWebviewOpen;

  String get payUrl => _payUrl;

  String? get partialPaymentPollingFactorId => _partialPaymentPollingFactorId;

  Factor? get factor => _factor;

  String get apiMessage => _apiMessage;

  RxInt get finalPrice => _finalPrice;

  RxBool get isWaitingForOtp => _isWaitingForOtp;

  bool get isWaitingOtpSucceed => _isWaitingOtpSucceed;

  bool get isOtpActive => _isOtpActive;

  WalletOtp? get walletOtp => _walletOtp;

  void setFinalPrice(int value) => _finalPrice.value = value;

  void resetReceivedFactorRelatedVars() {
    receivedFactorId = null;
    receivedFactor = null;
  }

  void resetFactorRelatedVars() {
    _payUrl = '';
    _partialPaymentPollingFactorId = null;
  }

  Future<bool> payManualFactor(String payManualFactorId) async {
    final Completer<bool> result = Completer();

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}factors/manual/$payManualFactorId/pay',
      data: {
        'id': 'manual/$payManualFactorId',
        'gateway': WalletController.walletSlug,
        'card_number': null,
        'pre_invoice_requested': false,
        'client_type_payment': 'app',
      },
      onSuccess: (response) {
        String url = DynamicConverter.toStringValue(response.data['data']);
        //fill received id
        receivedFactorId = Uri.parse(url).queryParameters["id"];

        result.complete(true);
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
    );

    return result.future;
  }

  Future<void> gatewayPaymentProcess({
    bool useRedirectUrl = false,
    String? directUrl,
  }) async {
    String? targetUrl =
        directUrl ?? (!useRedirectUrl ? payUrl : walletOtp?.gatewayUrl);
    if (targetUrl == null) return;

    _isWebviewOpen = true;
    _webUrlLauncherController.launchWebUrl(
      url: targetUrl,
      isPaymentMode: true,
      purchaseSources: null,
      needOpenInTheSameTab: true,
      actionOnCloseWebView: () {
        _isWebviewOpen = false;
      },
    );
  }

  Future<bool> getFactorDetails({required String factorId}) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}factors/$factorId',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _factor = Factor.fromJson(response.data['data']);
        _finalPrice.value = response.data['data']['total'];
        result.complete(true);
      },
    );
    return result.future;
  }

  Future<bool> payFactor({bool? withdrawFromWallet}) async {
    final Completer<bool> result = Completer();

    if (_factor == null) {
      result.complete(false);
      return result.future;
    }
    //freshen factor related vars
    resetFactorRelatedVars();

    InvoicePurchaseController invoicePurchaseController = Get.find(
      tag: AllControllersKey.invoicePurchaseControllerKey,
    );

    final body = {
      'id': _factor!.id,
      'gateway': invoicePurchaseController.getSelectedGatewaySlug(),
      'discount_code': invoicePurchaseController.isDiscountCodeApplied.value
          ? invoicePurchaseController.discountCode.value
          : '',
      'card_number':
          invoicePurchaseController.bankController.selectedBankCard?.cardNumber,
      'pre_invoice_requested':
          invoicePurchaseController.isFactorRequested.value,
      'withdraw_from_wallet': ?withdrawFromWallet,
      'client_type_payment': 'app',
    };

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}factors/${_factor?.id}/pay',
      data: HttpController().setBody(body: body),
      onSuccess: (response) {
        // if the payment is partial-> get wallet_url
        //otherwise get data as the url
        _payUrl = withdrawFromWallet != null && withdrawFromWallet
            ? response.data['data']['wallet_url']
            : response.data['data'];

        if (withdrawFromWallet != null && withdrawFromWallet) {
          _partialPaymentPollingFactorId =
              Uri.tryParse(
                response.data['data']['wallet_url'],
              )?.queryParameters['id'] ??
              '';
        }

        result.complete(true);
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
    );
    return result.future;
  }

  Future<bool> waitingForWalletOtp() async {
    bool success = false;
    _isWaitingForOtp.value = true;
    _isWaitingOtpSucceed = false;

    String factorId = '';
    if (purchaseType == PurchaseType.receivedFactor) {
      factorId = receivedFactorId ?? '';
    } else {
      factorId = _partialPaymentPollingFactorId ?? _factor?.id ?? '';
    }

    await ApiService.instance.request(
      method: HttpMethod.get,
      cancelToken: otpCancelToken,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}redirect/$factorId',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onSuccess: (response) async {
        String? urlFromResponse = response.data?['url'];

        //example of response url
        //https://main-panel.iranicard.plzdev.ir/payment
        //status=waitingForOtp OR success
        //tracking_id=tjk6uVIUEfDkfuCIcE85dP6giN8W1XZttoIQDoPb6ZI%3D
        //from_wallet_address=IRC-6731eb7ff299037e9b0df23a

        if (urlFromResponse != null) {
          Uri uri = Uri.parse(urlFromResponse);
          success = true;

          if (uri.pathSegments.contains('refer-to-gateway')) {
            //this is for partial payment without otp
            paymentType = PaymentType.partial;

            //TODO check this for when otp is active
            _isOtpActive = false;

            if (_isOtpActive) {
              // do nothing
              _isWaitingForOtp.value = false;
            } else {
              _isWaitingForOtp.value = true;
              gatewayPaymentProcess(directUrl: urlFromResponse);
            }
          } else {
            //this is for pay all with walletBalance
            paymentType = PaymentType.wallet;

            Map<String, String> queryParams = uri.queryParameters;
            _walletOtp = WalletOtp.fromJson(queryParams);
            //mean: the first time api call and otp send to user
            if (_walletOtp?.status == 'success') {
              _isOtpActive = false;
              _isWaitingForOtp.value = true;
              _isWaitingOtpSucceed = true;
            } else {
              //this is for pay all with gateway
              _isOtpActive = true;
              _isWaitingForOtp.value = false;
            }
          }
        }
      },
    );
    return success;
  }

  Future<bool> sendOtpApproveTransaction(ApproveOtp bodyData) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      data: HttpController().setBody(body: bodyData.toJson()),
      url:
          '${serverController.server.walletOtpServerAddress}approve-transaction',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) async {
        result.complete(true);
      },
    );
    return result.future;
  }

  Future<bool> resendWalletOtpCode(String trackingId) async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      data: HttpController().setBody(body: {"tracking_id": trackingId}),
      url:
          '${serverController.server.walletOtpServerAddress}approve-transaction/otp-resend',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        result = true;
      },
    );

    return result;
  }
}
