import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../shared/models/user_model.dart';
import '../../../shared/models/movie_model.dart';
import '../../../shared/models/series_model.dart';
import '../../../shared/models/notification_model.dart';
import '../../../shared/models/watch_party_room_model.dart';
import '../../movies/controllers/movies_controller.dart';
import '../../series/controllers/series_controller.dart';
import '../../watch_party/controllers/watch_party_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../notifications/controllers/notifications_controller.dart';

class AdminDashboardState {
  final List<User> users;
  final List<Movie> movies;
  final List<Series> series;
  final List<WatchPartyRoom> watchPartyRooms;
  final List<Notification> notifications;
  final bool isLoading;

  // Métricas agregadas
  final int totalMoviesCount;
  final int totalSeriesCount;
  final int totalUsersCount;
  final int premiumSubscribersCount;
  final int activeRoomsCount;

  AdminDashboardState({
    this.users = const [],
    this.movies = const [],
    this.series = const [],
    this.watchPartyRooms = const [],
    this.notifications = const [],
    this.isLoading = false,
    this.totalMoviesCount = 0,
    this.totalSeriesCount = 0,
    this.totalUsersCount = 0,
    this.premiumSubscribersCount = 0,
    this.activeRoomsCount = 0,
  });

  AdminDashboardState copyWith({
    List<User>? users,
    List<Movie>? movies,
    List<Series>? series,
    List<WatchPartyRoom>? watchPartyRooms,
    List<Notification>? notifications,
    bool? isLoading,
    int? totalMoviesCount,
    int? totalSeriesCount,
    int? totalUsersCount,
    int? premiumSubscribersCount,
    int? activeRoomsCount,
  }) {
    return AdminDashboardState(
      users: users ?? this.users,
      movies: movies ?? this.movies,
      series: series ?? this.series,
      watchPartyRooms: watchPartyRooms ?? this.watchPartyRooms,
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      totalMoviesCount: totalMoviesCount ?? this.totalMoviesCount,
      totalSeriesCount: totalSeriesCount ?? this.totalSeriesCount,
      totalUsersCount: totalUsersCount ?? this.totalUsersCount,
      premiumSubscribersCount: premiumSubscribersCount ?? this.premiumSubscribersCount,
      activeRoomsCount: activeRoomsCount ?? this.activeRoomsCount,
    );
  }
}

class AdminDashboardNotifier extends StateNotifier<AdminDashboardState> {
  final DatabaseService _dbService;
  final Ref _ref;

  AdminDashboardNotifier(this._dbService, this._ref) : super(AdminDashboardState()) {
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    state = state.copyWith(isLoading: true);
    try {
      final users = await _dbService.getUsers();
      final movies = await _dbService.getMovies();
      final series = await _dbService.getSeries();
      final rooms = await _dbService.getWatchPartyRooms();
      final notifications = await _dbService.getNotifications();

      final totalMovies = movies.length;
      final totalSeries = series.length;
      final totalUsers = users.where((u) => !u.isAdmin).length;
      final premiumSubs = users.where((u) => u.plan == 'premium' && !u.isAdmin).length;
      final activeRooms = rooms.where((r) => r.isLive).length;

      state = AdminDashboardState(
        users: List.from(users),
        movies: List.from(movies),
        series: List.from(series),
        watchPartyRooms: List.from(rooms),
        notifications: List.from(notifications),
        totalMoviesCount: totalMovies,
        totalSeriesCount: totalSeries,
        totalUsersCount: totalUsers,
        premiumSubscribersCount: premiumSubs,
        activeRoomsCount: activeRooms,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  // Películas CRUD
  Future<void> saveMovie(Movie movie) async {
    await _dbService.saveMovie(movie);
    // Forzar recarga en el controlador público de películas
    await _ref.read(moviesControllerProvider.notifier).loadMovies();
    await loadDashboardData();
  }

  Future<void> deleteMovie(int id) async {
    await _dbService.deleteMovie(id);
    await _ref.read(moviesControllerProvider.notifier).loadMovies();
    await loadDashboardData();
  }

  // Series CRUD
  Future<void> saveSeries(Series series) async {
    await _dbService.saveSeries(series);
    await _ref.read(seriesControllerProvider.notifier).loadSeries();
    await loadDashboardData();
  }

  Future<void> deleteSeries(int id) async {
    await _dbService.deleteSeries(id);
    await _ref.read(seriesControllerProvider.notifier).loadSeries();
    await loadDashboardData();
  }

  // Moderación de Usuarios
  Future<void> toggleUserPlan(int userId) async {
    final user = await _dbService.getUser(userId);
    if (user != null) {
      user.plan = user.plan == 'premium' ? 'free' : 'premium';
      await _dbService.saveUser(user);
      if (userId == 1) {
        await _ref.read(authControllerProvider.notifier).reloadCurrentUser();
      }
      await loadDashboardData();
    }
  }

  Future<void> deleteUser(int id) async {
    await _dbService.deleteUser(id);
    await loadDashboardData();
  }

  // Moderación de salas Watch Party
  Future<void> killWatchPartyRoom(String roomId) async {
    await _ref.read(watchPartyControllerProvider.notifier).removeRoom(roomId);
    await loadDashboardData();
  }

  // Enviar notificación global
  Future<void> broadcastNotification(String titulo, String mensaje) async {
    final notif = Notification.create(
      titulo: titulo,
      mensaje: mensaje,
      fecha: DateTime.now(),
    );
    await _dbService.saveNotification(notif);
    await _ref.read(notificationsControllerProvider.notifier).loadNotifications();
    await loadDashboardData();
  }
}

final adminDashboardControllerProvider =
    StateNotifierProvider<AdminDashboardNotifier, AdminDashboardState>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return AdminDashboardNotifier(dbService, ref);
});
