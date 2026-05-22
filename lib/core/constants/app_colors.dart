import 'package:flutter/material.dart';

/// Paleta cinematográfica CineVerse — oscuro profundo + acento neón único.
class AppColors {
  AppColors._();

  // Base
  static const Color background = Color(0xFF050508);
  static const Color surface = Color(0xFF12121A);
  static const Color surfaceElevated = Color(0xFF1C1C28);
  static const Color surfaceGlass = Color(0xB31C1C28);

  // Marca
  static const Color primary = Color(0xFFE50914);
  static const Color primarySoft = Color(0xFFFF3D47);
  static const Color accent = Color(0xFF7C4DFF);
  static const Color accentCyan = Color(0xFF00E5FF);
  static const Color live = Color(0xFFFF2D55);

  // Texto
  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFF9A9AAF);
  static const Color textMuted = Color(0xFF5C5C72);

  // UI
  static const Color cardBackground = Color(0xFF161622);
  static const Color border = Color(0xFF2A2A3D);
  static const Color divider = Color(0xFF232333);

  // Compatibilidad
  static const Color secondary = surface;

  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFFE50914), Color(0xFF7C4DFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [
      Colors.transparent,
      Color(0x66050508),
      Color(0xFF050508),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient liveGradient = LinearGradient(
    colors: [Color(0xFFFF2D55), Color(0xFFE50914)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient darkOverlayGradient = heroGradient;

  static const LinearGradient primaryGradient = brandGradient;

  static BoxShadow glow(Color color, {double blur = 24}) => BoxShadow(
        color: color.withValues(alpha: 0.35),
        blurRadius: blur,
        spreadRadius: 0,
      );
}
