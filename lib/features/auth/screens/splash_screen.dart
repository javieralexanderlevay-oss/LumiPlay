import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _navigationTimer;

  static const _splashDelay = Duration(
    milliseconds: int.fromEnvironment('SPLASH_MS', defaultValue: 3000),
  );

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(_splashDelay, _navigateToNext);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  Future<void> _navigateToNext() async {
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final isFirstRun = prefs.getBool('is_first_run') ?? true;
    final authState = ref.read(authControllerProvider);

    if (isFirstRun) {
      context.go('/onboarding');
    } else if (authState.isAuthenticated) {
      context.go('/');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo animado cinematográfico
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.play_circle_filled_rounded,
                  color: AppColors.primary,
                  size: 60,
                )
                    .animate()
                    .fade(duration: 800.ms)
                    .scale(begin: const Offset(0.5, 0.5), end: const Offset(1.0, 1.0), curve: Curves.easeOutBack),
                const SizedBox(width: 12),
                Text(
                  'CineVerse',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 42,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                )
                    .animate()
                    .fade(delay: 400.ms, duration: 800.ms)
                    .slideX(begin: 0.2, end: 0.0),
              ],
            ),
            const SizedBox(height: 16),
            const SizedBox(
              width: 150,
              child: LinearProgressIndicator(
                backgroundColor: AppColors.secondary,
                color: AppColors.primary,
                minHeight: 3,
              ),
            )
                .animate()
                .fade(delay: 1000.ms, duration: 500.ms),
          ],
        ),
      ),
    );
  }
}
