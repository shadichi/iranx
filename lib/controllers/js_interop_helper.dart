// Dart imports:
import 'dart:js_interop';

//-----------js interop for notification web view-----------
@JS()
@staticInterop
class JsNotification {}

extension JsNotificationExt on JsNotification {
  external JSString get title;
  external JSString get body;
  external JSString get type;
  external JSAny? get data;
}

@JS()
@staticInterop
class JsNotificationData {}

extension JsNotificationDataExt on JsNotificationData {
  @JS('click-action')
  external JSString get clickAction;
  @JS('notification-type')
  external JSString get notificationType;
}

Map<String, dynamic> convertNotificationFromJs(JSAny jsAny) {
  final jsObject = jsAny as JsNotification;

  JsNotificationData? jsData;
  if (jsObject.data != null) {
    jsData = jsObject.data as JsNotificationData;
  }

  return {
    'title': jsObject.title.toDart,
    'body': jsObject.body.toDart,
    'type': jsObject.type.toDart,
    'data': jsData != null
        ? {
            'click-action': jsData.clickAction.toDart,
            'notification-type': jsData.notificationType.toDart,
          }
        : null,
  };
}
