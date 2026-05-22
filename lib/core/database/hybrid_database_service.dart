import '../../features/tv/models/tv_channel_model.dart';
import '../../shared/models/episode_model.dart';
import '../../shared/models/favorite_model.dart';
import '../../shared/models/history_model.dart';
import '../../shared/models/movie_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/series_model.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/watch_party_room_model.dart';
import '../firebase/firestore_service.dart';
import 'database_service.dart';
import 'mock_database_service.dart';

/// Lee de Firestore cuando está disponible; si no, usa datos demo locales.
class HybridDatabaseService implements DatabaseService {
  HybridDatabaseService({
    MockDatabaseService? mock,
    FirestoreService? firestore,
  })  : _mock = mock ?? MockDatabaseService(),
        _firestore = firestore ?? FirestoreService();

  final MockDatabaseService _mock;
  final FirestoreService _firestore;

  Future<List<T>> _remoteOrMock<T>(
    Future<List<T>> Function() remote,
    Future<List<T>> Function() local,
  ) async {
    if (_firestore.available) {
      try {
        final data = await remote();
        if (data.isNotEmpty) return data;
      } catch (_) {}
    }
    return local();
  }

  @override
  Future<User?> getUser(int id) => _mock.getUser(id);

  @override
  Future<void> saveUser(User user) async {
    await _mock.saveUser(user);
  }

  @override
  Future<List<User>> getUsers() => _remoteOrMock(
        _firestore.getUsers,
        _mock.getUsers,
      );

  @override
  Future<void> deleteUser(int id) => _mock.deleteUser(id);

  @override
  Future<List<Movie>> getMovies() => _remoteOrMock(
        _firestore.getMovies,
        _mock.getMovies,
      );

  @override
  Future<Movie?> getMovie(int id) async {
    if (_firestore.available) {
      try {
        final m = await _firestore.getMovie(id);
        if (m != null) return m;
      } catch (_) {}
    }
    return _mock.getMovie(id);
  }

  @override
  Future<void> saveMovie(Movie movie) async {
    await _mock.saveMovie(movie);
    if (_firestore.available) await _firestore.saveMovie(movie);
  }

  @override
  Future<void> saveMovies(List<Movie> movies) async {
    for (final m in movies) {
      await saveMovie(m);
    }
  }

  @override
  Future<void> deleteMovie(int id) => _mock.deleteMovie(id);

  @override
  Future<List<Series>> getSeries() => _remoteOrMock(
        _firestore.getSeries,
        _mock.getSeries,
      );

  @override
  Future<Series?> getSeriesById(int id) async {
    if (_firestore.available) {
      try {
        final s = await _firestore.getSeriesById(id);
        if (s != null) return s;
      } catch (_) {}
    }
    return _mock.getSeriesById(id);
  }

  @override
  Future<void> saveSeries(Series series) => _mock.saveSeries(series);

  @override
  Future<void> saveSeriesList(List<Series> seriesList) async {
    for (final s in seriesList) {
      await _mock.saveSeries(s);
    }
  }

  @override
  Future<void> deleteSeries(int id) => _mock.deleteSeries(id);

  @override
  Future<List<Episode>> getEpisodes(int seriesId) => _remoteOrMock(
        () => _firestore.getEpisodes(seriesId),
        () => _mock.getEpisodes(seriesId),
      );

  @override
  Future<void> saveEpisode(Episode episode) => _mock.saveEpisode(episode);

  @override
  Future<void> saveEpisodes(List<Episode> episodes) async {
    for (final e in episodes) {
      await _mock.saveEpisode(e);
    }
  }

  @override
  Future<List<Favorite>> getFavorites(int userId) => _remoteOrMock(
        () => _firestore.getFavorites(userId),
        () => _mock.getFavorites(userId),
      );

  @override
  Future<void> addFavorite(Favorite favorite) => _mock.addFavorite(favorite);

  @override
  Future<void> removeFavorite(int userId, int contenidoId) =>
      _mock.removeFavorite(userId, contenidoId);

  @override
  Future<bool> isFavorite(int userId, int contenidoId) =>
      _mock.isFavorite(userId, contenidoId);

  @override
  Future<List<History>> getHistory(int userId) => _remoteOrMock(
        () => _firestore.getHistory(userId),
        () => _mock.getHistory(userId),
      );

  @override
  Future<void> saveHistory(History history) => _mock.saveHistory(history);

  @override
  Future<void> clearHistory(int userId) => _mock.clearHistory(userId);

  @override
  Future<List<Notification>> getNotifications() => _remoteOrMock(
        _firestore.getNotifications,
        _mock.getNotifications,
      );

  @override
  Future<void> saveNotification(Notification notification) =>
      _mock.saveNotification(notification);

  @override
  Future<List<WatchPartyRoom>> getWatchPartyRooms() => _remoteOrMock(
        _firestore.getWatchPartyRooms,
        _mock.getWatchPartyRooms,
      );

  @override
  Future<void> saveWatchPartyRoom(WatchPartyRoom room) =>
      _mock.saveWatchPartyRoom(room);

  @override
  Future<void> deleteWatchPartyRoom(String roomId) =>
      _mock.deleteWatchPartyRoom(roomId);

  MockDatabaseService get mock => _mock;

  Future<void> seedFirestoreIfNeeded() async {
    if (!_firestore.available) return;
    final series = await _mock.getSeries();
    final episodes = <Episode>[];
    for (final s in series) {
      episodes.addAll(await _mock.getEpisodes(s.id));
    }
    await _firestore.seedFromMock(
      movies: await _mock.getMovies(),
      series: series,
      episodes: episodes,
      channels: _mockTvChannels(),
      users: await _mock.getUsers(),
      notifications: await _mock.getNotifications(),
      rooms: await _mock.getWatchPartyRooms(),
    );
  }

  List<TvChannel> _mockTvChannels() => [
        TvChannel(
          id: 'cv_cinema',
          name: 'CineVerse Cinema',
          category: 'Cine y Películas',
          logoUrl:
              'https://images.unsplash.com/photo-1594909122845-11baa439b7bf?w=120',
          videoUrl:
              'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
          currentProgram: 'Big Buck Bunny',
          nextProgram: 'Sintel',
          epgTime: '21:00',
          isPremium: false,
        ),
        TvChannel(
          id: 'deportes_max',
          name: 'Deportes Max',
          category: 'Deportes',
          logoUrl:
              'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=120',
          videoUrl:
              'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
          currentProgram: 'Liga CineVerse',
          nextProgram: 'Resumen',
          epgTime: '20:00',
          isPremium: false,
        ),
        TvChannel(
          id: 'cv_premier',
          name: 'CineVerse Premier',
          category: 'Estrenos Premium',
          logoUrl:
              'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=120',
          videoUrl:
              'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/SubaruOutbackOnStreetAndDirt.mp4',
          currentProgram: 'Estreno exclusivo',
          nextProgram: 'Detrás de cámaras',
          epgTime: '21:30',
          isPremium: true,
        ),
      ];
}
