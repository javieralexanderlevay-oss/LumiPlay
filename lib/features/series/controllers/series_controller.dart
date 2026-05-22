import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/series_repository.dart';
import '../../../shared/models/series_model.dart';
import '../../../shared/models/episode_model.dart';

class SeriesState {
  final List<Series> seriesList;
  final bool isLoading;
  final String? errorMessage;

  SeriesState({
    this.seriesList = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  SeriesState copyWith({
    List<Series>? seriesList,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SeriesState(
      seriesList: seriesList ?? this.seriesList,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class SeriesNotifier extends StateNotifier<SeriesState> {
  final SeriesRepository _seriesRepository;

  SeriesNotifier(this._seriesRepository) : super(SeriesState()) {
    loadSeries();
  }

  Future<void> loadSeries() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final list = await _seriesRepository.getSeriesList();
      state = SeriesState(seriesList: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error al cargar series: $e',
      );
    }
  }
}

final seriesControllerProvider = StateNotifierProvider<SeriesNotifier, SeriesState>((ref) {
  final seriesRepo = ref.watch(seriesRepositoryProvider);
  return SeriesNotifier(seriesRepo);
});

// Provider para obtener una serie individual por ID
final seriesDetailProvider = FutureProvider.family<Series?, int>((ref, id) {
  final seriesRepo = ref.watch(seriesRepositoryProvider);
  return seriesRepo.getSeriesById(id);
});

// Provider para obtener los episodios de una serie por su ID
final episodesProvider = FutureProvider.family<List<Episode>, int>((ref, seriesId) {
  final seriesRepo = ref.watch(seriesRepositoryProvider);
  return seriesRepo.getEpisodes(seriesId);
});
