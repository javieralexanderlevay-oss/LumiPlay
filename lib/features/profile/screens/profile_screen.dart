import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../shared/widgets/premium_button.dart';
import '../../../shared/widgets/firebase_status_banner.dart';
import '../../../core/constants/app_colors.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: ElevatedButton(
            onPressed: () => context.go('/login'),
            child: const Text('Inicia Sesión'),
          ),
        ),
      );
    }

    final isPremium = user.plan == 'premium';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mi Perfil', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            const FirebaseStatusBanner(),
            if (authState.usesFirebase)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.verified_user_rounded,
                        size: 16, color: AppColors.accentCyan),
                    const SizedBox(width: 6),
                    Text(
                      'Cuenta sincronizada con Firebase',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.accentCyan.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            // User card/avatar
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 54,
                    backgroundColor: isPremium ? AppColors.accent : AppColors.secondary,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(user.avatar),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.nombre,
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Chip(
                    label: Text(
                      isPremium ? 'PLAN PREMIUM' : 'PLAN GRATUITO',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    backgroundColor: isPremium ? AppColors.accent : AppColors.secondary,
                    labelStyle: TextStyle(color: isPremium ? Colors.black : Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            if (!isPremium) ...[
              const PremiumButton(height: 54),
              const SizedBox(height: 24),
            ],

            // Action list
            _buildProfileTile(
              context,
              icon: Icons.history_rounded,
              title: 'Historial de Reproducción',
              onTap: () => context.push('/history'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.bookmark_rounded,
              title: 'Mi Lista',
              onTap: () => context.go('/favorites'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.live_tv_rounded,
              title: 'TV en Vivo',
              onTap: () => context.go('/live-tv'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.explore_rounded,
              title: 'Explorar catálogo',
              onTap: () => context.go('/browse'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.download_rounded,
              title: 'Descargas',
              onTap: () => context.push('/downloads'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.psychology_rounded,
              title: 'Recomendaciones IA',
              onTap: () => context.push('/ai-recommendations'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.family_restroom_rounded,
              title: 'Control Parental',
              onTap: () => context.push('/parental-control'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.groups_rounded,
              title: 'Watch Party',
              onTap: () => context.push('/watch-party'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.notifications_rounded,
              title: 'Notificaciones',
              onTap: () => context.push('/notifications'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.settings_rounded,
              title: 'Configuración',
              onTap: () => context.push('/settings'),
            ),
            _buildProfileTile(
              context,
              icon: Icons.admin_panel_settings_rounded,
              title: 'Portal de Administrador',
              onTap: () => context.push('/admin/login'),
            ),
            
            const SizedBox(height: 24),
            
            // Logout
            ElevatedButton(
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
              child: const Text('Cerrar Sesión', style: TextStyle(color: AppColors.primary)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white70),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        onTap: onTap,
      ),
    );
  }
}
