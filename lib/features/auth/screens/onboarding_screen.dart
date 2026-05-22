import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _slides = [
    {
      'title': 'El Universo del Cine en tus Manos',
      'desc': 'Explora un catálogo ilimitado de películas, series y contenido original de alta calidad.',
      'image': 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=600'
    },
    {
      'title': 'Experiencia Cinematográfica Premium',
      'desc': 'Disfruta de reproducción fluida, subtítulos adaptativos y audio inmersivo sin interrupciones.',
      'image': 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=600'
    },
    {
      'title': 'Recomendaciones Inteligentes por IA',
      'desc': 'Nuestro motor de recomendación aprende de tus gustos para ofrecerte el contenido perfecto.',
      'image': 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=600'
    }
  ];

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_first_run', false);
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // PageView
          PageView.builder(
            controller: _pageController,
            onPageChanged: (idx) => setState(() => _currentPage = idx),
            itemCount: _slides.length,
            itemBuilder: (context, idx) {
              final slide = _slides[idx];
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Imagen de fondo con filtro oscuro
                  Image.network(
                    slide['image']!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.secondary,
                      child: const Icon(
                        Icons.movie_filter_rounded,
                        size: 80,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.black.withOpacity(0.8),
                          AppColors.background,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  // Contenido de texto
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slide['title']!,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            height: 1.2,
                          ),
                        ).animate().fade().slideY(begin: 0.3, end: 0.0),
                        const SizedBox(height: 16),
                        Text(
                          slide['desc']!,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ).animate().fade(delay: 200.ms).slideY(begin: 0.3, end: 0.0),
                        const SizedBox(height: 140),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          
          // Controles de navegación inferiores
          Positioned(
            bottom: 40,
            left: 32,
            right: 32,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Indicadores de página
                Row(
                  children: List.generate(_slides.length, (idx) {
                    final isSelected = _currentPage == idx;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 8),
                      height: 8,
                      width: isSelected ? 24 : 8,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.textSecondary.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
                
                // Botón Siguiente / Empezar
                ElevatedButton(
                  onPressed: () {
                    if (_currentPage == _slides.length - 1) {
                      _finishOnboarding();
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    _currentPage == _slides.length - 1 ? 'Empezar' : 'Siguiente',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
