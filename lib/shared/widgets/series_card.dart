import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/series_model.dart';
import 'poster_widget.dart';
import '../../core/constants/app_colors.dart';

class SeriesCard extends StatefulWidget {
  final Series series;
  final double width;
  final double height;

  const SeriesCard({
    super.key,
    required this.series,
    this.width = 130,
    this.height = 190,
  });

  @override
  State<SeriesCard> createState() => _SeriesCardState();
}

class _SeriesCardState extends State<SeriesCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final series = widget.series;
    final matchPercent = 90 + (series.id * 2) % 10;
    final views = (5.2 + (series.id * 2.1) % 18).toStringAsFixed(1);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => context.push('/series/${series.id}'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          width: widget.width,
          margin: const EdgeInsets.only(right: 12),
          transform: _isHovered
              ? (Matrix4.identity()..scale(1.05, 1.05))
              : Matrix4.identity(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster with overlay on hover
              Stack(
                children: [
                  Hero(
                    tag: 'series-poster-${series.id}',
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: _isHovered
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                      child: PosterWidget(
                        imageUrl: series.poster,
                        width: widget.width,
                        height: widget.height,
                      ),
                    ),
                  ),
                  // Hover play icon overlay
                  if (_isHovered)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black.withOpacity(0.4),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.play_circle_fill_rounded,
                            color: Colors.white,
                            size: 44,
                          ),
                        ),
                      ),
                    ),
                  // Season badge top-left
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${series.temporadas} Temp.',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Title
              Text(
                series.titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              // Match percentage
              Row(
                children: [
                  Text(
                    '$matchPercent% coincidencia',
                    style: const TextStyle(
                      color: Color(0xFF46D369),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              // Views
              Row(
                children: [
                  Icon(Icons.visibility_rounded,
                      color: AppColors.textSecondary.withOpacity(0.6),
                      size: 12),
                  const SizedBox(width: 4),
                  Text(
                    '${views}K vistas',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
