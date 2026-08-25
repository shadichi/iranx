// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../models/strapi/app_warning/warning.dart';
import '../../models/strapi/strapi_request_input.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/custom_modal_bottom_sheet.dart';
import '../../widgets/route_warning_modal.dart';
import '../http/http_controller.dart';
import '../iran_exchange_config_manager.dart';
import '../routes/app_navigator.dart';
import '../server_controller.dart';

class WarningController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  // All variables
  Warning? _warning;

  bool isWarningModalOpen = false;

  bool isSchedulingWarning = false;

  String? lastDisplayedWarningRoute;

  List<WarningItem> warningsItem = [];

  // All getter
  Warning? get warning => _warning;

  bool get isWarningLoading => _warning == null;

  String get currentUrl => AppNavigator.getCurrentUrl();

  GoRouter? get _router => IranExchangeConfigManager.config.routerConfig.router;

  BuildContext? get _currentContext =>
      _router?.routerDelegate.navigatorKey.currentContext;

  @override
  void onInit() {
    super.onInit();
    _router?.routeInformationProvider.addListener(_onRouteChanged);
  }

  @override
  void onClose() {
    _router?.routerDelegate.removeListener(_onRouteChanged);
  }

  void resetWarningState({
    bool needClearRoute = false,
    bool needClearOpenModal = false,
  }) {
    warningsItem.clear();

    // If need clear open modal, clear the open modal state
    if (needClearOpenModal) isWarningModalOpen = false;

    // If need clear route, clear the last displayed warning route
    if (needClearRoute) lastDisplayedWarningRoute = null;
  }

  void _onRouteChanged() => showRouteWarningIfNeeded();

  // Check if the current url matches the display on route
  bool _matchesRoute(String currentUrl, String displayOnRoute) {
    String normalizedCurrent = _normalizeRoute(currentUrl);
    String normalizedDisplay = _normalizeRoute(displayOnRoute);

    // If the display on route is empty, return false
    if (normalizedDisplay.isEmpty) return false;

    // If the current url matches the display on route, return true
    return normalizedCurrent == normalizedDisplay;
  }

  // Normalize route to remove leading and trailing slashes
  String _normalizeRoute(String route) {
    String path = Uri.tryParse(route)?.path ?? route;
    return path.replaceAll(RegExp(r'^/+|/+$'), '');
  }

  // Check if warnings are active and match the desired route
  List<WarningItem> getActiveWarningsForRoute(String currentUrl) {
    Warning? data = _warning;

    // If the data is null or the data is not active, return an empty list
    if (data == null || !data.isActive) return [];

    return data.warnings
        .where(
          (warning) =>
              warning.isActive &&
              _matchesRoute(currentUrl, warning.displayOnRoute),
        )
        .toList();
  }

  // Get warning data from strapi
  Future<bool> getWarningData({StrapiRequestInput? inputs}) async {
    bool result = false;

    // Default request inputs for app warnings
    StrapiRequestInput requestInputs =
        inputs ??
        StrapiRequestInput(
          filters: {},
          deepPopulate: {
            'warnings': {
              'on': {
                'warning.warning': {
                  'populate': {'callToAction': '*'},
                },
              },
            },
          },
        );

    Uri url = Uri.parse(serverController.server.strapiServerAddress)
        .resolve('app-warning')
        .replace(queryParameters: requestInputs.toQueryParams());

    await ApiService.instance.request(
      url: url.toString(),
      method: HttpMethod.get,
      headers: HttpController().getHeader(needAuth: false),
      onCatchDioException: (error) {
        result = false;
      },
      onCatchException: (error) {
        result = false;
      },
      onSuccess: (response) {
        _warning = Warning.fromJson(response.data['data']);
        result = true;
      },
    );

    return result;
  }

  void showRouteWarningIfNeeded() {
    // If the warning is loading or the warning modal is already open or scheduling warning, return without doing anything
    if (isWarningLoading || isWarningModalOpen) {
      return;
    }

    List<WarningItem> warnings = getActiveWarningsForRoute(currentUrl);

    // If there are no warnings, clear the pending warnings and last displayed warning route
    if (warnings.isEmpty) {
      resetWarningState(needClearRoute: true);
      return;
    }

    // Do not show modal if the current url is the same as the last displayed warning route
    if (currentUrl == lastDisplayedWarningRoute) return;

    // Do not show modal if the current context is null
    if (_currentContext == null) return;

    // If the current context is mounted, show the next warning modal
    if (_currentContext?.mounted ?? false) {
      warningsItem = List.from(warnings);
      lastDisplayedWarningRoute = currentUrl;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showNextWarningModal();
      });
    }
  }

  void _showNextWarningModal() {
    if (_currentContext == null) {
      resetWarningState(needClearOpenModal: true);
      return;
    }

    if (_currentContext?.mounted ?? false) {
      if (warningsItem.isEmpty || currentUrl != lastDisplayedWarningRoute) {
        resetWarningState(needClearRoute: true);
        return;
      }

      WarningItem warning = warningsItem.removeAt(0);

      // Set the open modal state to true
      isWarningModalOpen = true;

      CustomModalBottomSheet(
        enableDrag: false,
        isDismissible: false,
        bottomSafeArea: true,
        bottomSheetModal: RouteWarningModal(warning: warning),
        actionOnCloseModal: (_) {
          isWarningModalOpen = false;
          if (warningsItem.isEmpty) return;

          if (_currentContext?.mounted ?? false) {
            // Show the next warning modal after the current modal is closed
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showNextWarningModal();
            });
          }
        },
      ).openBottomSheet(context: _currentContext!);
    }
  }
}
