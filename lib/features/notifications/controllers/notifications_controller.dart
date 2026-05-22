import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/notifications_repository.dart';
import '../../../shared/models/notification_model.dart';

class NotificationsState {
  final List<Notification> notifications;
  final bool isLoading;
  final String? errorMessage;

  NotificationsState({
    this.notifications = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  NotificationsState copyWith({
    List<Notification>? notifications,
    bool? isLoading,
    String? errorMessage,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  final NotificationsRepository _notificationsRepository;

  NotificationsNotifier(this._notificationsRepository) : super(NotificationsState()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final list = await _notificationsRepository.getNotifications();
      // En un caso real, ordenar por fecha descendente
      list.sort((a, b) => b.fecha.compareTo(a.fecha));
      state = NotificationsState(notifications: List.from(list), isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error al cargar notificaciones: $e',
      );
    }
  }

  Future<void> addNotification(String titulo, String mensaje) async {
    final notification = Notification.create(
      titulo: titulo,
      mensaje: mensaje,
      fecha: DateTime.now(),
    );
    await _notificationsRepository.saveNotification(notification);
    await loadNotifications();
  }
}

final notificationsControllerProvider = StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  final repository = ref.watch(notificationsRepositoryProvider);
  return NotificationsNotifier(repository);
});
