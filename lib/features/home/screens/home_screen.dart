import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../movies/controllers/movies_controller.dart';
import '../../history/controllers/history_controller.dart';
import '../../series/controllers/series_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/search_bar_premium.dart';
import '../../../shared/widgets/carousel_widget.dart';
import '../../../shared/widgets/series_card.dart';
import '../../../shared/widgets/continue_watching_card.dart';
import '../../../shared/widgets/premium_button.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../core/constants/app_colors.dart';
import '../../tv/controllers/tv_controller.dart';
import '../../tv/models/tv_channel_model.dart';
import '../../tv/screens/live_tv_screen.dart';
import '../../../shared/models/movie_model.dart';
import '../../../shared/widgets/firebase_status_banner.dart';
import '../../../shared/widgets/quick_hub_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moviesState = ref.watch(moviesControllerProvider);
    final seriesState = ref.watch(seriesControllerProvider);
    final historyState = ref.watch(historyControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final tvState = ref.watch(tvControllerProvider);

    if (moviesState.isLoading || seriesState.isLoading) {
      return const Scaffold(
        appBar: CustomAppBar(),
        body: LoadingWidget(message: 'Cargando tu universo cinematográfico...'),
      );
    }

    if (moviesState.errorMessage != null) {
      return Scaffold(
        appBar: const CustomAppBar(),
        body: CustomErrorWidget(
          message: moviesState.errorMessage!,
          onRetry: () {
            ref.read(moviesControllerProvider.notifier).loadMovies();
            ref.read(seriesControllerProvider.notifier).loadSeries();
          },
        ),
      );
    }

    final welcomeName = authState.currentUser?.nombre ?? 'Cinephile';
    final userPlan = authState.currentUser?.plan ?? 'free';

    return Scaffold(
      appBar: const CustomAppBar(),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.read(moviesControllerProvider.notifier).loadMovies();
          ref.read(seriesControllerProvider.notifier).loadSeries();
          ref.read(historyControllerProvider.notifier).loadHistory();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FirebaseStatusBanner(),
              // Welcome header and Premium indicator
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hola, $welcomeName 👋',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '¿Qué quieres ver hoy?',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (userPlan != 'premium') const PremiumButton(),
                  ],
                ),
              ),

              // Search Bar shortcut
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: GestureDetector(
                  onTap: () => context.push('/search'),
                  child: const AbsorbPointer(
                    child: SearchBarPremium(
                      hintText: 'Buscar películas, series, géneros...',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Hub rápido: Películas · Series · TV · Watch Party · IA
              SizedBox(
                height: 118,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    QuickHubCard(
                      label: 'Películas',
                      icon: Icons.movie_rounded,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE50914), Color(0xFF7C1A1A)],
                      ),
                      onTap: () => context.push('/search?query=película'),
                    ),
                    QuickHubCard(
                      label: 'Series',
                      icon: Icons.tv_rounded,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C4DFF), Color(0xFF4527A0)],
                      ),
                      onTap: () => context.push('/search?query=serie'),
                    ),
                    QuickHubCard(
                      label: 'TV en vivo',
                      icon: Icons.sensors_rounded,
                      gradient: AppColors.liveGradient,
                      badge: 'LIVE',
                      onTap: () => context.go('/live-tv'),
                    ),
                    QuickHubCard(
                      label: 'Watch Party',
                      icon: Icons.groups_rounded,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00BFA5), Color(0xFF00695C)],
                      ),
                      onTap: () => context.push('/watch-party'),
                    ),
                    QuickHubCard(
                      label: 'IA',
                      icon: Icons.auto_awesome_rounded,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFB300), Color(0xFFFF6F00)],
                      ),
                      onTap: () => context.push('/ai-recommendations'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Featured Carousel
              CarouselWidget(movies: moviesState.featuredMovies),
              const SizedBox(height: 28),

              // Continuar viendo (Playback History)
              if (historyState.historyItems.isNotEmpty) ...[
                _buildSectionHeader(
                  context,
                  icon: Icons.play_circle_outline_rounded,
                  title: 'Continuar Viendo',
                  onSeeAll: () => context.push('/history'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 210,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: historyState.historyItems.length,
                    itemBuilder: (context, index) {
                      final item = historyState.historyItems[index];
                      return ContinueWatchingCard(
                        movie: item.movie,
                        progreso: item.history.progreso,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
              ],

              // TV en Vivo - En el Aire Section
              if (tvState.channels.isNotEmpty) ...[
                _buildSectionHeader(
                  context,
                  icon: Icons.live_tv_rounded,
                  iconColor: AppColors.primary,
                  title: 'TV en Vivo',
                  subtitle: 'En el Aire',
                  onSeeAll: () => context.go('/live-tv'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 130,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: tvState.channels.length,
                    itemBuilder: (context, index) {
                      final ch = tvState.channels[index];
                      return _TvChannelMiniCard(
                        channel: ch,
                        onTap: () {
                          ref.read(tvControllerProvider.notifier).selectChannel(ch);
                          context.go('/live-tv');
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
              ],

              // Tendencias (Trending Movies) - Top 10
              _buildSectionHeader(
                context,
                icon: Icons.trending_up_rounded,
                iconColor: AppColors.primary,
                title: 'Top 10 Tendencias',
                subtitle: 'Lo más visto hoy',
                onSeeAll: () => context.push('/search'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 210,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: moviesState.trendingMovies.length,
                  itemBuilder: (context, index) {
                    final movie = moviesState.trendingMovies[index];
                    return Top10MovieCard(movie: movie, rank: index + 1);
                  },
                ),
              ),
              const SizedBox(height: 28),

              // Series Destacadas
              _buildSectionHeader(
                context,
                icon: Icons.tv_rounded,
                title: 'Series Destacadas',
                subtitle: 'Maratón perfecto',
                onSeeAll: () => context.push('/search'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 260,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: seriesState.seriesList.length,
                  itemBuilder: (context, index) {
                    final series = seriesState.seriesList[index];
                    return SeriesCard(series: series);
                  },
                ),
              ),
              const SizedBox(height: 28),

              // Categorías Rápidas
              _buildSectionHeader(
                context,
                icon: Icons.category_rounded,
                title: 'Explorar Categorías',
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  children: [
                    _CategoryChip(label: 'Ciencia Ficción', icon: Icons.rocket_launch_rounded, color: const Color(0xFF6366F1)),
                    _CategoryChip(label: 'Acción', icon: Icons.local_fire_department_rounded, color: const Color(0xFFEF4444)),
                    _CategoryChip(label: 'Aventura', icon: Icons.explore_rounded, color: const Color(0xFF22C55E)),
                    _CategoryChip(label: 'Fantasía', icon: Icons.auto_awesome_rounded, color: const Color(0xFFA855F7)),
                    _CategoryChip(label: 'Drama', icon: Icons.theater_comedy_rounded, color: const Color(0xFFF59E0B)),
                    _CategoryChip(label: 'Comedia', icon: Icons.sentiment_very_satisfied_rounded, color: const Color(0xFF14B8A6)),
                    _CategoryChip(label: 'Terror', icon: Icons.visibility_off_rounded, color: const Color(0xFF64748B)),
                    _CategoryChip(label: 'Romance', icon: Icons.favorite_rounded, color: const Color(0xFFEC4899)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// Reusable section header with icon, title, optional subtitle, and "Ver todo" link
  Widget _buildSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Color iconColor = Colors.white70,
    VoidCallback? onSeeAll,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary.withOpacity(0.7),
                    ),
                  ),
              ],
            ),
          ),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ver todo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary.withOpacity(0.9),
                    size: 18,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ---------- TV Channel Mini Card ----------
class _TvChannelMiniCard extends StatefulWidget {
  final TvChannel channel;
  final VoidCallback onTap;

  const _TvChannelMiniCard({required this.channel, required this.onTap});

  @override
  State<_TvChannelMiniCard> createState() => _TvChannelMiniCardState();
}

class _TvChannelMiniCardState extends State<_TvChannelMiniCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final ch = widget.channel;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 200,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered
                  ? AppColors.primary.withOpacity(0.6)
                  : AppColors.border,
              width: 1.5,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.15),
                      blurRadius: 12,
                    ),
                  ]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                // Background poster
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.35,
                    child: Image.network(
                      ch.logoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: AppColors.secondary),
                    ),
                  ),
                ),
                // Gradient Overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.9),
                          Colors.black38,
                          Colors.transparent,
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                ),
                // Info
                Positioned(
                  bottom: 8,
                  left: 10,
                  right: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ch.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (ch.isPremium)
                            Container(
                              margin: const EdgeInsets.only(left: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                gradient: AppColors.premiumGradient,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'PREMIUM',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 7,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ch.currentProgram,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Live pulsing badge
                const Positioned(
                  top: 8,
                  right: 8,
                  child: LiveIndicator(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- Category Chip ----------
class _CategoryChip extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  State<_CategoryChip> createState() => _CategoryChipState();
}

class _CategoryChipState extends State<_CategoryChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          // Category filter
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: _isHovered
                ? LinearGradient(
                    colors: [
                      widget.color.withOpacity(0.3),
                      widget.color.withOpacity(0.1),
                    ],
                  )
                : null,
            color: _isHovered ? null : AppColors.secondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered
                  ? widget.color.withOpacity(0.5)
                  : AppColors.border,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: widget.color, size: 16),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  color: _isHovered ? Colors.white : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Top 10 Movie Card with Giant Rank Number ----------
class Top10MovieCard extends StatefulWidget {
  final Movie movie;
  final int rank;

  const Top10MovieCard({super.key, required this.movie, required this.rank});

  @override
  State<Top10MovieCard> createState() => _Top10MovieCardState();
}

class _Top10MovieCardState extends State<Top10MovieCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => context.push('/movie/${widget.movie.id}'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(right: 16),
          width: 160,
          transform: _isHovered
              ? (Matrix4.identity()..scale(1.05, 1.05))
              : Matrix4.identity(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Movie poster shifted right
              Positioned(
                top: 5,
                right: 0,
                bottom: 5,
                width: 120,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: _isHovered
                            ? AppColors.primary.withOpacity(0.3)
                            : Colors.black.withOpacity(0.5),
                        blurRadius: _isHovered ? 16 : 6,
                        offset: const Offset(2, 2),
                      ),
                    ],
                    border: Border.all(
                      color: _isHovered
                          ? AppColors.primary.withOpacity(0.4)
                          : Colors.white.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        widget.movie.poster,
                        fit: BoxFit.cover,
                        errorBuilder: (context, _, __) => Container(
                          color: AppColors.secondary,
                          child: const Center(
                            child: Icon(Icons.movie,
                                color: Colors.white54, size: 28),
                          ),
                        ),
                      ),
                      // Hover play overlay
                      if (_isHovered)
                        Container(
                          color: Colors.black.withOpacity(0.4),
                          child: const Center(
                            child: Icon(
                              Icons.play_circle_fill_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Netflix-style gigantic outline rank number
              Positioned(
                left: 0,
                bottom: -15,
                child: Stack(
                  children: [
                    Text(
                      '${widget.rank}',
                      style: TextStyle(
                        fontSize: 110,
                        fontWeight: FontWeight.w900,
                        height: 0.9,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 5.0
                          ..color = _isHovered
                              ? AppColors.primary.withOpacity(0.6)
                              : const Color(0xFF404040),
                      ),
                    ),
                    Text(
                      '${widget.rank}',
                      style: const TextStyle(
                        fontSize: 110,
                        fontWeight: FontWeight.w900,
                        height: 0.9,
                        color: AppColors.background,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
