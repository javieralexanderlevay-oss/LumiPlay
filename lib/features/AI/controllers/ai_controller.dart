import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../movies/controllers/movies_controller.dart';
import '../../../shared/models/movie_model.dart';

class AiState {
  final List<Movie> recommendedMovies;
  final bool isAnalyzing;
  final String? responseText;

  AiState({
    this.recommendedMovies = const [],
    this.isAnalyzing = false,
    this.responseText,
  });

  AiState copyWith({
    List<Movie>? recommendedMovies,
    bool? isAnalyzing,
    String? responseText,
  }) {
    return AiState(
      recommendedMovies: recommendedMovies ?? this.recommendedMovies,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      responseText: responseText ?? this.responseText,
    );
  }
}

class AiNotifier extends StateNotifier<AiState> {
  final Ref _ref;

  AiNotifier(this._ref) : super(AiState());

  Future<void> generateRecommendations(String userPreference) async {
    state = state.copyWith(isAnalyzing: true, responseText: null);
    
    // Simular un procesamiento de IA local
    await Future.delayed(const Duration(seconds: 2));

    final movies = _ref.read(moviesControllerProvider).allMovies;
    List<Movie> matched = [];
    String message = '';

    final prefLower = userPreference.toLowerCase();
    if (prefLower.contains('ciencia') || prefLower.contains('espacio') || prefLower.contains('sueño') || prefLower.contains('sci-fi')) {
      matched = movies.where((m) => m.categoria == 'Ciencia Ficción').toList();
      message = 'He analizado tus gustos sobre ciencia ficción y el espacio. Te recomiendo estas obras maestras basadas en viajes en el tiempo, física cuántica y control mental.';
    } else if (prefLower.contains('accion') || prefLower.contains('batman') || prefLower.contains('pelea') || prefLower.contains('combate')) {
      matched = movies.where((m) => m.categoria == 'Acción').toList();
      message = 'Basado en tu búsqueda de acción y adrenalina, he seleccionado estas opciones de alta tensión que te mantendrán al borde del asiento.';
    } else {
      // Por defecto
      matched = movies.take(2).toList();
      message = 'Aquí tienes algunas recomendaciones generales basadas en las tendencias actuales de CineVerse y tus gustos habituales.';
    }

    state = AiState(
      recommendedMovies: matched,
      isAnalyzing: false,
      responseText: message,
    );
  }
}

final aiControllerProvider = StateNotifierProvider<AiNotifier, AiState>((ref) {
  return AiNotifier(ref);
});
