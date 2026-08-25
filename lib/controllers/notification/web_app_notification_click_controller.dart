// import 'package:web/web.dart' as web;
// import '../../models/notification_message.dart';
// import 'dart:js_interop';

// import '../js_interop_helper.dart';

// class NotificationClickController {
//   final String notificationClickedType = 'NOTIFICATION_CLICKED';

//   // Set up the service worker listener for web background click
//   void setupNotificationListener(
//     Function(NotificationMessage notification) clickNotification,
//   ) {
//     web.window.addEventListener(
//       'message',
//       ((JSAny event) {
//         final message = event as web.MessageEvent;

//         Map<String, dynamic> notificationMessage =
//             convertNotificationFromJs(message.data!);

//         // Check if the message is of type 'NOTIFICATION_CLICKED'
//         if (notificationMessage['type'] == notificationClickedType) {
//           // Handle the notification click event
//           clickNotification(
//             NotificationMessage(
//               title: notificationMessage['title'],
//               body: notificationMessage['body'],
//               data: notificationMessage['data'],
//             ),
//           );
//         }
//       }).toJS,
//     );
//   }
// }
