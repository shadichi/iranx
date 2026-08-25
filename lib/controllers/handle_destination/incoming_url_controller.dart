// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:app_links/app_links.dart';
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../models/route/app_link_redirect_helper.dart';
import '../../models/route/deep_link_redirect_helper.dart';
import '../../models/route/notification_redirect_helper.dart';
import '../../models/route/redirect_event.dart';
import '../../res/enum/incoming_link_type.dart';
import '../../res/key/all_controllers_key.dart';
import '../utils/custom_stream_controller.dart';
import 'url_destination_controller.dart';

class IncomingUrlController extends GetxController {
  // Initialize AppLinks
  final appLinks = AppLinks();

  //app link related variables
  UrlDestinationController urlDestinationController = Get.put(
    UrlDestinationController(),
    tag: AllControllersKey.urlDestinationControllerKey,
  );
  final CustomBehaviorSubjectController<RedirectEvent> _redirectStream =
      CustomBehaviorSubjectController<RedirectEvent>();

  StreamSubscription<Uri>? _deepLinkStreamSubscription;

  // Deep Links Patterns
  static const String iranexchangeDeepLinkPattern = 'irx';

  final List<String> deepLinkPatters = [iranexchangeDeepLinkPattern];

  // App Links Patterns
  static final List<String> iranExchangeAppLinksDomains = ['iranexchange.com'];

  //setter value on _redirectStream
  void addValue(RedirectEvent value) => _redirectStream.addValue(value);

  Stream<RedirectEvent> get stream => _redirectStream.stream;

  StreamSubscription<Uri>? get deepLinkStreamSubscription =>
      _deepLinkStreamSubscription;

  @override
  void onInit() {
    super.onInit();
    customLogger.debug(
      'IRANEXCHANGE UNIVERSAL REDIRECTION -> init IncomingUrlController',
    );
    _handleUpComingIntents();
  }

  Future<void> _handleUpComingIntents() async {
    // App/deep links
    if (!kIsWeb) {
      // Cold start
      final initialUri = await appLinks.getInitialLink();

      handleIncomingUri(initialUri);

      _deepLinkStreamSubscription = appLinks.uriLinkStream.listen((Uri? uri) {
        handleIncomingUri(uri);
      }, onError: (e) => e.printError());
    }
  }

  /// Called by deep/app links
  void handleIncomingUri(Uri? uri) {
    if (uri == null) return;

    final IncomingLinkType type =
        deepLinkPatters.any((pattern) => uri.toString().contains(pattern))
        ? IncomingLinkType.deepLink
        : IncomingLinkType.appLink;

    customLogger.debug(
      'IRANEXCHANGE UNIVERSAL REDIRECTION -> Handling incoming URI: $uri with type: $type',
    );

    switch (type) {
      case IncomingLinkType.deepLink:
        //add other query parameters if exist
        break;
      case IncomingLinkType.appLink:
        var appLinkParams = {
          UrlDestinationController.appLinkAddress: uri.pathSegments.join('/'),
        };
        // add appLinkParams to uri former uri query parameters
        uri = uri.replace(
          queryParameters: {...uri.queryParameters, ...appLinkParams},
        );
        break;
      default:
        customLogger.error(
          'IRANEXCHANGE UNIVERSAL REDIRECTION -> Unsupported link type: $type',
        );
    }

    final DeepLinkRedirectHelper? deepLink;

    if (uri.path.toLowerCase().contains('/response-bank-app/')) {
      deepLink = DeepLinkRedirectHelper.fromParamsUri(uri);
    } else if (uri.path.toLowerCase().contains('appredirect')) {
      deepLink = DeepLinkRedirectHelper.fromUri(uri);
    } else {
      //unknown deepLink type
      deepLink = null;
      customLogger.error(
        'IRANEXCHANGE UNIVERSAL REDIRECTION -> unknown deepLink type',
      );
    }

    _redirectStream.addValue(
      RedirectEvent(
        type: type.name,
        uri: uri,
        appLinkHelper: type == IncomingLinkType.appLink
            ? AppLinkRedirectHelper.fromParamsUri(uri)
            : null,
        deepLinkHelper: type == IncomingLinkType.deepLink ? deepLink : null,
      ),
    );
  }

  /// Called by notification clicks
  void handleNotificationClick(Uri uri) {
    customLogger.debug(
      'UNIVERSAL REDIRECTION -> Handling notification click: $uri',
    );
    _redirectStream.addValue(
      RedirectEvent(
        type: IncomingLinkType.notification.name,
        uri: uri,
        notificationHelper: NotificationRedirectHelper.fromParamsUri(uri),
      ),
    );
  }

  @override
  dispose() {
    super.dispose();
    _deepLinkStreamSubscription?.cancel();
    _redirectStream.dispose();
  }

  void clearLastRedirect() {
    _redirectStream.clear();
  }
}
