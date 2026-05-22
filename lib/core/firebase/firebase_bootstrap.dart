import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../firebase_options.dart';

/// Inicializa Firebase si está configurado; si no, la app sigue en modo demo.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool isReady = false;
  static String? initError;

  static Future<void> initialize() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      if (kDebugMode) {
        debugPrint(
          '[CineVerse] Modo demo: configura Firebase con flutterfire configure',
        );
      }
      return;
    }
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      isReady = true;
      initError = null;
      if (kDebugMode) debugPrint('[CineVerse] Firebase conectado');
    } catch (e, st) {
      isReady = false;
      initError = e.toString();
      if (kDebugMode) {
        debugPrint('[CineVerse] Firebase no disponible: $e\n$st');
      }
    }
  }
}
