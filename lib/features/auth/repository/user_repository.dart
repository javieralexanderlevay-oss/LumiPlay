import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../shared/models/user_model.dart';

abstract class UserRepository {
  Future<User?> getCurrentUser();
  Future<void> updateCurrentUser(User user);
}

class UserRepositoryImpl implements UserRepository {
  final DatabaseService _dbService;

  UserRepositoryImpl(this._dbService);

  @override
  Future<User?> getCurrentUser() {
    return _dbService.getUser(1); // Retorna el usuario principal mock
  }

  @override
  Future<void> updateCurrentUser(User user) {
    return _dbService.saveUser(user);
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return UserRepositoryImpl(dbService);
});
