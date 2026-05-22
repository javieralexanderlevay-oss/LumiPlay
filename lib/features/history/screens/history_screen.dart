import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/history_controller.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../core/constants/app_colors.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyState = ref.watch(historyControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Historial de Reproducción', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (historyState.historyItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.primary),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.secondary,
                    title: const Text('¿Limpiar Historial?', style: TextStyle(color: Colors.white)),
                    content: const Text(
                      'Esta acción borrará todo el historial de reproducción de tu cuenta permanentemente.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    actions: [
                      TextButton(
                        child: const Text('Cancelar'),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                      TextButton(
                        child: const Text('Limpiar', style: TextStyle(color: AppColors.primary)),
                        onPressed: () {
                          ref.read(historyControllerProvider.notifier).clearAllHistory();
                          Navigator.of(ctx).pop();
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: historyState.isLoading
          ? const LoadingWidget(message: 'Cargando historial...')
          : historyState.errorMessage != null
              ? CustomErrorWidget(
                  message: historyState.errorMessage!,
                  onRetry: () => ref.read(historyControllerProvider.notifier).loadHistory(),
                )
              : historyState.historyItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history_rounded, size: 64, color: AppColors.textSecondary.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          const Text(
                            'Historial Vacío',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Aquí aparecerán las películas y series que comiences a ver.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: historyState.historyItems.length,
                      itemBuilder: (context, index) {
                        final item = historyState.historyItems[index];
                        final movie = item.movie;
                        final history = item.history;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withOpacity(0.05)),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    movie.banner,
                                    width: 100,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                title: Text(
                                  movie.titulo,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      'Visto el: ${history.fecha.day}/${history.fecha.month}/${history.fecha.year}',
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Progreso: ${(history.progreso * 100).toInt()}%',
                                      style: const TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                trailing: CircleAvatar(
                                  backgroundColor: AppColors.primary.withOpacity(0.1),
                                  child: IconButton(
                                    icon: const Icon(Icons.play_arrow_rounded, color: AppColors.primary),
                                    onPressed: () => context.push('/player/${movie.id}'),
                                  ),
                                ),
                              ),
                              // Progreso visual inferior
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
                                child: LinearProgressIndicator(
                                  value: history.progreso,
                                  minHeight: 4,
                                  backgroundColor: Colors.transparent,
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }
}
