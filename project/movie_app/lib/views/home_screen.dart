import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/tmdb_service.dart';
import 'search_screen.dart';
import 'watchlist_screen.dart';
import 'profile_screen.dart';
import 'movie_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedBottomNavIndex = 0;
  int watchlistRefreshKey = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeTabContent(
        onWatchlistChanged: () => setState(() => watchlistRefreshKey++),
        onSwitchTab: (tab) => setState(() => selectedBottomNavIndex = tab),
      ),
      SearchScreen(
        onWatchlistChanged: () => setState(() => watchlistRefreshKey++),
      ),
      WatchlistScreen(
        key: ValueKey(watchlistRefreshKey),
        onWatchlistChanged: () => setState(() => watchlistRefreshKey++),
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF171725),
      body: screens[selectedBottomNavIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1F1D2B),
        selectedItemColor: const Color(0xFFE50914),
        unselectedItemColor: Colors.grey,
        currentIndex: selectedBottomNavIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (int index) {
          setState(() {
            selectedBottomNavIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: "Search"),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_border_rounded), label: "Watchlist"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: "Profile"),
        ],
      ),
    );
  }
}

class HomeTabContent extends StatefulWidget {
  final VoidCallback onWatchlistChanged;
  final ValueChanged<int> onSwitchTab;

  const HomeTabContent({
    super.key,
    required this.onWatchlistChanged,
    required this.onSwitchTab,
  });

  @override
  State<HomeTabContent> createState() => _HomeTabContentState();
}

class _HomeTabContentState extends State<HomeTabContent> {
  int selectedCategoryIndex = 0;
  String userName = "User";
  List<dynamic> displayedMovies = [];
  Map<String, dynamic>? featuredMovie;
  bool isLoadingMovies = true;
  String? moviesError;

  final categories = [
    "All",
    "Action",
    "Comedy",
    "Sci-Fi",
    "Horror",
    "Romance",
    "Drama",
    "Animation",
  ];

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadMovies();
  }

  Future<void> _loadUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final doc =
    await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final name = doc.data()?['name']?.toString();
    if (name != null && name.isNotEmpty && mounted) {
      setState(() => userName = name);
    }
  }

  Future<void> _loadMovies() async {
    setState(() {
      isLoadingMovies = true;
      moviesError = null;
    });

    try {
      final movies = await TmdbService.fetchMovies(
        category: categories[selectedCategoryIndex],
      );
      if (!mounted) return;
      setState(() {
        displayedMovies = movies;
        featuredMovie = movies.isNotEmpty
            ? Map<String, dynamic>.from(movies.first as Map)
            : null;
        isLoadingMovies = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        featuredMovie = null;
        moviesError =
        "Unable to load live movies. Check your TMDB API key or internet.";
        isLoadingMovies = false;
      });
    }
  }

  Future<void> _openDetails(Map<String, dynamic> movie) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovieDetailsScreen(
          movieTitle: (movie["title"] ?? "Unknown Movie").toString(),
          movieGenre: (movie["genre"] ?? "Drama").toString(),
          movieRating: (movie["rating"] ?? "8.0").toString(),
          movieYear: (movie["year"] ?? "2024").toString(),
          synopsis: movie["synopsis"]?.toString(),
          posterUrl: movie["posterUrl"]?.toString(),
        ),
      ),
    );
    widget.onWatchlistChanged();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = categories[selectedCategoryIndex];
    final bannerTitle = (featuredMovie?["title"] ??
        (isLoadingMovies ? "Loading Featured..." : "Featured Movie"))
        .toString();
    final bannerPosterUrl = (featuredMovie?["posterUrl"] ?? "").toString();

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Bar
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome Back, $userName 👋",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Let's Watch Movie!",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => widget.onSwitchTab(3),
                    child: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFE50914).withValues(alpha: 0.2),
                        border: Border.all(
                            color: const Color(0xFFE50914), width: 1.5),
                      ),
                      child: const Icon(Icons.person, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 2. Dynamic Featured Banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                height: 200,
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF1F1D2B),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (bannerPosterUrl.isNotEmpty)
                      Image.network(
                        bannerPosterUrl,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF171725).withValues(alpha: 0.92),
                            const Color(0xFF171725).withValues(alpha: 0.55),
                            Colors.transparent,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              "FEATURED",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: 220,
                            child: Text(
                              bannerTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE50914),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: featuredMovie == null
                                ? null
                                : () => _openDetails(featuredMovie!),
                            icon: const Icon(Icons.play_arrow, color: Colors.white),
                            label: const Text(
                              "Watch Now",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // 3. Category Selector
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final bool isSelected = selectedCategoryIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategoryIndex = index;
                      });
                      _loadMovies();
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFE50914)
                            : const Color(0xFF1F1D2B),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          categories[index],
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
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            // 4. Section Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedCategory == "All"
                        ? "Popular Movies"
                        : "$selectedCategory Movies",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onSwitchTab(1),
                    child: const Text(
                      "See All",
                      style: TextStyle(color: Color(0xFFE50914)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 5. Movies List / Loading / Error
            if (isLoadingMovies)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFFE50914)),
                ),
              )
            else if (moviesError != null)
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F1D2B),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        moviesError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7)),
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
              )
            else if (displayedMovies.isEmpty)
                Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F1D2B),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      "No $selectedCategory movies found right now.",
                      textAlign: TextAlign.center,
                      style:
                      TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 255,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: displayedMovies.length,
                    itemBuilder: (context, index) {
                      final movie = displayedMovies[index] as Map<String, dynamic>;
                      final posterUrl = (movie["posterUrl"] ?? "").toString();

                      return GestureDetector(
                        onTap: () => _openDetails(movie),
                        child: Container(
                          width: 145,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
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
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade800,
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(16)),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: posterUrl.isNotEmpty
                                      ? Image.network(
                                    posterUrl,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.topCenter,
                                    errorBuilder: (_, __, ___) =>
                                    const Center(
                                      child: Icon(Icons.movie,
                                          size: 50, color: Colors.white24),
                                    ),
                                  )
                                      : const Center(
                                    child: Icon(Icons.movie,
                                        size: 50, color: Colors.white24),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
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
                                      children: [
                                        const Icon(Icons.star,
                                            color: Colors.amber, size: 14),
                                        const SizedBox(width: 4),
                                        Text(
                                          (movie["rating"] ?? "8.0").toString(),
                                          style: const TextStyle(
                                              color: Colors.grey, fontSize: 12),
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
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class WatchlistStorage {
  static String _docId(String title) {
    return title
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }

  static Future<List<dynamic>> loadMovies() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('watchlist')
        .get();

    return snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['docId'] = doc.id;
      return data;
    }).toList();
  }

  static Future<void> addOrUpdateMovie(Map<String, dynamic> movie) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final title = (movie["title"] ?? "movie").toString();
    final id = _docId(title);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('watchlist')
        .doc(id)
        .set({
      "title": (movie["title"] ?? "").toString(),
      "genre": (movie["genre"] ?? "Drama").toString(),
      "rating": (movie["rating"] ?? "8.0").toString(),
      "year": (movie["year"] ?? "2024").toString(),
      "posterUrl": (movie["posterUrl"] ?? "").toString(),
      "note": (movie["note"] ?? "").toString(),
    }, SetOptions(merge: true));
  }

  static Future<void> removeMovie(String title) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final id = _docId(title);
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('watchlist')
        .doc(id)
        .delete();
  }

  static Future<void> updateNote(String title, String note) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final id = _docId(title);
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('watchlist')
        .doc(id)
        .update({"note": note});
  }
}