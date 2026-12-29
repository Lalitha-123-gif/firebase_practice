importScripts("https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyDGu66ybnEgEtE68SNr5eunBz7IrdMW5GI",
  appId: "1:292402072700:web:2c925ad7796294cb6e0df9",
  messagingSenderId: "292402072700",
  projectId: "fir-practice-b09b5",
  authDomain: "fir-practice-b09b5.firebaseapp.com",
  storageBucket: "fir-practice-b09b5.firebasestorage.app",
});

const messaging = firebase.messaging();