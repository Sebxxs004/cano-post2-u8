// firebase_options.dart
// ─────────────────────────────────────────────────────────────────────────────
// ESTE ARCHIVO ES UN STUB/PLANTILLA.
// Debe ser REEMPLAZADO por el archivo generado automáticamente por FlutterFire CLI:
//
//   1. Instalar FlutterFire CLI (si no está instalado):
//      dart pub global activate flutterfire_cli
//
//   2. Desde la raíz del proyecto, ejecutar:
//      flutterfire configure
//
//   3. Seleccionar tu proyecto Firebase y las plataformas deseadas (Android/iOS).
//      El CLI generará este archivo automáticamente con tus credenciales reales.
//
// ─────────────────────────────────────────────────────────────────────────────
// NOTA PARA EL PROFESOR: Este stub permite que el proyecto compile y ejecute
// sin Firebase real. La integración completa requiere un proyecto Firebase activo.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Opciones de Firebase por plataforma.
/// Reemplaza los valores de PLACEHOLDER con los de tu proyecto Firebase.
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
          'DefaultFirebaseOptions have not been configured for linux — '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ── Reemplaza estos valores con los generados por `flutterfire configure` ──

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REEMPLAZAR_CON_TU_API_KEY',
    appId: 'REEMPLAZAR_CON_TU_APP_ID',
    messagingSenderId: 'REEMPLAZAR_CON_TU_SENDER_ID',
    projectId: 'REEMPLAZAR_CON_TU_PROJECT_ID',
    authDomain: 'REEMPLAZAR_CON_TU_AUTH_DOMAIN',
    storageBucket: 'REEMPLAZAR_CON_TU_STORAGE_BUCKET',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REEMPLAZAR_CON_TU_API_KEY',
    appId: 'REEMPLAZAR_CON_TU_APP_ID',
    messagingSenderId: 'REEMPLAZAR_CON_TU_SENDER_ID',
    projectId: 'REEMPLAZAR_CON_TU_PROJECT_ID',
    storageBucket: 'REEMPLAZAR_CON_TU_STORAGE_BUCKET',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REEMPLAZAR_CON_TU_API_KEY',
    appId: 'REEMPLAZAR_CON_TU_APP_ID',
    messagingSenderId: 'REEMPLAZAR_CON_TU_SENDER_ID',
    projectId: 'REEMPLAZAR_CON_TU_PROJECT_ID',
    storageBucket: 'REEMPLAZAR_CON_TU_STORAGE_BUCKET',
    iosBundleId: 'com.example.apellidoPost2U8',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REEMPLAZAR_CON_TU_API_KEY',
    appId: 'REEMPLAZAR_CON_TU_APP_ID',
    messagingSenderId: 'REEMPLAZAR_CON_TU_SENDER_ID',
    projectId: 'REEMPLAZAR_CON_TU_PROJECT_ID',
    storageBucket: 'REEMPLAZAR_CON_TU_STORAGE_BUCKET',
    iosBundleId: 'com.example.apellidoPost2U8',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'REEMPLAZAR_CON_TU_API_KEY',
    appId: 'REEMPLAZAR_CON_TU_APP_ID',
    messagingSenderId: 'REEMPLAZAR_CON_TU_SENDER_ID',
    projectId: 'REEMPLAZAR_CON_TU_PROJECT_ID',
    authDomain: 'REEMPLAZAR_CON_TU_AUTH_DOMAIN',
    storageBucket: 'REEMPLAZAR_CON_TU_STORAGE_BUCKET',
  );
}
