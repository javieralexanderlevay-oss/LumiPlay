import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cineverse/core/database/database_initializer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('initialize no marca is_first_run como completado', () async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseInitializer.initialize();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('is_first_run'), isNull);
    expect(prefs.getBool('is_premium_active'), false);
  });

  test('initialize preserva is_first_run existente', () async {
    SharedPreferences.setMockInitialValues({'is_first_run': true});
    await DatabaseInitializer.initialize();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('is_first_run'), true);
  });
}
