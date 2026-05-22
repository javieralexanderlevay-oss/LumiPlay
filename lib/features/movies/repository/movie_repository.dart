import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../shared/models/movie_model.dart';

abstract class MovieRepository {
  Future<List<Movie>> getMovies();
  Future<Movie?> getMovieById(int id);
  Future<List<Movie>> getTrendingMovies();
  Future<List<Movie>> getFeaturedMovies();
  Future<List<Movie>> getTopRatedMovies();
  Future<void> saveMovie(Movie movie);
}

class MovieRepositoryImpl implements MovieRepository {
  final DatabaseService _dbService;

  MovieRepositoryImpl(this._dbService);

  @override
  Future<List<Movie>> getMovies() {
    return _dbService.getMovies();
  }

  @override
  Future<Movie?> getMovieById(int id) {
    return _dbService.getMovie(id);
  }

  @override
  Future<List<Movie>> getTrendingMovies() async {
    final list = await _dbService.getMovies();
    // Retorna las 3 primeras películas simulando tendencias
    return list.take(3).toList();
  }

  @override
  Future<List<Movie>> getFeaturedMovies() async {
    final list = await _dbService.getMovies();
    // Retorna películas filtradas por rating alto
    return list.where((m) => m.rating >= 4.8).toList();
  }

  @override
  Future<List<Movie>> getTopRatedMovies() async {
    final list = await _dbService.getMovies();
    // Ordenar de mayor a menor rating
    final sorted = List<Movie>.from(list)..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted;
  }

  @override
  Future<void> saveMovie(Movie movie) {
    return _dbService.saveMovie(movie);
  }
}

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return MovieRepositoryImpl(dbService);
});
