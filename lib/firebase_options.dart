// ignore_for_file: lines_longer_than_80_chars
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Replace values in this file by running:
/// `flutterfire configure`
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
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'Firebase is not configured for this platform. Run flutterfire configure.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA5i170wsNOzunAXfyfJtJxKPdxgBduyeM',
    appId: '1:9779368349:web:59ecde57ccca19c2fc5f74',
    messagingSenderId: '9779368349',
    projectId: 'freshtrack-ai-sagadat',
    authDomain: 'freshtrack-ai-sagadat.firebaseapp.com',
    storageBucket: 'freshtrack-ai-sagadat.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB_NosB7zgiO-wRagV19cz7h4P0_hdblPw',
    appId: '1:9779368349:android:55ed723baadc56e0fc5f74',
    messagingSenderId: '9779368349',
    projectId: 'freshtrack-ai-sagadat',
    storageBucket: 'freshtrack-ai-sagadat.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDLSlVeJdP85ZP-vgOgNTVR-GmdiqdyyWc',
    appId: '1:9779368349:ios:5ef9f2608941895dfc5f74',
    messagingSenderId: '9779368349',
    projectId: 'freshtrack-ai-sagadat',
    storageBucket: 'freshtrack-ai-sagadat.firebasestorage.app',
    iosBundleId: 'com.example.freshtrackAi',
  );
}
