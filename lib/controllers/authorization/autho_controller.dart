// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:authorization_core/authorization_core.dart' as module_routes;
import 'package:authorization_kyc/authorization_kyc.dart' as kyc;
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../res/enum/status_types.dart';
import '../home/fast_access_controller.dart';
import '../http/http_controller.dart';
import '../routes/app_navigator.dart';
import '/controllers/server_controller.dart';
import '/models/authorization/autho_status.dart';
import '/res/key/all_controllers_key.dart';
import 'authorization_module_initializer.dart';

class AuthOController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  final RxBool _bankCardVerified = false.obs;

  String _apiMessage = '';

  AuthOStatus? _authOStatus;

  final RxBool _authorizationCompleted = false.obs;

  RxBool get authorizationCompleted => _authorizationCompleted;

  RxBool get bankCardVerified => _bankCardVerified;

  String get apiMessage => _apiMessage;

  AuthOStatus? get authOStatus => _authOStatus;

  void resetAuthOStatus() => _authOStatus = null;

  // Request autho status base on needRefresh flag
  // If you need to fresh data use needRefresh = true
  Future<bool> getAuthOStatusRelatedVars({
    bool needRefresh = false,
    bool needToCheckForCompleteAuthO = false,
  }) async {
    bool result = true;

    if (_authOStatus == null || needRefresh) {
      bool value = await _fetchAuthOStatus();
      result = value;
    }

    // only check is authorization completed when needed
    if (needToCheckForCompleteAuthO) {
      // Init authorization module
      await AuthorizationModuleInitializer.initialize();

      // Check is autho completed or not
      _authorizationCompleted.value =
          await kyc.AuthOController().isAuthorizationCompleted;

      updateFastAccessListWithCheckAuthorization();
    }

    return result;
  }

  void updateFastAccessListWithCheckAuthorization() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<FastAccessController>(
        tag: AllControllersKey.fastAccessControllerKey,
      )) {
        FastAccessController fastAccessController = Get.find(
          tag: AllControllersKey.fastAccessControllerKey,
        );
        fastAccessController.updateFastAccessList();
      }
    });
  }

  Future<bool> _fetchAuthOStatus() async {
    bool result = false;

    String url =
        '${serverController.server.serverAddress}authentication-status?client_type=web';

    await ApiService.instance.request(
      url: url,
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      onSuccess: (response) {
        _authOStatus = AuthOStatus.fromJson(response.data['data']);

        checkBankCardVerified(response.data['data']);

        // Update HomBody header section
        update();
        result = true;
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
    );

    return result;
  }

  void checkBankCardVerified(Map<String, dynamic>? responseAuthOStatus) {
    List? docs = responseAuthOStatus?['doc'];
    _bankCardVerified.value =
        docs?.firstWhereOrNull(
          (item) => item['type'] == 'bank_card_image',
        )?['status'] ==
        StatusFlags.verify.name;
  }

  void navigateToAuthorizationScreen({
    String? source,
    kyc.AuthorizationSteps? step,
  }) {
    // init authorization module with needed dependencies is handled inside the [createAuthorizationRoute]
    // step is optional and used for redirecting from specific authorization step in order details
    AppNavigator.goNamed(
      routeName: module_routes.RoutesName.authorizationScreen,
      extra: {'step': step, 'source': source},
    );
  }
}
