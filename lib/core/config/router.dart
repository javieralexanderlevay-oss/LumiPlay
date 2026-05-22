import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Importación de pantallas
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/movies/screens/movie_details_screen.dart';
import '../../features/series/screens/series_details_screen.dart';
import '../../features/movies/screens/video_player_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/favorites/screens/favorites_screen.dart';
import '../../features/history/screens/history_screen.dart';
import '../../features/downloads/screens/downloads_screen.dart';
import '../../features/tv/screens/live_tv_screen.dart';
import '../../features/AI/screens/ai_recommendations_screen.dart';
import '../../features/premium/screens/premium_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/settings/screens/parental_control_screen.dart';
import '../../features/watch_party/screens/watch_party_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/browse/screens/browse_screen.dart';

// Importaciones del Panel de Administrador
import '../../features/admin/screens/admin_login_screen.dart';
import '../../features/admin/screens/admin_register_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/admin_movie_crud_screen.dart';
import '../../features/admin/screens/admin_party_moderator_screen.dart';
import '../../features/admin/screens/admin_notifications_screen.dart';
import '../../features/admin/screens/admin_users_screen.dart';

import '../../shared/widgets/cinematic_bottom_nav.dart';

// Clave global para la navegación
final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      // Splash
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      // Onboarding
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      // Login
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      // Registro
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      // Recuperar Contraseña
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      
      // ShellRoute para navegación principal con Bottom Navigation
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/browse',
            builder: (context, state) => const BrowseScreen(),
          ),
          GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritesScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/live-tv',
            builder: (context, state) => const LiveTvScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // Rutas secundarias fuera del ShellRoute (pantalla completa)
      GoRoute(
        path: '/downloads',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DownloadsScreen(),
      ),
      GoRoute(
        path: '/movie/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return MovieDetailsScreen(movieId: id);
        },
      ),
      GoRoute(
        path: '/series/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return SeriesDetailsScreen(seriesId: id);
        },
      ),
      GoRoute(
        path: '/player/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return VideoPlayerScreen(movieId: id);
        },
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/parental-control',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ParentalControlScreen(),
      ),
      GoRoute(
        path: '/ai-recommendations',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AiRecommendationsScreen(),
      ),
      GoRoute(
        path: '/premium',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PremiumScreen(),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/watch-party',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const WatchPartyScreen(),
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final query = state.uri.queryParameters['query'];
          return SearchScreen(initialQuery: query);
        },
      ),
      // Rutas del Panel de Administrador
      GoRoute(
        path: '/admin/login',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/admin/register',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminRegisterScreen(),
      ),
      GoRoute(
        path: '/admin/dashboard',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/movies-crud',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminMovieCrudScreen(),
      ),
      GoRoute(
        path: '/admin/party-moderator',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminPartyModeratorScreen(),
      ),
      GoRoute(
        path: '/admin/notifications',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminNotificationsScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AdminUsersScreen(),
      ),
    ],
  );
});

// Shell Layout que envuelve la navegación principal e integra la barra inferior
class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: const CinematicBottomNav(),
    );
  }
}
