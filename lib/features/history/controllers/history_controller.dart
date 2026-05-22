import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/history_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class HistoryState {
  final List<HistoryItem> historyItems;
  final bool isLoading;
  final String? errorMessage;

  HistoryState({
    this.historyItems = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  HistoryState copyWith({
    List<HistoryItem>? historyItems,
    bool? isLoading,
    String? errorMessage,
  }) {
    return HistoryState(
      historyItems: historyItems ?? this.historyItems,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class HistoryNotifier extends StateNotifier<HistoryState> {
  final HistoryRepository _historyRepository;
  final Ref _ref;

  HistoryNotifier(this._historyRepository, this._ref) : super(HistoryState()) {
    loadHistory();
  }

  Future<void> loadHistory() async {
    final authState = _ref.read(authControllerProvider);
    final userId = authState.currentUser?.id ?? 1;

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final list = await _historyRepository.getHistoryWithMetadata(userId);
      state = HistoryState(historyItems: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error al cargar historial: $e',
      );
    }
  }

  Future<void> saveProgress(int contenidoId, double progreso, int ultimoSegundo) async {
    final authState = _ref.read(authControllerProvider);
    final userId = authState.currentUser?.id ?? 1;

    await _historyRepository.saveHistory(userId, contenidoId, progreso, ultimoSegundo);
    await loadHistory();
  }

  Future<void> clearAllHistory() async {
    final authState = _ref.read(authControllerProvider);
    final userId = authState.currentUser?.id ?? 1;

    await _historyRepository.clearHistory(userId);
    await loadHistory();
  }
}

final historyControllerProvider = StateNotifierProvider<HistoryNotifier, HistoryState>((ref) {
  final historyRepo = ref.watch(historyRepositoryProvider);
  return HistoryNotifier(historyRepo, ref);
});
