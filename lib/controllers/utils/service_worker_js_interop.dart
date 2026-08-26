// Dart imports:
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;

/// Calls the JS function that registers service worker update checks.
/// Must be called on web after the app has loaded.
@JS('checkForServiceWorkerUpdate')
external void checkForServiceWorkerUpdate(); ////یک تابع JavaScript با این اسم وجود دارد؛ از Dart اجازه بده آن را صدا بزنم.

/// Requests activation of waiting SW by posting `skipWaiting`.
@JS('activateWaitingServiceWorker')
external void activateWaitingServiceWorker();

/// Returns true if the JS side has detected a newer deployed version.
@JS('isUpdateAvailable')
external bool isUpdateAvailable();

/// Clears SW registrations + browser caches, then reloads with cache-busting.
@JS('clearServiceWorkersAndCachesThenReload')
external void clearServiceWorkersAndCachesThenReload();

/// Fetches version.json and records it as the version now running, so the
/// next load does not re-prompt. Returns a JS promise that resolves once
/// stamped.
@JS('stampLatestDeployedVersion')
external JSPromise<JSAny?> stampLatestDeployedVersion();

String? _messageType(Object? data) {
  //این برای خواندن پیام‌هایی است که از JavaScript به Flutter می‌آیند.
  if (!kIsWeb || data == null) return null;
  try {
    final obj = data as JSObject;
    final typeAny = obj['type'];
    if (typeAny == null) return null;
    return (typeAny as JSString).toDart;
  } catch (_) {
    return null;
  }
}

/// Returns true if [data] is a JS object with type === 'NEW_VERSION_AVAILABLE'.
bool isNewVersionAvailableMessage(Object? data) {
  return _messageType(data) == 'NEW_VERSION_AVAILABLE';
}

/// Returns true if SW has been activated and controller is changed.
bool isServiceWorkerControllerChangedMessage(Object? data) {
  return _messageType(data) == 'SW_CONTROLLER_CHANGED';
}
