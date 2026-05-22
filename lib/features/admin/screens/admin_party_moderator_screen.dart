import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../watch_party/controllers/watch_party_controller.dart';
import '../controllers/admin_dashboard_controller.dart';
import '../../../shared/widgets/glass_card.dart';

class AdminPartyModeratorScreen extends ConsumerWidget {
  const AdminPartyModeratorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchPartyState = ref.watch(watchPartyControllerProvider);
    final rooms = watchPartyState.activeRooms;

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
          'Moderador de Salas (Watch Party)',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: rooms.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.tv_off, color: Colors.white24, size: 64),
                    SizedBox(height: 16),
                    Text(
                      'No hay salas activas en este momento',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                final room = rooms[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: GlassCard(
                    blur: 16,
                    opacity: 0.05,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (room.isLive)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                                  child: const Text('EN VIVO', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                ),
                              Expanded(
                                child: Text(
                                  room.name,
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '🎬 Película/Serie: ${room.movie}',
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text('Host: ${room.host}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              const SizedBox(width: 16),
                              const Icon(Icons.groups_outlined, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                '${room.participants}/${room.maxParticipants} Participantes',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                          const Divider(color: Colors.white10, height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Monitoreando chat de la sala "${room.name}" (Silencioso)'),
                                      backgroundColor: Colors.blue.shade700,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.remove_red_eye_outlined, size: 16),
                                label: const Text('Ver Chat'),
                                style: TextButton.styleFrom(foregroundColor: Colors.blueAccent),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () => _confirmCloseRoomDialog(context, ref, room.id, room.name),
                                icon: const Icon(Icons.close, size: 16, color: Colors.white),
                                label: const Text('Cerrar Sala', style: TextStyle(color: Colors.white)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _confirmCloseRoomDialog(BuildContext context, WidgetRef ref, String roomId, String roomName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.secondary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('¿Cerrar esta sala?', style: TextStyle(color: Colors.white, fontSize: 18)),
          content: Text(
            'Al cerrar la sala "$roomName", todos los usuarios conectados serán desconectados inmediatamente y la sala desaparecerá del listado público. ¿Desea continuar?',
            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(adminDashboardControllerProvider.notifier).killWatchPartyRoom(roomId);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sala disuelta con éxito'), backgroundColor: AppColors.primary),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Disolver Sala', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
