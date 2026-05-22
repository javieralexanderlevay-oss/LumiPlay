import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_service_provider.dart';
import '../models/tv_channel_model.dart';

class TvMessage {
  final String userName;
  final String message;
  final String avatarUrl;
  final DateTime timestamp;

  TvMessage({
    required this.userName,
    required this.message,
    required this.avatarUrl,
    required this.timestamp,
  });
}

class TvState {
  final List<TvChannel> channels;
  final TvChannel? selectedChannel;
  final List<TvMessage> chatMessages;
  final bool isLoading;

  TvState({
    this.channels = const [],
    this.selectedChannel,
    this.chatMessages = const [],
    this.isLoading = false,
  });

  TvState copyWith({
    List<TvChannel>? channels,
    TvChannel? selectedChannel,
    List<TvMessage>? chatMessages,
    bool? isLoading,
  }) {
    return TvState(
      channels: channels ?? this.channels,
      selectedChannel: selectedChannel ?? this.selectedChannel,
      chatMessages: chatMessages ?? this.chatMessages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class TvNotifier extends StateNotifier<TvState> {
  Timer? _chatTimer;
  final Random _random = Random();

  final List<String> _simulatedUsers = [
    'Carlos M.',
    'Sofía Gomez',
    'David_10',
    'Ana Martínez',
    'Lucas_Web',
    'Mariana R.',
    'El_Crítico',
    'GamerPro',
    'Cinefilo_Total',
    'Alejandro G.',
    'Laura_S',
    'Juan_Cine',
  ];

  final List<String> _simulatedMessages = [
    'Esta transmisión va de lujo! 🔥',
    'Alguien sabe a qué hora empieza la siguiente película?',
    'Increíble la calidad, mucho mejor que la competencia.',
    'Vamooos!!! Qué buen canal!',
    'CineVerse es la mejor app, por fin una plataforma decente.',
    'Me encanta este canal, siempre ponen buen contenido.',
    'Saludos desde mi casa! Disfrutando en familia 🍿',
    'Amo este clásico! Hacía años que no lo veía.',
    'Suscrito a Premium y vale totalmente la pena.',
    'Se ve súper fluido en la web.',
    '¡Qué buenísima producción!',
    'Esta parte es mi favorita de todo el programa.',
    '¿Esto es en vivo 100%?',
    'Se viene lo mejor, no se lo pierdan.',
  ];

  TvNotifier() : super(TvState()) {
    _initChannels();
  }

  void replaceChannels(List<TvChannel> channels) {
    if (channels.isEmpty) return;
    _chatTimer?.cancel();
    state = TvState(
      channels: channels,
      selectedChannel: channels.first,
      chatMessages: _generateSeedMessages(),
    );
    _startSimulatedChat();
  }

  void _initChannels() {
    final defaultChannels = [
      TvChannel(
        id: 'cv_cinema',
        name: 'CineVerse Cinema',
        category: 'Cine y Películas',
        logoUrl: 'https://images.unsplash.com/photo-1594909122845-11baa439b7bf?w=120&auto=format&fit=crop&q=80',
        videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        currentProgram: 'Big Buck Bunny: La Gran Aventura',
        nextProgram: 'Sintel: Una Historia de Fantasía',
        epgTime: '21:00 - 22:30',
        isPremium: false,
      ),
      TvChannel(
        id: 'deportes_max',
        name: 'Deportes Max',
        category: 'Deportes',
        logoUrl: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=120&auto=format&fit=crop&q=80',
        videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
        currentProgram: 'Liga CineVerse: Final de Temporada',
        nextProgram: 'Resumen Deportivo y Entrevistas',
        epgTime: '20:00 - 23:00',
        isPremium: true,
      ),
      TvChannel(
        id: 'cv_premier',
        name: 'CineVerse Premier',
        category: 'Estrenos Premium',
        logoUrl: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=120&auto=format&fit=crop&q=80',
        videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/SubaruOutbackOnStreetAndDirt.mp4',
        currentProgram: 'Cine Acción Estelar: A Toda Marcha',
        nextProgram: 'Especial Detrás de Cámaras: Hollywood',
        epgTime: '21:30 - 23:00',
        isPremium: true,
      ),
      TvChannel(
        id: 'cv_kids',
        name: 'CineVerse Kids',
        category: 'Infantil y Familiar',
        logoUrl: 'https://images.unsplash.com/photo-1515488042361-404e9250afef?w=120&auto=format&fit=crop&q=80',
        videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
        currentProgram: 'Aventuras Animadas Infantiles',
        nextProgram: 'Los Juguetes y Colores del Saber',
        epgTime: '21:00 - 22:00',
        isPremium: false,
      ),
    ];

    state = TvState(
      channels: defaultChannels,
      selectedChannel: defaultChannels.first,
    );

    _startSimulatedChat();
  }

  void selectChannel(TvChannel channel) {
    if (state.selectedChannel?.id == channel.id) return;
    
    _chatTimer?.cancel();
    state = state.copyWith(
      selectedChannel: channel,
      chatMessages: _generateSeedMessages(),
    );
    _startSimulatedChat();
  }

  List<TvMessage> _generateSeedMessages() {
    final List<TvMessage> seed = [];
    final int count = 3 + _random.nextInt(3); // 3 a 5 mensajes iniciales
    for (int i = 0; i < count; i++) {
      final user = _simulatedUsers[_random.nextInt(_simulatedUsers.length)];
      final msg = _simulatedMessages[_random.nextInt(_simulatedMessages.length)];
      seed.add(TvMessage(
        userName: user,
        message: msg,
        avatarUrl: 'https://api.dicebear.com/7.x/adventurer/svg?seed=$user',
        timestamp: DateTime.now().subtract(Duration(minutes: count - i)),
      ));
    }
    return seed;
  }

  void _startSimulatedChat() {
    state = state.copyWith(
      chatMessages: state.chatMessages.isEmpty ? _generateSeedMessages() : state.chatMessages,
    );

    _chatTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      final user = _simulatedUsers[_random.nextInt(_simulatedUsers.length)];
      final msg = _simulatedMessages[_random.nextInt(_simulatedMessages.length)];
      
      final newMsg = TvMessage(
        userName: user,
        message: msg,
        avatarUrl: 'https://api.dicebear.com/7.x/adventurer/svg?seed=$user',
        timestamp: DateTime.now(),
      );

      final List<TvMessage> updatedMessages = List.from(state.chatMessages);
      updatedMessages.add(newMsg);

      // Limitar a los últimos 40 mensajes para no saturar memoria
      if (updatedMessages.length > 40) {
        updatedMessages.removeAt(0);
      }

      state = state.copyWith(chatMessages: updatedMessages);
    });
  }

  void sendUserMessage(String text, String userName, String userAvatar) {
    final newMsg = TvMessage(
      userName: userName,
      message: text,
      avatarUrl: userAvatar,
      timestamp: DateTime.now(),
    );
    
    final List<TvMessage> updatedMessages = List.from(state.chatMessages);
    updatedMessages.add(newMsg);
    
    if (updatedMessages.length > 40) {
      updatedMessages.removeAt(0);
    }
    
    state = state.copyWith(chatMessages: updatedMessages);
  }

  @override
  void dispose() {
    _chatTimer?.cancel();
    super.dispose();
  }
}

final tvControllerProvider = StateNotifierProvider<TvNotifier, TvState>((ref) {
  final notifier = TvNotifier();
  Future.microtask(() async {
    final firestore = ref.read(firestoreServiceProvider);
    if (firestore.available) {
      try {
        final channels = await firestore.getTvChannels();
        if (channels.isNotEmpty) {
          notifier.replaceChannels(channels);
        }
      } catch (_) {}
    }
  });
  return notifier;
});
