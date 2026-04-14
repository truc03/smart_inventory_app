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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyALmRUP4-UCQCWiGuRbza-A8vna3CxVh9U',
    appId: '1:721242852731:web:06d2dad1674ec0a89581de',
    messagingSenderId: '721242852731',
    projectId: 'smart-inventory-app-b7b9d',
    authDomain: 'smart-inventory-app-b7b9d.firebaseapp.com',
    storageBucket: 'smart-inventory-app-b7b9d.firebasestorage.app',
    measurementId: 'G-6CPT0BSZLC',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBrnaaiq00LO-bYRwu3JYihLQMDYCISAEE',
    appId: '1:721242852731:android:7b9f664b01daa98d9581de',
    messagingSenderId: '721242852731',
    projectId: 'smart-inventory-app-b7b9d',
    storageBucket: 'smart-inventory-app-b7b9d.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDi0Y8Z4tfSik4trJByFzEHH-oHSoJ1GS8',
    appId: '1:721242852731:ios:65434ec55df1eac79581de',
    messagingSenderId: '721242852731',
    projectId: 'smart-inventory-app-b7b9d',
    storageBucket: 'smart-inventory-app-b7b9d.firebasestorage.app',
    iosBundleId: 'com.example.smartInventoryApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDi0Y8Z4tfSik4trJByFzEHH-oHSoJ1GS8',
    appId: '1:721242852731:ios:65434ec55df1eac79581de',
    messagingSenderId: '721242852731',
    projectId: 'smart-inventory-app-b7b9d',
    storageBucket: 'smart-inventory-app-b7b9d.firebasestorage.app',
    iosBundleId: 'com.example.smartInventoryApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyALmRUP4-UCQCWiGuRbza-A8vna3CxVh9U',
    appId: '1:721242852731:web:ea967f60207510f29581de',
    messagingSenderId: '721242852731',
    projectId: 'smart-inventory-app-b7b9d',
    authDomain: 'smart-inventory-app-b7b9d.firebaseapp.com',
    storageBucket: 'smart-inventory-app-b7b9d.firebasestorage.app',
    measurementId: 'G-WZK64001PV',
  );
}
