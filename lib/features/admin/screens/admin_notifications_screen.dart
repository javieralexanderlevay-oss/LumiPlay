import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/admin_dashboard_controller.dart';
import '../../../shared/widgets/glass_card.dart';

class AdminNotificationsScreen extends ConsumerStatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  ConsumerState<AdminNotificationsScreen> createState() => _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends ConsumerState<AdminNotificationsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    if (!_formKey.currentState!.validate()) return;

    final dashboardNotifier = ref.read(adminDashboardControllerProvider.notifier);
    await dashboardNotifier.broadcastNotification(
      _titleController.text.trim(),
      _messageController.text.trim(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Notificación difundida globalmente! 📣'),
          backgroundColor: Colors.green,
        ),
      );
      _titleController.clear();
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(adminDashboardControllerProvider);
    final notifications = dashboardState.notifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.go('/admin/dashboard'),
        ),
        title: const Text(
          'Difusión Global',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Formulario de envío
            GlassCard(
              blur: 20,
              opacity: 0.05,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.campaign_outlined, color: AppColors.accent, size: 28),
                          SizedBox(width: 10),
                          Text(
                            'Redactar Aviso Global',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Este mensaje se enviará a todos los usuarios de la plataforma y aparecerá en sus centros de notificaciones de inmediato.',
                        style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, height: 1.4),
                      ),
                      const SizedBox(height: 24),

                      // Campo Título
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Título del Aviso (Ej. Mantenimiento del Sistema)',
                          prefixIcon: Icon(Icons.title, color: AppColors.textSecondary),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Por favor introduce un título';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Campo Mensaje
                      TextFormField(
                        controller: _messageController,
                        maxLines: 4,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Escribe el cuerpo del aviso aquí...',
                          alignLabelWithHint: true,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Por favor introduce un mensaje';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Botón Enviar
                      ElevatedButton.icon(
                        onPressed: _handleSend,
                        icon: const Icon(Icons.send, size: 18),
                        label: const Text('Enviar Difusión Global', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ).animate().fadeIn().slideY(begin: 0.05),

            const SizedBox(height: 32),

            // Historial de Avisos
            const Text(
              'Avisos Enviados Recientemente',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ).animate().fadeIn(delay: 150.ms),
            const SizedBox(height: 12),

            if (notifications.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No se han enviado notificaciones recientemente.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notif = notifications[index];
                  final formattedTime = '${notif.fecha.day}/${notif.fecha.month} - ${notif.fecha.hour.toString().padLeft(2, '0')}:${notif.fecha.minute.toString().padLeft(2, '0')}';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.03)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                notif.titulo,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                            Text(
                              formattedTime,
                              style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          notif.mensaje,
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, height: 1.4),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: Duration(milliseconds: 150 + (index * 50)));
                },
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
