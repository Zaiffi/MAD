import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'video_player_screen.dart';

class MovieDetailsScreen extends StatefulWidget {
  final String movieTitle;
  final String movieGenre;
  final String movieRating;
  final String movieYear;
  final String? synopsis;
  final String? posterUrl;

  const MovieDetailsScreen({
    super.key,
    required this.movieTitle,
    required this.movieGenre,
    required this.movieRating,
    required this.movieYear,
    this.synopsis,
    this.posterUrl,
  });

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  bool isSavedInWatchlist = false;

  @override
  void initState() {
    super.initState();
    _checkWatchlistStatus();
  }

  Future<void> _checkWatchlistStatus() async {
    final movies = await WatchlistStorage.loadMovies();
    final exists = movies.any(
          (m) =>
      (m["title"] ?? "").toString().toLowerCase() ==
          widget.movieTitle.toLowerCase(),
    );
    if (mounted) {
      setState(() => isSavedInWatchlist = exists);
    }
  }

  Future<void> _toggleWatchlist() async {
    if (isSavedInWatchlist) {
      await WatchlistStorage.removeMovie(widget.movieTitle);
      if (!mounted) return;
      setState(() => isSavedInWatchlist = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Removed from Watchlist"),
          backgroundColor: Color(0xFFE50914),
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      await WatchlistStorage.addOrUpdateMovie({
        "title": widget.movieTitle,
        "genre": widget.movieGenre,
        "rating": widget.movieRating,
        "year": widget.movieYear,
        "posterUrl": widget.posterUrl ?? "",
        "note": "",
      });
      if (!mounted) return;
      setState(() => isSavedInWatchlist = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Added to Watchlist!"),
          backgroundColor: Color(0xFFE50914),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cleanPosterUrl = (widget.posterUrl ?? "").trim();
    final hasPoster = cleanPosterUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF171725),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 380,
                  width: double.infinity,
                  child: ColoredBox(
                    color: const Color(0xFF1F1D2B),
                    child: hasPoster
                        ? Image.network(
                      cleanPosterUrl,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE50914),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.movie_rounded,
                          size: 80,
                          color: Colors.white24,
                        ),
                      ),
                    )
                        : const Center(
                      child: Icon(
                        Icons.movie_rounded,
                        size: 80,
                        color: Colors.white24,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Color(0xFF171725),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.45, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 10),
                    child: CircleAvatar(
                      backgroundColor:
                      const Color(0xFF1F1D2B).withValues(alpha: 0.85),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.movieTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F1D2B),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.movieRating,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "${widget.movieGenre} • ${widget.movieYear} • 2h 15m",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE50914),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VideoPlayerScreen(
                                    movieTitle: widget.movieTitle),
                              ),
                            );
                          },
                          icon: const Icon(Icons.play_arrow, color: Colors.white),
                          label: const Text(
                            "Watch Movie",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F1D2B),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: IconButton(
                          icon: Icon(
                            isSavedInWatchlist
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: isSavedInWatchlist
                                ? const Color(0xFFE50914)
                                : Colors.white,
                          ),
                          onPressed: _toggleWatchlist,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    "Storyline",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.synopsis ??
                        "This is a dark-themed movie discovery and watchlist application built with Flutter. Browse genres, search titles, and manage your saved watchlist.",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}