importScripts('https://www.gstatic.com/firebasejs/11.10.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/11.10.0/firebase-messaging-compat.js');
importScripts('./bevies-firebase-config.js');
firebase.initializeApp(self.BEVIES_FIREBASE_CONFIG);
const messaging = firebase.messaging();
self.addEventListener('install', event => event.waitUntil(self.skipWaiting()));
// FCM displays notification payloads automatically in the background.
// Only display data-only messages here to prevent duplicate alerts.
messaging.onBackgroundMessage(payload => {
  if (payload.notification) return;
  const data = payload.data || {};
  return self.registration.showNotification(data.title || 'BEVIES', {
    body: data.body || 'Un nouveau rappel est disponible.',
    icon: '/icons/Icon-192.png',
    data: {url: '/'}
  });
});
