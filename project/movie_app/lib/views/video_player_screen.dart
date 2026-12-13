import 'package:flutter/material.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String movieTitle;

  const VideoPlayerScreen({super.key, required this.movieTitle});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool isPlaying = true;
  double currentProgress = 35.0;

  String _formatTime(double percent) {
    final totalSeconds = ((percent / 100.0) * 8100).round(); // 2h 15m = 8100s
    final hours = totalSeconds ~/ 3600;
    final mins = (totalSeconds % 3600) ~/ 60;
    final secs = totalSeconds % 60;
    return "${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.movie_creation_outlined, size: 80, color: Colors.white24),
                const SizedBox(height: 15),
                Text(
                  "Previewing: ${widget.movieTitle}",
                  style: const TextStyle(color: Colors.white54, fontSize: 16),
                ),
              ],
            ),
          ),

          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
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
                        icon: const Icon(Icons.settings_outlined, color: Colors.white),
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

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 50,
                      icon: const Icon(Icons.replay_10_rounded, color: Colors.white),
                      onPressed: () {
                        setState(() {
                          currentProgress = (currentProgress - 5).clamp(0, 100);
                        });
                      },
                    ),
                    const SizedBox(width: 40),
                    Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFE50914),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        iconSize: 50,
                        icon: Icon(
                          isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            isPlaying = !isPlaying;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 40),
                    IconButton(
                      iconSize: 50,
                      icon: const Icon(Icons.forward_10_rounded, color: Colors.white),
                      onPressed: () {
                        setState(() {
                          currentProgress = (currentProgress + 5).clamp(0, 100);
                        });
                      },
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatTime(currentProgress),
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          const Text("02:15:00", style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                      Slider(
                        value: currentProgress,
                        min: 0,
                        max: 100,
                        activeColor: const Color(0xFFE50914),
                        inactiveColor: Colors.white24,
                        onChanged: (value) {
                          setState(() {
                            currentProgress = value;
                          });
                        },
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