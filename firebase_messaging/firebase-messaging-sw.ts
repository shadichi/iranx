import { initializeApp } from 'firebase/app';
import { getMessaging, isSupported, onBackgroundMessage } from 'firebase/messaging/sw';

declare var self: ServiceWorkerGlobalScope;

// Automatically activate the service worker without waiting for user refresh
self.addEventListener('install', (event) => {
  event.waitUntil(self.skipWaiting());
});

self.addEventListener('activate', function (event) {
  const action = async () => {
    await self.clients.claim()
    await self.clients
      .matchAll({
        type: 'window',
        includeUncontrolled: true
      })
      .then(clientList => {
        clientList.forEach(client =>
          console.log('activate FCM background message received:', client)
        )
      })
  }
  event.waitUntil(action())
})

// Firebase Configuration
const firebaseConfig = {
  apiKey: 'AIzaSyB7FEC8edI0h5_wYnBvbsBE4qbBe7VIy_8',
  appId: '1:151399667682:web:9dd09b36482f6f1b44cbbb',
  messagingSenderId: '151399667682',
  projectId: 'irxpaliz',
  authDomain: 'irxpaliz.firebaseapp.com',
  storageBucket: 'irxpaliz.firebasestorage.app',
  measurementId: 'G-FFGKT3L31G',
};

const app = initializeApp(firebaseConfig);

// Check if Firebase Cloud Messaging (FCM) is supported
isSupported().then((supported) => {
  if (supported) {
    const messaging = getMessaging(app);
  } else {
    console.warn('Firebase Messaging is not supported in this environment.');
  }
});

const registerSelfNotification = function (notificationData: any) {
  try {
    // Extract notification title and data
    const notificationTitle = notificationData.title || 'Default Title';
    const notificationBody = notificationData.body || 'Default Body';
    const notificationDataPayload = notificationData.data || {};

    // Standardize the data structure to match FCM_MSG format
    const fcmMsgStyleData = {
      FCM_MSG: {
        data: notificationDataPayload,
      },
    };

    // Define notification options
    const notificationOptions: NotificationOptions = {
      body: notificationBody,
      data: fcmMsgStyleData, // Include the standardized FCM_MSG-style data
      dir: 'rtl',
    };

    // Show the notification
    return self.registration.showNotification(notificationTitle, notificationOptions);
  } catch (error) {
    console.error('Error showing notification:', error);
  }
  return Promise.resolve(null);
};

const onPush = function (event: PushEvent) {
  try {

    console.log("OnPush even, ", event)

    const payload = event.data?.json();
    const title = payload?.notification?.title || 'Default Title';
    const body = payload?.notification?.body || 'Default Body';

    // Parse the FCM message data
    const fcmData = payload?.data || {};
    const parsedData = typeof fcmData === 'string' ? JSON.parse(fcmData) : fcmData;

    // Extract serializable data from the notification
    const notificationData = {
      title: title + "(push)",
      body: body,
      data: parsedData, // Custom data attached to the notification
    };

    event.waitUntil(
      title
        ? registerSelfNotification(notificationData)
        : Promise.resolve(null)
    )
  } catch {
    event.waitUntil(Promise.resolve(null))
  }
  //self.removeEventListener('push', onPush)
}

self.addEventListener('push', onPush)


// Handle notification click events
const onClick = async (evt: NotificationEvent) => {
  console.log('Notification clicked:', evt);

  evt.notification.close(); // Close the notification

  // Extract the notification data
  const { data } = evt.notification;
  let url: string;

  if ('FCM_MSG' in (data || {})) {
    // Parse the FCM message data
    const fcmData = data.FCM_MSG?.data || {};
    const parsedData = typeof fcmData === 'string' ? JSON.parse(fcmData) : fcmData;

    // Focus an existing tab with the same URL or open a new one
    evt.waitUntil(
      self.clients
        .matchAll({
          type: 'window',
          includeUncontrolled: true
        })
        .then(clientList => {
          if (clientList.length) {
            const client = clientList[0]
            console.log("MatchingClient => ", client)

            if ('focus' in client && 'postMessage' in client) {
              // Extract serializable data from the notification
              const notificationData = {
                title: evt.notification.title,
                body: evt.notification.body,
                data: parsedData, // Custom data attached to the notification
              };

              console.log('Sending message to client:', notificationData);
              client.postMessage({
                messageType: 'notification-clicked',
                notification: notificationData, // Send only serializable data
              });

              return client.focus()
            }

          } else if (self.clients.openWindow) {
            const targetClickAction = parsedData['click-action'] || '';
            const url = self.location.origin + targetClickAction;
            console.log('Opening new window with URL:', url)
            return self.clients.openWindow(url)
          }
        })
    )

  }
};

self.addEventListener(
  'message',
  function (evt) {
    console.log('background message received with :', evt.data.type);
  },
  false
)

// Set up the notification click event listener
//self.onnotificationclick = onClick
self.addEventListener('notificationclick', onClick)