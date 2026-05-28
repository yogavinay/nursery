// Generated Firebase configuration for project: nursery-37e14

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
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD98owe8weyX6LBIDrx_5Ig8zz0S9SQPT0',
    appId: '1:368276740712:web:76750fdc660444b95af9dd',
    messagingSenderId: '368276740712',
    projectId: 'nursery-37e14',
    authDomain: 'nursery-37e14.firebaseapp.com',
    databaseURL: 'https://nursery-37e14-default-rtdb.firebaseio.com',
    storageBucket: 'nursery-37e14.firebasestorage.app',
    measurementId: 'G-Q33XVXSDVD',
  );

  // TODO: Replace with actual Android app credentials from Firebase Console
  // Go to: Firebase Console → Project Settings → Your Apps → Android
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD98owe8weyX6LBIDrx_5Ig8zz0S9SQPT0',
    appId: '1:368276740712:web:76750fdc660444b95af9dd',
    messagingSenderId: '368276740712',
    projectId: 'nursery-37e14',
    databaseURL: 'https://nursery-37e14-default-rtdb.firebaseio.com',
    storageBucket: 'nursery-37e14.firebasestorage.app',
  );

  // TODO: Replace with actual iOS app credentials from Firebase Console
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD98owe8weyX6LBIDrx_5Ig8zz0S9SQPT0',
    appId: '1:368276740712:web:76750fdc660444b95af9dd',
    messagingSenderId: '368276740712',
    projectId: 'nursery-37e14',
    databaseURL: 'https://nursery-37e14-default-rtdb.firebaseio.com',
    storageBucket: 'nursery-37e14.firebasestorage.app',
    iosBundleId: 'com.svnursery.sriVenkateswaraNursery',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyD98owe8weyX6LBIDrx_5Ig8zz0S9SQPT0',
    appId: '1:368276740712:web:76750fdc660444b95af9dd',
    messagingSenderId: '368276740712',
    projectId: 'nursery-37e14',
    databaseURL: 'https://nursery-37e14-default-rtdb.firebaseio.com',
    storageBucket: 'nursery-37e14.firebasestorage.app',
    iosBundleId: 'com.svnursery.sriVenkateswaraNursery',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyD98owe8weyX6LBIDrx_5Ig8zz0S9SQPT0',
    appId: '1:368276740712:web:76750fdc660444b95af9dd',
    messagingSenderId: '368276740712',
    projectId: 'nursery-37e14',
    authDomain: 'nursery-37e14.firebaseapp.com',
    databaseURL: 'https://nursery-37e14-default-rtdb.firebaseio.com',
    storageBucket: 'nursery-37e14.firebasestorage.app',
    measurementId: 'G-Q33XVXSDVD',
  );
}
