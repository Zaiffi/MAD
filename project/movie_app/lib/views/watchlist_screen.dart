import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'movie_details_screen.dart';

class WatchlistScreen extends StatefulWidget {
  final VoidCallback? onWatchlistChanged;

  const WatchlistScreen({super.key, this.onWatchlistChanged});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  List<dynamic> watchlistMovies = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWatchlist();
  }

  Future<void> _loadWatchlist() async {
    final movies = await WatchlistStorage.loadMovies();
    if (!mounted) return;
    setState(() {
      watchlistMovies = movies;
      isLoading = false;
    });
  }

  Future<void> _editMovieNote(int index) async {
    final title = (watchlistMovies[index]["title"] ?? "Movie").toString();
    final currentNote = (watchlistMovies[index]["note"] ?? "").toString();
    final controller = TextEditingController(text: currentNote);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1F1D2B),
        title: Text(
          "Note for $title",
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        content: TextField(
          controller: controller,
          maxLines: 2,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Write watch note (e.g. Watch in HD tonight)",
            hintStyle: TextStyle(color: Colors.white54),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
            onPressed: () async {
              final newNote = controller.text.trim();
              await WatchlistStorage.updateNote(title, newNote);
              final updatedMovie = Map<String, dynamic>.from(watchlistMovies[index] as Map);
              updatedMovie["note"] = newNote;
              watchlistMovies[index] = updatedMovie;
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) setState(() {});
              widget.onWatchlistChanged?.call();
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF171725),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "My Watchlist",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F1D2B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${watchlistMovies.length} Movies",
                      style: const TextStyle(
                        color: Color(0xFFE50914),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
                )
              else if (watchlistMovies.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bookmark_border_rounded,
                          size: 80,
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          "Your Watchlist is Empty!",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Save your favorite movies from Home or Search to watch later.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: watchlistMovies.length,
                    itemBuilder: (context, index) {
                      final movie = watchlistMovies[index] as Map<String, dynamic>;
                      final title = (movie["title"] ?? "Movie").toString();
                      final note = (movie["note"] ?? "").toString().trim();
                      final posterUrl = (movie["posterUrl"] ?? "").toString().trim();

                      return GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MovieDetailsScreen(
                                movieTitle: title,
                                movieGenre: (movie["genre"] ?? "Drama").toString(),
                                movieRating: (movie["rating"] ?? "8.0").toString(),
                                movieYear: (movie["year"] ?? "2024").toString(),
                                posterUrl: posterUrl,
                              ),
                            ),
                          );
                          await _loadWatchlist();
                          widget.onWatchlistChanged?.call();
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1F1D2B),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 70,
                                height: 95,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade800,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: posterUrl.isNotEmpty
                                    ? Image.network(
                                  posterUrl,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                  errorBuilder: (_, __, ___) => const Center(
                                    child: Icon(
                                      Icons.movie_rounded,
                                      color: Colors.white24,
                                      size: 30,
                                    ),
                                  ),
                                )
                                    : const Center(
                                  child: Icon(
                                    Icons.movie_rounded,
                                    color: Colors.white24,
                                    size: 30,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      "${(movie["genre"] ?? "Drama").toString()} • ${(movie["year"] ?? "2024").toString()}",
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.5),
                                        fontSize: 13,
                                      ),
                                    ),
                                    if (note.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        "Note: $note",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.amber, fontSize: 12),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.star, color: Colors.amber, size: 14),
                                        const SizedBox(width: 4),
                                        Text(
                                          (movie["rating"] ?? "8.0").toString(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_note_rounded, color: Colors.white70),
                                onPressed: () => _editMovieNote(index),
                              ),
                              IconButton(
                                icon: const Icon(Icons.bookmark_rounded, color: Color(0xFFE50914)),
                                onPressed: () async {
                                  await WatchlistStorage.removeMovie(title);
                                  setState(() {
                                    watchlistMovies.removeAt(index);
                                  });
                                  widget.onWatchlistChanged?.call();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Removed from Watchlist",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      backgroundColor: Color(0xFFE50914),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}