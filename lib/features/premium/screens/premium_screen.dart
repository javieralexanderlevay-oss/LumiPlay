import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/repository/user_repository.dart';
import '../../../core/constants/app_colors.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  Future<void> _activatePremium(BuildContext context, WidgetRef ref) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_premium_active', true);
    
    // Actualizar plan del usuario en local
    final userRepo = ref.read(userRepositoryProvider);
    final user = await userRepo.getCurrentUser();
    if (user != null) {
      user.plan = 'premium';
      await userRepo.updateCurrentUser(user);
    }
    
    // Recargar Auth Controller
    ref.invalidate(authControllerProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Felicidades! Ya eres Premium en CineVerse 🚀'),
          backgroundColor: Colors.amber,
        ),
      );
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('CineVerse Premium', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.premiumGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: const [
                  Icon(Icons.star_rounded, size: 50, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'LLEVA EL CINE A OTRO NIVEL',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Disfruta de beneficios ilimitados sin anuncios y en máxima calidad.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Benefits list
            _buildBenefitItem(Icons.hd_rounded, 'Calidad Ultra HD / 4K', 'Disfruta de tus películas favoritas con la mayor nitidez de imagen.'),
            _buildBenefitItem(Icons.download_for_offline_rounded, 'Descargas Ilimitadas', 'Descarga cualquier película o serie para verla sin internet.'),
            _buildBenefitItem(Icons.block_rounded, 'Sin Anuncios', 'Disfruta de reproducción continua sin interrupciones molestas.'),
            _buildBenefitItem(Icons.devices_rounded, 'Múltiples Dispositivos', 'Mira simultáneamente en tu teléfono, tablet, PC o Smart TV.'),
            
            const SizedBox(height: 40),

            // CTA Button
            ElevatedButton(
              onPressed: () => _activatePremium(context, ref),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Comenzar Suscripción Premium',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Cancela en cualquier momento. Solo \$9.99/mes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.accent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
