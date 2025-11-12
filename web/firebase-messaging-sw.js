/* eslint-disable no-undef */
importScripts("https://www.gstatic.com/firebasejs/10.8.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.8.1/firebase-messaging-compat.js");

// 🔥 Configuração do Firebase (vinda do firebase_options.dart)
firebase.initializeApp({
  apiKey: "AIzaSyCcGxDdYMhZU4fO9473zz9vMRJsLdzZkYI",
  authDomain: "barcelos-bets-1836f.firebaseapp.com",
  projectId: "barcelos-bets-1836f",
  storageBucket: "barcelos-bets-1836f.firebasestorage.app",
  messagingSenderId: "977228884623",
  appId: "1:977228884623:web:c51d0b6cfc49ccd2d0defa",
  measurementId: "G-EYZFGJ01C4"
});

// 🚀 Inicializa o Firebase Messaging
const messaging = firebase.messaging();

// 🔔 Mostra notificações quando o app estiver fechado/em background
messaging.onBackgroundMessage((payload) => {
  console.log("📩 Notificação recebida em background: ", payload);

  const notificationTitle = payload.notification?.title || "Nova Notificação";
  const notificationOptions = {
    body: payload.notification?.body || "",
    icon: "/icons/Icon-192.png", // opcional (adiciona ícone se quiser)
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
