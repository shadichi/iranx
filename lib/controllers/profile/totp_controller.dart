// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../global_configs.dart';
import '../http/http_controller.dart';
import '../server_controller.dart';
import '../utils/status_controller.dart';
import '/../models/status.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/status_types.dart';
import '/../res/key/all_controllers_key.dart';

class TotpController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  final Map<String, String> _publicParams = {'country_code': 'IR'};

  String? _secretAddress;

  String _apiMessage = nullString;

  final Rxn<Status?> _totpStatus = Rxn<Status?>(null);

  String get apiMessage => _apiMessage;

  Rxn<Status?> get totpStatus => _totpStatus;

  String? get secretAddress => _secretAddress;

  void resetAllVariables() {
    _secretAddress = null;
    _totpStatus.value = null;
    _apiMessage = nullString;
  }

  // Check for totp activation
  Future<bool> isTotpActive() async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: '${serverController.server.serverAddressCas}user/info',
      headers: HttpController().getHeader(needAuth: false, needCasToken: true),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        bool totpActive = DynamicConverter.toBoolValue(
          response.data['data']['totp_activate'],
        );

        totpStatus.value = StatusController().statusFinder(
          totpActive ? StatusFlags.active.name : StatusFlags.inactive.name,
        );

        result = true;
      },
    );

    return result;
  }

  // Generate otp for activate TOTP flow (Step 1)
  Future<bool> generateOtp({required String phoneNumber}) async {
    bool result = false;

    String payload = HttpController().setBody(
      body: {
        ..._publicParams,
        'client': 'Iranexchange',
        'phone_number': phoneNumber,
      },
    );

    await ApiService.instance.request(
      data: payload,
      method: HttpMethod.post,
      url: '${serverController.server.serverAddressCas}totp/send-otp',
      headers: HttpController().getHeader(),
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

  // Generate secret Address for TOTP flow (Step 2)
  Future<bool> generateSetup({
    required String otp,
    required String phoneNumber,
  }) async {
    bool result = false;

    String payload = HttpController().setBody(
      body: {..._publicParams, 'otp': otp, 'phone_number': phoneNumber},
    );

    await ApiService.instance.request(
      data: payload,
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddressCas}totp/generate-setup',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _secretAddress = DynamicConverter.toStringValue(
          response.data['data']['qr_code_url'],
        );
        result = true;
      },
    );

    return result;
  }

  // Activate or deactivate totp
  Future<bool> activateOrDeactivateTotp({
    required String totp,
    required bool activate,
    required String phoneNumber,
  }) async {
    bool result = false;

    var payload = HttpController().setBody(
      body: {
        ..._publicParams,
        'totp_code': totp.toEnglishDigit(),
        'phone_number': phoneNumber,
      },
    );

    await ApiService.instance.request(
      data: payload,
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddressCas}totp/${activate ? 'activate' : 'deactivate'}',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _apiMessage = DynamicConverter.toStringValue(response.data['message']);
        result = true;
      },
    );

    return result;
  }
}
