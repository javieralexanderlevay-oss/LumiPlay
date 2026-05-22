import 'package:shared_preferences/shared_preferences.dart';

class DatabaseInitializer {
  DatabaseInitializer._();

  static Future<void> initialize() async {
    // Inicializar SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    
    // Valores por defecto (is_first_run lo gestiona onboarding al completarse)
    if (!prefs.containsKey('is_premium_active')) {
      await prefs.setBool('is_premium_active', false);
    }
  }
}
