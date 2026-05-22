import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../shared/models/history_model.dart';
import '../../../shared/models/movie_model.dart';
import '../../../features/movies/repository/movie_repository.dart';

abstract class HistoryRepository {
  Future<List<HistoryItem>> getHistoryWithMetadata(int userId);
  Future<void> saveHistory(int userId, int contenidoId, double progreso, int ultimoSegundo);
  Future<void> clearHistory(int userId);
}

class HistoryItem {
  final History history;
  final Movie movie;

  HistoryItem(this.history, this.movie);
}

class HistoryRepositoryImpl implements HistoryRepository {
  final DatabaseService _dbService;
  final MovieRepository _movieRepo;

  HistoryRepositoryImpl(this._dbService, this._movieRepo);

  @override
  Future<List<HistoryItem>> getHistoryWithMetadata(int userId) async {
    final list = await _dbService.getHistory(userId);
    final List<HistoryItem> items = [];
    for (var h in list) {
      final movie = await _movieRepo.getMovieById(h.contenidoId);
      if (movie != null) {
        items.add(HistoryItem(h, movie));
      }
    }
    return items;
  }

  @override
  Future<void> saveHistory(int userId, int contenidoId, double progreso, int ultimoSegundo) {
    return _dbService.saveHistory(History.create(
      userId: userId,
      contenidoId: contenidoId,
      progreso: progreso,
      ultimoSegundo: ultimoSegundo,
      fecha: DateTime.now(),
    ));
  }

  @override
  Future<void> clearHistory(int userId) {
    return _dbService.clearHistory(userId);
  }
}

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  final movieRepo = ref.watch(movieRepositoryProvider);
  return HistoryRepositoryImpl(dbService, movieRepo);
});
