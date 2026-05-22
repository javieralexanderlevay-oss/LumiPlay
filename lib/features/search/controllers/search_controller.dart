import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../movies/repository/movie_repository.dart';
import '../../series/repository/series_repository.dart';
import '../../../shared/models/movie_model.dart';
import '../../../shared/models/series_model.dart';

class SearchSearchResult {
  final List<Movie> movies;
  final List<Series> series;

  const SearchSearchResult({
    this.movies = const [],
    this.series = const [],
  });

  bool get isEmpty => movies.isEmpty && series.isEmpty;
}

class SearchState {
  final String query;
  final SearchSearchResult results;
  final bool isLoading;
  final String? errorMessage;
  final List<String> recentSearches;
  final String? selectedCategory;

  SearchState({
    this.query = '',
    this.results = const SearchSearchResult(),
    this.isLoading = false,
    this.errorMessage,
    this.recentSearches = const ['Inception', 'Stranger Things', 'Interstellar'],
    this.selectedCategory,
  });

  SearchState copyWith({
    String? query,
    SearchSearchResult? results,
    bool? isLoading,
    String? errorMessage,
    List<String>? recentSearches,
    String? selectedCategory,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      recentSearches: recentSearches ?? this.recentSearches,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  final MovieRepository _movieRepository;
  final SeriesRepository _seriesRepository;

  SearchNotifier(this._movieRepository, this._seriesRepository) : super(SearchState());

  void setCategory(String? category) {
    state = state.copyWith(selectedCategory: category);
    search(state.query);
  }

  Future<void> search(String query) async {
    state = state.copyWith(query: query, isLoading: true, errorMessage: null);

    try {
      if (query.trim().isEmpty && state.selectedCategory == null) {
        state = state.copyWith(
          results: const SearchSearchResult(),
          isLoading: false,
        );
        return;
      }

      final allMovies = await _movieRepository.getMovies();
      final allSeries = await _seriesRepository.getSeriesList();

      final filteredMovies = allMovies.where((movie) {
        final matchesQuery = query.isEmpty ||
            movie.titulo.toLowerCase().contains(query.toLowerCase()) ||
            movie.descripcion.toLowerCase().contains(query.toLowerCase()) ||
            movie.categoria.toLowerCase().contains(query.toLowerCase());

        final matchesCategory = state.selectedCategory == null ||
            movie.categoria.toLowerCase() == state.selectedCategory!.toLowerCase();

        return matchesQuery && matchesCategory;
      }).toList();

      final filteredSeries = allSeries.where((series) {
        final matchesQuery = query.isEmpty ||
            series.titulo.toLowerCase().contains(query.toLowerCase()) ||
            series.descripcion.toLowerCase().contains(query.toLowerCase());

        // Series model does not have a formal 'categoria' field, but we can treat it as matching query if query is empty
        final matchesCategory = state.selectedCategory == null; // category filter applies mainly to movies in this simple model

        return matchesQuery && matchesCategory;
      }).toList();

      state = state.copyWith(
        results: SearchSearchResult(
          movies: filteredMovies,
          series: filteredSeries,
        ),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error en la búsqueda: $e',
      );
    }
  }

  void addRecentSearch(String search) {
    if (search.trim().isEmpty) return;
    final current = List<String>.from(state.recentSearches);
    current.remove(search);
    current.insert(0, search);
    if (current.length > 5) {
      current.removeLast();
    }
    state = state.copyWith(recentSearches: current);
  }

  void clearRecentSearches() {
    state = state.copyWith(recentSearches: const []);
  }

  void removeRecentSearch(String search) {
    final current = List<String>.from(state.recentSearches)..remove(search);
    state = state.copyWith(recentSearches: current);
  }
}

final searchControllerProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  final movieRepo = ref.watch(movieRepositoryProvider);
  final seriesRepo = ref.watch(seriesRepositoryProvider);
  return SearchNotifier(movieRepo, seriesRepo);
});
