import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Firebase is not configured for Web.');
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Firebase is only configured for Android.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCgqwHuYTkJGfPAOgA7avcHQ-lcy69QRRM',
    appId: '1:794722002:android:c6c4ffaa70ba2556cdb70b',
    messagingSenderId: '794722002',
    projectId: 'hospital-management-app-d3130',
    storageBucket: 'hospital-management-app-d3130.firebasestorage.app',
  );
}
