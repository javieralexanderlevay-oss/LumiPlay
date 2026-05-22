import 'package:isar/isar.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/movie_model.dart';
import '../../shared/models/series_model.dart';
import '../../shared/models/episode_model.dart';
import '../../shared/models/favorite_model.dart';
import '../../shared/models/history_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/watch_party_room_model.dart';
import 'database_service.dart';

class MockDatabaseService implements DatabaseService {
  final List<Movie> _movies = [];
  final List<Series> _series = [];
  final List<Episode> _episodes = [];
  final List<Favorite> _favorites = [];
  final List<History> _history = [];
  final List<Notification> _notifications = [];
  final List<User> _users = [];
  final List<WatchPartyRoom> _watchPartyRooms = [];
  User? _currentUser;

  MockDatabaseService() {
    _initMockData();
  }

  void _initMockData() {
    // Current User (Regular User, Premium)
    _currentUser = User.create(
      nombre: 'Usuario CineVerse',
      email: 'premium@cineverse.com',
      avatar: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      plan: 'premium',
      fechaRegistro: DateTime.now().subtract(const Duration(days: 30)),
      ultimaConexion: DateTime.now(),
      isAdmin: false,
    )..id = 1;

    // Free User
    final freeUser = User.create(
      nombre: 'Juan Pérez',
      email: 'free@cineverse.com',
      avatar: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      plan: 'free',
      fechaRegistro: DateTime.now().subtract(const Duration(days: 10)),
      ultimaConexion: DateTime.now(),
      isAdmin: false,
    )..id = 2;

    // Admin User
    final adminUser = User.create(
      nombre: 'Administrador CineVerse',
      email: 'admin@cineverse.com',
      avatar: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
      plan: 'premium',
      fechaRegistro: DateTime.now().subtract(const Duration(days: 60)),
      ultimaConexion: DateTime.now(),
      isAdmin: true,
    )..id = 3;

    _users.addAll([_currentUser!, freeUser, adminUser]);

    // Initial Watch Party Rooms
    _watchPartyRooms.addAll([
      WatchPartyRoom(
        id: 'room_1',
        name: 'Noche de Ciencia Ficción',
        host: 'Carlos M.',
        movie: 'Inception',
        participants: 5,
        maxParticipants: 8,
        poster: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=300',
        isLive: true,
      ),
      WatchPartyRoom(
        id: 'room_2',
        name: 'Maratón de Series',
        host: 'Ana R.',
        movie: 'Stranger Things - T4',
        participants: 3,
        maxParticipants: 10,
        poster: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=300',
        isLive: true,
      ),
      WatchPartyRoom(
        id: 'room_3',
        name: 'Clásicos del Cine',
        host: 'Miguel T.',
        movie: 'Gladiator',
        participants: 7,
        maxParticipants: 12,
        poster: 'https://images.unsplash.com/photo-1558591710-4b4a1ae0f04d?w=300',
        isLive: false,
      ),
    ]);

    // Movies
    _movies.addAll([
      Movie.create(
        titulo: 'Inception',
        descripcion: 'Un ladrón que roba secretos corporativos a través del uso de la tecnología de compartir sueños tiene la tarea inversa de plantar una idea en la mente de un director ejecutivo.',
        poster: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=500',
        banner: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=1200',
        duracion: '2h 28m',
        categoria: 'Ciencia Ficción',
        rating: 4.8,
        trailer: 'assets/movies/trailers/trailer_1.mp4',
        videoLocal: 'assets/movies/trailers/trailer_1.mp4',
        fechaEstreno: DateTime(2010, 7, 16),
        favorito: false,
      )..id = 1,
      Movie.create(
        titulo: 'Interstellar',
        descripcion: 'Un equipo de exploradores viaja a través de un agujero de gusano en el espacio en un intento por asegurar la supervivencia de la humanidad.',
        poster: 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=500',
        banner: 'https://images.unsplash.com/photo-1446776811953-b23d57bd21aa?w=1200',
        duracion: '2h 49m',
        categoria: 'Ciencia Ficción',
        rating: 4.9,
        trailer: 'assets/movies/trailers/trailer_2.mp4',
        videoLocal: 'assets/movies/trailers/trailer_2.mp4',
        fechaEstreno: DateTime(2014, 11, 7),
        favorito: false,
      )..id = 2,
      Movie.create(
        titulo: 'The Dark Knight',
        descripcion: 'Cuando la amenaza conocida como el Joker causa estragos y caos en la gente de Gotham, Batman debe aceptar una de las mayores pruebas para luchar contra la injusticia.',
        poster: 'https://images.unsplash.com/photo-1478760329108-5c3ed9d495a0?w=500',
        banner: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=1200',
        duracion: '2h 32m',
        categoria: 'Acción',
        rating: 4.9,
        trailer: 'assets/movies/trailers/trailer_1.mp4',
        videoLocal: 'assets/movies/trailers/trailer_1.mp4',
        fechaEstreno: DateTime(2008, 7, 18),
        favorito: false,
      )..id = 3,
      Movie.create(
        titulo: 'Gladiator',
        descripcion: 'Un ex general romano busca vengarse del emperador corrupto que asesinó a su familia y lo envió a la esclavitud.',
        poster: 'https://images.unsplash.com/photo-1558591710-4b4a1ae0f04d?w=500',
        banner: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=1200',
        duracion: '2h 35m',
        categoria: 'Acción',
        rating: 4.7,
        trailer: 'assets/movies/trailers/trailer_2.mp4',
        videoLocal: 'assets/movies/trailers/trailer_2.mp4',
        fechaEstreno: DateTime(2000, 5, 5),
        favorito: false,
      )..id = 4,
      Movie.create(
        titulo: 'Blade Runner 2049',
        descripcion: 'Un nuevo blade runner descubre un secreto largamente oculto que podría sumergir lo que queda de la sociedad en el caos.',
        poster: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=500',
        banner: 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=1200',
        duracion: '2h 44m',
        categoria: 'Ciencia Ficción',
        rating: 4.6,
        trailer: 'assets/movies/trailers/trailer_1.mp4',
        videoLocal: 'assets/movies/trailers/trailer_1.mp4',
        fechaEstreno: DateTime(2017, 10, 6),
        favorito: false,
      )..id = 5,
    ]);

    // Series
    _series.addAll([
      Series.create(
        titulo: 'Stranger Things',
        descripcion: 'Cuando un niño desaparece, una ciudad descubre un misterio que involucra experimentos secretos, fuerzas sobrenaturales aterradoras y una extraña niña.',
        poster: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=500',
        banner: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=1200',
        temporadas: 4,
      )..id = 1,
      Series.create(
        titulo: 'Breaking Bad',
        descripcion: 'Un profesor de química de secundaria diagnosticado con cáncer de pulmón inoperable se asocia con un exalumno para fabricar y vender metanfetamina.',
        poster: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=500',
        banner: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=1200',
        temporadas: 5,
      )..id = 2,
    ]);

    // Episodes for Stranger Things (Series 1)
    _episodes.addAll([
      Episode.create(
        serieId: 1,
        numero: 1,
        titulo: 'Capítulo uno: La desaparición de Will Byers',
        duracion: '48m',
        videoLocal: 'assets/movies/trailers/trailer_1.mp4',
      )..id = 1,
      Episode.create(
        serieId: 1,
        numero: 2,
        titulo: 'Capítulo dos: La loca de la calle Maple',
        duracion: '55m',
        videoLocal: 'assets/movies/trailers/trailer_2.mp4',
      )..id = 2,
      Episode.create(
        serieId: 1,
        numero: 3,
        titulo: 'Capítulo tres: Todo está bien',
        duracion: '51m',
        videoLocal: 'assets/movies/trailers/trailer_1.mp4',
      )..id = 3,
    ]);

    // Episodes for Breaking Bad (Series 2)
    _episodes.addAll([
      Episode.create(
        serieId: 2,
        numero: 1,
        titulo: 'Piloto',
        duracion: '58m',
        videoLocal: 'assets/movies/trailers/trailer_2.mp4',
      )..id = 4,
      Episode.create(
        serieId: 2,
        numero: 2,
        titulo: 'El gato está en la bolsa...',
        duracion: '48m',
        videoLocal: 'assets/movies/trailers/trailer_1.mp4',
      )..id = 5,
    ]);

    // Notifications
    _notifications.addAll([
      Notification.create(
        titulo: '¡Bienvenido a CineVerse!',
        mensaje: 'Explora miles de horas de contenido premium.',
        fecha: DateTime.now().subtract(const Duration(hours: 2)),
      )..id = 1,
      Notification.create(
        titulo: 'Nueva temporada disponible',
        mensaje: 'Ya puedes ver la temporada 4 de Stranger Things.',
        fecha: DateTime.now().subtract(const Duration(days: 1)),
      )..id = 2,
    ]);

    // History
    _history.addAll([
      History.create(
        userId: 1,
        contenidoId: 1, // Inception
        progreso: 0.65,
        ultimoSegundo: 3450,
        fecha: DateTime.now().subtract(const Duration(hours: 1)),
      )..id = 1,
      History.create(
        userId: 1,
        contenidoId: 2, // Interstellar
        progreso: 0.12,
        ultimoSegundo: 1200,
        fecha: DateTime.now().subtract(const Duration(hours: 5)),
      )..id = 2,
    ]);
  }

