import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Placeholder keys. Replace these with your actual keys from the Firebase console.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "demo-apiKey-12345",
    appId: "demo-appId-12345",
    messagingSenderId: "12345",
    projectId: "studyfinder-demo",
    authDomain: "studyfinder-demo.firebaseapp.com",
    storageBucket: "studyfinder-demo.appspot.com",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "demo-apiKey-12345",
    appId: "demo-appId-12345",
    messagingSenderId: "12345",
    projectId: "studyfinder-demo",
    storageBucket: "studyfinder-demo.appspot.com",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "demo-apiKey-12345",
    appId: "demo-appId-12345",
    messagingSenderId: "12345",
    projectId: "studyfinder-demo",
    storageBucket: "studyfinder-demo.appspot.com",
    iosBundleId: "com.example.controllerApp",
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: "demo-apiKey-12345",
    appId: "demo-appId-12345",
    messagingSenderId: "12345",
    projectId: "studyfinder-demo",
    storageBucket: "studyfinder-demo.appspot.com",
    iosBundleId: "com.example.controllerApp",
  );
}
