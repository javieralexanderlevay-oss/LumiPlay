import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../shared/models/favorite_model.dart';
import '../../../shared/models/movie_model.dart';
import '../../../features/movies/repository/movie_repository.dart';

abstract class FavoriteRepository {
  Future<List<Movie>> getFavoriteMovies(int userId);
  Future<void> addFavorite(int userId, int contenidoId);
  Future<void> removeFavorite(int userId, int contenidoId);
  Future<bool> isFavorite(int userId, int contenidoId);
}

class FavoriteRepositoryImpl implements FavoriteRepository {
  final DatabaseService _dbService;
  final MovieRepository _movieRepo;

  FavoriteRepositoryImpl(this._dbService, this._movieRepo);

  @override
  Future<List<Movie>> getFavoriteMovies(int userId) async {
    final favList = await _dbService.getFavorites(userId);
    final List<Movie> movies = [];
    for (var f in favList) {
      final movie = await _movieRepo.getMovieById(f.contenidoId);
      if (movie != null) {
        movies.add(movie);
      }
    }
    return movies;
  }

  @override
  Future<void> addFavorite(int userId, int contenidoId) {
    return _dbService.addFavorite(Favorite.create(
      userId: userId,
      contenidoId: contenidoId,
    ));
  }

  @override
  Future<void> removeFavorite(int userId, int contenidoId) {
    return _dbService.removeFavorite(userId, contenidoId);
  }

  @override
  Future<bool> isFavorite(int userId, int contenidoId) {
    return _dbService.isFavorite(userId, contenidoId);
  }
}

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  final movieRepo = ref.watch(movieRepositoryProvider);
  return FavoriteRepositoryImpl(dbService, movieRepo);
});