  @override
  Future<User?> getUser(int id) async {
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (_) {
      return _currentUser;
    }
  }

  @override
  Future<void> saveUser(User user) async {
    final idx = _users.indexWhere((u) => u.id == user.id);
    if (idx != -1) {
      _users[idx] = user;
    } else {
      if (user.id == 0 || user.id == Isar.autoIncrement) {
        user.id = _users.map((u) => u.id).fold(0, (max, id) => id > max ? id : max) + 1;
      }
      _users.add(user);
    }
    if (user.id == 1) {
      _currentUser = user;
    }
  }

  @override
  Future<List<User>> getUsers() async {
    return _users;
  }

  @override
  Future<void> deleteUser(int id) async {
    _users.removeWhere((u) => u.id == id);
  }

  @override
  Future<List<Movie>> getMovies() async {
    return _movies;
  }

  @override
  Future<Movie?> getMovie(int id) async {
    try {
      return _movies.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveMovie(Movie movie) async {
    final idx = _movies.indexWhere((m) => m.id == movie.id);
    if (idx != -1) {
      _movies[idx] = movie;
    } else {
      movie.id = _movies.isEmpty ? 1 : _movies.map((m) => m.id).fold(0, (max, id) => id > max ? id : max) + 1;
      _movies.add(movie);
    }
  }

  @override
  Future<void> saveMovies(List<Movie> movies) async {
    for (var m in movies) {
      await saveMovie(m);
    }
  }

  @override
  Future<void> deleteMovie(int id) async {
    _movies.removeWhere((m) => m.id == id);
  }

  @override
  Future<List<Series>> getSeries() async {
    return _series;
  }

  @override
  Future<Series?> getSeriesById(int id) async {
    try {
      return _series.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSeries(Series series) async {
    final idx = _series.indexWhere((s) => s.id == series.id);
    if (idx != -1) {
      _series[idx] = series;
    } else {
      series.id = _series.isEmpty ? 1 : _series.map((s) => s.id).fold(0, (max, id) => id > max ? id : max) + 1;
      _series.add(series);
    }
  }

  @override
  Future<void> saveSeriesList(List<Series> seriesList) async {
    for (var s in seriesList) {
      await saveSeries(s);
    }
  }

  @override
  Future<void> deleteSeries(int id) async {
    _series.removeWhere((s) => s.id == id);
    _episodes.removeWhere((e) => e.serieId == id);
  }

  @override
  Future<List<Episode>> getEpisodes(int seriesId) async {
    return _episodes.where((e) => e.serieId == seriesId).toList();
  }

  @override
  Future<void> saveEpisode(Episode episode) async {
    final idx = _episodes.indexWhere((e) => e.id == episode.id);
    if (idx != -1) {
      _episodes[idx] = episode;
    } else {
      episode.id = _episodes.isEmpty ? 1 : _episodes.map((e) => e.id).fold(0, (max, id) => id > max ? id : max) + 1;
      _episodes.add(episode);
    }
  }

  @override
  Future<void> saveEpisodes(List<Episode> episodes) async {
    for (var e in episodes) {
      await saveEpisode(e);
    }
  }

  @override
  Future<List<Favorite>> getFavorites(int userId) async {
    return _favorites.where((f) => f.userId == userId).toList();
  }

  @override
  Future<void> addFavorite(Favorite favorite) async {
    final exists = _favorites.any(
      (f) => f.userId == favorite.userId && f.contenidoId == favorite.contenidoId
    );
    if (!exists) {
      favorite.id = _favorites.length + 1;
      _favorites.add(favorite);
      // Actualizar flag favorito en la película/serie
      final movieIdx = _movies.indexWhere((m) => m.id == favorite.contenidoId);
      if (movieIdx != -1) {
        _movies[movieIdx].favorito = true;
      }
    }
  }

  @override
  Future<void> removeFavorite(int userId, int contenidoId) async {
    _favorites.removeWhere((f) => f.userId == userId && f.contenidoId == contenidoId);
    final movieIdx = _movies.indexWhere((m) => m.id == contenidoId);
    if (movieIdx != -1) {
      _movies[movieIdx].favorito = false;
    }
  }

  @override
  Future<bool> isFavorite(int userId, int contenidoId) async {
    return _favorites.any((f) => f.userId == userId && f.contenidoId == contenidoId);
  }

  @override
  Future<List<History>> getHistory(int userId) async {
    return _history.where((h) => h.userId == userId).toList();
  }

  @override
  Future<void> saveHistory(History history) async {
    _history.removeWhere(
      (h) => h.userId == history.userId && h.contenidoId == history.contenidoId
    );
    history.id = _history.length + 1;
    _history.insert(0, history); // Más reciente primero
  }

  @override
  Future<void> clearHistory(int userId) async {
    _history.removeWhere((h) => h.userId == userId);
  }

  @override
  Future<List<Notification>> getNotifications() async {
    return _notifications;
  }

  @override
  Future<void> saveNotification(Notification notification) async {
    notification.id = _notifications.isEmpty ? 1 : _notifications.map((n) => n.id).fold(0, (max, id) => id > max ? id : max) + 1;
    _notifications.insert(0, notification);
  }

  // Watch Parties
  @override
  Future<List<WatchPartyRoom>> getWatchPartyRooms() async {
    return _watchPartyRooms;
  }

  @override
  Future<void> saveWatchPartyRoom(WatchPartyRoom room) async {
    final idx = _watchPartyRooms.indexWhere((r) => r.id == room.id);
    if (idx != -1) {
      _watchPartyRooms[idx] = room;
    } else {
      _watchPartyRooms.add(room);
    }
  }

  @override
  Future<void> deleteWatchPartyRoom(String roomId) async {
    _watchPartyRooms.removeWhere((r) => r.id == roomId);
  }
}
