import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import '../../shared/models/user_model.dart';
import 'firebase_bootstrap.dart';
import 'firestore_service.dart';

class FirebaseAuthService {
  FirebaseAuthService(this._firestore);

  final FirestoreService _firestore;
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;

  bool get available => FirebaseBootstrap.isReady;

  Stream<fb.User?> get authStateChanges => _auth.authStateChanges();

  fb.User? get currentFirebaseUser => _auth.currentUser;

  Future<User?> resolveAppUser() async {
    final fu = _auth.currentUser;
    if (fu == null) return null;
    var user = await _firestore.getUserByAuthUid(fu.uid);
    if (user != null) return user;
    user = User.create(
      nombre: fu.displayName ?? fu.email?.split('@').first ?? 'Usuario',
      email: fu.email ?? '',
      avatar: fu.photoURL ??
          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      plan: 'free',
      fechaRegistro: DateTime.now(),
      ultimaConexion: DateTime.now(),
    );
    await _firestore.saveUser(user, authUid: fu.uid);
    return user;
  }

  Future<({bool ok, String? error, User? user})> signIn(
    String email,
    String password,
  ) async {
    if (!available) {
      return (ok: false, error: 'Firebase no configurado', user: null);
    }
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      final user = await resolveAppUser();
      return (ok: true, error: null, user: user);
    } on fb.FirebaseAuthException catch (e) {
      return (ok: false, error: _mapAuthError(e), user: null);
    }
  }

  Future<({bool ok, String? error, User? user})> register(
    String nombre,
    String email,
    String password,
  ) async {
    if (!available) {
      return (ok: false, error: 'Firebase no configurado', user: null);
    }
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await cred.user?.updateDisplayName(nombre);
      final user = User.create(
        nombre: nombre,
        email: email,
        avatar:
            'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
        plan: 'free',
        fechaRegistro: DateTime.now(),
        ultimaConexion: DateTime.now(),
      );
      if (cred.user != null) {
        await _firestore.saveUser(user, authUid: cred.user!.uid);
      }
      return (ok: true, error: null, user: user);
    } on fb.FirebaseAuthException catch (e) {
      return (ok: false, error: _mapAuthError(e), user: null);
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> resetPassword(String email) async {
    if (!available) return;
    await _auth.sendPasswordResetEmail(email: email);
  }

  String _mapAuthError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No existe una cuenta con este correo.';
      case 'wrong-password':
        return 'Contraseña incorrecta.';
      case 'email-already-in-use':
        return 'Este correo ya está registrado.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'invalid-email':
        return 'Correo electrónico inválido.';
      default:
        return e.message ?? 'Error de autenticación.';
    }
  }
}
