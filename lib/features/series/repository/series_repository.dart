import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../shared/models/series_model.dart';
import '../../../shared/models/episode_model.dart';

abstract class SeriesRepository {
  Future<List<Series>> getSeriesList();
  Future<Series?> getSeriesById(int id);
  Future<List<Episode>> getEpisodes(int seriesId);
  Future<void> saveSeries(Series series);
  Future<void> saveEpisode(Episode episode);
}

class SeriesRepositoryImpl implements SeriesRepository {
  final DatabaseService _dbService;

  SeriesRepositoryImpl(this._dbService);

  @override
  Future<List<Series>> getSeriesList() {
    return _dbService.getSeries();
  }

  @override
  Future<Series?> getSeriesById(int id) {
    return _dbService.getSeriesById(id);
  }

  @override
  Future<List<Episode>> getEpisodes(int seriesId) {
    return _dbService.getEpisodes(seriesId);
  }

  @override
  Future<void> saveSeries(Series series) {
    return _dbService.saveSeries(series);
  }

  @override
  Future<void> saveEpisode(Episode episode) {
    return _dbService.saveEpisode(episode);
  }
}

final seriesRepositoryProvider = Provider<SeriesRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return SeriesRepositoryImpl(dbService);
});
