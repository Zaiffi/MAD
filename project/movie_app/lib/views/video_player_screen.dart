import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String movieTitle;
  final String? assetPath;
  final int? movieIndex;

  const VideoPlayerScreen({
    super.key,
    required this.movieTitle,
    this.assetPath,
    this.movieIndex,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  static const List<String> _localVideoAssets = [
    'assets/videos/1.mp4',
    'assets/videos/2.mp4',
    'assets/videos/3.mp4',
    'assets/videos/4.mp4',
  ];

  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isLoading = true;
  bool _isSeeking = false;
  double? _dragValueMs;
  String? _activeAsset;
  String? _errorMessage;
  String? _seekNotice;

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

  List<String> _buildCandidateAssets() {
    final candidates = <String>[];

    if (widget.assetPath != null && widget.assetPath!.trim().isNotEmpty) {
      candidates.add(widget.assetPath!.trim());
    }

    if (widget.movieIndex != null && _localVideoAssets.isNotEmpty) {
      final idx = widget.movieIndex!.abs() % _localVideoAssets.length;
      candidates.add(_localVideoAssets[idx]);
    } else if (widget.movieTitle.trim().isNotEmpty &&
        _localVideoAssets.isNotEmpty) {
      final hashIdx =
          widget.movieTitle.trim().toLowerCase().hashCode.abs() %
              _localVideoAssets.length;
      candidates.add(_localVideoAssets[hashIdx]);
    }

    for (final path in _localVideoAssets) {
      if (!candidates.contains(path)) {
        candidates.add(path);
      }
    }

    return candidates;
  }

  @override
  void initState() {
    super.initState();
    _initAssetPlayer();
  }

  Future<void> _initAssetPlayer() async {
    setState(() {
      _isLoading = true;
      _isInitialized = false;
      _isSeeking = false;
      _dragValueMs = null;
      _errorMessage = null;
      _seekNotice = null;
    });

    final candidates = _buildCandidateAssets();

    for (final path in candidates) {
      final oldController = _controller;
      _controller = null;
      await oldController?.dispose();

      final controller = VideoPlayerController.asset(path);
      try {
        await controller.initialize();
        if (!mounted) {
          await controller.dispose();
          return;
        }
        controller.addListener(() {
          if (mounted && !_isSeeking) {
            setState(() {});
          }
        });
        await controller.play();
        if (!mounted) return;
        _controller = controller;
        setState(() {
          _activeAsset = path;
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
      "Could not load local asset video (1.mp4 - 4.mp4). Check that files exist in assets/videos/, pubspec.yaml is saved, flutter pub get ran, and the app was fully restarted.";
    });
  }

  Future<void> _performSeek(Duration target) async {
    final controller = _controller;
    if (!_isInitialized || controller == null) return;

    final duration = controller.value.duration;
    var safeTarget = target;
    if (safeTarget < Duration.zero) {
      safeTarget = Duration.zero;
    }
    if (duration > Duration.zero && safeTarget >= duration) {
      safeTarget = duration - const Duration(seconds: 1);
      if (safeTarget < Duration.zero) safeTarget = Duration.zero;
    }

    final wasPlaying = controller.value.isPlaying;

    setState(() {
      _isSeeking = true;
      _dragValueMs = safeTarget.inMilliseconds.toDouble();
      _seekNotice = null;
    });

    try {
      if (wasPlaying) {
        await controller.pause();
      }
      await controller.seekTo(safeTarget);
      if (wasPlaying && mounted) {
        await controller.play();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _seekNotice =
          "Seek issue in this video/browser: ${e.toString()}";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSeeking = false;
          _dragValueMs = null;
        });
      }
    }
  }

  Future<void> _seekBy(int seconds) async {
    final controller = _controller;
    if (!_isInitialized || controller == null) return;
    final current = controller.value.position;
    await _performSeek(current + Duration(seconds: seconds));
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
    final double currentSliderMs = _isSeeking && _dragValueMs != null
        ? _dragValueMs!.clamp(0, durationMs.toDouble())
        : positionMs.toDouble();
    final Duration displayPosition = _isSeeking && _dragValueMs != null
        ? Duration(milliseconds: _dragValueMs!.round())
        : (value?.position ?? Duration.zero);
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
                    onPressed: _initAssetPlayer,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.movieTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_activeAsset != null)
                              Text(
                                "Source: $_activeAsset",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings_outlined,
                            color: Colors.white),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Playback Source: Local Assets"),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Center Playback Controls
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          iconSize: 48,
                          icon: const Icon(Icons.replay_10_rounded,
                              color: Colors.white),
                          onPressed:
                          (_isInitialized && !_isSeeking)
                              ? () => _seekBy(-10)
                              : null,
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
                          onPressed:
                          (_isInitialized && !_isSeeking)
                              ? () => _seekBy(10)
                              : null,
                        ),
                      ],
                    ),
                    if (_seekNotice != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        color: Colors.black.withValues(alpha: 0.7),
                        child: Text(
                          _seekNotice!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.amber, fontSize: 12),
                        ),
                      ),
                    ],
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
                            _formatDuration(displayPosition),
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
                        value: currentSliderMs,
                        min: 0,
                        max: durationMs.toDouble(),
                        activeColor: const Color(0xFFE50914),
                        inactiveColor: Colors.white24,
                        onChangeStart: (_isInitialized && controller != null)
                            ? (startVal) {
                          setState(() {
                            _isSeeking = true;
                            _dragValueMs = startVal;
                          });
                        }
                            : null,
                        onChanged: (_isInitialized && controller != null)
                            ? (newVal) {
                          setState(() {
                            _dragValueMs = newVal;
                          });
                        }
                            : null,
                        onChangeEnd: (_isInitialized && controller != null)
                            ? (endVal) async {
                          await _performSeek(
                              Duration(milliseconds: endVal.round()));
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