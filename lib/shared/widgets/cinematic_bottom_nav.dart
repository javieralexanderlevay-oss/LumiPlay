import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';

class CinematicBottomNav extends StatelessWidget {
  const CinematicBottomNav({super.key});

  int _index(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    if (path == '/') return 0;
    if (path.startsWith('/browse')) return 1;
    if (path.startsWith('/live-tv')) return 2;
    if (path.startsWith('/favorites')) return 3;
    if (path.startsWith('/profile')) return 4;
    return 0;
  }

  void _go(int i, BuildContext context) {
    const routes = ['/', '/browse', '/live-tv', '/favorites', '/profile'];
    context.go(routes[i]);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _index(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        border: const Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _item(context, 0, Icons.home_rounded, 'Inicio', selected),
              _item(context, 1, Icons.explore_rounded, 'Explorar', selected),
              _live(context, 2, selected),
              _item(context, 3, Icons.bookmark_rounded, 'Mi lista', selected),
              _item(context, 4, Icons.person_rounded, 'Perfil', selected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    int i,
    IconData icon,
    String label,
    int selected,
  ) {
    final on = selected == i;
    return InkWell(
      onTap: () => _go(i, context),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: on ? AppColors.primary.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: on ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                color: on ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _live(BuildContext context, int i, int selected) {
    final on = selected == i;
    return InkWell(
      onTap: () => _go(i, context),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: on ? AppColors.liveGradient : null,
          color: on ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.sensors_rounded,
                  size: 24,
                  color: on ? Colors.white : AppColors.textMuted,
                ),
                if (!on)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.live,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'En vivo',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: on ? Colors.white : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
