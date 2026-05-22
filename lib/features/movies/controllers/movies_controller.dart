import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/movie_repository.dart';
import '../../../shared/models/movie_model.dart';

class MoviesState {
  final List<Movie> allMovies;
  final List<Movie> trendingMovies;
  final List<Movie> featuredMovies;
  final List<Movie> topRatedMovies;
  final bool isLoading;
  final String? errorMessage;

  MoviesState({
    this.allMovies = const [],
    this.trendingMovies = const [],
    this.featuredMovies = const [],
    this.topRatedMovies = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  MoviesState copyWith({
    List<Movie>? allMovies,
    List<Movie>? trendingMovies,
    List<Movie>? featuredMovies,
    List<Movie>? topRatedMovies,
    bool? isLoading,
    String? errorMessage,
  }) {
    return MoviesState(
      allMovies: allMovies ?? this.allMovies,
      trendingMovies: trendingMovies ?? this.trendingMovies,
      featuredMovies: featuredMovies ?? this.featuredMovies,
      topRatedMovies: topRatedMovies ?? this.topRatedMovies,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class MoviesNotifier extends StateNotifier<MoviesState> {
  final MovieRepository _movieRepository;

  MoviesNotifier(this._movieRepository) : super(MoviesState()) {
    loadMovies();
  }

  Future<void> loadMovies() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final all = await _movieRepository.getMovies();
      final trending = await _movieRepository.getTrendingMovies();
      final featured = await _movieRepository.getFeaturedMovies();
      final topRated = await _movieRepository.getTopRatedMovies();

      state = MoviesState(
        allMovies: all,
        trendingMovies: trending,
        featuredMovies: featured,
        topRatedMovies: topRated,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error al cargar películas: $e',
      );
    }
  }

  Future<void> toggleFavorite(int movieId) async {
    final movie = state.allMovies.firstWhere((m) => m.id == movieId);
    movie.favorito = !movie.favorito;
    await _movieRepository.saveMovie(movie);
    await loadMovies(); // Recargar datos
  }
}

final moviesControllerProvider = StateNotifierProvider<MoviesNotifier, MoviesState>((ref) {
  final movieRepo = ref.watch(movieRepositoryProvider);
  return MoviesNotifier(movieRepo);
});

// Provider para obtener una película individual por ID
final movieDetailProvider = FutureProvider.family<Movie?, int>((ref, id) {
  final movieRepo = ref.watch(movieRepositoryProvider);
  return movieRepo.getMovieById(id);
});
