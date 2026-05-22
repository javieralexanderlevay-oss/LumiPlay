import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../core/firebase/firebase_auth_service.dart';
import '../../../core/firebase/firebase_bootstrap.dart';
import '../repository/user_repository.dart';
import '../../../shared/models/user_model.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? errorMessage;
  final User? currentUser;
  final bool usesFirebase;

  AuthState({
    required this.isAuthenticated,
    required this.isLoading,
    this.errorMessage,
    this.currentUser,
    this.usesFirebase = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? errorMessage,
    User? currentUser,
    bool? usesFirebase,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      currentUser: currentUser ?? this.currentUser,
      usesFirebase: usesFirebase ?? this.usesFirebase,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._userRepository, this._firebaseAuth)
      : super(AuthState(isAuthenticated: false, isLoading: true)) {
    _bootstrap();
  }

  final UserRepository _userRepository;
  final FirebaseAuthService _firebaseAuth;

  Future<void> _bootstrap() async {
    if (_firebaseAuth.available && _firebaseAuth.currentFirebaseUser != null) {
      final user = await _firebaseAuth.resolveAppUser();
      if (user != null) {
        state = AuthState(
          isAuthenticated: true,
          isLoading: false,
          currentUser: user,
          usesFirebase: true,
        );
        return;
      }
    }
    await _checkLocalLogin();
  }

  Future<void> _checkLocalLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

    if (isLoggedIn) {
      final user = await _userRepository.getCurrentUser();
      state = AuthState(
        isAuthenticated: true,
        isLoading: false,
        currentUser: user,
        usesFirebase: FirebaseBootstrap.isReady,
      );
    } else {
      state = AuthState(isAuthenticated: false, isLoading: false);
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (_firebaseAuth.available) {
      final result = await _firebaseAuth.signIn(email, password);
      if (result.ok && result.user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        state = AuthState(
          isAuthenticated: true,
          isLoading: false,
          currentUser: result.user,
          usesFirebase: true,
        );
        return true;
      }
      if (result.error != null && !result.error!.contains('no configurado')) {
        state = state.copyWith(isLoading: false, errorMessage: result.error);
        return false;
      }
    }

    await Future.delayed(const Duration(milliseconds: 600));
    if (email.contains('@') && password.length >= 6) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      final user = await _userRepository.getCurrentUser();
      state = AuthState(
        isAuthenticated: true,
        isLoading: false,
        currentUser: user,
        usesFirebase: false,
      );
      return true;
    }
    state = state.copyWith(
      isLoading: false,
      errorMessage: 'Credenciales inválidas. Email o contraseña incorrectos.',
    );
    return false;
  }

  Future<bool> register(String nombre, String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    if (_firebaseAuth.available) {
      final result = await _firebaseAuth.register(nombre, email, password);
      if (result.ok && result.user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        state = AuthState(
          isAuthenticated: true,
          isLoading: false,
          currentUser: result.user,
          usesFirebase: true,
        );
        return true;
      }
      if (result.error != null && !result.error!.contains('no configurado')) {
        state = state.copyWith(isLoading: false, errorMessage: result.error);
        return false;
      }
    }

    await Future.delayed(const Duration(milliseconds: 600));
    if (nombre.isNotEmpty && email.contains('@') && password.length >= 6) {
      final newUser = User.create(
        nombre: nombre,
        email: email,
        avatar:
            'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
        plan: 'free',
        fechaRegistro: DateTime.now(),
        ultimaConexion: DateTime.now(),
      );
      await _userRepository.updateCurrentUser(newUser);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      state = AuthState(
        isAuthenticated: true,
        isLoading: false,
        currentUser: newUser,
        usesFirebase: false,
      );
      return true;
    }
    state = state.copyWith(
      isLoading: false,
      errorMessage: 'Por favor, rellene todos los campos correctamente.',
    );
    return false;
  }

  Future<void> logout() async {
    if (_firebaseAuth.available) {
      await _firebaseAuth.signOut();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    state = AuthState(isAuthenticated: false, isLoading: false);
  }

  Future<void> reloadCurrentUser() async {
    if (_firebaseAuth.available && _firebaseAuth.currentFirebaseUser != null) {
      final user = await _firebaseAuth.resolveAppUser();
      if (user != null) {
        state = state.copyWith(currentUser: user);
        return;
      }
    }
    final user = await _userRepository.getCurrentUser();
    if (user != null) {
      state = state.copyWith(currentUser: user);
    }
  }
}

final authControllerProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final userRepo = ref.watch(userRepositoryProvider);
  final firebaseAuth = ref.watch(firebaseAuthServiceProvider);
  return AuthNotifier(userRepo, firebaseAuth);
});
