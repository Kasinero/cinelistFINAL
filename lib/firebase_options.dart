import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static const _placeholder = 'PREENCHA_COM_FLUTTERFIRE_CONFIGURE';

  static bool get isConfigured =>
      currentPlatform.apiKey.isNotEmpty &&
      currentPlatform.projectId.isNotEmpty &&
      currentPlatform.apiKey != _placeholder &&
      currentPlatform.projectId != _placeholder;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return ios;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDbn5-6_qBYet6seHpsvI8dVQt9t_tLGmQ',
    appId: '1:268650049602:web:349b4e97b7dab1e1703ddb',
    messagingSenderId: '268650049602',
    projectId: 'cinelist-c4449',
    authDomain: 'cinelist-c4449.firebaseapp.com',
    storageBucket: 'cinelist-c4449.firebasestorage.app',
  );

  static const FirebaseOptions android = web;
  static const FirebaseOptions ios = web;
  static const FirebaseOptions macos = web;
  static const FirebaseOptions windows = web;
  static const FirebaseOptions linux = web;
}
