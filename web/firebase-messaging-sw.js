// Import Firebase libraries

importScripts(
  'https://www.gstatic.com/firebasejs/13.4.0/firebase-app-compat.js'
);

importScripts(
  'https://www.gstatic.com/firebasejs/13.4.0/firebase-messaging-compat.js'
);

// Initialize Arrow Firebase project

firebase.initializeApp({
  apiKey: "AIzaSyAsr1Ixe67oHLfXEkGOff-nTK3H3ZzqB2A",

  authDomain: "arrow-app-9e08d.firebaseapp.com",

  projectId: "arrow-app-9e08d",

  storageBucket: "arrow-app-9e08d.firebasestorage.app",

  messagingSenderId: "310665395517",

  appId: "1:310665395517:web:c5b90b58e5c7fe26b91954"
});

// Initialize Firebase Cloud Messaging

const messaging = firebase.messaging();

// Handle background notifications

messaging.onBackgroundMessage(function(payload) {
  console.log("Arrow background notification received.");
});
