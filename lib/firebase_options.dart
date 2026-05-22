// Proyecto Firebase: LumiPlay (lumi-play)
// Generado para CineVerse — Flutter Firebase SDK

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static const bool isConfigured = true;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.windows:
        return windows;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDGCCKLmKoDQgmIA00euQwzola5dIy6dJA',
    appId: '1:671695022996:web:e56b26ef46b38a419efd81',
    messagingSenderId: '671695022996',
    projectId: 'lumi-play',
    authDomain: 'lumi-play.firebaseapp.com',
    storageBucket: 'lumi-play.firebasestorage.app',
    measurementId: 'G-BVWN5TVZSR',
  );

  /// Misma app web hasta registrar Android en Firebase Console.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDGCCKLmKoDQgmIA00euQwzola5dIy6dJA',
    appId: '1:671695022996:web:e56b26ef46b38a419efd81',
    messagingSenderId: '671695022996',
    projectId: 'lumi-play',
    authDomain: 'lumi-play.firebaseapp.com',
    storageBucket: 'lumi-play.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDGCCKLmKoDQgmIA00euQwzola5dIy6dJA',
    appId: '1:671695022996:web:e56b26ef46b38a419efd81',
    messagingSenderId: '671695022996',
    projectId: 'lumi-play',
    authDomain: 'lumi-play.firebaseapp.com',
    storageBucket: 'lumi-play.firebasestorage.app',
    iosBundleId: 'com.cineverse.app',
  );

  static const FirebaseOptions windows = web;
}
