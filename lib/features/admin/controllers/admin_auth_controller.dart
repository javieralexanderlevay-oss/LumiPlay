import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../shared/models/user_model.dart';

class AdminAuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? errorMessage;
  final User? currentAdmin;

  AdminAuthState({
    required this.isAuthenticated,
    required this.isLoading,
    this.errorMessage,
    this.currentAdmin,
  });

  AdminAuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? errorMessage,
    User? currentAdmin,
  }) {
    return AdminAuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      currentAdmin: currentAdmin ?? this.currentAdmin,
    );
  }
}

class AdminAuthNotifier extends StateNotifier<AdminAuthState> {
  final DatabaseService _dbService;

  AdminAuthNotifier(this._dbService)
      : super(AdminAuthState(isAuthenticated: false, isLoading: false)) {
    _checkAdminStatus();
  }

  Future<void> _checkAdminStatus() async {
    state = state.copyWith(isLoading: true);
    final prefs = await SharedPreferences.getInstance();
    final isAdminLoggedIn = prefs.getBool('is_admin_logged_in') ?? false;

    if (isAdminLoggedIn) {
      final users = await _dbService.getUsers();
      final admin = users.firstWhere(
        (u) => u.isAdmin,
        orElse: () => User.create(
          nombre: 'Administrador CineVerse',
          email: 'admin@cineverse.com',
          avatar: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
          plan: 'premium',
          fechaRegistro: DateTime.now(),
          ultimaConexion: DateTime.now(),
          isAdmin: true,
        ),
      );
      state = AdminAuthState(isAuthenticated: true, isLoading: false, currentAdmin: admin);
    } else {
      state = AdminAuthState(isAuthenticated: false, isLoading: false);
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await Future.delayed(const Duration(milliseconds: 800)); // Simular delay

    final users = await _dbService.getUsers();
    
    // Buscar si el usuario existe, es admin y la contraseña coincide (demo: 'admin123' o password>=6)
    try {
      final admin = users.firstWhere(
        (u) => u.email == email && u.isAdmin,
      );

      // Validación de contraseña demo
      if (password == 'admin123' || password.length >= 6) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_admin_logged_in', true);
        
        // Actualizar última conexión
        admin.ultimaConexion = DateTime.now();
        await _dbService.saveUser(admin);

        state = AdminAuthState(
          isAuthenticated: true,
          isLoading: false,
          currentAdmin: admin,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Contraseña incorrecta. Pista: admin123',
        );
        return false;
      }
    } catch (_) {
      // Si el email es el admin por defecto, pero no está en la base de datos por alguna razón, lo registramos
      if (email == 'admin@cineverse.com' && (password == 'admin123' || password.length >= 6)) {
        final defaultAdmin = User.create(
          nombre: 'Administrador CineVerse',
          email: 'admin@cineverse.com',
          avatar: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
          plan: 'premium',
          fechaRegistro: DateTime.now(),
          ultimaConexion: DateTime.now(),
          isAdmin: true,
        )..id = 3;
        
        await _dbService.saveUser(defaultAdmin);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_admin_logged_in', true);

        state = AdminAuthState(
          isAuthenticated: true,
          isLoading: false,
          currentAdmin: defaultAdmin,
        );
        return true;
      }
      
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'El correo no corresponde a un administrador registrado.',
      );
      return false;
    }
  }

  Future<bool> register(String nombre, String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await Future.delayed(const Duration(milliseconds: 800));

    if (nombre.isEmpty || !email.contains('@') || password.length < 6) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Datos inválidos. Asegúrese de llenar todos los campos correctamente.',
      );
      return false;
    }

    final users = await _dbService.getUsers();
    final exists = users.any((u) => u.email == email);
    if (exists) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'El correo ya está registrado en el sistema.',
      );
      return false;
    }

    final newAdmin = User.create(
      nombre: nombre,
      email: email,
      avatar: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
      plan: 'premium',
      fechaRegistro: DateTime.now(),
      ultimaConexion: DateTime.now(),
      isAdmin: true,
    );

    await _dbService.saveUser(newAdmin);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_admin_logged_in', true);

    state = AdminAuthState(
      isAuthenticated: true,
      isLoading: false,
      currentAdmin: newAdmin,
    );
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_admin_logged_in', false);
    state = AdminAuthState(isAuthenticated: false, isLoading: false);
  }
}

final adminAuthControllerProvider = StateNotifierProvider<AdminAuthNotifier, AdminAuthState>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return AdminAuthNotifier(dbService);
});
