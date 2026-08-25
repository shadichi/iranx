// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../models/payment.dart';
import '../../res/common/pagination_helpers.dart';
import '../../res/crypto_module.dart';
import '../authentication/auth_controller.dart';
import '../http/http_controller.dart';
import '../http/request_retry_controller.dart';
import '../server_controller.dart';
import '/../global_configs.dart';
import '/../models/identity_info.dart';
import '/../res/key/all_controllers_key.dart';

class ProfileController extends GetxController {
  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  static const _pageSize = defaultPaginationPageSize;

  late final PagingController<int, Payment> paymentsPagingController =
      createIntPagingController(pageSize: _pageSize, fetchPage: _getPayments);

  IdentityInfo? _identityInfo;

  final RxString _imageUrl = nullString.obs;

  //all getter

  IdentityInfo? get identityInfo => _identityInfo;

  RxString get imageUrl => _imageUrl;

  @override
  void onClose() {
    paymentsPagingController.dispose();
    super.onClose();
  }

  void resetIdentityInfo() => _identityInfo = null;

  Future<bool> getProfileIdentityInfo({bool needRefresh = false}) async {
    final result = Completer<bool>();
    if (needRefresh || _identityInfo == null) {
      RequestRetryController requestRetryController = RequestRetryController()
        ..initialDelay = const Duration(milliseconds: 400);

      await requestRetryController.retry(() async {
        await ApiService.instance.request(
          method: HttpMethod.get,
          headers: HttpController().getHeader(),
          url:
              '${serverController.server.serverAddress}verification-doc/identity-info',
          onCatchDioException: (error) {
            result.complete(false);
          },
          onCatchException: (error) {
            result.complete(false);
          },
          onSuccess: (response) {
            _identityInfo = IdentityInfo.fromJson(response.data['data']);
            _imageUrl.value = _identityInfo!.profileImageUrl ?? nullString;
            update();
            result.complete(true);
          },
        );
      });
    } else {
      result.complete(true);
    }
    return result.future;
  }

  Future<List<Payment>> _getPayments(int pageKey, _) async {
    final completer = Completer<List<Payment>>();
    String url =
        '${serverController.server.serverAddress}bills?page=$pageKey&module=${CryptoModule.crypto.slug}';

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: url,
      onSuccess: (response) {
        final payments = <Payment>[];
        if (response.data['data'] is List) {
          for (var payment in response.data['data']) {
            payments.add(Payment.fromJson(payment));
          }
        } else {
          final data = response.data['data'] as Map;
          for (var value in data.values) {
            payments.add(Payment.fromJson(value));
          }
        }
        completer.complete(payments);
      },
      onCatchDioException: (error) {
        completer.completeError(error);
      },
      onCatchException: (error) {
        completer.completeError(error);
      },
    );

    return completer.future;
  }
}
