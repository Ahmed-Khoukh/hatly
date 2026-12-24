import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kDebugMode, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with Firebase.initializeApp.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return kDebugMode ? androidDebug : android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return ios;
      default:
        return kDebugMode ? androidDebug : android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCn1-eclbvLMJVMtnCICO83mEspjomtCqg',
    appId: '1:535130089179:web:6d5d67820f6626d0234efe',
    messagingSenderId: '535130089179',
    projectId: 'hatly-app-2026',
    authDomain: 'hatly-app-2026.firebaseapp.com',
    storageBucket: 'hatly-app-2026.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCn1-eclbvLMJVMtnCICO83mEspjomtCqg',
    appId: '1:535130089179:android:8728266b7fe3d87f234efe',
    messagingSenderId: '535130089179',
    projectId: 'hatly-app-2026',
    storageBucket: 'hatly-app-2026.firebasestorage.app',
  );

  static const FirebaseOptions androidDebug = FirebaseOptions(
    apiKey: 'AIzaSyCn1-eclbvLMJVMtnCICO83mEspjomtCqg',
    appId: '1:535130089179:android:8649d2b935692a00234efe',
    messagingSenderId: '535130089179',
    projectId: 'hatly-app-2026',
    storageBucket: 'hatly-app-2026.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC39-B-jbtDejKcBjfZfakzRQejnpFf4tU',
    appId: '1:535130089179:ios:cf34efbe9bf48a4b234efe',
    messagingSenderId: '535130089179',
    projectId: 'hatly-app-2026',
    storageBucket: 'hatly-app-2026.firebasestorage.app',
    iosBundleId: 'com.example.hatly',
  );
}
