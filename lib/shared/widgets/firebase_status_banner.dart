import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/firebase/firebase_bootstrap.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

final firebaseModeProvider = Provider<String>((ref) {
  if (FirebaseBootstrap.isReady) {
    return 'Conectado a Firebase — datos en la nube';
  }
  return 'Modo demo local — configura Firebase para sincronizar';
});

class FirebaseStatusBanner extends ConsumerWidget {
  const FirebaseStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = ref.watch(firebaseModeProvider);
    final connected = FirebaseBootstrap.isReady;

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: connected
            ? AppColors.accent.withValues(alpha: 0.12)
            : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(
          color: connected
              ? AppColors.accent.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            connected ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
            size: 18,
            color: connected ? AppColors.accentCyan : AppColors.textMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: connected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
