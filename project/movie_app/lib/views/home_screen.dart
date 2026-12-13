import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'search_screen.dart';
import 'watchlist_screen.dart';
import 'profile_screen.dart';
import 'movie_details_screen.dart';

class MovieCatalog {
  static const movies = [
    {
      "title": "Inception",
      "genre": "Sci-Fi",
      "rating": "8.8",
      "year": "2010",
      "synopsis":
      "A skilled thief who steals corporate secrets through dream-sharing technology is given an inverse task of planting an idea.",
    },
    {
      "title": "The Dark Knight",
      "genre": "Action",
      "rating": "9.0",
      "year": "2008",
      "synopsis":
      "Batman faces the Joker, a criminal mastermind who plunges Gotham into anarchy and tests every limit of heroism.",
    },
    {
      "title": "Interstellar",
      "genre": "Sci-Fi",
      "rating": "8.7",
      "year": "2014",
      "synopsis":
      "A team of explorers travels through a wormhole in space in an attempt to ensure humanity's survival.",
    },
    {
      "title": "Avengers: Endgame",
      "genre": "Action",
      "rating": "8.4",
      "year": "2019",
      "synopsis":
      "The surviving Avengers assemble once more to reverse Thanos's actions and restore balance to the universe.",
    },
    {
      "title": "Joker",
      "genre": "Drama",
      "rating": "8.4",
      "year": "2019",
      "synopsis":
      "In Gotham City, a struggling comedian's descent into madness sparks a wider social movement.",
    },
    {
      "title": "Spider-Man: Across the Spider-Verse",
      "genre": "Animation",
      "rating": "8.7",
      "year": "2023",
      "synopsis":
      "Miles Morales journeys across the multiverse and encounters a team of Spider-People charged with protecting its existence.",
    },
  ];
}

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
  }

  Future<void> _loadUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final name = doc.data()?['name']?.toString();
    if (name != null && name.isNotEmpty && mounted) {
      setState(() => userName = name);
    }
  }

  Future<void> _openDetails(Map<String, String> movie) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovieDetailsScreen(
          movieTitle: movie["title"] ?? "Unknown Movie",
          movieGenre: movie["genre"] ?? "Drama",
          movieRating: movie["rating"] ?? "8.0",
          movieYear: movie["year"] ?? "2024",
          synopsis: movie["synopsis"],
        ),
      ),
    );
    widget.onWatchlistChanged();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = categories[selectedCategoryIndex];
    final displayedMovies = selectedCategory == "All"
        ? MovieCatalog.movies
        : MovieCatalog.movies
        .where((m) => (m["genre"] ?? "").toLowerCase() == selectedCategory.toLowerCase())
        .toList();

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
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
                        border: Border.all(color: const Color(0xFFE50914), width: 1.5),
                      ),
                      child: const Icon(Icons.person, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFE50914).withValues(alpha: 0.85),
                      const Color(0xFF1F1D2B),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -10,
                      bottom: -10,
                      child: Icon(
                        Icons.movie,
                        size: 180,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                          const Text(
                            "Cyberpunk 2077\nEdgerunners",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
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
                            onPressed: () => _openDetails({
                              "title": "Cyberpunk 2077: Edgerunners",
                              "genre": "Sci-Fi / Animation",
                              "rating": "9.1",
                              "year": "2022",
                              "synopsis":
                              "A street kid in Night City tries to survive in a technology and body-modification obsessed future.",
                            }),
                            icon: const Icon(Icons.play_arrow, color: Colors.white),
                            label: const Text(
                              "Watch Now",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFE50914) : const Color(0xFF1F1D2B),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          categories[index],
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedCategory == "All" ? "Popular Movies" : "$selectedCategory Movies",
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

            displayedMovies.isEmpty
                ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1D2B),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  "No $selectedCategory titles in catalog right now. Try 'All' or Search.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                ),
              ),
            )
                : SizedBox(
              height: 230,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                itemCount: displayedMovies.length,
                itemBuilder: (context, index) {
                  final movie = displayedMovies[index];
                  return GestureDetector(
                    onTap: () => _openDetails(movie),
                    child: Container(
                      width: 140,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F1D2B),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 150,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade800,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            ),
                            child: const Center(
                              child: Icon(Icons.movie, size: 50, color: Colors.white24),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  movie["title"] ?? "Movie",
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
                                    const Icon(Icons.star, color: Colors.amber, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      movie["rating"] ?? "8.0",
                                      style: const TextStyle(color: Colors.grey, fontSize: 12),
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
    return title.toLowerCase().trim().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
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
      final data = doc.data();
      data['docId'] = doc.id;
      return data;
    }).toList();
  }

  static Future<void> addOrUpdateMovie(Map<String, String> movie) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final title = movie["title"] ?? "movie";
    final id = _docId(title);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('watchlist')
        .doc(id)
        .set({
      "title": movie["title"] ?? "",
      "genre": movie["genre"] ?? "Drama",
      "rating": movie["rating"] ?? "8.0",
      "year": movie["year"] ?? "2024",
      "note": movie["note"] ?? "",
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