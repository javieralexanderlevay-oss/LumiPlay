import '../../shared/models/user_model.dart';
import '../../shared/models/movie_model.dart';
import '../../shared/models/series_model.dart';
import '../../shared/models/episode_model.dart';
import '../../shared/models/favorite_model.dart';
import '../../shared/models/history_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/watch_party_room_model.dart';

abstract class DatabaseService {
  // User
  Future<User?> getUser(int id);
  Future<void> saveUser(User user);
  Future<List<User>> getUsers();
  Future<void> deleteUser(int id);

  // Movies
  Future<List<Movie>> getMovies();
  Future<Movie?> getMovie(int id);
  Future<void> saveMovie(Movie movie);
  Future<void> saveMovies(List<Movie> movies);
  Future<void> deleteMovie(int id);

  // Series
  Future<List<Series>> getSeries();
  Future<Series?> getSeriesById(int id);
  Future<void> saveSeries(Series series);
  Future<void> saveSeriesList(List<Series> seriesList);
  Future<void> deleteSeries(int id);

  // Episodes
  Future<List<Episode>> getEpisodes(int seriesId);
  Future<void> saveEpisode(Episode episode);
  Future<void> saveEpisodes(List<Episode> episodes);

  // Favorites
  Future<List<Favorite>> getFavorites(int userId);
  Future<void> addFavorite(Favorite favorite);
  Future<void> removeFavorite(int userId, int contenidoId);
  Future<bool> isFavorite(int userId, int contenidoId);

  // History
  Future<List<History>> getHistory(int userId);
  Future<void> saveHistory(History history);
  Future<void> clearHistory(int userId);

  // Notifications
  Future<List<Notification>> getNotifications();
  Future<void> saveNotification(Notification notification);

  // Watch Parties
  Future<List<WatchPartyRoom>> getWatchPartyRooms();
  Future<void> saveWatchPartyRoom(WatchPartyRoom room);
  Future<void> deleteWatchPartyRoom(String roomId);
}
