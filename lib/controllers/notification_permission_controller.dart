// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import '../global_configs.dart';
// import '../main.dart';
// import '../models/alert/alert_type.dart';
// import '../res/enum/alert_types.dart';
// import '../res/key/all_storages_key.dart';
// import '../widgets/alert/custom_alert.dart';
// import '../widgets/common/overlay_animation_manager.dart';

// class NotificationPermissionController {
//   final int LIMIT_OF_DAYS = 10;

//   Future<void> handleNotificationPermission() async {
//     //request Permission and FCM token firebase
//     NotificationSettings settings =
//         await firebaseMessagingController.messaging.getNotificationSettings();
//     if (settings.authorizationStatus == AuthorizationStatus.notDetermined &&
//         kIsWeb) {
//       /// Perform an action if limit of days passed have passed
//       if (await isLimitDaysPassed()) {
//         showNotificationHandler();
//       }
//     } else if (settings.authorizationStatus == AuthorizationStatus.authorized) {
//       await firebaseMessagingController.getFCMToken();
//     } else {
//       await firebaseMessagingController.init();
//     }
//   }

//   void showNotificationHandler() {
//     OverlayAnimationManager(
//       builder: (hide) => Padding(
//         padding: globalMarginAll * 3,
//         child: CustomAlert(
//           alertType: AlertType(
//             type: AlertTypes.neutral,
//             button: 'allow'.tr,
//             alertTitle: 'access'.tr,
//             alertDesc: 'access_notification_permission'.tr,
//           ),
//           needIcon: false,
//           needTitle: false,
//           needCloseButton: true,
//           onTap: () async {
//             //on button clicked
//             hide();
//             await firebaseMessagingController.init();
//           },
//           onDismiss: () {
//             //hide on dismiss
//             hide();
//           },
//         ),
//       ),
//     ).show();
//   }

//   // Save now date time in shared preferences
//   Future<void> savePermissionDateTime() async {
//     final now = DateTime.now().toUtc();

//     final sharedPreference = await SharedPreferences.getInstance();

//     await sharedPreference.setInt(
//       AllStoragesKey.permissionDateTime,
//       now.millisecondsSinceEpoch,
//     );
//   }

//   // Check if 2 weeks have passed since the last saved date
//   Future<bool> isLimitDaysPassed() async {
//     final sharedPreference = await SharedPreferences.getInstance();
//     final lastSavedTime =
//         sharedPreference.getInt(AllStoragesKey.permissionDateTime);

//     if (lastSavedTime == null) {
//       // If no date is saved, consider it expired and save the current date
//       await savePermissionDateTime();
//       return true;
//     }

//     final lastSavedDate = DateTime.fromMillisecondsSinceEpoch(
//       lastSavedTime,
//     );
//     final now = DateTime.now();

//     final difference = now.difference(lastSavedDate).inDays;

//     return difference >= LIMIT_OF_DAYS;
//   }
// }
