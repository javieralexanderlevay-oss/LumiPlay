import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/admin_auth_controller.dart';
import '../controllers/admin_dashboard_controller.dart';
import '../../../shared/widgets/glass_card.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(adminAuthControllerProvider);
    final dashboardState = ref.watch(adminDashboardControllerProvider);

    // Si la sesión no está activa, redirigir a Login de Admin
    if (!authState.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/admin/login');
      });
      return const Scaffold(backgroundColor: AppColors.background, body: Center(child: CircularProgressIndicator()));
    }

    final adminName = authState.currentAdmin?.nombre ?? 'Administrador';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.go('/profile'),
        ),
        title: const Text(
          'Panel de Control',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.primary),
            tooltip: 'Cerrar Sesión Admin',
            onPressed: () async {
              await ref.read(adminAuthControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go('/profile');
              }
            },
          ),
        ],
      ),
      body: dashboardState.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: () => ref.read(adminDashboardControllerProvider.notifier).loadDashboardData(),
              color: AppColors.primary,
              backgroundColor: AppColors.secondary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cabecera Bienvenida
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.accent.withOpacity(0.2),
                          child: const Icon(Icons.security, color: AppColors.accent, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bienvenido, $adminName',
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Sesión de Administrador Autorizada',
                                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ).animate().fadeIn().slideY(begin: -0.1),
                    const SizedBox(height: 28),

                    // Grid de Métricas del Sistema
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.4,
                      children: [
                        _buildMetricCard(
                          title: 'Usuarios Activos',
                          value: dashboardState.totalUsersCount.toString(),
                          icon: Icons.people_outline,
                          color: Colors.blueAccent,
                        ),
                        _buildMetricCard(
                          title: 'Suscriptores Premium',
                          value: dashboardState.premiumSubscribersCount.toString(),
                          icon: Icons.star_border,
                          color: AppColors.accent,
                        ),
                        _buildMetricCard(
                          title: 'Películas & Series',
                          value: (dashboardState.totalMoviesCount + dashboardState.totalSeriesCount).toString(),
                          icon: Icons.movie_outlined,
                          color: Colors.purpleAccent,
                        ),
                        _buildMetricCard(
                          title: 'Watch Parties Activas',
                          value: dashboardState.activeRoomsCount.toString(),
                          icon: Icons.live_tv,
                          color: Colors.greenAccent,
                        ),
                      ],
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 28),

                    // Sección de Gráficos Interactivos de Carga
                    const Text(
                      'Actividad de Reproducción (Simulada)',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 12),
                    _buildActivityChartCard().animate().fadeIn(delay: 250.ms),
                    const SizedBox(height: 28),

                    // Menú de Herramientas del Administrador
                    const Text(
                      'Herramientas de Gestión',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ).animate().fadeIn(delay: 300.ms),
                    const SizedBox(height: 12),
                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildToolTile(
                          context,
                          title: 'Catálogo Multimedia',
                          subtitle: 'Añadir, editar o eliminar películas y series',
                          icon: Icons.video_library_outlined,
                          color: AppColors.primary,
                          route: '/admin/movies-crud',
                        ),
                        _buildToolTile(
                          context,
                          title: 'Control de Usuarios y Planes',
                          subtitle: 'Cambiar planes de suscripción y ver PIN de control parental',
                          icon: Icons.manage_accounts_outlined,
                          color: Colors.blueAccent,
                          route: '/admin/users',
                        ),
                        _buildToolTile(
                          context,
                          title: 'Moderador en Vivo (Watch Party)',
                          subtitle: 'Monitorear y forzar el cierre de salas de streaming en vivo',
                          icon: Icons.groups_outlined,
                          color: Colors.greenAccent,
                          route: '/admin/party-moderator',
                        ),
                        _buildToolTile(
                          context,
                          title: 'Difusión de Avisos Globales',
                          subtitle: 'Redactar y transmitir notificaciones a todos los usuarios',
                          icon: Icons.campaign_outlined,
                          color: AppColors.accent,
                          route: '/admin/notifications',
                        ),
                      ],
                    ).animate().fadeIn(delay: 350.ms),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return GlassCard(
      blur: 16,
      opacity: 0.04,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityChartCard() {
    return GlassCard(
      blur: 20,
      opacity: 0.05,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Horas Pico de Consumo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    SizedBox(height: 4),
                    Text('Usuarios en línea por tramos horarios', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.green.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                  child: const Text('ESTABLE', style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Simulación visual de un gráfico de barras estilizado
            SizedBox(
              height: 100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildChartBar(0.2, '00h', Colors.redAccent),
                  _buildChartBar(0.1, '04h', Colors.redAccent),
                  _buildChartBar(0.4, '08h', Colors.redAccent),
                  _buildChartBar(0.65, '12h', Colors.redAccent),
                  _buildChartBar(0.8, '16h', Colors.redAccent),
                  _buildChartBar(0.95, '20h', AppColors.primary),
                  _buildChartBar(0.7, '22h', Colors.redAccent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartBar(double heightFactor, String label, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 24,
          height: 70 * heightFactor,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color.withOpacity(0.2)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
      ],
    );
  }

  Widget _buildToolTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 16),
        onTap: () => context.push(route),
      ),
    );
  }
}
