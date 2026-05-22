import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/movies_controller.dart';
import '../../favorites/controllers/favorites_controller.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../core/constants/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MovieDetailsScreen extends ConsumerWidget {
  final int movieId;

  const MovieDetailsScreen({super.key, required this.movieId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movieDetailAsync = ref.watch(movieDetailProvider(movieId));
    final isFavoriteAsync = ref.watch(isFavoriteProvider(movieId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: movieDetailAsync.when(
        data: (movie) {
          if (movie == null) {
            return const CustomErrorWidget(message: 'Película no encontrada.');
          }

          return CustomScrollView(
            slivers: [
              // Banner header with back button and favorite option
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: AppColors.background,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  isFavoriteAsync.when(
                    data: (isFav) => IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: isFav ? AppColors.primary : Colors.white,
                      ),
                      onPressed: () {
                        ref.read(favoritesControllerProvider.notifier).toggleFavorite(movie.id);
                        ref.invalidate(isFavoriteProvider(movie.id));
                      },
                    ),
                    loading: () => const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                    error: (_, __) => const Icon(Icons.error_outline),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share_rounded, color: Colors.white),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Enlace copiado al portapapeles')),
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: movie.banner,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(color: AppColors.secondary),
                        errorWidget: (context, url, error) => const Icon(Icons.error_outline),
                      ),
                      // Gradient shadow overlay
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black54,
                              Colors.transparent,
                              AppColors.background,
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Movie Details Info
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        movie.titulo,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Category, duration, rating, year
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              movie.categoria,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.access_time_rounded, color: AppColors.textSecondary, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            movie.duracion,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.star_rounded, color: AppColors.accent, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            movie.rating.toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Play button
                      ElevatedButton.icon(
                        onPressed: () => context.push('/player/${movie.id}'),
                        icon: const Icon(Icons.play_arrow_rounded, size: 24, color: Colors.white),
                        label: const Text('Reproducir Ahora'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Description
                      const Text(
                        'Sinopsis',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        movie.descripcion,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Trailer section
                      const Text(
                        'Ver Tráiler Oficial',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => context.push('/player/${movie.id}'),
                        child: Container(
                          height: 180,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white10),
                            image: DecorationImage(
                              image: CachedNetworkImageProvider(movie.banner),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: const Center(
                            child: CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Cargando detalles...'),
        error: (err, _) => CustomErrorWidget(message: 'Ocurrió un error: $err'),
      ),
    );
  }
}
