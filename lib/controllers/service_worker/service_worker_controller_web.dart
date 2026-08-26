// Web implementation of ServiceWorkerController.

// Dart imports:
import 'dart:async';
import 'dart:js_interop';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// Package imports:
import 'package:get/get.dart';
import 'package:web/web.dart' as web;

import '../../global_configs.dart';
import '../../models/service_worker_config_modal.dart';
import '../utils/service_worker_js_interop.dart';

// Project imports:

///  Listens for PWA service worker update messages and shows mobile bottom sheet
///  or desktop top-corner popup (LTR: top-right, RTL: top-left).
class ServiceWorkerController {
  ServiceWorkerController._();
  static final ServiceWorkerController _instance = ServiceWorkerController._();
  factory ServiceWorkerController() => _instance;

  bool _listening = false;
  bool _isPromptVisible = false;
  bool _isReloadingForUpdate = false;
  bool _hasShownUpdateThisSession = false;
  Timer? _periodicUpdateCheckTimer;

  // Desktop popup state

  void startListening() {
  if (!kIsWeb || _listening) return;

  _listening = true;

  print('🟢 SW: startListening');

  checkForServiceWorkerUpdate();

  print('🟢 SW: checkForServiceWorkerUpdate called');

  _periodicUpdateCheckTimer?.cancel();
  _periodicUpdateCheckTimer = Timer.periodic(
    const Duration(seconds: 5),
    (_) {
      print('🟡 SW: periodic check');
      checkForServiceWorkerUpdate();
      _pollUpdateFlag();
    },
  );

  web.window.onMessage.listen((web.MessageEvent event) {
    print('🔵 SW: MESSAGE RECEIVED');
    print('🔵 SW: data = ${event.data}');

    final Object? data = event.data;

    if (data == null) {
      print('🔴 SW: message data is null');
      return;
    }

    if (isServiceWorkerControllerChangedMessage(data)) {
      print('🟣 SW: CONTROLLER CHANGED');

      if (_isReloadingForUpdate) {
        print('🟣 SW: reloading after controller change');
        _reloadWithCacheBusting();
      }

      return;
    }

    if (!isNewVersionAvailableMessage(data)) {
      print('⚪ SW: unknown message');
      return;
    }

    print('🚨 SW: NEW VERSION AVAILABLE');

    _showUpdateModal();
  });
}

  void _pollUpdateFlag() {
    try {
      if (isUpdateAvailable() && !_hasShownUpdateThisSession && !_isReloadingForUpdate) {
        print('🟡 SW: poll detected update available');
        _showUpdateModal();
      }
    } catch (_) {}
  }

  void _showUpdateModal() {
    if (_isPromptVisible || _hasShownUpdateThisSession) return;
    _hasShownUpdateThisSession = true;
    _isPromptVisible = true;

    print('🚨 SW: showing update modal');

    Get.bottomSheet(
      ServiceWorkerConfigModal(
        onReload: reloadWebApp,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: false,
    ).whenComplete(() {
      print('🟠 SW: bottom sheet closed');
      _isPromptVisible = false;
    });
  }

  Future<void> reloadWebApp() async {
    customLogger.info('WebApp reload by user');

    _isReloadingForUpdate = true;
    try {
      // Force an immediate update check before trying to activate.
      checkForServiceWorkerUpdate();
      activateWaitingServiceWorker();
    } catch (e) {
      customLogger.error('Failed to activate waiting service worker: $e');
    }

    // Fallback in case controller change does not fire promptly.
    Future.delayed(const Duration(seconds: 4), () {
      if (_isReloadingForUpdate) {
        customLogger.warning(
          'Service worker did not take control in time. '
          'Clearing service workers/caches and reloading.',
        );
        _isReloadingForUpdate = false;
        try {
          clearServiceWorkersAndCachesThenReload();//unregister all service workers->delete all cache storage->stamp localstorage with fresh version.json
        } catch (e) {
          customLogger.error(
            'Failed to clear service workers/caches before reload: $e',
          );
          _reloadWithCacheBusting();
        }
      }
    });
  }

  Future<void> _reloadWithCacheBusting() async {
    _isReloadingForUpdate = false;
    try {
      // Record the deployed version before navigating away so the next load
      // does not immediately re-prompt.
      await stampLatestDeployedVersion().toDart;
    } catch (_) {
      // Stamping is best-effort; still reload.
    }
    final baseHref = web.document.querySelector('base')?.getAttribute('href') ?? '/';
    web.window.location.assign('$baseHref?v=${DateTime.now().millisecondsSinceEpoch}');
  }
}
