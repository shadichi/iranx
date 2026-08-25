// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';

// import '../../models/notification_message.dart';

// @pragma('vm:entry-point') // Ensures the function is preserved
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   debugPrint("Handling background message: ${message.messageId}");
// }

// class NotificationClickController {
//   void setupNotificationListener(
//     Function(NotificationMessage notification) clickNotification,
//   ) {
//     _getUpComingBackGroundNotificationForPlatform(
//       clickNotification: clickNotification,
//     );
//     _getUpComingTerminatedNotificationForPlatform(
//       clickNotification: clickNotification,
//     );
//     _handleBackgroundNotificationForAndroid();
//   }

//   //when application opened from terminated state
//   void _getUpComingBackGroundNotificationForPlatform({
//     required Function(NotificationMessage notification) clickNotification,
//   }) {
//     FirebaseMessaging.instance
//         .getInitialMessage()
//         .then((RemoteMessage? initialMessage) {
//       if (initialMessage != null) {
//         clickNotification(
//           NotificationMessage(
//             title: initialMessage.notification?.title ?? '',
//             body: initialMessage.notification?.body ?? '',
//             data: initialMessage.data,
//           ),
//         );

//         debugPrint(
//           'This is terminated notification ${initialMessage.notification?.title ?? ''}',
//         );
//       }
//     });
//   }

//   //Terminated when application opened from background state
//   void _getUpComingTerminatedNotificationForPlatform(
//       {required Function(NotificationMessage notification) clickNotification}) {
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       clickNotification(
//         NotificationMessage(
//           title: message.notification?.title ?? '',
//           body: message.notification?.body ?? '',
//           data: message.data,
//         ),
//       );

//       debugPrint(
//         'This is background notification ${message.notification?.title ?? ''}',
//       );
//     });
//   }

//   //Handle background notification for android
//   //in order not to get this error:
//   //NoSuchMethodError: No top-level getter '_firebaseMessagingBackgroundHandler' declared.
//   //we need to declare the function in the main.dart file
//   void _handleBackgroundNotificationForAndroid() {
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
//   }
// }
