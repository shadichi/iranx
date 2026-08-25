// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../global_configs.dart';
import '../../res/common/pagination_helpers.dart';
import '../../res/enum/sessions/sort_type.dart';
import '../../res/key/all_controllers_key.dart';
import '../http/http_controller.dart';
import '../server_controller.dart';
import '/../models/session.dart';

class SessionController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  String _apiMessage = '';

  static const _pageSize = defaultPaginationPageSize;

  late final PagingController<int, Session> activeSessionsPagingController =
      createIntPagingController(
        pageSize: _pageSize,
        fetchPage: _getActiveSessions,
      );

  late final PagingController<int, Session> loginHistoryPagingController =
      createIntPagingController(
        pageSize: _pageSize,
        fetchPage: _getLoginHistory,
      );

  final RxBool _isTerminateLoading = false.obs;

  String get apiMessage => _apiMessage;

  RxBool get isTerminateLoading => _isTerminateLoading;

  Future<List<Session>> _getActiveSessions(int pageKey, _) {
    return _fetchSessionsPage(pageKey: pageKey, endpoint: 'user/sessions');
  }

  Future<List<Session>> _getLoginHistory(int pageKey, _) {
    return _fetchSessionsPage(pageKey: pageKey, endpoint: 'user/login-history');
  }

  Future<List<Session>> _fetchSessionsPage({
    required int pageKey,
    required String endpoint,
    SortType sortType = SortType.desc,
  }) async {
    final completer = Completer<List<Session>>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: Uri.parse(serverController.server.serverAddressCas)
          .resolve(endpoint)
          .replace(
            queryParameters: {
              'sort': sortType.name,
              'page': pageKey.toString(),
              'per_page': _pageSize.toString(),
            },
          )
          .toString(),
      headers: HttpController().getHeader(needAuth: false, needCasToken: true),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onSuccess: (response) {
        final sessions = <Session>[];
        for (var session in response.data['data']) {
          sessions.add(Session.fromJson(session));
        }
        completer.complete(sessions);
      },
    );

    return completer.future;
  }

  Future<bool> terminateSession({required String sessionId}) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.delete,
      headers: HttpController().getHeader(needAuth: false, needCasToken: true),
      url: Uri.parse(
        '${serverController.server.serverAddressCas}user/terminate-session/$sessionId',
      ).toString(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        result.complete(true);
      },
    );

    return result.future;
  }

  @override
  void onClose() {
    activeSessionsPagingController.dispose();
    loginHistoryPagingController.dispose();
    super.onClose();
  }
}
