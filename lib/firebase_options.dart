// This file is a placeholder for Firebase configuration.
// Replace this with your actual Firebase configuration from Firebase Console.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      // case TargetPlatform.iOS:
      //   return ios;
      // case TargetPlatform.macOS:
      //   return macos;
      // case TargetPlatform.windows:
      //   return windows; // Added Windows support
      // case TargetPlatform.linux:
      //   return linux; // Added Linux support
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCI3OV2Y0pYyVi70Af2HIHMhm1ffMrPSQM',
    appId: '1:280126029941:web:8495ce67dd20375b6bb83c',
    messagingSenderId: '280126029941',
    projectId: 'minute-mart-a5a74',
    authDomain: 'minute-mart-a5a74.firebaseapp.com',
    storageBucket: 'minute-mart-a5a74.firebasestorage.app',
    measurementId: 'G-4E4W0ZNLYB',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAPv3irw5bWErOKzwoV3pRCFa02xhT6eCg',
    appId: '1:280126029941:android:03bde2d3710b0c5e6bb83c',
    messagingSenderId: '280126029941',
    projectId: 'minute-mart-a5a74',
    storageBucket: 'minute-mart-a5a74.firebasestorage.app',
  );

  // static const FirebaseOptions ios = FirebaseOptions(
  //   apiKey: 'your-api-key',
  //   appId: 'your-app-id',
  //   messagingSenderId: 'your-sender-id',
  //   projectId: 'your-project-id',
  //   storageBucket: 'your-project-id.appspot.com',
  //   iosClientId: 'your-ios-client-id',
  //   iosBundleId: 'com.example.minuteMart',
  // );

  // static const FirebaseOptions macos = FirebaseOptions(
  //   apiKey: 'your-api-key',
  //   appId: 'your-app-id',
  //   messagingSenderId: 'your-sender-id',
  //   projectId: 'your-project-id',
  //   storageBucket: 'your-project-id.appspot.com',
  //   iosClientId: 'your-ios-client-id',
  //   iosBundleId: 'com.example.minuteMart',
  // );

  // // Added Windows configuration
  // static const FirebaseOptions windows = FirebaseOptions(
  //   apiKey: 'your-api-key',
  //   appId: 'your-app-id',
  //   messagingSenderId: 'your-sender-id',
  //   projectId: 'your-project-id',
  //   storageBucket: 'your-project-id.appspot.com',
  // );

  // // Added Linux configuration
  // static const FirebaseOptions linux = FirebaseOptions(
  //   apiKey: 'your-api-key',
  //   appId: 'your-app-id',
  //   messagingSenderId: 'your-sender-id',
  //   projectId: 'your-project-id',
  //   storageBucket: 'your-project-id.appspot.com',
  // );
}
