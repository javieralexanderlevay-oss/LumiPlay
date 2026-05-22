import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../../history/controllers/history_controller.dart';
import '../../../shared/widgets/player_controls.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/custom_error_widget.dart';

class VideoPlayerScreen extends ConsumerStatefulWidget {
  final int movieId;

  const VideoPlayerScreen({super.key, required this.movieId});

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isFullScreen = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      // Usar video público de alta calidad para pruebas locales
      const videoUrl = 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
      
      _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      await _controller!.initialize();
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _controller!.play();
        _controller!.addListener(_videoListener);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al cargar el video: $e';
        });
      }
    }
  }

  void _videoListener() {
    if (_controller == null || !_controller!.value.isInitialized) return;
    
    final position = _controller!.value.position;
    final duration = _controller!.value.duration;
    
    if (duration.inSeconds > 0) {
      final progress = position.inSeconds / duration.inSeconds;
      // Guardar progreso cada 10 segundos
      if (position.inSeconds % 10 == 0) {
        ref.read(historyControllerProvider.notifier).saveProgress(
          widget.movieId,
          progress,
          position.inSeconds,
        );
      }
    }
  }

  void _toggleFullScreen() {
    setState(() {
      _isFullScreen = !_isFullScreen;
    });

    if (_isFullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: CustomErrorWidget(
          message: _errorMessage!,
          onRetry: () {
            setState(() {
              _errorMessage = null;
              _isInitialized = false;
            });
            _initializePlayer();
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: _isInitialized && _controller != null
            ? Stack(
                alignment: Alignment.center,
                children: [
                  AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio,
                    child: VideoPlayer(_controller!),
                  ),
                  
                  // Controls Overlay
                  PlayerControls(
                    controller: _controller!,
                    onFullScreenToggle: _toggleFullScreen,
                    isFullScreen: _isFullScreen,
                  ),
                ],
              )
            : const LoadingWidget(message: 'Iniciando reproducción...'),
      ),
    );
  }
}
