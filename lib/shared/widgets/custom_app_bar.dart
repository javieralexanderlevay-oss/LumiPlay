import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showActions;

  const CustomAppBar({
    super.key,
    this.title = 'CineVerse',
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background.withValues(alpha: 0.95),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.background.withValues(alpha: 0.98),
              AppColors.surface.withValues(alpha: 0.9),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
      title: Row(
        children: [
          // Logo with glow effect
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.45),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.play_circle_filled_rounded,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (bounds) => AppColors.brandGradient.createShader(bounds),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
      actions: showActions
          ? [
              // AI Recommendations
              _AppBarAction(
                icon: Icons.psychology_rounded,
                color: AppColors.accent,
                tooltip: 'Recomendaciones IA',
                onTap: () => context.push('/ai-recommendations'),
              ),
              // Notifications
              _AppBarAction(
                icon: Icons.notifications_none_rounded,
                color: Colors.white,
                tooltip: 'Notificaciones',
                onTap: () => context.push('/notifications'),
                showBadge: true,
              ),
              const SizedBox(width: 8),
            ]
          : null,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _AppBarAction extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;
  final bool showBadge;

  const _AppBarAction({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
    this.showBadge = false,
  });

  @override
  State<_AppBarAction> createState() => _AppBarActionState();
}

class _AppBarActionState extends State<_AppBarAction> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _isHovered
              ? Colors.white.withOpacity(0.1)
              : Colors.transparent,
        ),
        child: Stack(
          children: [
            IconButton(
              icon: Icon(widget.icon, color: widget.color),
              tooltip: widget.tooltip,
              onPressed: widget.onTap,
            ),
            if (widget.showBadge)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.background,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
