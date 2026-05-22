import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _wifiOnly = true;
  bool _pushNotifications = true;
  bool _autoplay = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Configuración', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          _buildSectionHeader('Preferencias de Video'),
          _buildSwitchTile(
            title: 'Auto-reproducción',
            subtitle: 'Reproducir siguiente episodio automáticamente',
            value: _autoplay,
            onChanged: (val) => setState(() => _autoplay = val),
          ),
          _buildSwitchTile(
            title: 'Descargas solo por Wi-Fi',
            subtitle: 'Ahorra datos móviles al descargar películas',
            value: _wifiOnly,
            onChanged: (val) => setState(() => _wifiOnly = val),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader('Notificaciones'),
          _buildSwitchTile(
            title: 'Notificaciones Push',
            subtitle: 'Novedades, estrenos y ofertas especiales',
            value: _pushNotifications,
            onChanged: (val) => setState(() => _pushNotifications = val),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader('Seguridad y Control'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Control Parental', style: TextStyle(color: Colors.white, fontSize: 16)),
            subtitle: const Text('Restringir contenido según su clasificación', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: () => context.push('/parental-control'),
          ),

          const SizedBox(height: 40),
          Center(
            child: Text(
              'CineVerse v1.0.0 (Local Build)',
              style: TextStyle(color: AppColors.textSecondary.withOpacity(0.5), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
        activeTrackColor: AppColors.primary.withOpacity(0.3),
        inactiveThumbColor: Colors.grey,
        inactiveTrackColor: Colors.white12,
      ),
    );
  }
}
