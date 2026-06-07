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
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAeeHTaNX8zDr9qSLzLiaH7Y6HtFc_XkaU',
    appId: '1:680745397855:web:d875612732fc7b4f24f5ea',
    messagingSenderId: '680745397855',
    projectId: 'opportunities-sites',
    authDomain: 'opportunities-sites.firebaseapp.com',
    databaseURL:
        'https://opportunities-sites-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'opportunities-sites.firebasestorage.app',
    measurementId: 'G-WNXNCF74C8',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD0sXLiCuomM5TR-eCcN4oW6ox3cLzt0L0',
    appId: '1:680745397855:android:405cd8b831ead0b924f5ea',
    messagingSenderId: '680745397855',
    projectId: 'opportunities-sites',
    databaseURL:
        'https://opportunities-sites-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'opportunities-sites.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAaIGjv1GIz8PdVl9T5WGHK-vxJIKZlmDQ',
    appId: '1:680745397855:ios:b8e75b73f9c19c1124f5ea',
    messagingSenderId: '680745397855',
    projectId: 'opportunities-sites',
    databaseURL:
        'https://opportunities-sites-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'opportunities-sites.firebasestorage.app',
    iosClientId:
        '680745397855-p72iruue860letlmh739vg63m7f92718.apps.googleusercontent.com',
    iosBundleId: 'com.opportunityapp',
  );
}
