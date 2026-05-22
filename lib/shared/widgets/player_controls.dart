import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../core/constants/app_colors.dart';

class PlayerControls extends StatefulWidget {
  final VideoPlayerController controller;
  final VoidCallback onFullScreenToggle;
  final bool isFullScreen;

  const PlayerControls({
    super.key,
    required this.controller,
    required this.onFullScreenToggle,
    required this.isFullScreen,
  });

  @override
  State<PlayerControls> createState() => _PlayerControlsState();
}

class _PlayerControlsState extends State<PlayerControls> {
  bool _showControls = true;
  bool _isMuted = false;
  double _quality = 1080;
  bool _subtitlesEnabled = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_updateListener);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateListener);
    super.dispose();
  }

  void _updateListener() {
    if (mounted) setState(() {});
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  void _togglePlay() {
    setState(() {
      if (widget.controller.value.isPlaying) {
        widget.controller.pause();
      } else {
        widget.controller.play();
      }
    });
  }

  void _skipForward() {
    final current = widget.controller.value.position;
    final target = current + const Duration(seconds: 10);
    widget.controller.seekTo(target);
  }

  void _skipBackward() {
    final current = widget.controller.value.position;
    final target = current - const Duration(seconds: 10);
    widget.controller.seekTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.controller.value;
    final position = value.position;
    final duration = value.duration;

    return GestureDetector(
      onTap: () => setState(() => _showControls = !_showControls),
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          color: Colors.black45,
          child: Stack(
            children: [
              // Top Bar (Back button, Title, Settings)
              Positioned(
                top: widget.isFullScreen ? 40 : 20,
                left: 20,
                right: 20,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    // Subtítulos
                    IconButton(
                      icon: Icon(
                        _subtitlesEnabled ? Icons.subtitles_rounded : Icons.subtitles_off_rounded,
                        color: _subtitlesEnabled ? AppColors.primary : Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          _subtitlesEnabled = !_subtitlesEnabled;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _subtitlesEnabled ? 'Subtítulos activados (Español)' : 'Subtítulos desactivados',
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    // Velocidad de Reproducción
                    PopupMenuButton<double>(
                      icon: const Icon(Icons.speed_rounded, color: Colors.white),
                      tooltip: 'Velocidad de reproducción',
                      onSelected: (val) {
                        widget.controller.setPlaybackSpeed(val);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Velocidad de reproducción: ${val}x'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 0.5, child: Text('0.5x (Lento)')),
                        const PopupMenuItem(value: 1.0, child: Text('1.0x (Normal)')),
                        const PopupMenuItem(value: 1.5, child: Text('1.5x (Rápido)')),
                        const PopupMenuItem(value: 2.0, child: Text('2.0x (Veloz)')),
                      ],
                    ),
                    // Calidad Adaptativa
                    PopupMenuButton<double>(
                      icon: const Icon(Icons.settings_rounded, color: Colors.white),
                      onSelected: (val) {
                        setState(() => _quality = val);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Calidad cambiada a ${_quality.toInt()}p'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 1080, child: Text('1080p (Full HD)')),
                        const PopupMenuItem(value: 720, child: Text('720p (HD)')),
                        const PopupMenuItem(value: 480, child: Text('480p (SD)')),
                      ],
                    ),
                  ],
                ),
              ),

              // Center Controls (Play, Rewind, Fast Forward)
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.replay_10_rounded, color: Colors.white, size: 42),
                      onPressed: _skipBackward,
                    ),
                    const SizedBox(width: 32),
                    GestureDetector(
                      onTap: _togglePlay,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                    ),
                    const SizedBox(width: 32),
                    IconButton(
                      icon: const Icon(Icons.forward_10_rounded, color: Colors.white, size: 42),
                      onPressed: _skipForward,
                    ),
                  ],
                ),
              ),

              // Bottom Bar (Progress slider, time indicators, fullscreen, volume)
              Positioned(
                bottom: widget.isFullScreen ? 40 : 20,
                left: 20,
                right: 20,
                child: Column(
                  children: [
                    // Slider
                    Row(
                      children: [
                        Text(
                          _formatDuration(position),
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: AppColors.primary,
                              inactiveTrackColor: Colors.white30,
                              thumbColor: AppColors.primary,
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                            ),
                            child: Slider(
                              min: 0.0,
                              max: duration.inMilliseconds.toDouble() == 0
                                  ? 1.0
                                  : duration.inMilliseconds.toDouble(),
                              value: position.inMilliseconds.toDouble().clamp(
                                    0.0,
                                    duration.inMilliseconds.toDouble() == 0
                                        ? 1.0
                                        : duration.inMilliseconds.toDouble(),
                                  ),
                              onChanged: (val) {
                                widget.controller.seekTo(Duration(milliseconds: val.toInt()));
                              },
                            ),
                          ),
                        ),
                        Text(
                          _formatDuration(duration),
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                    
                    // Volume and FullScreen toggles
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(
                            _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              _isMuted = !_isMuted;
                              widget.controller.setVolume(_isMuted ? 0.0 : 1.0);
                            });
                          },
                        ),
                        
                        IconButton(
                          icon: Icon(
                            widget.isFullScreen
                                ? Icons.fullscreen_exit_rounded
                                : Icons.fullscreen_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: widget.onFullScreenToggle,
                        ),
                      ],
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
}
