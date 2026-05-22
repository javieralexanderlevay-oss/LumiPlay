import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/database_service_provider.dart';
import '../../../shared/models/watch_party_room_model.dart';

class WatchPartyState {
  final List<WatchPartyRoom> activeRooms;
  final List<ChatMessage> chatMessages;
  final bool isLoading;

  WatchPartyState({
    this.activeRooms = const [],
    this.chatMessages = const [],
    this.isLoading = false,
  });

  WatchPartyState copyWith({
    List<WatchPartyRoom>? activeRooms,
    List<ChatMessage>? chatMessages,
    bool? isLoading,
  }) {
    return WatchPartyState(
      activeRooms: activeRooms ?? this.activeRooms,
      chatMessages: chatMessages ?? this.chatMessages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ChatMessage {
  final String id;
  final String user;
  final String message;
  final String time;
  final bool isHost;

  ChatMessage({
    required this.id,
    required this.user,
    required this.message,
    required this.time,
    required this.isHost,
  });
}

class WatchPartyNotifier extends StateNotifier<WatchPartyState> {
  final DatabaseService _dbService;

  WatchPartyNotifier(this._dbService) : super(WatchPartyState()) {
    loadRooms();
    _initMockChat();
  }

  Future<void> loadRooms() async {
    state = state.copyWith(isLoading: true);
    final rooms = await _dbService.getWatchPartyRooms();
    state = WatchPartyState(
      activeRooms: List.from(rooms),
      chatMessages: state.chatMessages,
      isLoading: false,
    );
  }

  void _initMockChat() {
    final list = [
      ChatMessage(id: '1', user: 'Carlos M.', message: '¡Esta escena es increíble! 🤯', time: 'Hace 2 min', isHost: true),
      ChatMessage(id: '2', user: 'Laura S.', message: 'Totalmente de acuerdo, la cinematografía es espectacular', time: 'Hace 1 min', isHost: false),
      ChatMessage(id: '3', user: 'Pedro J.', message: '¿Alguien más sintió el giro argumental? 😱', time: 'Ahora', isHost: false),
    ];
    state = state.copyWith(chatMessages: list);
  }

  Future<void> createRoom({
    required String name,
    required String host,
    required String movie,
    required int maxParticipants,
    required String poster,
  }) async {
    final newRoom = WatchPartyRoom.create(
      name: name,
      host: host,
      movie: movie,
      participants: 1,
      maxParticipants: maxParticipants,
      poster: poster,
      isLive: true,
    );

    await _dbService.saveWatchPartyRoom(newRoom);
    await loadRooms();
  }

  Future<void> joinRoom(String roomId) async {
    final rooms = await _dbService.getWatchPartyRooms();
    final idx = rooms.indexWhere((r) => r.id == roomId);
    if (idx != -1) {
      final room = rooms[idx];
      if (room.participants < room.maxParticipants) {
        room.participants += 1;
        await _dbService.saveWatchPartyRoom(room);
        await loadRooms();
      }
    }
  }

  Future<void> sendChatMessage(String user, String message, bool isHost) async {
    final newMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      user: user,
      message: message,
      time: 'Ahora',
      isHost: isHost,
    );
    state = state.copyWith(
      chatMessages: [...state.chatMessages, newMsg],
    );
  }

  Future<void> removeRoom(String roomId) async {
    await _dbService.deleteWatchPartyRoom(roomId);
    await loadRooms();
  }
}

final watchPartyControllerProvider = StateNotifierProvider<WatchPartyNotifier, WatchPartyState>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return WatchPartyNotifier(dbService);
});
