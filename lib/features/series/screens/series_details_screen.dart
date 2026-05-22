import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/series_controller.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../core/constants/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SeriesDetailsScreen extends ConsumerWidget {
  final int seriesId;

  const SeriesDetailsScreen({super.key, required this.seriesId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seriesDetailAsync = ref.watch(seriesDetailProvider(seriesId));
    final episodesAsync = ref.watch(episodesProvider(seriesId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: seriesDetailAsync.when(
        data: (series) {
          if (series == null) {
            return const CustomErrorWidget(message: 'Serie no encontrada.');
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: AppColors.background,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.favorite_border_rounded, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: CachedNetworkImage(
                    imageUrl: series.banner,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: AppColors.secondary),
                    errorWidget: (context, url, error) => const Icon(Icons.error_outline),
                  ),
                ),
              ),
              
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        series.titulo,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${series.temporadas} Temporadas  •  Drama, Suspenso',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        series.descripcion,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      const Text(
                        'Episodios',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),

              // List of episodes
              episodesAsync.when(
                data: (episodes) {
                  if (episodes.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('No hay episodios cargados para esta serie.'),
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final ep = episodes[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: Container(
                              width: 80,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.black26,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Center(
                                child: Icon(Icons.play_circle_filled_rounded, color: AppColors.primary),
                              ),
                            ),
                            title: Text(
                              'E${ep.numero}. ${ep.titulo}',
                              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              ep.duracion,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                            onTap: () {
                              // Play episode (using video player screen with movieId, we can extend video player to play episode)
                              context.push('/player/1'); // Mock play inception video
                            },
                          ),
                        );
                      },
                      childCount: episodes.length,
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(child: LoadingWidget()),
                error: (e, _) => SliverToBoxAdapter(child: Text('Error al cargar episodios: $e')),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Cargando detalles de serie...'),
        error: (err, _) => CustomErrorWidget(message: 'Error: $err'),
      ),
    );
  }
}
