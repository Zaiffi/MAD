import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String movieTitle;
  final String? videoUrl;

  const VideoPlayerScreen({
    super.key,
    required this.movieTitle,
    this.videoUrl,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  static const List<String> _fallbackVideoUrls = [
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
  ];

  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isLoading = true;
  String? _errorMessage;

  String _formatDuration(Duration d) {
    final totalSeconds = d.inSeconds < 0 ? 0 : d.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final mins = (totalSeconds % 3600) ~/ 60;
    final secs = totalSeconds % 60;
    if (hours > 0) {
      return "${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
    }
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  @override
  void initState() {
    super.initState();
    _initPlayerWithFallback();
  }

  Future<void> _initPlayerWithFallback() async {
    setState(() {
      _isLoading = true;
      _isInitialized = false;
      _errorMessage = null;
    });

    final candidates = <String>[
      if (widget.videoUrl != null && widget.videoUrl!.trim().isNotEmpty)
        widget.videoUrl!.trim(),
      ..._fallbackVideoUrls,
    ];

    for (final url in candidates) {
      final oldController = _controller;
      _controller = null;
      await oldController?.dispose();

      final controller = VideoPlayerController.networkUrl(Uri.parse(url));
      try {
        await controller.initialize();
        if (!mounted) {
          await controller.dispose();
          return;
        }
        controller.addListener(() {
          if (mounted) {
            setState(() {});
          }
        });
        await controller.play();
        if (!mounted) return;
        _controller = controller;
        setState(() {
          _isInitialized = true;
          _isLoading = false;
          _errorMessage = null;
        });
        return;
      } catch (_) {
        await controller.dispose();
      }
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _isInitialized = false;
      _errorMessage =
      "Browser could not play the video stream. Check internet connection or try on an Android emulator/device.";
    });
  }

  Future<void> _seekBy(int seconds) async {
    final controller = _controller;
    if (!_isInitialized || controller == null) return;
    final current = controller.value.position;
    final duration = controller.value.duration;
    var target = current + Duration(seconds: seconds);
    if (target < Duration.zero) target = Duration.zero;
    if (target > duration) target = duration;
    await controller.seekTo(target);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final value = controller?.value;
    final durationMs = (value != null && value.duration.inMilliseconds > 0)
        ? value.duration.inMilliseconds
        : 1;
    final positionMs = value != null
        ? value.position.inMilliseconds.clamp(0, durationMs)
        : 0;
    final isPlaying = value?.isPlaying ?? false;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: _isLoading
                ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: Color(0xFFE50914)),
                const SizedBox(height: 15),
                Text(
                  "Loading: ${widget.movieTitle}",
                  style: const TextStyle(
                      color: Colors.white54, fontSize: 15),
                ),
              ],
            )
                : _errorMessage != null
                ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 54, color: Color(0xFFE50914)),
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE50914),
                    ),
                    onPressed: _initPlayerWithFallback,
                    child: const Text(
                      "Retry Video",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
                : (controller != null && value != null)
                ? AspectRatio(
              aspectRatio:
              value.aspectRatio > 0 ? value.aspectRatio : 16 / 9,
              child: VideoPlayer(controller),
            )
                : const SizedBox.shrink(),
          ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Bar
                Container(
                  color: Colors.black.withValues(alpha: 0.55),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.movieTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings_outlined,
                            color: Colors.white),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Playback Quality: Auto (1080p)"),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Center Playback Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 48,
                      icon: const Icon(Icons.replay_10_rounded,
                          color: Colors.white),
                      onPressed: _isInitialized ? () => _seekBy(-10) : null,
                    ),
                    const SizedBox(width: 36),
                    Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFE50914),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        iconSize: 48,
                        icon: Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                        ),
                        onPressed: (_isInitialized && controller != null)
                            ? () async {
                          if (controller.value.isPlaying) {
                            await controller.pause();
                          } else {
                            await controller.play();
                          }
                        }
                            : null,
                      ),
                    ),
                    const SizedBox(width: 36),
                    IconButton(
                      iconSize: 48,
                      icon: const Icon(Icons.forward_10_rounded,
                          color: Colors.white),
                      onPressed: _isInitialized ? () => _seekBy(10) : null,
                    ),
                  ],
                ),

                // Bottom Seek Bar
                Container(
                  color: Colors.black.withValues(alpha: 0.55),
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(value?.position ?? Duration.zero),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            _formatDuration(value?.duration ?? Duration.zero),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                      Slider(
                        value: positionMs.toDouble(),
                        min: 0,
                        max: durationMs.toDouble(),
                        activeColor: const Color(0xFFE50914),
                        inactiveColor: Colors.white24,
                        onChanged: (_isInitialized && controller != null)
                            ? (newVal) async {
                          await controller.seekTo(
                            Duration(milliseconds: newVal.round()),
                          );
                        }
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}