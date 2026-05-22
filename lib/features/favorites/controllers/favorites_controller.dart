import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/favorite_repository.dart';
import '../../../shared/models/movie_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../movies/controllers/movies_controller.dart';

class FavoritesState {
  final List<Movie> favoriteMovies;
  final bool isLoading;
  final String? errorMessage;

  FavoritesState({
    this.favoriteMovies = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  FavoritesState copyWith({
    List<Movie>? favoriteMovies,
    bool? isLoading,
    String? errorMessage,
  }) {
    return FavoritesState(
      favoriteMovies: favoriteMovies ?? this.favoriteMovies,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class FavoritesNotifier extends StateNotifier<FavoritesState> {
  final FavoriteRepository _favoriteRepository;
  final Ref _ref;

  FavoritesNotifier(this._favoriteRepository, this._ref) : super(FavoritesState()) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final authState = _ref.read(authControllerProvider);
    final userId = authState.currentUser?.id ?? 1;

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final list = await _favoriteRepository.getFavoriteMovies(userId);
      state = FavoritesState(favoriteMovies: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error al cargar favoritos: $e',
      );
    }
  }

  Future<void> toggleFavorite(int movieId) async {
    final authState = _ref.read(authControllerProvider);
    final userId = authState.currentUser?.id ?? 1;

    final isFav = await _favoriteRepository.isFavorite(userId, movieId);
    if (isFav) {
      await _favoriteRepository.removeFavorite(userId, movieId);
    } else {
      await _favoriteRepository.addFavorite(userId, movieId);
    }

    // Actualizar estados
    await loadFavorites();
    _ref.read(moviesControllerProvider.notifier).loadMovies();
  }
}

final favoritesControllerProvider = StateNotifierProvider<FavoritesNotifier, FavoritesState>((ref) {
  final favRepo = ref.watch(favoriteRepositoryProvider);
  return FavoritesNotifier(favRepo, ref);
});

final isFavoriteProvider = FutureProvider.family<bool, int>((ref, movieId) async {
  final favRepo = ref.watch(favoriteRepositoryProvider);
  final authState = ref.watch(authControllerProvider);
  final userId = authState.currentUser?.id ?? 1;
  return favRepo.isFavorite(userId, movieId);
});
