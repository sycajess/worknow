// Firebase Cloud Messaging service worker for Flutter web.
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyAet1RqRDDORaeFtfIvaegusSbCqRjVkLA',
  appId: '1:354259919198:web:0b55ec8f91d1e1d9ecefcf',
  messagingSenderId: '354259919198',
  projectId: 'worknow-3af75',
  authDomain: 'worknow-3af75.firebaseapp.com',
  storageBucket: 'worknow-3af75.firebasestorage.app',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const title = payload.notification?.title ?? 'WorkNow';
  const options = {
    body: payload.notification?.body ?? '',
    icon: '/icons/Icon-192.png',
  };
  return self.registration.showNotification(title, options);
});
