import 'package:flutter/material.dart';
import '../services/tmdb_service.dart';
import 'movie_details_screen.dart';

class SearchScreen extends StatefulWidget {
  final VoidCallback? onWatchlistChanged;

  const SearchScreen({super.key, this.onWatchlistChanged});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();
  int selectedFilterIndex = 0;
  List<dynamic> movies = [];
  bool isLoading = true;
  String? errorMessage;

  final List<String> filters = [
    "All",
    "Action",
    "Drama",
    "Sci-Fi",
    "Animation",
    "Horror",
  ];

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await TmdbService.fetchMovies(
        category: filters[selectedFilterIndex],
        query: searchController.text,
      );
      if (!mounted) return;
      setState(() {
        movies = results;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        errorMessage =
        "Unable to fetch movies from TMDB. Check your API key or internet.";
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String searchQuery = searchController.text.toLowerCase().trim();
    final String selectedCategory = filters[selectedFilterIndex];

    final filteredMovies = movies.where((item) {
      final movie = item as Map<String, dynamic>;
      final title = (movie["title"] ?? "").toString().toLowerCase();
      final genre = (movie["genre"] ?? "").toString().toLowerCase();
      final bool matchesSearch = searchQuery.isEmpty ||
          title.contains(searchQuery) ||
          genre.contains(searchQuery);
      final bool matchesCategory =
          selectedCategory == "All" || genre == selectedCategory.toLowerCase();
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF171725),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Search Movies",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1D2B),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: searchController,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (_) {
                    setState(() {});
                    _loadMovies();
                  },
                  decoration: InputDecoration(
                    hintText: "Search title, genre...",
                    hintStyle:
                    TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                    prefixIcon:
                    const Icon(Icons.search, color: Color(0xFFE50914)),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        searchController.clear();
                        setState(() {});
                        _loadMovies();
                      },
                    )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  itemBuilder: (context, index) {
                    final bool isSelected = selectedFilterIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedFilterIndex = index;
                        });
                        _loadMovies();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFE50914)
                              : const Color(0xFF1F1D2B),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          filters[index],
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.6),
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Result Movies",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "${filteredMovies.length} Found",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              if (isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFE50914)),
                  ),
                )
              else if (errorMessage != null)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE50914),
                            ),
                            onPressed: _loadMovies,
                            child: const Text(
                              "Retry",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (filteredMovies.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 60,
                            color: Colors.white24,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "No Movies Found",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "Try searching with another keyword or genre.",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: GridView.builder(
                      itemCount: filteredMovies.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: 0.62,
                      ),
                      itemBuilder: (context, index) {
                        final movie =
                        filteredMovies[index] as Map<String, dynamic>;
                        final posterUrl = (movie["posterUrl"] ?? "").toString();

                        return GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MovieDetailsScreen(
                                  movieTitle:
                                  (movie["title"] ?? "Movie").toString(),
                                  movieGenre:
                                  (movie["genre"] ?? "Drama").toString(),
                                  movieRating:
                                  (movie["rating"] ?? "8.0").toString(),
                                  movieYear:
                                  (movie["year"] ?? "2024").toString(),
                                  synopsis: movie["synopsis"]?.toString(),
                                  posterUrl: posterUrl,
                                ),
                              ),
                            );
                            widget.onWatchlistChanged?.call();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF1F1D2B),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    width: double.infinity,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF282638),
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(16),
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: posterUrl.isNotEmpty
                                        ? Image.network(
                                      posterUrl,
                                      fit: BoxFit.cover,
                                      alignment: Alignment.topCenter,
                                      loadingBuilder: (
                                          context,
                                          child,
                                          loadingProgress,
                                          ) {
                                        if (loadingProgress == null) {
                                          return child;
                                        }
                                        return const Center(
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFFE50914),
                                          ),
                                        );
                                      },
                                      errorBuilder: (_, __, ___) =>
                                      const Center(
                                        child: Icon(
                                          Icons.movie_rounded,
                                          size: 50,
                                          color: Colors.white24,
                                        ),
                                      ),
                                    )
                                        : const Center(
                                      child: Icon(
                                        Icons.movie_rounded,
                                        size: 50,
                                        color: Colors.white24,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (movie["title"] ?? "Movie").toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            (movie["genre"] ?? "Drama")
                                                .toString(),
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.5),
                                              fontSize: 12,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                color: Colors.amber,
                                                size: 13,
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                (movie["rating"] ?? "8.0")
                                                    .toString(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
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