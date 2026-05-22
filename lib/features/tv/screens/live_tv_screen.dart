import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../auth/controllers/auth_controller.dart';
import '../controllers/tv_controller.dart';
import '../models/tv_channel_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/glass_card.dart';

class LiveTvScreen extends ConsumerStatefulWidget {
  const LiveTvScreen({super.key});

  @override
  ConsumerState<LiveTvScreen> createState() => _LiveTvScreenState();
}

class _LiveTvScreenState extends ConsumerState<LiveTvScreen> {
  VideoPlayerController? _videoController;
  bool _isInitialized = false;
  String? _errorMessage;
  bool _isMuted = false;
  bool _showOverlayControls = true;
  final ScrollController _chatScrollController = ScrollController();
  final TextEditingController _chatInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Iniciar con el canal preseleccionado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selected = ref.read(tvControllerProvider).selectedChannel;
      if (selected != null) {
        _initializePlayer(selected);
      }
    });
  }

  Future<void> _initializePlayer(TvChannel channel) async {
    final user = ref.read(authControllerProvider).currentUser;
    final isPremiumUser = user?.plan == 'premium';

    // Si es un canal Premium y el usuario no lo es, detenemos y limpiamos el player
    if (channel.isPremium && !isPremiumUser) {
      if (mounted) {
        setState(() {
          _isInitialized = false;
          _errorMessage = null;
        });
      }
      _cleanupPlayer();
      return;
    }

    if (mounted) {
      setState(() {
        _isInitialized = false;
        _errorMessage = null;
      });
    }

    _cleanupPlayer();

    try {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(channel.videoUrl));
      await _videoController!.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _videoController!.play();
        _videoController!.setLooping(true);
        _videoController!.setVolume(_isMuted ? 0.0 : 1.0);
        _videoController!.addListener(_videoListener);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al cargar señal en vivo: $e';
        });
      }
    }
  }

  void _videoListener() {
    if (mounted) setState(() {});
  }

  void _cleanupPlayer() {
    if (_videoController != null) {
      _videoController!.removeListener(_videoListener);
      _videoController!.pause();
      _videoController!.dispose();
      _videoController = null;
    }
  }

  @override
  void dispose() {
    _cleanupPlayer();
    _chatScrollController.dispose();
    _chatInputController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendChat() {
    final text = _chatInputController.text.trim();
    if (text.isEmpty) return;

    final user = ref.read(authControllerProvider).currentUser;
    final userName = user?.nombre ?? 'Usuario CineVerse';
    final userAvatar = user?.avatar ?? 'https://api.dicebear.com/7.x/adventurer/svg?seed=CineVerse';

    ref.read(tvControllerProvider.notifier).sendUserMessage(text, userName, userAvatar);
    _chatInputController.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final tvState = ref.watch(tvControllerProvider);
    final selectedChannel = tvState.selectedChannel;
    final user = ref.watch(authControllerProvider).currentUser;
    final isPremiumUser = user?.plan == 'premium';

    // Escuchar el cambio de canal para reinicializar el reproductor
    ref.listen<TvChannel?>(
      tvControllerProvider.select((s) => s.selectedChannel),
      (prev, next) {
        if (next != null && prev?.id != next.id) {
          _initializePlayer(next);
        }
      },
    );

    // Escuchar nuevos mensajes del chat para auto-scroll
    ref.listen<int>(
      tvControllerProvider.select((s) => s.chatMessages.length),
      (prev, next) {
        _scrollToBottom();
      },
    );

    final isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.live_tv_rounded, color: AppColors.primary, size: 28),
            const SizedBox(width: 8),
            const Text(
              'CineVerse TV',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Row(
                children: [
                  LiveIndicator(),
                  SizedBox(width: 4),
                  Text(
                    'EN VIVO',
                    style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: selectedChannel == null
          ? const LoadingWidget(message: 'Cargando canales...')
          : LayoutBuilder(
              builder: (context, constraints) {
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Panel izquierdo: Player + Guía EPG
                      Expanded(
                        flex: 3,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildPlayerContainer(selectedChannel, isPremiumUser),
                              const SizedBox(height: 16),
                              _buildChannelInfoCard(selectedChannel),
                              const SizedBox(height: 24),
                              _buildEPGGuideHeader(),
                              const SizedBox(height: 12),
                              _buildEPGGuideList(tvState.channels, selectedChannel),
                              const SizedBox(height: 30),
                            ],
                          ),
                        ),
                      ),
                      // Panel derecho: Chat en Vivo
                      Container(
                        width: 380,
                        decoration: const BoxDecoration(
                          border: Border(
                            left: BorderSide(color: AppColors.border, width: 1.5),
                          ),
                          color: AppColors.cardBackground,
                        ),
                        child: _buildChatPanel(tvState),
                      ),
                    ],
                  );
                } else {
                  // Layout móvil: Player arriba, y pestañas Chat / Guía abajo
                  return Column(
                    children: [
                      _buildPlayerContainer(selectedChannel, isPremiumUser),
                      _buildChannelInfoCard(selectedChannel),
                      Expanded(
                        child: DefaultTabController(
                          length: 2,
                          child: Column(
                            children: [
                              const TabBar(
                                labelColor: AppColors.primary,
                                unselectedLabelColor: AppColors.textSecondary,
                                indicatorColor: AppColors.primary,
                                tabs: [
                                  Tab(icon: Icon(Icons.chat_bubble_rounded), text: 'Chat en Vivo'),
                                  Tab(icon: Icon(Icons.list_alt_rounded), text: 'Guía EPG'),
                                ],
                              ),
                              Expanded(
                                child: TabBarView(
                                  children: [
                                    _buildChatPanel(tvState),
                                    SingleChildScrollView(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _buildEPGGuideHeader(),
                                          const SizedBox(height: 12),
                                          _buildEPGGuideList(tvState.channels, selectedChannel, isVertical: true),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
    );
  }

  Widget _buildPlayerContainer(TvChannel channel, bool isPremiumUser) {
    final showLock = channel.isPremium && !isPremiumUser;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Video Player o Pantalla de Carga/Error
            if (showLock)
              Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(channel.logoUrl),
                    fit: BoxFit.cover,
                    opacity: 0.2,
                  ),
                ),
              )
            else if (_errorMessage != null)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.primary, size: 48),
                    const SizedBox(height: 12),
                    Text(_errorMessage!, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => _initializePlayer(channel),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              )
            else if (_isInitialized && _videoController != null)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showOverlayControls = !_showOverlayControls;
                  });
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio: _videoController!.value.aspectRatio,
                      child: VideoPlayer(_videoController!),
                    ),
                    // Capa de Controles Rápidos en Vivo
                    AnimatedOpacity(
                      opacity: _showOverlayControls ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      child: Container(
                        color: Colors.black45,
                        child: Stack(
                          children: [
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  channel.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: FloatingActionButton(
                                onPressed: () {
                                  setState(() {
                                    if (_videoController!.value.isPlaying) {
                                      _videoController!.pause();
                                    } else {
                                      _videoController!.play();
                                    }
                                  });
                                },
                                backgroundColor: AppColors.primary,
                                child: Icon(
                                  _videoController!.value.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 12,
                              right: 12,
                              left: 12,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                          color: Colors.white,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _isMuted = !_isMuted;
                                            _videoController!.setVolume(_isMuted ? 0.0 : 1.0);
                                          });
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'LIVE | ${channel.epgTime.split(' ').first}',
                                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  // Barra de progreso ficticia para directo
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Row(
                                      children: [
                                        LiveIndicator(),
                                        SizedBox(width: 4),
                                        Text(
                                          'TRANSMISIÓN DIRECTA',
                                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              const LoadingWidget(message: 'Conectando con la señal...'),

            // Elegant Locked Gate with Blur
            if (showLock)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      color: Colors.black.withOpacity(0.55),
                      child: Center(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: GlassCard(
                              blur: 20,
                              opacity: 0.15,
                              color: AppColors.accent,
                              border: Border.all(
                                color: AppColors.accent.withOpacity(0.3),
                                width: 1.5,
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                              borderRadius: BorderRadius.circular(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.lock_rounded,
                                      color: AppColors.accent,
                                      size: 40,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'CANAL PREMIUM 👑',
                                    style: TextStyle(
                                      color: AppColors.accent,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2.0,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Para sintonizar transmisiones exclusivas en vivo (como Deportes Max o CineVerse Premier) necesitas subir de nivel a Premium.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () => context.push('/premium'),
                                    icon: const Icon(Icons.star_rounded, color: Colors.black),
                                    label: const Text(
                                      'Adquirir Premium',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.accent,
                                      foregroundColor: Colors.black,
                                      elevation: 8,
                                      shadowColor: AppColors.accent.withOpacity(0.4),
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChannelInfoCard(TvChannel channel) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                channel.name,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              if (channel.isPremium)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: AppColors.premiumGradient,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'PREMIUM',
                    style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            channel.category,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const Divider(color: AppColors.border, height: 24),
          const Text(
            'EN EMISIÓN AHORA:',
            style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 4),
          Text(
            channel.currentProgram,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            'Horario: ${channel.epgTime}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.next_plan_outlined, color: AppColors.textSecondary, size: 16),
              const SizedBox(width: 6),
              Text(
                'Siguiente: ${channel.nextProgram}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEPGGuideHeader() {
    return const Row(
      children: [
        Icon(Icons.list_alt_rounded, color: AppColors.textSecondary),
        SizedBox(width: 8),
        Text(
          'Guía EPG - Canales en Vivo',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildEPGGuideList(List<TvChannel> channels, TvChannel selected, {bool isVertical = false}) {
    if (isVertical) {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: channels.length,
        itemBuilder: (context, index) {
          final ch = channels[index];
          return _buildEPGItem(ch, selected);
        },
      );
    }

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: channels.length,
        itemBuilder: (context, index) {
          final ch = channels[index];
          return _buildEPGItemHorizontal(ch, selected);
        },
      ),
    );
  }

  Widget _buildEPGItem(TvChannel ch, TvChannel selected) {
    final isCurrent = ch.id == selected.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isCurrent ? AppColors.primary.withOpacity(0.1) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent ? AppColors.primary : AppColors.border,
          width: 1.5,
        ),
      ),
      child: ListTile(
        onTap: () => ref.read(tvControllerProvider.notifier).selectChannel(ch),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            ch.logoUrl,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, _, __) => const Icon(Icons.tv),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                ch.name,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
            if (ch.isPremium)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  gradient: AppColors.premiumGradient,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'PREMIUM',
                  style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '🔴 Sintonizando: ${ch.currentProgram}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              'Horario: ${ch.epgTime}',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        trailing: const Icon(Icons.play_circle_fill_rounded, color: AppColors.primary),
      ),
    );
  }

  Widget _buildEPGItemHorizontal(TvChannel ch, TvChannel selected) {
    final isCurrent = ch.id == selected.id;

    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: isCurrent ? AppColors.primary.withOpacity(0.08) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent ? AppColors.primary : AppColors.border,
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () => ref.read(tvControllerProvider.notifier).selectChannel(ch),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  ch.logoUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, _, __) => const Icon(Icons.tv),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ch.name,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (ch.isPremium)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              gradient: AppColors.premiumGradient,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'PREMIUM',
                              style: TextStyle(color: Colors.black, fontSize: 7, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ch.currentProgram,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ch.epgTime,
                      style: const TextStyle(color: Colors.white54, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatPanel(TvState tvState) {
    return Column(
      children: [
        // Cabecera del chat
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chat de la Comunidad',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Row(
                children: [
                  Icon(Icons.people_alt_rounded, color: Colors.green, size: 16),
                  SizedBox(width: 4),
                  Text(
                    '1.4k online',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Mensajes del chat
        Expanded(
          child: ListView.builder(
            controller: _chatScrollController,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: tvState.chatMessages.length,
            itemBuilder: (context, index) {
              final msg = tvState.chatMessages[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: NetworkImage(msg.avatarUrl),
                      backgroundColor: AppColors.secondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                msg.userName,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 9),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(8),
                                bottomLeft: Radius.circular(8),
                                bottomRight: Radius.circular(8),
                              ),
                            ),
                            child: Text(
                              msg.message,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        // Campo de texto para el chat
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: AppColors.background,
            border: Border(top: BorderSide(color: AppColors.border, width: 1)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatInputController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendChat(),
                  decoration: InputDecoration(
                    hintText: 'Comentar en vivo...',
                    hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    fillColor: AppColors.secondary,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _sendChat,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class LiveIndicator extends StatefulWidget {
  const LiveIndicator({super.key});

  @override
  State<LiveIndicator> createState() => _LiveIndicatorState();
}

class _LiveIndicatorState extends State<LiveIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animationController,
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
