// import 'dart:io';

// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../handle_destination/incoming_url_controller.dart';
// import '/../models/route/routes_name.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import '../../models/notification_message.dart';
// import '../../res/enum/notification_type.dart';
// import '../../res/key/all_controllers_key.dart';
// import '../../res/key/all_storages_key.dart';
// import '../../res/key/all_secure_key.dart';
// import '../../widgets/common/custom_in_app_notification.dart';
// import '../../widgets/common/overlay_animation_manager.dart';
// import '../http/request_retry_controller.dart';
// import '../routes/route_helper.dart';

// // Conditional imports
// import 'web_app_notification_click_controller.dart'
//     if (dart.library.io) 'notification_click_controller.dart';

// String fcmTokenKey = '';

// class FirebaseMessagingController {
//   final RequestRetryController _requestRetryController =
//       RequestRetryController();

//   FirebaseMessaging messaging = FirebaseMessaging.instance;

//   Future<void> init() async {
//     //change initial retry request time
//     _requestRetryController.initialDelay = Duration(seconds: 4);

//     AuthorizationStatus authorizationStatus = await _requestForPermission();

//     if (authorizationStatus == AuthorizationStatus.authorized) {
//       debugPrint('User granted permission');
//       //try to get FCM message
//       getFCMToken();
//     } else {
//       debugPrint('User denied permission');
//     }
//   }

//   //Request for get notification in client application
//   Future<AuthorizationStatus> _requestForPermission() async {
//     NotificationSettings settings = await messaging.requestPermission(
//       // alert: true,
//       // announcement: true,
//       // badge: true,
//       // criticalAlert: true,
//       // provisional: true, //Sets whether provisional permissions are granted.
//       // sound: true,
//     );

//     return settings.authorizationStatus;
//   }

//   //Get FCM Token for web notification
//   Future<void> getFCMToken() async {
//     String? token;

//     _requestRetryController.retry(() async {
//       try {
//         if (!kIsWeb) {
//           if (Platform.isIOS) {
//             // For apple platforms, ensure the APNS token is available before making any FCM plugin API calls
//             final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
//             debugPrint("Received APNS token -> $apnsToken");

//             // If APNS token is not available, throw an exception to trigger a retry
//             if (apnsToken == null) {
//               debugPrint('APNS token is not fetched. Retrying...');
//               throw Exception('APNS token not fetched');
//             }
//           }
//         }

//         token = await messaging.getToken(
//           vapidKey: AllSecureKey.WEB_PUSH_NOTIFICATION_VAPID_KEY,
//         );

//         debugPrint('FCM Token: $token');
//         fcmTokenKey = token!;
//         _persistFcmTokenToSharedPref();
//       } catch (exception, stackTrace) {
//         debugPrint('Error getting FCM token: $exception');
//         debugPrint('Stack trace: $stackTrace');
//         rethrow; // Rethrow the exception to allow the retry mechanism to handle it
//       }
//     });

//     // Any time the token refreshes,
//     FirebaseMessaging.instance.onTokenRefresh
//         .listen((token) {
//           debugPrint('Refreshed FCM Token: $token');
//           fcmTokenKey = token;
//           _persistFcmTokenToSharedPref();
//         })
//         .onError((error) => debugPrint('Error refreshing FCM token: $error'));
//   }

//   //persist FCM token to shared pref
//   Future<void> _persistFcmTokenToSharedPref() async {
//     final preferences = await SharedPreferences.getInstance();
//     await preferences.setString(AllStoragesKey.fcmTokenKey, fcmTokenKey);
//   }

//   //get stored fcm token from shared pref
//   Future<String?> getStoredFcmTokenFromSharedPref() async {
//     final preferences = await SharedPreferences.getInstance();
//     if (preferences.containsKey(AllStoragesKey.fcmTokenKey)) {
//       return preferences.getString(AllStoragesKey.fcmTokenKey);
//     }
//     return null;
//   }

//   //Handle In_App notification for all platforms for foreground notification
//   void handleForegroundNotification() {
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       //handle on received notification in foreground

//       NotificationType type = getNotificationTypeFromString(
//         message.data['notification-type'],
//       );

//       //check if need click action
//       String? clickAction = message.data['click-action'];

//       if (RouteHelper.globalNavigatorKey.currentState!.mounted) {
//         //show notification
//         OverlayAnimationManager(
//           displayDuration: clickAction != null
//               ? Duration(seconds: 8)
//               : Duration(seconds: 6),
//           builder: (hide) => CustomInAppNotification(
//             messageText: message.notification?.body ?? "",
//             type: type,
//             clickAction: clickAction == null
//                 ? null
//                 : () {
//                     //handle foreground notification interaction
//                     _clickNotification(
//                       notification: NotificationMessage(
//                         title: message.notification?.title ?? '',
//                         body: message.notification?.body ?? '',
//                         data: message.data,
//                       ),
//                     );
//                     //hide the notification
//                     hide();
//                   },
//           ),
//         ).show();
//       }
//     });
//   }

//   //Handle background notification interaction
//   void handleBackgroundNotificationInteraction() {
//     NotificationClickController().setupNotificationListener((
//       NotificationMessage notification,
//     ) {
//       _clickNotification(notification: notification);
//     });
//   }

//   //handle notification click for all platforms
//   void _clickNotification({required NotificationMessage notification}) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       IncomingUrlController incomingUrlController = Get.find(
//         tag: AllControllersKey.incomingUrlControllerKey,
//       );
//       Uri uri = Uri.parse(
//         notification.data?['click-action'] ?? '/${RoutesName.homeScreen}',
//       );
//       // TODO: PASHM
//       // urlDestinationController.handleDestination(uri, isNotification: true);
//       incomingUrlController.handleIncomingUri(uri);
//     });
//   }
// }
