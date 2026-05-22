import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../shared/models/notification_model.dart';

abstract class NotificationsRepository {
  Future<List<Notification>> getNotifications();
  Future<void> saveNotification(Notification notification);
}

class NotificationsRepositoryImpl implements NotificationsRepository {
  final DatabaseService _dbService;

  NotificationsRepositoryImpl(this._dbService);

  @override
  Future<List<Notification>> getNotifications() {
    return _dbService.getNotifications();
  }

  @override
  Future<void> saveNotification(Notification notification) {
    return _dbService.saveNotification(notification);
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return NotificationsRepositoryImpl(dbService);
});
