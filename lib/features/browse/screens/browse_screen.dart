import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/content_section_header.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/firebase_status_banner.dart';
import '../../movies/controllers/movies_controller.dart';
import '../../series/controllers/series_controller.dart';
import '../../../shared/widgets/movie_card.dart';
import '../../../shared/widgets/series_card.dart';

class BrowseScreen extends ConsumerWidget {
  const BrowseScreen({super.key});

  static const _genres = [
    ('Acción', Icons.local_fire_department_rounded, AppColors.primary),
    ('Ciencia Ficción', Icons.rocket_launch_rounded, AppColors.accent),
    ('Drama', Icons.theater_comedy_rounded, AppColors.accentCyan),
    ('Terror', Icons.nightlight_round, Color(0xFF6A1B9A)),
    ('Comedia', Icons.sentiment_very_satisfied_rounded, Color(0xFFFFB300)),
    ('Documental', Icons.menu_book_rounded, Color(0xFF43A047)),
    ('Infantil', Icons.child_care_rounded, Color(0xFF29B6F6)),
    ('Deportes', Icons.sports_soccer_rounded, Color(0xFFE64A19)),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movies = ref.watch(moviesControllerProvider).allMovies;
    final series = ref.watch(seriesControllerProvider).seriesList;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Explorar'),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: FirebaseStatusBanner()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                readOnly: true,
                onTap: () => context.push('/search'),
                decoration: InputDecoration(
                  hintText: 'Buscar películas, series, canales...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    onPressed: () => context.push('/search'),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ContentSectionHeader(
              title: 'Géneros',
              subtitle: 'Encuentra tu próxima obsesión',
              icon: Icons.grid_view_rounded,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.4,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final g = _genres[i];
                  return Material(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => context.push('/search?query=${g.$1}'),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            Icon(g.$2, color: g.$3, size: 26),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                g.$1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                childCount: _genres.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ContentSectionHeader(
              title: 'Películas',
              onSeeAll: () => context.push('/search?query=película'),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: movies.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: MovieCard(movie: movies[i]),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ContentSectionHeader(
              title: 'Series',
              onSeeAll: () => context.push('/search?query=serie'),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                itemCount: series.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SeriesCard(series: series[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
